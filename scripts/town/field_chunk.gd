## A street of the Countryside (areas.gd): open farmland on the road to the Abbey
## in a plague year, built in the town street's stages (chunk_round.gd) and seen
## as a town street is.
##
## Rows face the camera and away by turns (even rows +1, odd rows -1), as the
## Harbour's and the Pits' do. Where two rows meet front to front runs the road
## to the Abbey, each street drawing its own half of it; behind each street's
## half of the road stands its hedge with a gate, and behind that its field:
## stubble with its stooks and the corn not yet reaped, ploughland with the
## plough left in its last furrow, a sheepfold of hurdles, a farmstead, an
## orchard, a mill on its pond and race, a wayside shrine with its fresh graves,
## a crossroads with its hollow lane, fingerpost and gibbet. Two rows meet back
## to back along a hedge (the even row's), and every street keeps the hedge on
## its own +x side, so every field is shut in with a gate or a gap in each side.
## Where the lattice puts one (green_of), four streets round a back-to-back seam
## are a village green with no hedges between them, its cottages round it with
## their backs to the road: an Exterminators' Square takes it whole. Once a run
## (hanged_of), four more round another seam are the Hanged King's lea: one
## pasture with no house and no hedge inside it, the dead tree where the four
## meet (church/hanged_tree.gd); round.gd reserves its four streets.
##
## Hedges, walls and hurdles are walls to the Colony, the Lead Rat and the Crowd
## (blockers laid down when the street is furnished, so a Square takes them away
## with the rest of its furniture); the gates and gaps are open. The mill's pond
## and race are water (flagged "water", which neither a Square nor a falling
## house takes away), crossed at the footbridge and the ford.
extends "res://scripts/town/chunk.gd"

const Kit := preload("res://scripts/town/field_kit.gd")
const HK := preload("res://scripts/town/harbour_kit.gd")
const PK := preload("res://scripts/town/pits_kit.gd")

## The Countryside's street kinds (areas.gd COUNTRYSIDE_STREETS), its green and its rite's yard.
const KINDS_OF := ["stubble", "ploughed", "sheepfold", "farmstead", "orchard", "mill", "shrine", "crossroads"]
const GREEN := "green"
const HANGED := "hanged"
const RITE := "field_rite"
## The First Night's gate's yard (first_night.gd): its streets, the Town's wall along
## frame z YARD_WALL_Z behind the road, and the gap its gate keeps (metres).
const YARD := "gate_yard"
const YARD_GATE := "gate_yard_gate"
const YARD_WALL_Z := -4.0
const YARD_GAP := 5.2
## One green to so many blocks of four streets, along x and z.
const GREEN_EVERY := Vector2i(3, 2)
## The Hanged King's lea lies this far from the start (its middle, metres).
const HANGED_NEAR := 70.0
const HANGED_FAR := 130.0
## A quarter of the tree's trunk stands in each of its four streets, solid.
const TRUNK_QUARTER := 0.9

const FRONT_Z := 9.9             # the hedge behind the road
const BACK_Z := -13.2            # the hedge along a back-to-back seam (the even row's)
const SIDE_X := 13.3             # the hedge along a street's own +x side
const HEDGE_W := 1.35
const HEDGE_H := 1.85
const GAP := 4.4                 # a gate's open width
const ROAD_HALF := 2.3           # the road's half width
const SWAY := 0.45               # how far the road wanders either side of the seam
const RUT := 0.85                # the ruts either side of the road's middle

var _models: Array[String] = []
var _variant := 0                # a green's: +1 where its middle lies at the street's +x, -1 at -x

static var _cuts := {}
static var _grounds := {}


# ---------------------------------------------------------------- the plan
## The street a cell is built as: [kind, facing, variant]. A rite's yard where
## one is reserved (or a single theme where one is asked for); a quarter of a
## village green where the lattice puts one; else the theme by the town's die.
static func field_plan(at: Vector2i, world_seed: int, themes: Array) -> Array:
	var facing := 1 if posmod(at.y, 2) == 0 else -1
	if themes.size() == 1:
		var only: String = themes[0]
		var k := RITE if only == "rite" else only
		return [k, facing, green_variant(at, facing) if k == GREEN or k == HANGED else 0]
	if green_of(at, world_seed) != Vector2i.MAX:
		return [GREEN, facing, green_variant(at, facing)]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, at])
	var theme: String = themes[rng.randi_range(0, themes.size() - 1)]
	return [RITE if theme == "rite" else theme, facing, 0]


## Which side of a green's quarter its middle lies, in the street's own x: +1 or -1.
static func green_variant(at: Vector2i, facing: int) -> int:
	return (1 if posmod(at.x, 2) == 0 else -1) * facing


## The top-left cell of the village green whose four streets hold `at` (an odd
## row and the even row under it, an even column and the next), or Vector2i.MAX.
static func green_of(at: Vector2i, world_seed: int) -> Vector2i:
	var top := Vector2i(at.x - posmod(at.x, 2), at.y if posmod(at.y, 2) == 1 else at.y - 1)
	var block := Vector2i(top.x / 2, (top.y - 1) / 2)
	var sb := Vector2i(floori(float(block.x) / GREEN_EVERY.x), floori(float(block.y) / GREEN_EVERY.y))
	return top if green_in(sb, world_seed) == top else Vector2i.MAX


## The green's top-left cell in a lattice block `sb`.
static func green_in(sb: Vector2i, world_seed: int) -> Vector2i:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, "green", sb])
	var ox := rng.randi_range(0, GREEN_EVERY.x - 1)
	var oz := rng.randi_range(0, GREEN_EVERY.y - 1)
	return Vector2i(2 * (sb.x * GREEN_EVERY.x + ox), 2 * (sb.y * GREEN_EVERY.y + oz) + 1)


## The village greens round `p`, nearest first: their top-left cells.
static func greens_near(p: Vector3, world_seed: int) -> Array[Vector2i]:
	var cell := Vector2i(roundi(p.x / SIZE), roundi(p.z / SIZE))
	var block := Vector2i(floori(cell.x / 2.0), floori((cell.y - 1) / 2.0))
	var sb := Vector2i(floori(float(block.x) / GREEN_EVERY.x), floori(float(block.y) / GREEN_EVERY.y))
	var out: Array[Vector2i] = []
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			out.append(green_in(sb + Vector2i(dx, dz), world_seed))
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return Vector2(p.x, p.z).distance_squared_to(green_middle(a)) < Vector2(p.x, p.z).distance_squared_to(green_middle(b)))
	return out


## The middle of a green from its top-left cell, on the ground (x, z).
static func green_middle(top_left: Vector2i) -> Vector2:
	return Vector2(top_left * SIZE) + Vector2(SIZE, SIZE) * 0.5


