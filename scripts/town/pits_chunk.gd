## A street of the Plague Pits (areas.gd): the burial ground outside the walls
## in a plague year, built in the town street's stages (chunk_round.gd) and seen
## as a town street is.
##
## Every street is a lane of trodden earth with its sheds and houses at the back
## and a band of open pits in front, the pits' far bank beyond (pits_kit.gd).
## Rows face the camera and away by turns (even rows +1, odd rows -1), as the
## Harbour's do, so two rows of pits face each other across one bank and two
## lanes meet back to back behind their buildings: an Exterminators' Square
## takes a back-to-back seam (round.gd square_cell), whole ground with the pits
## at its north and south. Banks of earth cross the pit band between the pits
## and at every street's ends, planks cross the pits themselves, so every
## street can be crossed. The pits' square has no pits: trenches are cut across
## its open ground, and the great pyre burns there.
##
## An open pit is a wall to the Colony, the Lead Rat and the Crowd: blockers
## flagged "water" (which neither a Square nor a falling house takes away) and
## "pit". The planks are left open over it.
extends "res://scripts/town/chunk.gd"

const Kit := preload("res://scripts/town/pits_kit.gd")
const HK := preload("res://scripts/town/harbour_kit.gd")
const HOUSE_Z := -9.4            # the buildings' middles; their fronts look out over the lane
const PLANK := 2.1               # a plank's open width (the boards are 1.8)
const SHRINK := 0.2              # a pit's wall stands this far inside its rect (its ragged mouth further in)

## The Pits' street kinds (areas.gd PITS_STREETS) and its rite's yard.
const KINDS_OF := ["lime_pits", "great_pit", "pyre_ground", "charnel_row", "dead_carts", "pest_house", "pits_square"]
const RITE := "pits_rite"
const MUD := Color(0.6, 0.56, 0.5)

var _models: Array[String] = []
var _pits: Node3D                # the pits, their lime and planks, the square's trenches: a Square leaves them
var _open: Array[Rect2] = []     # local: the open pits less the planks
var _pyres: Array[Node3D] = []   # one per pyre, in the scenery a Square clears

static var _cuts := {}
static var _grounds := {}


## The theme by the same die a town street throws; the facing by its row.
static func pits_plan(at: Vector2i, world_seed: int, themes: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, at])
	var theme: String = themes[rng.randi_range(0, themes.size() - 1)]
	return [RITE if theme == "rite" else theme, 1 if posmod(at.y, 2) == 0 else -1]


func begin(at: Vector2i, world_seed: int, themes: Array) -> void:
	coordinate = at
	chunk_seed = hash([world_seed, at])
	var planned := pits_plan(at, world_seed, themes)
	kind = planned[0]
	facing = planned[1]
	origin = Vector3(at.x * SIZE, 0, at.y * SIZE)
	bounds = Rect2(Vector2(at * SIZE) - Vector2.ONE * SIZE / 2, Vector2.ONE * SIZE)
	_k = Props.new(chunk_seed)
	_collision = StaticBody3D.new()
	add_child(_collision)
	add_child(scenery)
	for house: Array in design(kind)["houses"]:
		frontage.append(Vector3(house[1], HOUSE_Z, 0.0))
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
	_add_pit_walls()
	_lay_ground()
	var doors: Array = []
	for h: Dictionary in _houses:
		doors.append(h.house.door_position)
	var land := Rect2(Vector2(-14.0, -14.0), Vector2(28.0, 16.6))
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
		_prop(p[0], p[1], p[2], p[3], p[4])
	if _batch and not _yard_meshes.has(kind):
		_yard_parts = Node3D.new()
	_front_stock.clear()
	_dress_yards()
	var lamp: Vector2 = plan["lamp"]
	if lamp.is_finite():
		_k.lamp_post(scenery, _spot(lamp.x, lamp.y))
	var cut := _cut_of(kind, _cam())
	for box: Array in cut["solid"]:
		var c: Vector2 = box[0]
		var size: Vector2 = box[1]
		_add_box(Transform3D(Basis(Vector3.UP, -float(box[2])), _spot(c.x, c.y)), Vector3(size.x, box[3], size.y))
	_light_pyres(cut)
	_build_pits(cut)
	if _batch:
		_gather_scenery()


