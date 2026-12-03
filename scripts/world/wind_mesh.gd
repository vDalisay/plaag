## Authored pins and object-space anchors survive static district batching.
## Ordinary surfaces on the same prop still batch with the surrounding town.
extends MeshInstance3D

static var _parts := {}

func bind(kind: int) -> void:
	extra_cull_margin = 0.45
	var source := mesh
	if not _parts.has(source):
		_parts[source] = _partition(source, kind)
	var parts: Array = _parts[source]
	mesh = parts[0]
	if parts[1]:
		var fixed := MeshInstance3D.new()
		fixed.mesh = parts[1]
		fixed.cast_shadow = cast_shadow
		add_child(fixed)
	for surface in mesh.get_surface_count():
		set_surface_override_material(surface, Ink.wind_material(mesh.surface_get_material(surface), kind))


static func _partition(source: Mesh, kind: int) -> Array:
	var moving := ArrayMesh.new()
	var fixed := ArrayMesh.new()
	for surface in source.get_surface_count():
		var mat := source.surface_get_material(surface)
		var arrays := source.surface_get_arrays(surface)
		var mobile := mat.resource_name.begins_with("Leaf_") if kind in [1, 5] else _has_free_vertices(arrays)
		var target := moving if mobile else fixed
		target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		target.surface_set_material(target.get_surface_count() - 1, mat)
	return [moving, fixed if fixed.get_surface_count() else null]


static func _has_free_vertices(arrays: Array) -> bool:
	var pins: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	for pin in pins:
		if pin.x > 0.0001:
			return true
	return false