## The top-left cell of the Hanged King's lea for a run of `world_seed` (four
## streets round a back-to-back seam, as a green's are), by its own die among
## the blocks whose middle lies HANGED_NEAR to HANGED_FAR from the start and
## that are not a green; Vector2i.MAX if none is.
static func hanged_of(world_seed: int) -> Vector2i:
	var blocks: Array[Vector2i] = []
	for by in range(-4, 4):
		for bx in range(-4, 4):
			var top := Vector2i(2 * bx, 2 * by + 1)
			var d := green_middle(top).length()
			if d < HANGED_NEAR or d > HANGED_FAR or green_of(top, world_seed) == top:
				continue
			blocks.append(top)
	if blocks.is_empty():
		return Vector2i.MAX
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, "hanged_tree"])
	return blocks[rng.randi_range(0, blocks.size() - 1)]


## Where an Exterminators' Square may straddle four streets: on a back-to-back
## seam, whole ground between the hedges of two roads; on a village green where
## one lies on the seam within two streets of it.
static func square_cell(cell: Vector2i, ahead: Vector3, world_seed: int) -> Vector2i:
	var top := cell
	if posmod(cell.y, 2) == 0:
		top = cell + (Vector2i.UP if ahead.z - cell.y * SIZE < SIZE * 0.5 else Vector2i.DOWN)
	for dx: int in [0, -1, 1, -2, 2]:
		var c := Vector2i(top.x + dx, top.y)
		if posmod(c.x, 2) == 0 and green_of(c, world_seed) == c:
			return c
	return top


## The middle of the road at x in a street's own frame (z), the road shared with
## the row beyond the street's front: the same line seen from either side.
static func road_z(x: float, cam: float) -> float:
	return 14.0 + cam * SWAY * cos(TAU * x / SIZE)


# ---------------------------------------------------------------- the build
func begin(at: Vector2i, world_seed: int, themes: Array) -> void:
	coordinate = at
	chunk_seed = hash([world_seed, at])
	var planned := field_plan(at, world_seed, themes)
	kind = planned[0]
	facing = planned[1]
	_variant = planned[2]
	origin = Vector3(at.x * SIZE, 0, at.y * SIZE)
	bounds = Rect2(Vector2(at * SIZE) - Vector2.ONE * SIZE / 2, Vector2.ONE * SIZE)
	_k = Props.new(chunk_seed)
	_collision = StaticBody3D.new()
	add_child(_collision)
	add_child(scenery)
	for house: Array in design(kind, _cam(), _variant)["houses"]:
		frontage.append(Vector3(house[1], house[2], house[3]))
		_models.append(house[0])


func wander_spot() -> Vector3:
	return _spot(0.6, -1.4)


func build_house(slot: int) -> void:
	var lot := frontage[slot]
	var pos := origin + Vector3(lot.x, 0, lot.y) * facing
	var yaw := lot.z + (180 if facing < 0 else 0)
	_place_kit_house({"pos": pos, "rot": yaw}, _models[slot], false, false)


func _paved_width() -> float:
	return 0.0


func dress_ground() -> void:
	_lay_ground()
	var cut := _cut_of(kind, _cam(), _variant)
	for r: Rect2 in cut["water"]:
		_add_box(Transform3D(Basis.IDENTITY, _spot(r.get_center().x, r.get_center().y)), Vector3(r.size.x, 0.8, r.size.y))
		_blockers.back()["water"] = true
	var kept := MeshInstance3D.new()
	kept.name = "FieldGround"
	kept.mesh = cut["kept"]
	kept.material_override = Kit.material()
	kept.position = origin
	kept.rotation.y = PI if facing < 0 else 0.0
	kept.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(kept)


func pave() -> void:
	pass


func furnish() -> void:
	var d := design(kind, _cam(), _variant)
	var cam := _cam()
	for t: Array in d["trees"]:
		if float(t[2]) == BACK_Z and not _has_back():
			continue
		_prop(t[0], t[1], t[2], 0.0, t[3])
	for p: Array in d["kit"]:
		if bool(p[5]):
			_prop(p[0], p[1], p[2], p[3], p[4])
		else:
			_market_detail(p[0], _spot(p[1], p[2]), float(p[3]) + (180 if facing < 0 else 0), p[4])
	var cut := _cut_of(kind, cam, _variant)
	for box: Array in cut["solid"]:
		var c: Vector2 = box[0]
		var size: Vector2 = box[1]
		_add_box(Transform3D(Basis(Vector3.UP, -float(box[2])), _spot(c.x, c.y)), Vector3(size.x, box[3], size.y))
	_front_stock.clear()
	if _batch:
		_gather_scenery()


func place_scenery() -> void:
	super()
	var land: ArrayMesh = _cut_of(kind, _cam(), _variant)["land"]
	if land != null:
		var mesh := MeshInstance3D.new()
		mesh.name = "FieldLand"
		mesh.mesh = land
		mesh.material_override = Kit.material()
		mesh.position = origin
		mesh.rotation.y = PI if facing < 0 else 0.0
		scenery.add_child(mesh)


func _dress_yards() -> void:
	pass


func _place_yard_mesh() -> void:
	pass


## The z sign of the street's own frame that looks at the camera.
func _cam() -> float:
	return 1.0 if facing > 0 else -1.0


func _has_back() -> bool:
	return facing > 0 and kind != GREEN and kind != HANGED


func _lay_ground() -> void:
	var key := "%s|%d|%d" % [kind, int(_cam()), _variant]
	if not _grounds.has(key):
		_grounds[key] = _ground_mesh(kind, _cam(), _variant)
	if StreetGround._paper == null:
		StreetGround._paper = ShaderMaterial.new()
		StreetGround._paper.shader = preload("res://shaders/ink/town_ground.gdshader")
		StreetGround._paper.set_shader_parameter("wash_texture", preload("res://Assets/ink/textures/wash.png"))
		StreetGround._paper.set_shader_parameter("albedo_texture", preload("res://Assets/ink/textures/town_ground.png"))
	var ground := MeshInstance3D.new()
	ground.mesh = _grounds[key]
	ground.material_override = StreetGround._paper
	ground.position = origin
	ground.rotation.y = PI if facing < 0 else 0.0
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ground)