func place_scenery() -> void:
	super()
	var land: ArrayMesh = _cut_of(kind, _cam())["land"]
	if land != null:
		var ground := MeshInstance3D.new()
		ground.name = "PitsLand"
		ground.mesh = land
		ground.material_override = Kit.material()
		ground.position = origin
		ground.rotation.y = PI if facing < 0 else 0.0
		scenery.add_child(ground)


func _dress_yards() -> void:
	for y: Array in design(kind)["yard"]:
		_yard(y[0], y[1], y[2], y[3], y[4], y[5] if y.size() > 5 else 0.0)


## The z sign of the street's own frame that looks at the camera.
func _cam() -> float:
	return 1.0 if facing > 0 else -1.0


# ---------------------------------------------------------------- the pits
## The pits, their lime and planks and the square's trenches, outside the
## scenery: a Square that opens over the street leaves them, as it leaves the
## walls of the pits.
func _build_pits(cut: Dictionary) -> void:
	_pits = Node3D.new()
	_pits.name = "Pits"
	_pits.position = origin
	_pits.rotation.y = PI if facing < 0 else 0.0
	add_child(_pits)
	var mesh := MeshInstance3D.new()
	mesh.name = "PitsCut"
	mesh.mesh = cut["kept"]
	mesh.material_override = Kit.material()
	# A pit's walls would shade its floor and its dead to mud; its lip throws none.
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pits.add_child(mesh)


## The open pits as walls (flagged "water" and "pit"), the planks left open.
func _add_pit_walls() -> void:
	_open.assign(_cut_of(kind, _cam())["open"])
	for r: Rect2 in _open:
		_add_box(Transform3D(Basis.IDENTITY, _spot(r.get_center().x, r.get_center().y)),
				Vector3(maxf(r.size.x - SHRINK * 2.0, 0.2), 0.8, maxf(r.size.y - SHRINK * 2.0, 0.2)))
		_blockers.back()["water"] = true
		_blockers.back()["pit"] = true


## A pit over `r` (local) less its planks, as rectangles.
static func open_of(r: Rect2, planks: Array) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var marks: Array[float] = [r.position.x]
	for x: float in planks:
		marks.append(x - PLANK * 0.5)
		marks.append(x + PLANK * 0.5)
	marks.append(r.end.x)
	for i in range(0, marks.size(), 2):
		if marks[i + 1] - marks[i] > 0.05:
			out.append(Rect2(marks[i], r.position.y, marks[i + 1] - marks[i], r.size.y))
	return out


## Each pyre a node in the scenery; a burning one with its flames, its smoke
## and one light that lights the earth about it.
func _light_pyres(cut: Dictionary) -> void:
	_pyres.clear()
	for p: Dictionary in cut["pyres"]:
		var at: Vector2 = p["at"]
		var node := Node3D.new()
		node.name = "Pyre"
		node.position = _spot(at.x, at.y)
		scenery.add_child(node)
		_pyres.append(node)
		if not p["burning"]:
			continue
		var size: Vector2 = p["size"]
		var top: float = p["top"]
		var f := float(facing)
		FireProps.flame(node, Vector3(0.0, top - 0.15, 0.0), Vector2(size.x * 0.8, 2.9), 1.35, 0.55)
		var spots: Array[Vector2] = [Vector2(-0.34, -0.2), Vector2(0.36, 0.12), Vector2(-0.05, 0.34)]
		for k in spots.size():
			var o := Vector2(spots[k].x * size.x, spots[k].y * size.y) * f
			FireProps.flame(node, Vector3(o.x, top - 0.35 - 0.1 * k, o.y), Vector2(1.0 + 0.15 * k, 1.6 + 0.25 * k), 0.0 if k != 1 else 0.9, 0.8)
		var light := FireLight.fire(float(p["radius"]))
		light.position = Vector3(0.0, top + 1.3, 0.0)
		node.add_child(light)


func _lay_ground() -> void:
	if not _grounds.has(kind):
		var paths: Array[Vector2] = []
		for f in frontage:
			paths.append(Vector2(f.x + 0.6, f.y + 2.0))
		_grounds[kind] = _ground_mesh(kind, paths)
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


