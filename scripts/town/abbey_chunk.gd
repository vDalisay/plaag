extends "res://scripts/town/chunk.gd"
## A crossing in the Abbey. Pairs of piers continue in long files along z.
## Either flank is a side room with a door halfway down the aisle, and a
## straight walk to its altar. A Square can remove all the masonry at once
## without touching the pavement. The rite's court is open from the start.

const Kit := preload("res://scripts/town/abbey_kit.gd")
const RITE := "abbey_rite"
const AISLE_X := 9.65
const PEW_Z := 5.3
const SHRINE_Z := -9.65

static var _cuts := {}


static func hall_at(cell: Vector2i, world_seed: int, themes: Array) -> String:
	if themes.size() > 1 and cell == Vector2i.ZERO:
		return "nave"
	var chosen: String = plan(cell, world_seed, themes)[0]
	return RITE if chosen == "rite" else chosen


func begin(at: Vector2i, world_seed: int, themes: Array) -> void:
	coordinate = at
	chunk_seed = hash([world_seed, at])
	kind = hall_at(at, world_seed, themes)
	facing = 1
	origin = Vector3(at.x * SIZE, 0, at.y * SIZE)
	bounds = Rect2(Vector2(at * SIZE) - Vector2.ONE * SIZE / 2, Vector2.ONE * SIZE)
	_k = Props.new(chunk_seed)
	_collision = StaticBody3D.new()
	add_child(_collision)
	add_child(scenery)


func warm_merchant_front() -> void:
	pass


func dress_ground() -> void:
	# Leave the same sheet of paper under the outermost streaming lots.
	StreetGround.lay(self, "abbey", origin, facing, [], SIZE)
	if DisplayServer.get_name() == "headless":
		return
	if not _cuts.has(kind):
		_cuts[kind] = [Kit.pavement(kind), Kit.arcade(kind, fixtures())]
	var flags := MeshInstance3D.new()
	flags.name = "AbbeyFloor"
	flags.mesh = _cuts[kind][0]
	flags.material_override = Kit.material()
	flags.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flags.position = origin
	add_child(flags)


func pave() -> void:
	pass


## [piece, x, z, width, depth, height]. The choir screen is cut short on
## either side of the door. No impassable lip crosses the nave or the aisle.
func fixtures() -> Array:
	var pieces := []
	for side: int in [-1, 1]:
		for end: int in [-1, 1]:
			if kind == RITE:
				pieces.append(["pier", side * 12.35, end * 12.35, 1.65, 1.65, 2.45])
				continue
			pieces.append(["pier", side * 6.55, end * 4.65, 1.65, 1.65, 2.05])
			pieces.append(["pier", side * 6.55, end * 12.45, 1.8, 1.8, 2.65])
			pieces.append(["screen", side * 6.55, end * 5.9, 0.73, 1.48, 1.20])
			pieces.append(["screen", side * 6.55, end * 11.22, 0.73, 1.56, 1.38])
			# One wall per seam, owned by the street on the west.
			if side == 1:
				pieces.append(["arcade", 13.32, end * 8.82, 1.26, 10.36, 3.8])
		if kind != RITE:
			pieces.append(["altar" if side < 0 else kind, side * AISLE_X, -12.02, 3.8, 1.85, 1.1])
			pieces.append(["stalls", side * AISLE_X, 12.0, 3.6, 1.3, 1.1])
	return pieces


func furnish() -> void:
	for piece: Array in fixtures():
		_add_box(Transform3D(Basis.IDENTITY, _spot(piece[1], piece[2])), Vector3(piece[3], piece[5], piece[4]))


func place_scenery() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var stone := MeshInstance3D.new()
	stone.name = "AbbeyArcade"
	stone.mesh = _cuts[kind][1]
	stone.material_override = Kit.material()
	stone.position = origin
	scenery.add_child(stone)


func stock() -> void:
	if kind != RITE:
		var scrap := Scrap.new()
		scrap.kind = &"bone" if kind == "ossuary" else &"crumb"
		scrap.position = _spot(AISLE_X, 2.5)
		scrap.pickup_radius = Run.stat("scrap_radius")
		add_child(scrap)
	region.bake(bounds, _blockers)


## Positions for AbbeyFolk to populate once the Colony can reach the lot.
func side_room() -> Dictionary:
	if kind == RITE or has_meta("square_yard"):
		return {}
	return {"prayer": _spot(-AISLE_X, PEW_Z), "chapel": _spot(-AISLE_X, SHRINE_Z),
		"prey": _spot(AISLE_X, PEW_Z), "watch": _spot(AISLE_X, SHRINE_Z)}
