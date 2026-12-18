extends Node3D
const Props := preload("res://scripts/town_props.gd")
const KIT := "res://Assets/kit/"

## Kit building sizes: body length (X), wall top and ridge height, plus an
## optional extra block [centre, size] (the Inn wing, the Workshop lean-to).
const KIT_HOUSES := {
	"gabled_house_1": {"length": 6.0, "top": 2.5, "ridge": 4.85},
	"gabled_house_2": {"length": 6.0, "top": 5.4, "ridge": 7.75},
	"cottage": {"length": 6.0, "top": 2.0, "ridge": 4.35},
	"inn": {"length": 6.0, "top": 2.5, "ridge": 4.85, "wing": [Vector3(-1.0, 0, -3.0), Vector3(4.0, 2.5, 2.0)]},
	"warehouse": {"length": 9.0, "top": 2.8, "ridge": 5.35},
	"workshop": {"length": 6.0, "top": 2.5, "ridge": 4.85, "wing": [Vector3(4.1, 0, 0), Vector3(2.2, 2.0, 4.0)]},
}

## Kit props are drawn at true size; the game's people are 2.7 m, so props are
## scaled up to sit with them (the well a little more, as the square's centre).
const PROP_SCALE := 1.25
const Trees := preload("res://scripts/town/tree_meshes.gd")
const WORLD_LAYER := 1

## District rectangle on the ground (x -> X, y -> Z): spacious 68 x 68 u arena.
@export var bounds := Rect2(-34.0, -34.0, 68.0, 68.0)

## Look stage 0..2 (see _read_stage()).
var visual_stage := 0
var _k: Props
var _collision: StaticBody3D

# Ground footprints of everything solid: {"xf": Transform3D (centre + yaw), "half": Vector2 (x, z)}.
var _blockers: Array[Dictionary] = []

## One per house: {"root": Node3D visual, "inv": Transform3D world -> house
## local, "boxes": Array of [centre, half] local occluder boxes (walls, roof),
## "cut": bool, "clear": float s since it last occluded, "tween": Tween}.
var _houses: Array[Dictionary] = []
## Physical footprints include the Inn and Workshop wings, one house each.
var _house_walls: Array[Dictionary] = []
var _house_by_body := {}     # StaticBody3D -> visual root

## Local footprint AABB per kit prop path (for colliders).
var _prop_bounds := {}
var _market_materials := {}