## The street's earth as the town's paper, the pits' ragged mouths cut out of
## it: trodden earth and the dead-carts' ruts (the lime and the ash are cut
## pieces, pits_kit.gd). A metre's square at a time, a square a mouth crosses
## clipped to the earth left of it.
static func _ground_mesh(street: String, paths: Array[Vector2]) -> ArrayMesh:
	var d := design(street)
	var holes: Array[Rect2] = []
	var mouths: Array[PackedVector2Array] = []
	for i in d.pits.size():
		var r: Rect2 = d.pits[i]["rect"]
		holes.append(r)
		mouths.append(mouth_of(street, i, r)["ring"])
	var noise := FastNoiseLite.new()
	noise.frequency = 1.15
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colours := PackedColorArray()
	var indices := PackedInt32Array()
	var tones := {}
	for ix in 28:
		for iz in 28:
			var cell := Rect2(-14.0 + ix, -14.0 + iz, 1.0, 1.0)
			var pieces: Array[PackedVector2Array] = [PackedVector2Array([cell.position, Vector2(cell.end.x, cell.position.y),
					cell.end, Vector2(cell.position.x, cell.end.y)])]
			for k in holes.size():
				if not holes[k].intersects(cell):
					continue
				var left: Array[PackedVector2Array] = []
				for piece in pieces:
					for part: PackedVector2Array in Geometry2D.clip_polygons(piece, mouths[k]):
						if part.size() >= 3:   # a mouth never lies whole inside a square: no holes come back
							left.append(part)
				pieces = left
			for piece in pieces:
				var faces := Geometry2D.triangulate_polygon(piece)
				var first := points.size()
				for p in piece:
					points.append(Vector3(p.x, 0.0, p.y))
					normals.append(Vector3.UP)
					uvs.append(p / 4.7)
					if not tones.has(p):
						tones[p] = _pigment(p, paths, bool(d.ruts), noise)
					colours.append(tones[p])
				for f in range(0, faces.size() - 2, 3):
					var a := piece[faces[f]]
					var b := piece[faces[f + 1]]
					var c := piece[faces[f + 2]]
					# Clockwise seen from above (x right, z down), as the page faces up.
					if (b - a).cross(c - a) > 0.0:
						indices.append_array(PackedInt32Array([first + faces[f], first + faces[f + 1], first + faces[f + 2]]))
					else:
						indices.append_array(PackedInt32Array([first + faces[f], first + faces[f + 2], first + faces[f + 1]]))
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


static func _pigment(p: Vector2, paths: Array[Vector2], ruts: bool, noise: FastNoiseLite) -> Color:
	var c := StreetGround._pigment(p, "pits", paths, noise, 14.0)
	var alpha := c.a
	var fleck := noise.get_noise_2dv(p)
	var verge := smoothstep(0.0, 2.8, 14.0 - maxf(absf(p.x), absf(p.y)))
	# Trodden earth, not the town's grass. The lime and the ash are cut, not
	# washed in (pits_kit.gd lip, scorch): no halo round a pit or a pyre.
	c = c.lerp(Ink.CREAM.lerp(Ink.PAGE, 0.6 + fleck * 0.1), 0.6 * verge)
	if ruts:
		for rz: float in [-2.9, -1.5]:
			var t := 1.0 - smoothstep(0.07, 0.24, absf(p.y - rz - sin(p.x * 0.37) * 0.16) + fleck * 0.05)
			c = c.lerp(MUD, t * 0.8 * verge)
	c.a = alpha
	return c


# ---------------------------------------------------------------- hooks
## The street's pits in world terms: {"rect" (Rect2, the whole pit: its wall
## stands SHRINK inside it), "poly" (the ragged mouth the eye sees, x and z,
## inside the rect), "open" (Rect2s of the rect less the planks), "planks" ([{"a"
## on the lane's side, "b" on the far bank}]), "depth", "street", "cell"}.
func pit_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var pits: Array = design(kind)["pits"]
	var mouths: Array = _cut_of(kind, _cam())["mouths"]
	for i in pits.size():
		var p: Dictionary = pits[i]
		var r: Rect2 = p["rect"]
		var planks: Array[Dictionary] = []
		for x: float in p["planks"]:
			planks.append({"a": _spot(x, r.position.y - 0.6), "b": _spot(x, r.end.y + 0.6)})
		var open: Array[Rect2] = []
		for o in open_of(r, p["planks"]):
			open.append(_world_rect(o))
		var poly := PackedVector2Array()
		for q: Vector2 in mouths[i]:
			var g := _spot(q.x, q.y)
			poly.append(Vector2(g.x, g.z))
		out.append({"rect": _world_rect(r), "poly": poly, "open": open, "planks": planks, "depth": p["depth"], "street": kind, "cell": coordinate})
	return out


