extends Node3D
## The record of a massacre: a plague stain under every one of the Crowd's dead,
## kept in a long ring so the street a Round has been through stays marked. Where
## blood already lies it spreads instead of being printed twice.

const Cuts := preload("res://scripts/modes/endless/stain_cuts.gd")
const SLOTS := 3300
const CELL := 0.75
const MOST := 1.7
const SHAPES := 5

static var _blot_cache: Array[ArrayMesh] = []

var _pools: Array[MultiMesh] = []
var _next: Array[int] = []
var _lies := {}                 # cell -> [pool, slot, size, place, turn]
var _cell_of := {}              # pool * SLOTS + slot -> cell


static func clear_cache() -> void:
	_blot_cache.clear()


func _ready() -> void:
	if _blot_cache.is_empty():
		var ink := StandardMaterial3D.new()
		ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ink.albedo_color = Color(0.72, 0.10, 0.08)
		for k in SHAPES:
			_blot_cache.append(_blot(k, ink))
	for k in SHAPES:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _blot_cache[k]
		mm.instance_count = SLOTS / SHAPES
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.custom_aabb = AABB(Vector3(-1e5, -1, -1e5), Vector3(2e5, 4, 2e5))
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_pools.append(mm)
		_next.append(0)


## A pool and the drops thrown off it, as they were cut (stain_cuts.gd).
func _blot(k: int, ink: Material) -> ArrayMesh:
	var verts := PackedVector3Array()
	var index := PackedInt32Array()
	for ring: Array in Cuts.POOLS[k]:
		var points := PackedVector2Array()
		for i in range(0, ring.size(), 2):
			points.append(Vector2(ring[i], ring[i + 1]))
		for i in Geometry2D.triangulate_polygon(points):
			index.append(verts.size() + i)
		for p in points:
			verts.append(Vector3(p.x, 0.0, p.y))
	# Seen from above, whichever way a ring ran.
	for i in range(0, index.size(), 3):
		if (verts[index[i + 1]] - verts[index[i]]).cross(verts[index[i + 2]] - verts[index[i]]).y > 0.0:
			var swap := index[i + 1]
			index[i + 1] = index[i + 2]
			index[i + 2] = swap
	var normals := PackedVector3Array()
	normals.resize(verts.size())
	normals.fill(Vector3.UP)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, ink)
	return mesh

func add(at: Vector3, seed_value: float, size := 1.0) -> void:
	var s := size * (0.62 + fposmod(seed_value * 3.7, 1.0) * 0.6)
	var cell := Vector2i(floori(at.x / CELL), floori(at.z / CELL))
	if _lies.has(cell):
		var had: Array = _lies[cell]
		had[2] = minf(MOST, maxf(had[2], s) + 0.14 * size)
		_pools[had[0]].set_instance_transform(had[1], Transform3D(Basis(Vector3.UP, had[4]).scaled(Vector3(had[2], 1.0, had[2])), had[3]))
		return
	var k := int(seed_value * 7.0) % SHAPES
	var mm := _pools[k]
	var n := _next[k]
	var key := k * SLOTS + n
	if _cell_of.has(key):
		_lies.erase(_cell_of[key])
	var place := Vector3(at.x, 0.05 + 0.0004 * (n % 40), at.z)
	var turn := seed_value * 6.0
	mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, turn).scaled(Vector3(s, 1.0, s)), place))
	mm.visible_instance_count = maxi(mm.visible_instance_count, n + 1)
	_lies[cell] = [k, n, s, place, turn]
	_cell_of[key] = cell
	_next[k] = (n + 1) % mm.instance_count
