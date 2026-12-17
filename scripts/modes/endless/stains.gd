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
var _ring := StreetStains.new()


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
	_ring.setup(_pools, SLOTS, CELL, MOST)
	RenderingServer.frame_pre_draw.connect(_flush)


func _flush() -> void:
	_ring.flush()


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
	_ring.add(at, seed_value, size)