## The street's pyres standing: {"at", "burning", "radius" (of the ash), "cell"}.
## None once a Square has cleared the street.
func pyre_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if has_meta("square_yard"):
		return out
	var pyres: Array = _cut_of(kind, _cam())["pyres"]
	for i in mini(pyres.size(), _pyres.size()):
		if is_instance_valid(_pyres[i]):
			out.append({"at": _pyres[i].global_position, "burning": pyres[i]["burning"], "radius": pyres[i]["radius"], "cell": coordinate})
	return out


## The trenches cut across the pits' square: {"a", "b" (ends at ground level),
## "width", "cell"}.
func trench_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Array in design(kind)["trenches"]:
		var a: Vector2 = t[0]
		var b: Vector2 = t[1]
		out.append({"a": _spot(a.x, a.y), "b": _spot(b.x, b.y), "width": t[2], "cell": coordinate})
	return out


## True if p stands over an open pit in this street (not a plank).
func in_pit(p: Vector3) -> bool:
	var l := (p - origin) * facing
	for r in _open:
		if r.has_point(Vector2(l.x, l.z)):
			return true
	return false


func _world_rect(r: Rect2) -> Rect2:
	var a := _spot(r.position.x, r.position.y)
	var b := _spot(r.end.x, r.end.y)
	return Rect2(Vector2(minf(a.x, b.x), minf(a.z, b.z)), Vector2(absf(a.x - b.x), absf(a.z - b.z)))