## The street's ground as the town's paper: short grass, the road's half worn to
## earth, the tracks from the gates, a farmyard trodden bare. A metre's square
## at a time.
static func _ground_mesh(street: String, cam: float, variant: int) -> ArrayMesh:
	var d := design(street, cam, variant)
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * SIZE
	plane.subdivide_width = SIZE - 1
	plane.subdivide_depth = SIZE - 1
	var arrays := plane.get_mesh_arrays()
	var colours := PackedColorArray()
	var uv := PackedVector2Array()
	var noise := FastNoiseLite.new()
	noise.frequency = 1.15
	for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		colours.append(_pigment(Vector2(v.x, v.z), d, cam, noise))
		uv.append(Vector2(v.x, v.z) / 4.7)
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func _pigment(p: Vector2, d: Dictionary, cam: float, noise: FastNoiseLite) -> Color:
	var fleck := noise.get_noise_2dv(p)
	var edge := smoothstep(0.0, 2.0, 14.0 - maxf(absf(p.x), absf(p.y)))
	var grass_share := 0.2 if d["green"] else 0.15
	var grass := Ink.CREAM.lerp(Ink.SAGE, grass_share + fleck * 0.06 * edge)
	var earth := Ink.CREAM.lerp(Ink.PAGE, 0.62 + fleck * 0.08 * edge)
	var worn := 0.0
	# The road: its half worn to earth, its edge broken.
	var road := absf(p.y - road_z(p.x, cam)) - ROAD_HALF
	worn = maxf(worn, 1.0 - smoothstep(-0.35, 0.45, road + fleck * 0.5))
	for t: Array in d["tracks"]:
		var a: Vector2 = t[0]
		var b: Vector2 = t[1]
		var gap := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) - float(t[2]) * 0.5
		worn = maxf(worn, (1.0 - smoothstep(-0.3, 0.6, gap + fleck * 0.6)) * 0.85)
	for r: Rect2 in d["yards"]:
		var inside := minf(minf(p.x - r.position.x, r.end.x - p.x), minf(p.y - r.position.y, r.end.y - p.y))
		worn = maxf(worn, smoothstep(-0.6, 1.2, inside + fleck * 0.7) * 0.9)
	var c := grass.lerp(earth, worn)
	c.a = worn
	return c


# ---------------------------------------------------------------- hooks
## The street's fields in world terms: {"rect", "kind" ("stubble", "pasture",
## "ploughed" or "orchard"), "cell"}.
func field_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for f: Array in design(kind, _cam(), _variant)["fields"]:
		out.append({"rect": _world_rect(f[1]), "kind": f[0], "cell": coordinate})
	return out


## The street's hedges, walls and hurdles standing, as straight runs on the
## ground: {"a", "b", "kind" ("hedge", "wall" or "hurdle"), "cell"}. None once
## a Square has cleared the street.
func hedge_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if has_meta("square_yard"):
		return out
	for l: Array in _cut_of(kind, _cam(), _variant)["lines"]:
		var a: Vector2 = l[0]
		var b: Vector2 = l[1]
		out.append({"a": _spot(a.x, a.y), "b": _spot(b.x, b.y), "kind": l[2], "cell": coordinate})
	return out


## The ways through the street's hedges: {"at" (the middle of the opening),
## "across" (unit, from the road's or the next field's side into this one),
## "width", "gate" (a gate hangs there), "cell"}.
func gate_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if has_meta("square_yard"):
		return out
	for g: Array in _cut_of(kind, _cam(), _variant)["gates"]:
		var at: Vector2 = g[0]
		var into: Vector2 = g[1]
		out.append({"at": _spot(at.x, at.y), "across": Vector3(into.x, 0.0, into.y) * facing, "width": g[2], "gate": g[3], "cell": coordinate})
	return out


## The middle of the road along the street's front, west to east.
func road_line() -> PackedVector3Array:
	var out := PackedVector3Array()
	for k in 7:
		var x := -12.0 + k * 4.0
		out.append(_spot(x, road_z(x, _cam())))
	if facing < 0:
		out.reverse()
	return out


func _world_rect(r: Rect2) -> Rect2:
	var a := _spot(r.position.x, r.position.y)
	var b := _spot(r.end.x, r.end.y)
	return Rect2(Vector2(minf(a.x, b.x), minf(a.z, b.z)), Vector2(absf(a.x - b.x), absf(a.z - b.z)))