## One kit building on a plan slot: the roof for this stage, the House body
## (collider, door, cutaway) and its chimney and ridge for smoke and crows.
func _place_kit_house(spec: Dictionary, kind: String, baker := false, shopfront := true) -> void:
	var pos: Vector3 = spec["pos"]
	# The kit is drawn square to the street; only the facing is kept.
	var rot := 180.0 if absf(wrapf(float(spec["rot"]), -180.0, 180.0)) > 90.0 else 0.0
	var dims: Dictionary = KIT_HOUSES[kind]
	var root := (load(KIT + "buildings/%s.glb" % kind) as PackedScene).instantiate() as Node3D
	root.name = "Kit_%s_%d" % [kind, _houses.size()]
	root.position = pos
	root.rotation_degrees.y = rot
	add_child(root)
	var asset := root.get_child(0) as Node3D
	for st in 3:
		var roof := asset.get_node_or_null("Roof_Y%d" % st)
		if roof != null and st != visual_stage:
			roof.free()
	if kind == "inn":
		var sign_mesh := asset.get_node("Sign") as MeshInstance3D
		sign_mesh.set_script(preload("res://scripts/world/wind_mesh.gd"))
		sign_mesh.call("bind", 2)
	var length: float = dims["length"]
	var depth := 4.0
	var top: float = dims["top"]
	var ridge: float = dims["ridge"]
	var pitch := rad_to_deg(atan((ridge - top) / ((depth + 0.7) * 0.5)))
	var door := asset.get_node_or_null("Door") as Node3D
	var door_x := door.position.x if door else 0.0
	var door_bay := clampi(roundi((door_x / length + 0.5) * 100.0 - 0.5), 0, 99)
	var chim := asset.get_node_or_null("Chimney") as Node3D
	_add_house_body(root, pos, rot, length, depth, top, 0.0,
		{"pitch": pitch, "door_bay": door_bay, "chimney": chim != null}, 100)
	var h: Dictionary = _houses.back()
	h["roof_root"] = root
	h["chimney"] = asset.transform * chim.position if chim else Vector3(NAN, 0, 0)
	h["ridge"] = [Vector3(-length * 0.4, ridge, 0.0), Vector3(length * 0.4, ridge, 0.0)]
	if dims.has("wing"):
		var w: Array = dims["wing"]
		var basis := Basis(Vector3.UP, deg_to_rad(rot))
		var at := pos + basis * (w[0] as Vector3)
		_add_box(Transform3D(basis, at), w[1], h.house)
		h.wing = {"house": h.house, "yaw": rot, "center": Vector2(at.x, at.z), "size": Vector2(w[1].x, w[1].z)}
		_house_walls.append(h.wing)
	# A torch in an iron bracket beside most doors (a position hash, so the
	# layout RNG is untouched); the baker's sign takes the right-hand side.
	var torch_roll := fposmod(sin(pos.x * 12.9898 + pos.z * 78.233) * 43758.5453, 1.0)
	if door and torch_roll < 0.7:
		var side := -1.0 if baker or torch_roll < 0.35 else 1.0
		var tx := clampf(door_x + side * 1.05, -length * 0.5 + 0.4, length * 0.5 - 0.4)
		FireProps.wall_torch(_k, root, Vector3(tx, 1.75, depth * 0.5 + 0.02))
	if baker:
		# The bread sign on a bracket beside the door, facing the street.
		var board := _kit_prop("sign_bread", Vector3.ZERO, 0.0, PROP_SCALE, false)
		if board:
			board.reparent(root, false)
			board.position = Vector3(door_x + 1.6, 1.7, depth * 0.5 + 0.1)
			board.rotation = Vector3.ZERO

	if shopfront:
		_dress_shopfront(root, kind, _houses.size() - 1, baker)

## Use the shop's local frame so the goods stay on the window side of the door
## on either street facing. Wall fittings follow the existing house cutaway.
func _dress_shopfront(root: Node3D, kind: String, slot: int, baker: bool) -> void:
	var canvas := ["linen", "madder", "indigo"]
	var stock := ["basket_grain", "barrel", "crate_slatted", "grain_sack"]
	var front := 1.55 if kind == "gabled_house_2" else 2.0
	var counter_x := 2.55 if kind == "warehouse" else 1.55
	if baker:
		counter_x = -1.7  # Leave the existing bread board exposed on the right.
	var side := -1.0 if baker else 1.0
	var canopy := _market_detail("awning_" + str(canvas[slot % 3]), Vector3.ZERO, 0.0, 1.0)
	canopy.reparent(root, false)
	var canopy_x := counter_x - side * 0.42 if slot % 2 == 0 else counter_x
	canopy.position = Vector3(canopy_x, 0.0, front - 0.26)
	if not baker and kind != "inn":
		var badges := ["sign_fish", "sign_bread", "sign_tankard"]
		var board := _market_detail(badges[(slot / 2) % 3], Vector3.ZERO, 0.0, PROP_SCALE)
		board.reparent(root, false)
		board.position = Vector3(-2.1, 1.35, front + 0.18)
	var inner := 2.02 if kind == "warehouse" else 1.03
	if baker:
		inner = 1.40
	if slot % 2 == 0:
		var table := _market_detail("wares_counter", Vector3.ZERO, 0.0, 1.0)
		table.reparent(root, false)
		table.position = Vector3(counter_x + side * 0.53, 0.0, front + 0.42)
	var display := [Vector2(inner + 1.90, 0.76), Vector2(inner + 2.04, 1.69),
			Vector2(inner + 0.99, 1.70), Vector2(inner + 0.04, 1.66)]
	for i in range(3 + slot % 2):
		var offset: Vector2 = display[i]
		if slot % 2 == 0 and i == 0:
			offset.x += 0.58  # Beside the outer end of the trestle.
		if baker and i == 3:
			offset = Vector2(2.05, 0.58)  # Behind the counter, beside the offset doorway.
		var goods := Vector3(side * offset.x, 0.0, front + offset.y)
		_shop_goods(stock[(slot + i) % stock.size()], root.to_global(goods),
				root.rotation_degrees.y + (i - 1) * 9.0)
	var weeds := Vector3(2.6 if slot % 2 == 0 else -2.7, 0, front + 0.23)
	_market_detail("flowering_weeds", root.to_global(weeds), root.rotation_degrees.y, 1.0)