# ---------------------------------------------------------------- the streets
## What stands in each kind of street, in its own frame (x along the row, z
## out over the pits). Houses stand at HOUSE_Z looking out over the lane; pits
## lie in the band from about z 3.8 to 10.4, never nearer the street's ends than
## 1.6 m, so a bank of earth crosses the band at every seam; the lane's middle
## (where Gates and Bands come in) and a rite's place (rites.gd PLACE) stay open.
static func design(street: String) -> Dictionary:
	var d := {"houses": [], "pits": [], "mounds": [], "pyres": [], "carts": [], "biers": [], "barrows": [], "sacks": [], "graves": [],
			"stakes": [], "stacks": [], "trenches": [], "sheds": [], "tools": [], "props": [], "yard": [],
			"gibbet": Vector2.INF, "bell": Vector2.INF, "lych": Vector2.INF, "lamp": Vector2.INF, "ruts": false}
	match street:
		"lime_pits":
			# The gravediggers' yard: three lime pits, their shed and tools.
			d.houses = [["cottage", -9.0], ["workshop", 4.4]]
			d.pits = [
				{"rect": Rect2(-12.2, 4.2, 6.9, 5.6), "depth": 1.7, "dead": 4, "planks": []},
				{"rect": Rect2(-3.3, 3.9, 6.8, 6.3), "depth": 1.9, "dead": 5, "planks": [0.2]},
				{"rect": Rect2(5.5, 4.3, 6.6, 5.5), "depth": 1.6, "dead": 3, "planks": [9.0]},
			]
			d.mounds = [[-8.8, 12.4, 3.4, 1.4, 0.08, true], [4.6, 12.5, 2.8, 1.2, -0.1, false]]
			d.sacks = [[-10.6, 2.2, 4]]
			d.barrows = [[-1.4, 2.5, 0.35], [7.4, 2.9, -0.5]]
			d.sheds = [[-3.2, -8.6, 3.4]]
			d.tools = [["spade", -4.3, 3.3, 0.7, 0.3], ["mattock", 4.5, 3.4, -0.6, 0.35], ["spade", -7.6, -7.0, -PI * 0.5, 0.25]]
			d.yard = [["bucket", -6.6, -6.2, 0.0, 1.0]]
			d.lamp = Vector2(-2.2, -3.4)
		"great_pit":
			# One great pit the length of the street, two planks across it, the
			# dead-cart backed up to its lip.
			d.houses = [["gabled_house_1", -8.2], ["cottage", 7.8]]
			d.pits = [{"rect": Rect2(-11.8, 3.8, 23.6, 6.8), "depth": 2.1, "dead": 9, "planks": [-5.2, 5.6]}]
			d.carts = [[2.4, 2.0, 0.12, 4]]
			d.biers = [[-8.8, 1.9, 0.1, true]]
			d.mounds = [[-1.0, 12.5, 4.4, 1.5, 0.05, true], [9.4, 12.4, 2.6, 1.2, -0.1, false]]
			d.sacks = [[10.4, 2.1, 3]]
			d.yard = [["bucket", -5.6, -6.2, 0.0, 1.0]]
			d.lamp = Vector2(-3.0, -3.0)
		"pyre_ground":
			# The dead burnt where the pits are full: two pyres burning on the
			# band, a cold one built on the far bank, a pit beside them.
			d.houses = [["gabled_house_2", -7.8], ["cottage", 7.0]]
			d.pits = [{"rect": Rect2(3.4, 4.4, 8.6, 5.4), "depth": 1.6, "dead": 3, "planks": [7.4]}]
			d.pyres = [
				{"at": Vector2(-8.4, 6.8), "size": Vector2(2.6, 2.1), "layers": 5, "dead": 2, "burning": true, "ash": 3.0},
				{"at": Vector2(-2.2, 7.6), "size": Vector2(2.2, 1.8), "layers": 4, "dead": 2, "burning": true, "ash": 2.6},
				{"at": Vector2(-5.2, 12.4), "size": Vector2(2.0, 1.6), "layers": 3, "dead": 1, "burning": false, "ash": 1.4},
			]
			d.biers = [[-5.3, 3.0, 1.45, true]]
			d.props = [["log_pile", -12.0, 2.4, 80.0, 1.15]]
			d.yard = [["bucket", -4.0, -6.0, 0.0, 1.0]]
		"charnel_row":
			# The charnel house, its bones stacked at its door, two pits.
			d.houses = [["warehouse", -6.0], ["gabled_house_1", 8.2]]
			d.stacks = [[-8.4, -6.6, 2.6, 9], [-3.6, -6.65, 2.2, 8]]
			d.pits = [
				{"rect": Rect2(-11.8, 4.0, 9.0, 6.0), "depth": 1.8, "dead": 4, "planks": [-7.2]},
				{"rect": Rect2(1.0, 4.3, 10.8, 5.6), "depth": 1.7, "dead": 5, "planks": [6.4]},
			]
			d.mounds = [[-2.0, 12.4, 3.0, 1.3, 0.06, false], [10.0, 12.5, 2.4, 1.1, -0.1, true]]
			d.biers = [[1.6, -4.8, 0.05, false]]
			d.barrows = [[-1.0, 2.8, 0.2]]
			d.lamp = Vector2(2.8, -3.0)
		"dead_carts":
			# The dead-carts' lane: two carts in their ruts, a bier waiting.
			d.houses = [["inn", -8.0], ["gabled_house_2", 7.6]]
			d.carts = [[-5.4, -2.3, 0.06, 3], [4.8, 1.2, PI + 0.16, 2]]
			d.ruts = true
			d.pits = [
				{"rect": Rect2(-11.6, 4.4, 7.8, 5.4), "depth": 1.7, "dead": 4, "planks": []},
				{"rect": Rect2(-1.6, 4.0, 13.2, 6.2), "depth": 1.9, "dead": 6, "planks": [4.8]},
			]
			d.mounds = [[-7.6, 12.4, 2.8, 1.2, 0.1, true], [0.6, 12.6, 2.8, 1.2, -0.08, false], [9.8, 12.3, 2.2, 1.1, 0.0, false]]
			d.barrows = [[10.0, 2.5, -0.3]]
			d.biers = [[-10.4, -4.6, 0.0, false]]
			d.lamp = Vector2(1.6, -4.2)
		"pest_house":
			# The pest-house and its graves: fresh graves beyond the lych-gate,
			# one pit for those the graves cannot take.
			d.houses = [["inn", -7.8], ["gabled_house_1", 8.0]]
			d.graves = [[-11.0, 6.3, PI * 0.5 + 0.05, true], [-8.6, 6.1, PI * 0.5 - 0.08, false], [-6.0, 6.4, PI * 0.5 + 0.1, true],
					[-3.4, 6.2, PI * 0.5, false], [-10.0, 9.1, PI * 0.5 - 0.06, false], [-7.3, 9.0, PI * 0.5 + 0.07, true],
					[-4.6, 9.2, PI * 0.5 - 0.1, true]]
			d.lych = Vector2(-7.2, 3.5)
			d.stakes = [[-12.6, 4.6, 1.0, true], [-1.8, 4.4, 1.1, true], [-1.6, 10.8, 0.9, false]]
			d.pits = [{"rect": Rect2(1.8, 4.4, 9.8, 5.6), "depth": 1.8, "dead": 4, "planks": [6.2]}]
			d.sheds = [[0.2, -8.6, 3.0]]
			d.mounds = [[9.8, 12.4, 2.4, 1.2, 0.05, true]]
			d.props = [["plank_trestle", -3.4, -5.8, 80.0, 1.25]]
			d.yard = [["shrouds", -3.4, -5.8, -14.0, 1.08, 1.0], ["plague_door", -5.6, -6.0, 90.0, 1.0], ["bucket", -2.0, -6.4, 0.0, 1.0]]
			d.lamp = Vector2(2.6, -3.4)
		"pits_square":
			# The pits' square: no pits, trenches cut across its open ground,
			# the great pyre, the gibbet and the bell.
			d.houses = [["gabled_house_2", -8.4], ["gabled_house_1", 7.6]]
			d.trenches = [[Vector2(-12.0, 5.8), Vector2(-3.4, 6.8), 0.85], [Vector2(1.6, 9.6), Vector2(12.2, 8.7), 0.85],
					[Vector2(-8.4, 11.8), Vector2(-0.8, 12.5), 0.8]]
			d.pyres = [{"at": Vector2(4.8, 5.0), "size": Vector2(3.0, 2.4), "layers": 5, "dead": 3, "burning": true, "ash": 3.4}]
			d.gibbet = Vector2(-9.0, 2.6)
			d.bell = Vector2(-3.0, -3.8)
			d.graves = [[-6.2, 9.4, 0.08, true], [-3.4, 9.6, -0.1, true]]
			d.sacks = [[10.2, 2.4, 3]]
			d.yard = [["bucket", 8.4, 3.2, 0.0, 1.0]]
		_:
			# A rite's yard: two pits, the lane's middle left open for what will stand there.
			d.houses = [["cottage", -10.4], ["gabled_house_1", 7.8]]
			d.pits = [
				{"rect": Rect2(-11.6, 4.2, 9.2, 5.8), "depth": 1.7, "dead": 3, "planks": [-6.6]},
				{"rect": Rect2(1.6, 4.0, 10.2, 6.0), "depth": 1.8, "dead": 4, "planks": [6.6]},
			]
			d.mounds = [[-1.0, 12.4, 2.8, 1.2, 0.0, true], [10.6, 12.5, 2.0, 1.1, 0.1, false]]
			d.lamp = Vector2(6.0, -1.5)
	return d