# ---------------------------------------------------------------- the streets
## What stands in each kind of street, in its own frame (x along the row, z
## toward the road). Boundaries are pieces [kind, from, to, laid?]: "front" along
## FRONT_Z and "back" along BACK_Z (even rows only) in x, "side" along SIDE_X in
## z; the gaps between pieces are the ways through, "gates" ([where, at]) hang a
## gate in one. Every boundary is a hedge where a street's edge cuts it, so the
## next street's goes on. The middle of the street (where Gates and Bands come
## in), the wanderer's spot, the scrap's and a rite's place (rites.gd PLACE) stay
## open.
static func design(street: String, cam: float, variant: int) -> Dictionary:
	var d := {"houses": [], "front": [], "back": [], "side": [], "gates": [], "inner": [], "fields": [], "stubble": [], "plough": [],
			"corn": [], "tussocks": [], "stooks": [], "ricks": [], "carts": [], "ploughs": [], "scarecrows": [], "sheep": [],
			"pens": [], "mounds": [], "sacks": [], "graves": [], "calvary": [], "milestone": Vector2.INF, "fingerpost": Vector2.INF,
			"gibbet": Vector2.INF, "millstone": Vector2.INF, "ponds": [], "races": [], "fords": [], "bridges": [], "wheel": [],
			"water": [], "tracks": [], "yards": [], "ruts": [], "trees": [], "kit": [], "green": false, "blocks": []}
	var whole := Rect2(-13.6, -12.3, 26.0, 21.5)
	match street:
		"stubble":
			# The harvest half in: stooks standing in their rows, the corn not
			# yet reaped along the back, the wain loading, the barn.
			d.houses = [["warehouse", -8.0, -9.4, 0.0]]
			d.front = [["hedge", -14.0, 3.8, true], ["hedge", 8.2, 14.0]]
			d.back = [["hedge", -14.0, -3.2], ["hedge", 1.2, 14.0]]
			d.side = [["hedge", -14.0, -5.2], ["hedge", -0.8, 9.9]]
			d.gates = [["front", 6.0], ["back", -1.0], ["side", -3.0]]
			d.fields = [["stubble", whole]]
			d.stubble = [Rect2(-13.6, -6.6, 26.0, 15.4), Rect2(-2.8, -9.1, 15.2, 2.5)]
			d.corn = [[Rect2(1.4, -12.3, 10.8, 2.9), Vector2(0.0, 1.0)]]
			d.stooks = [[-10.6, -4.4, 0.1, 3], [-7.0, -4.2, -0.05, 2], [-3.4, -4.5, 0.08, 3], [4.0, -4.3, 0.0, 2], [7.6, -4.4, -0.1, 3], [11.0, -4.2, 0.05, 2],
					[-11.4, 1.4, 0.0, 3], [-7.8, 1.6, 0.1, 2], [-4.2, 1.3, -0.06, 3], [5.0, 1.5, 0.04, 3], [8.6, 1.3, -0.1, 2], [11.6, 1.6, 0.0, 2],
					[-9.6, 6.2, 0.06, 2], [-6.0, 6.0, -0.08, 3], [-2.4, 6.3, 0.0, 2], [11.0, 6.2, 0.1, 3]]
			d.carts = [[3.0, -6.9, 0.22, true]]
			d.tracks = [[Vector2(6.0, 9.6), Vector2(-5.2, -7.2), 2.2]]
			d.trees = [["tree_b", -11.2, FRONT_Z, 1.2], ["tree_b", 10.0, BACK_Z, 1.25]]
		"ploughed":
			# Ploughland nearly turned: furrow on furrow from the road back to
			# the plough, left standing in its last furrow, the stubble beyond.
			d.houses = [["cottage", 8.4, -9.6, 0.0]]
			d.front = [["hedge", -14.0, -9.2], ["hedge", -4.8, 14.0, true]]
			d.back = [["hedge", -14.0, -5.2], ["hedge", -0.8, 14.0]]
			d.side = [["hedge", -14.0, -0.2], ["hedge", 4.2, 9.9]]
			d.gates = [["front", -7.0], ["back", -3.0], ["side", 2.0]]
			d.fields = [["ploughed", Rect2(-12.0, -4.2, 23.0, 11.4)], ["stubble", Rect2(-13.6, -12.3, 18.0, 7.6)]]
			d.plough = [[Rect2(-12.0, -4.2, 23.0, 11.4), -1, -2.2]]
			d.stubble = [Rect2(-13.6, -12.0, 18.0, 7.2)]
			d.ploughs = [[-2.6, -4.0, 0.0]]
			d.scarecrows = [Vector2(-7.4, 2.6)]
			d.tracks = [[Vector2(-7.0, 9.6), Vector2(-7.0, 7.4), 2.0]]
			d.tussocks = [[Rect2(-13.6, 7.4, 26.0, 1.6), 5]]
			d.trees = [["tree_b", 4.0, FRONT_Z, 1.15]]
		"sheepfold":
			# Sheep country: dry-stone walls, the fold of hurdles, the flock.
			d.houses = [["cottage", -9.0, -9.8, 0.0]]
			d.front = [["hedge", -14.0, -11.4], ["wall", -11.9, -0.2], ["wall", 4.2, 11.9], ["hedge", 11.4, 14.0]]
			d.back = [["hedge", -14.0, 3.8], ["hedge", 8.2, 14.0]]
			d.side = [["wall", -14.0, -4.2], ["wall", 0.2, 9.9]]
			d.gates = [["front", 2.0], ["back", 6.0], ["side", -2.0]]
			d.fields = [["pasture", whole]]
			d.pens = [[1.0, 10.0, -10.0, false], [-10.0, -4.0, 1.0, true], [-10.0, -4.0, 10.0, true], [1.0, 4.2, -4.0, false], [7.2, 10.0, -4.0, false]]
			d.sheep = [[2.6, -8.6, 0.3, false], [4.4, -7.4, 2.6, true], [6.2, -8.8, -0.4, false], [8.3, -6.6, 1.9, false], [3.0, -5.6, -1.2, true],
					[6.6, -5.4, 0.8, false], [8.6, -8.9, 3.4, true], [-7.0, -2.0, 0.6, true], [-9.6, 3.6, -2.2, true], [-3.8, 5.6, 1.4, false],
					[6.0, 3.0, 2.8, true], [10.4, 5.8, 0.2, true]]
			d.kit = [["trough", -1.6, -6.4, 0.0, 1.15, true], ["hay_sheaf", 0.0, -8.6, 20.0, 1.2, false], ["hay_sheaf", 11.2, -2.4, -40.0, 1.2, false]]
			d.tussocks = [[Rect2(-13.6, -6.5, 14.0, 15.0), 9], [Rect2(1.0, -3.0, 11.0, 12.0), 6]]
			d.trees = [["tree_b", -5.6, 4.6, 0.95]]
			d.tracks = [[Vector2(2.0, 9.6), Vector2(5.7, -4.0), 2.0]]
		"farmstead":
			# The farm: the house and the barn round a trodden yard, the midden
			# and the rick, the pigs in their sty, the wain unhitched.
			d.houses = [["cottage", -8.8, -9.8, 0.0], ["warehouse", 6.6, -9.4, 0.0]]
			d.front = [["hedge", -14.0, -3.6], ["hedge", 1.6, 14.0]]
			d.back = [["hedge", -14.0, -4.2], ["hedge", 0.2, 14.0]]
			d.side = [["hurdle", -14.0, 2.2], ["hurdle", 6.6, 9.9]]
			d.gates = [["front", -1.0, 5.2], ["back", -2.0]]
			d.fields = [["pasture", Rect2(2.4, 1.6, 10.2, 7.4)]]
			d.yards = [Rect2(-12.6, -7.6, 25.0, 8.6)]
			d.tracks = [[Vector2(-1.0, 9.8), Vector2(-1.0, 0.0), 3.2]]
			d.mounds = [[-3.2, -5.4, 3.0, 1.6, 0.12]]
			d.ricks = [[8.6, -3.2, 0.0, Vector2(4.0, 2.6)]]
			d.carts = [[-7.6, -2.6, 0.42, false]]
			d.sacks = [[2.6, -6.4, 3]]
			# The sty, its hurdle gate on the yard side left open.
			d.pens = [[-12.6, -11.0, 2.4, false], [-12.6, -9.0, 5.8, false], [2.4, 5.8, -9.0, true], [2.4, 5.8, -12.6, true]]
			d.sheep = [[5.2, 4.4, 0.6, true], [8.6, 6.4, -2.0, true], [10.6, 3.6, 1.4, false]]
			d.kit = [["pig", -11.0, 4.0, 30.0, 1.15, false], ["pig", -10.0, 3.2, -120.0, 1.15, false], ["trough", -10.6, 6.8, 0.0, 1.0, true],
					["dovecote", 11.6, -5.6, 0.0, 1.0, true], ["hen", -5.6, -2.0, 40.0, 1.0, false], ["hen", -4.4, -1.2, 200.0, 1.0, false],
					["hen", 0.4, -3.4, 110.0, 1.0, false], ["log_pile", -12.4, -6.6, 90.0, 1.0, true]]
		"orchard":
			# The orchard: fruit trees in their rows in long grass, the skeps.
			d.houses = [["cottage", -9.2, -9.8, 0.0]]
			d.front = [["hedge", -14.0, -5.2], ["hedge", -0.8, 14.0, true]]
			d.back = [["hedge", -14.0, 4.8], ["hedge", 9.2, 14.0]]
			d.side = [["hedge", -14.0, 0.8], ["hedge", 5.2, 9.9]]
			d.gates = [["front", -3.0], ["back", 7.0], ["side", 3.0]]
			d.fields = [["orchard", whole]]
			for z: float in [-5.4, 5.6]:
				for x: float in [-10.5, -5.5, 4.5, 9.5]:
					d.trees.append(["tree_a", x, z, 0.82])
			for x: float in [-8.4, 6.6, 11.4]:
				d.trees.append(["tree_a", x, 0.4, 0.78])
			for x: float in [-1.5, 3.5]:
				d.trees.append(["tree_a", x, -10.0, 0.8])
			d.kit = [["bee_skeps", 10.8, -9.6, 0.0, 1.1, true], ["basket_grain", -5.2, 3.4, 30.0, 1.0, false], ["basket_grain", 6.2, -3.6, -10.0, 1.0, false]]
			d.tussocks = [[Rect2(-13.6, -9.0, 26.0, 18.0), 16]]
			d.tracks = [[Vector2(-3.0, 9.6), Vector2(-3.0, -7.0), 1.6]]
		"mill":
			# The mill: its pond held at the end of the street, the race along
			# the mill's long wall to the tail pool, the wheel standing in it
			# with its face to the eye, the footbridge and the ford across.
			# Laid out for the eye on +z and turned over for the other rows.
			var m := cam
			d.houses = [["gabled_house_1", 8.4, -5.4 * m, 180.0 if m > 0.0 else 0.0]]
			d.front = [["hedge", -14.0, -1.6], ["hedge", 2.8, 14.0]]
			d.back = [["hedge", -14.0, -12.8], ["hedge", -8.4, 14.0]]
			d.side = [["hedge", -14.0, 2.4], ["hedge", 6.8, 9.9]] if m > 0.0 else [["hedge", -14.0, -6.8], ["hedge", -2.4, 9.9]]
			d.gates = [["front", 0.6], ["back", -10.6]]
			d.fields = [["pasture", _mz(Rect2(-13.6, 1.0, 26.8, 8.4), m)]]
			var pond := PackedVector2Array()
			for q: Vector2 in [Vector2(-12.4, -5.2), Vector2(-11.0, -6.6), Vector2(-8.4, -6.9), Vector2(-5.8, -6.3), Vector2(-4.4, -4.8),
					Vector2(-3.9, -3.0), Vector2(-4.0, -1.6), Vector2(-4.6, -0.2), Vector2(-6.4, 0.7), Vector2(-9.2, 0.9), Vector2(-11.6, 0.2),
					Vector2(-12.7, -1.6), Vector2(-12.8, -3.6)]:
				pond.append(Vector2(q.x, q.y * m))
			var tail := PackedVector2Array()
			for q: Vector2 in [Vector2(10.6, -3.4), Vector2(11.4, -4.1), Vector2(12.6, -4.0), Vector2(13.1, -3.0), Vector2(13.0, -1.4),
					Vector2(12.2, -0.7), Vector2(11.0, -0.9), Vector2(10.6, -1.6)]:
				tail.append(Vector2(q.x, q.y * m))
			d.ponds = [pond, tail]
			d.races = [[Vector2(-4.6, -2.4 * m), Vector2(11.0, -2.4 * m), 1.4]]
			d.bridges = [[Vector2(-1.6, -3.45 * m), Vector2(-1.6, -1.35 * m)]]
			d.fords = [[Vector2(2.6, -3.35 * m), Vector2(2.6, -1.45 * m)]]
			d.wheel = [Vector3(7.6, 1.0, -2.4 * m), 1.4, Vector3(0.0, 0.0, 1.0), -1.0 * m]
			d.water = [_mz(Rect2(-12.6, -6.6, 8.4, 7.2), m), _mz(Rect2(-4.2, -3.1, 1.7, 1.4), m), _mz(Rect2(-0.7, -3.1, 2.4, 1.4), m),
					_mz(Rect2(3.5, -3.1, 7.3, 1.4), m), _mz(Rect2(10.8, -4.0, 2.3, 3.2), m)]
			d.sacks = [[12.3, -6.4 * m, 3]]
			d.millstone = Vector2(4.3, -6.6 * m)
			if m > 0.0:
				d.tracks = [[Vector2(0.6, 9.6), Vector2(2.6, -1.2), 2.0], [Vector2(2.6, -3.5), Vector2(4.8, -6.0), 1.6]]
			else:
				d.tracks = [[Vector2(0.6, 9.6), Vector2(2.6, 3.6), 2.0], [Vector2(2.6, 1.2), Vector2(0.0, -6.0), 1.6]]
			d.trees = [["tree_a", -10.4, -9.8 * m, 1.1], ["tree_b", -6.0, FRONT_Z, 1.2]]
			d.tussocks = [[_mz(Rect2(-13.6, 1.4, 26.0, 7.6), m), 8]]
		"shrine":
			# The wayside shrine: the calvary inside the wall by the road, the
			# plague dead buried by it, the votive niche, the yew.
			d.houses = [["cottage", 8.8, -9.8, 0.0]]
			d.front = [["hedge", -14.0, -11.4], ["wall", -11.9, -5.2], ["wall", -0.8, 11.9], ["hedge", 11.4, 14.0]]
			d.back = [["hedge", -14.0, 2.3], ["hedge", 6.7, 14.0]]
			d.side = [["hedge", -14.0, -8.2], ["hedge", -3.8, 9.9]]
			d.gates = [["back", 4.5], ["side", -6.0]]
			d.fields = [["pasture", whole]]
			d.calvary = [Vector2(-7.4, 7.3)]
			d.graves = [[-11.2, 2.8, PI * 0.5, true], [-9.3, 2.6, PI * 0.5 + 0.06, true], [-7.4, 2.9, PI * 0.5 - 0.08, false], [-11.0, -0.4, PI * 0.5 - 0.04, true]]
			d.kit = [["votive_shrine", 2.6, -8.6, 0.0, 1.25, true]]
			d.trees = [["tree_b", -11.0, -8.0, 1.35]]
			d.tracks = [[Vector2(-3.0, 9.6), Vector2(-3.0, 4.0), 1.8], [Vector2(-3.0, 4.0), Vector2(2.6, -7.0), 1.2]]
			d.tussocks = [[Rect2(-13.6, -6.0, 26.0, 14.0), 10]]
		"crossroads":
			# The crossroads: the hollow lane running back between high hedges on
			# their banks, the fingerpost and the milestone at its mouth, the
			# gibbet where everyone passing sees it.
			d.houses = [["cottage", -9.4, -10.2, 0.0]]
			d.front = [["hedge", -14.0, -2.9], ["hedge", 2.9, 14.0]]
			d.back = [["hedge", -14.0, -2.2], ["hedge", 2.2, 14.0]]
			d.side = [["hedge", -14.0, -11.8], ["hedge", -7.4, 9.9]]
			d.gates = [["back", 0.0], ["side", -9.6]]
			d.inner = [[Vector2(-3.6, FRONT_Z), Vector2(-3.6, -6.6), false, false], [Vector2(3.6, FRONT_Z), Vector2(3.6, -6.6), false, false]]
			d.fields = [["stubble", Rect2(-13.6, -6.6, 9.2, 15.8)], ["ploughed", Rect2(4.8, -5.6, 7.0, 12.8)], ["pasture", Rect2(-13.6, -12.3, 26.0, 5.4)]]
			d.stubble = [Rect2(-13.6, -6.2, 9.0, 15.0)]
			d.plough = [[Rect2(5.0, -5.4, 6.8, 12.6), 0]]
			d.stooks = [[-11.0, -3.6, 1.5, 2], [-7.6, -4.0, 1.62, 3], [-11.2, 1.2, 1.55, 2]]
			d.gibbet = Vector2(-7.6, 6.0)
			d.fingerpost = Vector2(4.4, 10.95)
			d.milestone = Vector2(-4.3, 11.0)
			d.tracks = [[Vector2(0.0, 11.0), Vector2(0.0, -14.0), 3.6]]
			d.ruts = [[Vector2(-0.8, 10.6), Vector2(-0.8, -6.2)], [Vector2(0.8, 10.6), Vector2(0.8, -6.2)]]
			d.tussocks = [[Rect2(-13.6, -12.3, 26.0, 5.0), 6]]
		GREEN:
			# A quarter of the village green: open grass to the middle, the
			# cottages round it with their backs to the road, the oak, the
			# well, the stocks and the preaching cross at its edges, a few
			# sheep grazing. `variant`: the side its middle lies.
			var u := float(variant)
			d.green = true
			var pair: Array = [["cottage", -5.0], ["gabled_house_2", 5.2]] if cam > 0.0 else [["gabled_house_1", -5.2], ["cottage", 5.4]]
			if (cam > 0.0) == (variant > 0):
				pair = [["cottage", -5.6], ["cottage", 5.0]]
			for h: Array in pair:
				d.houses.append([h[0], float(h[1]) * u, 8.7, 180.0])
			d.front = [["hedge", -14.0, -11.0], ["hedge", 11.0, 14.0]]
			if variant < 0:
				d.side = [["hedge", -14.0, -8.4], ["hedge", -4.0, 9.9]]
				d.gates = [["side", -6.2]]
			d.trees = [["tree_b", -10.2 * u, -8.6, 1.6]]
			d.kit = [["well", -9.0 * u, 2.2, 0.0, 1.5, true], ["stocks", -11.4 * u, -2.6, 90.0, 1.25, true]]
			d.calvary = [Vector2(-11.2 * u, 5.4)]
			d.sheep = [[2.0 * u, -6.0, 0.4, true], [5.4 * u, -2.2, 2.2, true], [-4.0 * u, -10.4, -0.8, false]]
			d.tracks = [[Vector2(0.2 * u, 11.0), Vector2(14.0 * u, -14.0), 1.5]]
			d.tussocks = [[Rect2(-13.6, -13.6, 4.0, 18.0), 4]]
		HANGED:
			# A quarter of the Hanged King's lea: one pasture to the dead tree where
			# the four streets meet, no house and no hedge inside it; a gate from the
			# road and, on its outer side, one from the next field; a trodden way to
			# the tree. `variant`: the side the tree lies.
			var u := float(variant)
			d.green = true
			d.front = [["hedge", -14.0, -2.4], ["hedge", 2.4, 14.0]]
			d.gates = [["front", 0.0]]
			if variant < 0:
				d.side = [["hedge", -14.0, -3.4], ["hedge", 1.0, 9.9]]
				d.gates.append(["side", -1.2])
			d.fields = [["pasture", whole]]
			d.tracks = [[Vector2(0.0, 11.0), Vector2(12.6 * u, -12.6), 1.3]]
			d.tussocks = [[Rect2(-13.6, 0.0, 26.0, 8.0), 6], [Rect2(-13.6, -12.0, 8.0, 10.0), 3]]
		YARD, YARD_GATE:
			# The First Night's gate's yard (docs/adr/0013; first_night/gate_yard.gd draws
			# the Town's wall and gate over it): trodden earth from the wall to the far
			# edge, no hedge and no house, wide open for the Gatewarden. Behind the road
			# the wall is solid; its gate's gap is in the street that keeps the gate.
			d.yards = [Rect2(-14.6, -14.6, 29.2, 29.2)]
			if cam > 0.0:
				if street == YARD:
					d.blocks = [[Vector2(0.0, YARD_WALL_Z), Vector2(28.0, 1.8), 0.0, 6.0]]
				else:
					var piece := 14.0 - YARD_GAP * 0.5
					d.blocks = [[Vector2(-14.0 + piece * 0.5, YARD_WALL_Z), Vector2(piece, 1.8), 0.0, 6.0],
							[Vector2(14.0 - piece * 0.5, YARD_WALL_Z), Vector2(piece, 1.8), 0.0, 6.0]]
		_:
			# A rite's yard: a quiet paddock, its middle left open for what will stand there.
			d.houses = [["cottage", 8.6, -9.8, 0.0]]
			d.front = [["hedge", -14.0, -6.6], ["hedge", -2.2, 14.0]]
			d.back = [["hedge", -14.0, -1.2], ["hedge", 3.2, 14.0]]
			d.side = [["hedge", -14.0, -4.2], ["hedge", 0.2, 9.9]]
			d.gates = [["front", -4.4], ["back", 1.0], ["side", -2.0]]
			d.fields = [["pasture", whole]]
			d.tussocks = [[Rect2(4.0, -6.0, 8.0, 14.0), 5]]
			d.tracks = [[Vector2(-4.4, 9.6), Vector2(-4.4, -2.0), 1.6]]
	return d