func _shop_goods(model: String, pos: Vector3, yaw: float) -> void:
	_market_detail(model, pos, yaw, 1.14)

## Small edge pieces use the shared kit materials for cell batching.
func _market_detail(prop: String, pos: Vector3, yaw: float, scl: float) -> Node3D:
	var piece := _kit_prop(prop, pos, yaw, scl, false)
	_share_kit_drawings(piece, true)
	return piece


func _share_kit_drawings(piece: Node3D, shadowless: bool) -> void:
	for mi: MeshInstance3D in piece.find_children("*", "MeshInstance3D", true, false):
		if shadowless:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for surface in mi.mesh.get_surface_count():
			if mi.get_surface_override_material(surface) is ShaderMaterial:
				continue
			var mat := mi.mesh.surface_get_material(surface)
			# Kit exports use the same drawing and swatch for each material name.
			if not _market_materials.has(mat.resource_name):
				_market_materials[mat.resource_name] = mat
			mi.set_surface_override_material(surface, _market_materials[mat.resource_name])

func _bind_wind(root: Node3D, kind: int) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		mi.set_script(preload("res://scripts/world/wind_mesh.gd"))
		mi.call("bind", kind)

## A kit prop (Assets/kit/props/<name>.glb) at `pos`, turned `rot_y` degrees.
## `solid` gives it a collider and a nav blocker from its footprint.
func _kit_prop(prop: String, pos: Vector3, rot_y := 0.0, scl := PROP_SCALE, solid := true, parent: Node3D = null) -> Node3D:
	var path := KIT + "props/%s.glb" % prop
	if not ResourceLoader.exists(path):
		return null
	var n := (load(path) as PackedScene).instantiate() as Node3D
	n.name = prop.capitalize().replace(" ", "")
	n.position = pos
	n.rotation_degrees.y = rot_y
	n.scale = Vector3.ONE * scl
	if parent != null:
		parent.add_child(n)
	else:
		add_child(n)
	if solid and Trees.has(prop) and prop != "shrub":
		# Only the trunk stands in the way; everyone passes under the crown.
		_add_box(Transform3D(Basis.IDENTITY, pos), Vector3(Trees.TRUNK, 2.0, Trees.TRUNK) * scl)
	elif solid:
		if not _prop_bounds.has(path):
			_prop_bounds[path] = _local_aabb(n, Transform3D())
		var a: AABB = _prop_bounds[path]
		var basis := Basis(Vector3.UP, deg_to_rad(rot_y))
		var c := a.get_center() * scl
		_add_box(Transform3D(basis, pos + basis * Vector3(c.x, 0, c.z)),
			Vector3(a.size.x, a.size.y, a.size.z) * scl)
	if prop.begins_with("stall_"):
		_bind_wind(n, 3)
	elif prop.begins_with("awning_") or prop == "market_pennon":
		_bind_wind(n, 0)
	elif prop == "hen":
		_bind_wind(n, 4)
	elif Trees.has(prop):
		# The footprint stays the kit's; only the drawing is cut anew.
		Trees.plant(n, prop)
		_bind_wind(n, 5)
	elif prop == "flowering_weeds":
		_bind_wind(n, 1)
	elif prop.begins_with("sign_"):
		_bind_wind(n, 2)
	return n