## The street's pits, earth, timber and dead, cut once per kind and side: the
## pits' mesh (kept by a Square), the land's (in the scenery a Square clears),
## the open pits less the planks, the solid footprints ([middle, size, yaw,
## height]) and the pyres.
static func _cut_of(street: String, cam: float) -> Dictionary:
	var key := "%s|%d" % [street, int(cam)]
	if _cuts.has(key):
		return _cuts[key]
	var d := design(street)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["pits", street])
	var kept := HK.Cut.new()
	var land := HK.Cut.new()
	var open: Array[Rect2] = []
	var solid: Array = []
	var pyres: Array[Dictionary] = []
	var mouths: Array[PackedVector2Array] = []
	for i in d.pits.size():
		var p: Dictionary = d.pits[i]
		var r: Rect2 = p["rect"]
		var mouth := mouth_of(street, i, r)
		mouths.append(mouth["ring"])
		Kit.pit(kept, r, mouth, p["depth"], cam, p["dead"], rng)
		Kit.lip(kept, r, mouth, p["planks"], cam, rng)
		for x: float in p["planks"]:
			Kit.plank(kept, x, r.position.y, r.end.y, rng)
		open.append_array(open_of(r, p["planks"]))
	for t: Array in d.trenches:
		Kit.trench(kept, t[0], t[1], t[2], cam, rng)
	for m: Array in d.mounds:
		Kit.mound(land, Vector2(m[0], m[1]), Vector2(m[2], m[3]), m[4], cam, rng, m[5])
		solid.append([Vector2(m[0], m[1]), Vector2(m[2] * 0.86, m[3] * 0.8), m[4], 0.55])
	for p: Dictionary in d.pyres:
		var at: Vector2 = p["at"]
		var size: Vector2 = p["size"]
		Kit.scorch(land, at, p["ash"], rng)
		var top := Kit.pyre(land, at, size, p["layers"], p["dead"], p["burning"], cam, rng)
		Kit.charred(land, at, maxf(size.x, size.y) * 0.85 + 0.4, 5 if p["burning"] else 2, rng)
		solid.append([at, size + Vector2(0.4, 0.4), 0.0, 1.2])
		pyres.append({"at": at, "size": size, "top": top, "burning": p["burning"], "radius": p["ash"]})
	for c: Array in d.carts:
		var turn := Transform2D(c[2], Vector2(c[0], c[1]))
		Kit.dead_cart(land, Vector2(c[0], c[1]), c[2], cam, c[3], rng)
		solid.append([turn * Vector2(0.75, 0.0), Vector2(4.0, 1.9), c[2], 1.3])
	for b: Array in d.biers:
		Kit.bier(land, Vector2(b[0], b[1]), b[2], b[3], rng)
		solid.append([Vector2(b[0], b[1]), Vector2(2.6, 0.8), b[2], 0.6])
	for b: Array in d.barrows:
		var turn := Transform2D(b[2], Vector2(b[0], b[1]))
		Kit.barrow(land, Vector2(b[0], b[1]), b[2], cam, rng)
		solid.append([turn * Vector2(-0.3, 0.0), Vector2(1.9, 0.75), b[2], 0.7])
	for s: Array in d.sacks:
		Kit.sacks(land, Vector2(s[0], s[1]), s[2], rng)
		solid.append([Vector2(s[0], s[1] + 0.25), Vector2(2.1, 1.1), 0.0, 0.4])
	for g: Array in d.graves:
		Kit.grave(land, Vector2(g[0], g[1]), g[2], g[3], cam, rng)
	for s: Array in d.stakes:
		Kit.stake(land, Vector3(s[0], 0.0, s[1]), s[2], cam, rng, s[3])
	for s: Array in d.stacks:
		Kit.bone_stack(land, Vector2(s[0], s[1]), s[2], cam, s[3], rng)
		solid.append([Vector2(s[0], s[1]), Vector2(s[2], 0.85), 0.0, 0.9])
	for s: Array in d.sheds:
		Kit.shed(land, Vector2(s[0], s[1]), s[2], cam, rng)
		solid.append([Vector2(s[0], s[1]), Vector2(s[2] + 0.2, 1.9), 0.0, 2.0])
	for t: Array in d.tools:
		var base := Vector3(t[1], 0.0, t[2])
		if t[0] == "spade":
			Kit.spade(land, base, t[3], t[4])
		else:
			Kit.mattock(land, base, t[3], t[4])
	if d.gibbet != Vector2.INF:
		var g: Vector2 = d.gibbet
		Kit.gibbet(land, g, cam, rng)
		solid.append([g, Vector2(1.9, 0.45), 0.0, 1.0])
		solid.append([g + Vector2(1.57, 0.0), Vector2(0.8, 0.8), 0.0, 1.4])
	if d.bell != Vector2.INF:
		var b: Vector2 = d.bell
		Kit.bell_post(land, b, cam, rng)
		solid.append([b, Vector2(2.3, 0.4), 0.0, 1.0])
	if d.lych != Vector2.INF:
		var l: Vector2 = d.lych
		Kit.lych_gate(land, l, cam, rng)
		for sx: float in [-1.3, 1.3]:
			for sz: float in [-0.7, 0.7]:
				solid.append([l + Vector2(sx, sz), Vector2(0.3, 0.3), 0.0, 1.0])
	var out := {"kept": kept.commit(), "land": land.commit(), "open": open, "solid": solid, "pyres": pyres, "mouths": mouths}
	_cuts[key] = out
	return out


## The ragged mouth of the street's `i`th pit over `r` (pits_kit.gd
## pit_outline): the ground's hole and the pit's walls are cut to the same one.
static func mouth_of(street: String, i: int, r: Rect2) -> Dictionary:
	return Kit.pit_outline(r, hash(["pit", street, i]))