## `r` turned over in z when `m` is -1.
static func _mz(r: Rect2, m: float) -> Rect2:
	return r if m > 0.0 else Rect2(r.position.x, -r.end.y, r.size.x, r.size.y)


## The street's land cut once per kind, side and variant: the ground's marks
## (kept by a Square: furrows, stubble, the road's ruts, water), the land's
## standing pieces (in the scenery a Square clears: hedges, walls, gates, stooks,
## carts), the solid footprints ([middle, size, yaw, height]), the water's
## footprints, the boundary runs ([a, b, kind]) and the ways through ([middle,
## into, width, gate]).
static func _cut_of(street: String, cam: float, variant: int) -> Dictionary:
	var key := "%s|%d|%d" % [street, int(cam), variant]
	if _cuts.has(key):
		return _cuts[key]
	var d := design(street, cam, variant)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["fields", street, int(cam), variant])
	var kept := HK.Cut.new()
	var land := HK.Cut.new()
	var solid: Array = []
	var lines: Array = []
	var gates: Array = []
	var back := cam > 0.0 and street != GREEN and street != HANGED
	# The Hanged King's tree: a quarter of its trunk in each of its four streets.
	if street == HANGED:
		var q := TRUNK_QUARTER * 0.5
		solid.append([Vector2((SIZE * 0.5 - q) * float(variant), -(SIZE * 0.5 - q)), Vector2(TRUNK_QUARTER, TRUNK_QUARTER), 0.0, 3.0])
	# The boundaries.
	var runs: Array = []    # [kind, a, b, flat_a, flat_b, laid]
	for p: Array in d.front:
		runs.append([p[0], Vector2(p[1], FRONT_Z), Vector2(p[2], FRONT_Z), absf(p[1]) > 13.9, absf(p[2]) > 13.9, p.size() > 3 and p[3]])
	if back:
		for p: Array in d.back:
			runs.append([p[0], Vector2(p[1], BACK_Z), Vector2(p[2], BACK_Z), absf(p[1]) > 13.9, absf(p[2]) > 13.9, p.size() > 3 and p[3]])
	for p: Array in d.side:
		var z0: float = p[1]
		var z1: float = p[2]
		var flat0 := z0 < -13.9
		if flat0 and back:
			z0 = BACK_Z
		runs.append([p[0], Vector2(SIDE_X, z0), Vector2(SIDE_X, z1), flat0, z1 > FRONT_Z - 0.05, p.size() > 3 and p[3]])
	for r: Array in runs:
		var a: Vector2 = r[1]
		var b: Vector2 = r[2]
		var along_z := absf(a.x - b.x) < 0.01
		var length := a.distance_to(b)
		var mid := (a + b) * 0.5
		var yaw := PI * 0.5 if along_z else 0.0
		match r[0]:
			"hedge":
				Kit.hedge(land, a, b, cam, rng, r[3], r[4], HEDGE_H, HEDGE_W, r[5])
				solid.append([mid, Vector2(length, HEDGE_W * 0.92), yaw, 1.8])
			"wall":
				Kit.wall(land, a.y if along_z else a.x, b.y if along_z else b.x, a.x if along_z else a.y, along_z, cam, rng)
				solid.append([mid, Vector2(length, 0.8), yaw, 1.2])
			"hurdle":
				Kit.hurdles(land, a.y if along_z else a.x, b.y if along_z else b.x, a.x if along_z else a.y, along_z, cam, rng)
				solid.append([mid, Vector2(length, 0.4), yaw, 1.1])
		lines.append([a, b, r[0]])
	# Solid ground that the street's own art does not draw (the gate's yard's wall).
	for b: Array in d.blocks:
		solid.append(b)
	# The hollow lane's hedges, high on their banks.
	for h: Array in d.inner:
		var a: Vector2 = h[0]
		var b: Vector2 = h[1]
		Kit.hedge(land, a, b, cam, rng, h[2], h[3], 2.05, 1.4, false, 0.3)
		solid.append([(a + b) * 0.5, Vector2(a.distance_to(b), 1.6), PI * 0.5 if absf(a.x - b.x) < 0.01 else 0.0, 2.3])
		lines.append([a, b, "hedge"])
	# The ways through: every gap in a boundary, a gate hung in some.
	for where: String in ["front", "back", "side"]:
		if where == "back" and not back:
			continue
		var pieces: Array = d[where]
		var spans: Array[Vector2] = []
		for p: Array in pieces:
			spans.append(Vector2(p[1], p[2]))
		spans.sort_custom(func(m: Vector2, n: Vector2) -> bool: return m.x < n.x)
		for i in spans.size() - 1:
			var g0 := spans[i].y
			var g1 := spans[i + 1].x
			if g1 - g0 < 1.5:
				continue
			var c := (g0 + g1) * 0.5
			var at := Vector2(SIDE_X, c) if where == "side" else Vector2(c, FRONT_Z if where == "front" else BACK_Z)
			var into := Vector2(-1.0, 0.0) if where == "side" else Vector2(0.0, -1.0 if where == "front" else 1.0)
			var hung := false
			for g: Array in d.gates:
				if g[0] == where and absf(float(g[1]) - c) < 0.6:
					hung = true
			if hung:
				var across := Vector2(0.0, 1.0) if where == "side" else Vector2(1.0, 0.0)
				var hinge := at - across * ((g1 - g0) * 0.5 - 0.25)
				if where == "side":
					Kit.gate(land, hinge, across, g1 - g0 - 0.5, into, rng.randf_range(1.75, 2.15), cam, rng)
				else:
					# Swung right back against the hedge's face toward the eye, so
					# its rails show against the black, hung on a post before it.
					var eye := Vector2(0.0, cam)
					Kit.gate(land, hinge + eye * 0.8, across, g1 - g0 - 0.5, eye, rng.randf_range(2.5, 2.7), cam, rng, at + across * ((g1 - g0) * 0.5 - 0.25))
			gates.append([at, into, g1 - g0, hung])
	# The ground: stubble, ploughland, the corn standing, rough grass.
	for r: Rect2 in d.stubble:
		Kit.stubble(kept, r, cam, rng)
	for p: Array in d.plough:
		Kit.ploughland(kept, p[0], p[1], cam, rng, p[2] if p.size() > 2 else INF)
	for c: Array in d.corn:
		var r: Rect2 = c[0]
		Kit.standing_corn(land, r, c[1], cam, rng)
		solid.append([r.get_center(), r.size, 0.0, 1.0])
	for t: Array in d.tussocks:
		var r: Rect2 = t[0]
		for k in int(t[1]):
			Kit.tussock(kept, Vector2(rng.randf_range(r.position.x, r.end.x), rng.randf_range(r.position.y, r.end.y)), cam, rng, rng.randf_range(0.9, 1.25))
	# The road's half: the rut, a puddle in it, the verge's edge broken.
	_road(kept, cam, rng)
	for r: Array in d.ruts:
		Kit.rut(kept, r[0], r[1], rng)
	# Water.
	var water: Array[Rect2] = []
	for p: PackedVector2Array in d.ponds:
		Kit.water(kept, p, cam, rng, 3, 2)
	for r: Array in d.races:
		Kit.race(kept, r[0], r[1], r[2], cam, rng)
	for b: Array in d.bridges:
		Kit.footbridge(kept, b[0], b[1], cam, rng)
	for f: Array in d.fords:
		Kit.ford(kept, f[0], f[1], cam, rng)
	if not d.wheel.is_empty():
		Kit.waterwheel(land, d.wheel[0], d.wheel[1], d.wheel[2], d.wheel[3], cam, rng)
	for r: Rect2 in d.water:
		water.append(r)
	# What stands in the fields.
	for s: Array in d.stooks:
		Kit.stook(land, Vector2(s[0], s[1]), s[2], s[3], cam, rng)
	for r: Array in d.ricks:
		var size: Vector2 = r[3]
		Kit.rick(land, Vector2(r[0], r[1]), r[2], size, cam, rng)
		solid.append([Vector2(r[0], r[1]), size + Vector2(0.2, 0.2), r[2], 2.4])
	for c: Array in d.carts:
		var turn := Transform2D(float(c[2]), Vector2(c[0], c[1]))
		Kit.hay_cart(land, Vector2(c[0], c[1]), c[2], cam, rng, c[3])
		solid.append([turn * Vector2(0.4, 0.0), Vector2(4.6, 2.0), c[2], 1.6])
	for p: Array in d.ploughs:
		var turn := Transform2D(float(p[2]), Vector2(p[0], p[1]))
		Kit.plough(land, Vector2(p[0], p[1]), p[2], cam, rng)
		solid.append([turn * Vector2(0.25, 0.0), Vector2(3.8, 0.8), p[2], 0.8])
	for s: Vector2 in d.scarecrows:
		Kit.scarecrow(land, s, cam, rng)
	for s: Array in d.sheep:
		Kit.sheep(land, Vector2(s[0], s[1]), s[2], s[3], cam, rng)
	for p: Array in d.pens:
		Kit.hurdles(land, p[0], p[1], p[2], p[3], cam, rng)
		var a := Vector2(p[2], p[0]) if p[3] else Vector2(p[0], p[2])
		var b := Vector2(p[2], p[1]) if p[3] else Vector2(p[1], p[2])
		solid.append([(a + b) * 0.5, Vector2(a.distance_to(b), 0.4), PI * 0.5 if p[3] else 0.0, 1.1])
		lines.append([a, b, "hurdle"])
	for m: Array in d.mounds:
		PK.mound(land, Vector2(m[0], m[1]), Vector2(m[2], m[3]), m[4], cam, rng, true)
		solid.append([Vector2(m[0], m[1]), Vector2(m[2] * 0.86, m[3] * 0.8), m[4], 0.55])
	for s: Array in d.sacks:
		PK.sacks(land, Vector2(s[0], s[1]), s[2], rng)
		solid.append([Vector2(s[0], s[1] + 0.25), Vector2(2.1, 1.1), 0.0, 0.4])
	for g: Array in d.graves:
		PK.grave(land, Vector2(g[0], g[1]), g[2], g[3], cam, rng)
	for c: Vector2 in d.calvary:
		Kit.calvary(land, c, cam, rng)
		solid.append([c, Vector2(1.9, 1.9), 0.0, 1.0])
	if d.millstone != Vector2.INF:
		Kit.millstone(land, d.millstone, cam)
	if d.milestone != Vector2.INF:
		Kit.milestone(land, d.milestone, 3, cam, rng)
	if d.fingerpost != Vector2.INF:
		Kit.fingerpost(land, d.fingerpost, cam, rng)
	if d.gibbet != Vector2.INF:
		var g: Vector2 = d.gibbet
		PK.gibbet(land, g, cam, rng)
		solid.append([g, Vector2(1.9, 0.45), 0.0, 1.0])
		solid.append([g + Vector2(1.57, 0.0), Vector2(0.8, 0.8), 0.0, 1.4])
	var out := {"kept": kept.commit(), "land": land.commit(), "solid": solid, "water": water, "lines": lines, "gates": gates}
	_cuts[key] = out
	return out


