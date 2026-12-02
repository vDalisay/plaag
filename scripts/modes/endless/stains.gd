extends Node3D
## The record of a massacre: a plague stain under every one of the Crowd's dead,
## kept in a ring so the street a Round has been through stays marked.

const SLOTS := 900
const SHAPES := 3

var _pools: Array[MultiMesh] = []
var _next: Array[int] = []


func _ready() -> void:
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.albedo_color = Color(0.72, 0.10, 0.08)
	for k in SHAPES:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _blot(k, ink)
		mm.instance_count = SLOTS / SHAPES
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.custom_aabb = AABB(Vector3(-1e5, -1, -1e5), Vector3(2e5, 4, 2e5))
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_pools.append(mm)
		_next.append(0)


## A torn blot with a few drops thrown off it.
func _blot(k: int, ink: Material) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 40 + k
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim: Array[Vector3] = []
	for i in 14:
		var a := TAU * i / 14
		var r := rng.randf_range(0.48, 0.98) if i % 2 else rng.randf_range(0.36, 0.60)
		rim.append(Vector3(cos(a) * r, 0, sin(a) * r * 0.8))
	for i in 14:
		for p: Vector3 in [Vector3.ZERO, rim[i], rim[(i + 1) % 14]]:
			st.set_normal(Vector3.UP)
			st.add_vertex(p)
	for d in 4:
		var a := rng.randf() * TAU
		var c := Vector3(cos(a), 0, sin(a)) * rng.randf_range(1.0, 1.45)
		var s := rng.randf_range(0.08, 0.19)
		for i in 5:
			for p: Vector3 in [c, c + Vector3(cos(TAU * i / 5), 0, sin(TAU * i / 5)) * s, c + Vector3(cos(TAU * (i + 1) / 5), 0, sin(TAU * (i + 1) / 5)) * s]:
				st.set_normal(Vector3.UP)
				st.add_vertex(p)
	st.set_material(ink)
	return st.commit()


func add(at: Vector3, seed_value: float, size := 1.0) -> void:
	var k := int(seed_value * 7.0) % SHAPES
	var mm := _pools[k]
	var n := _next[k]
	var s := size * (0.62 + fposmod(seed_value * 3.7, 1.0) * 0.6)
	var basis := Basis(Vector3.UP, seed_value * 6.0).scaled(Vector3(s, 1.0, s))
	mm.set_instance_transform(n, Transform3D(basis, Vector3(at.x, 0.05 + 0.0004 * (n % 40), at.z)))
	mm.visible_instance_count = maxi(mm.visible_instance_count, n + 1)
	_next[k] = (n + 1) % mm.instance_count