## The merged mesh bounds of `n`'s children in `n`'s own frame (`xf` so far).
static func _local_aabb(n: Node, xf: Transform3D) -> AABB:
	var out := AABB()
	var first := true
	for c in n.get_children():
		if not (c is Node3D):
			continue
		var cx := xf * (c as Node3D).transform
		var a := AABB()
		if c is MeshInstance3D and (c as MeshInstance3D).mesh != null:
			a = cx * (c as MeshInstance3D).get_aabb()
			var sub := _local_aabb(c, cx)
			if sub.size != Vector3.ZERO:
				a = a.merge(sub)
		else:
			a = _local_aabb(c, cx)
		if a.size == Vector3.ZERO:
			continue
		out = a if first else out.merge(a)
		first = false
	return out

func _add_house_body(root: Node3D, pos: Vector3, rot: float, length: float, depth: float,
		top: float, j: float, opts: Dictionary, n_bays: int) -> void:
	var basis := Basis(Vector3.UP, deg_to_rad(rot))
	var centre := pos + basis * Vector3(0, 0, j * 0.5)
	var body := House.new()
	body.name = "HouseBody%d" % _houses.size()
	body.index = _houses.size()
	body.collision_layer = WORLD_LAYER
	body.collision_mask = 0
	add_child(body)
	var size := Vector3(length + 0.2, top, depth + 0.12 + j)
	_add_box(Transform3D(basis, centre), size, body)
	body.setup(root, length, depth, top, j, opts["pitch"], opts["door_bay"], n_bays,
		j * 0.5 + size.z * 0.5, _k)
	_house_by_body[body] = root
	var rise := (depth + j + 0.7) * 0.5 * tan(deg_to_rad(opts["pitch"]))
	var roof_h := rise + (0.6 if opts["chimney"] else 0.0)
	_houses.append({
		"house": body,
		"root": root,
		"center": Vector2(centre.x, centre.z),
		"size": Vector2(size.x, size.z),
		"yaw": rot,
		"inv": root.global_transform.affine_inverse(),
		"boxes": [
			[Vector3(0, top * 0.5, j * 0.5), Vector3(length + 0.2, top, depth + 0.12 + j) * 0.5],
			[Vector3(0, top + roof_h * 0.5, j * 0.5), Vector3(length + 0.7, roof_h, depth + j + 0.7) * 0.5],
		],
		"cut": false,
		"clear": 0.0,
		"tween": null,
	})
	_house_walls.append(_houses.back())

## Box collider standing on the ground; `xf` is its ground centre and yaw.
## It goes on `body`, or on the shared world collision body.
func _add_box(xf: Transform3D, size: Vector3, body: StaticBody3D = null) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.transform = Transform3D(xf.basis, xf.origin + Vector3(0, size.y * 0.5, 0))
	(body if body else _collision).add_child(cs)
	_blockers.append({"xf": xf, "half": Vector2(size.x, size.z) * 0.5})



func ambient_houses() -> Array:
	var houses: Array = []
	for h in _houses:
		if not h.has("roof_root"):
			continue
		houses.append({"house": h["house"], "root": h["root"], "roof_root": h["roof_root"],
			"chimney": h["chimney"], "ridge": h["ridge"]})
	return houses

## Both the District and chunks register kit water at the drawn surface.
static func kit_water_surface(pos: Vector3, kind: String, size: float) -> Array:
	if kind == "well":
		return [pos + Vector3.UP * (0.65 * size), 0.79 * size]
	return [pos + Vector3.UP * (0.38 * size), 0.21 * size, 0.66 * size]


## True if a circle of `radius` at p overlaps no footprint and lies inside the bounds.
func is_free(p: Vector3, radius: float) -> bool:
	return free_in(p, radius, bounds, _blockers)


static func free_in(p: Vector3, radius: float, rect: Rect2, blockers: Array[Dictionary]) -> bool:
	if not rect.grow(-radius - 0.3).has_point(Vector2(p.x, p.z)):
		return false
	for b in blockers:
		var xf: Transform3D = b["xf"]
		var half: Vector2 = b["half"]
		var l := xf.affine_inverse() * p
		if absf(l.x) < half.x + radius and absf(l.z) < half.y + radius:
			return false
	return true