const BLACK := HK.BLACK


## The street's half of the road: its rut broken in lengths along the road's
## line, a puddle or two lying in it, the verge's edge cut here and there.
static func _road(cut: HK.Cut, cam: float, rng: RandomNumberGenerator) -> void:
	# The rut in long runs worn by the wheels, broken where the road's stones
	# come up; square at the street's ends, where the next street's runs on.
	var s := -14.0
	var zs := road_z(s, cam) - RUT
	var w := rng.randf_range(0.17, 0.21)
	var open := false
	while s < 13.99:
		var e := minf(s + rng.randf_range(1.2, 2.2), 14.0)
		if 14.0 - e < 0.8:
			e = 14.0
		var ze := road_z(e, cam) - RUT + (0.0 if e >= 14.0 else rng.randf_range(-0.05, 0.05))
		var breaks := e < 13.0 and rng.randf() < 0.2
		Kit.strip(cut, Vector2(s, zs), Vector2(e, ze), w, 0.012, BLACK, 0.35 if open else 0.0, 0.35 if breaks else 0.0)
		open = breaks
		s = e
		zs = ze
		if breaks:
			s += rng.randf_range(0.3, 1.0)
			zs = road_z(s, cam) - RUT + rng.randf_range(-0.05, 0.05)
			w = rng.randf_range(0.17, 0.21)
	for k in rng.randi_range(1, 2):
		var x := rng.randf_range(-11.0, 11.0)
		Kit.puddle(cut, Vector2(x, road_z(x, cam) - RUT + 0.1), Vector2(rng.randf_range(1.0, 1.6), rng.randf_range(0.5, 0.7)), cam, rng)
	var v := -14.0 + rng.randf_range(0.0, 2.0)
	while v < 13.0:
		var e := minf(v + rng.randf_range(0.5, 1.4), 14.0)
		Kit.sliver(cut, Vector2(v, road_z(v, cam) - ROAD_HALF + 0.15), Vector2(e, road_z(e, cam) - ROAD_HALF + 0.15 + rng.randf_range(-0.08, 0.08)),
				rng.randf_range(0.13, 0.17), 0.012, BLACK, Vector3.ZERO, 0.3, 3)
		v = e + rng.randf_range(1.5, 4.5)
