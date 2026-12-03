extends RefCounted
## Trebuchets, for whoever is outside the walls: a trestle and the arm that swings
## on it, with a cage of heads for a counterweight. Each is one mesh.
##
##   figures.add_pool("siege_frame", Siege.frame(figures), 6)
##   figures.add_pool("siege_arm", Siege.arm(figures), 6)
##   Siege.draw(figures, at, yaw, size, t)

const FUR := Color("3a302a")
const BONE := Color("f4e6c3")
const INK := Color("191512")


static func _beam(st: SurfaceTool, size: Vector3, at: Transform3D) -> void:
	for face: Array in [[0, 2, 3, 1], [5, 7, 6, 4], [4, 6, 2, 0], [1, 3, 7, 5], [2, 6, 7, 3], [4, 0, 1, 5]]:
		for k: int in [0, 1, 2, 0, 2, 3]:
			var c: int = face[k]
			var corner := Vector3(1.0 if c & 1 else -1.0, 1.0 if c & 2 else -1.0, -1.0 if c & 4 else 1.0)
			st.set_normal((at.basis * corner).normalized())
			st.add_vertex(at * (corner * size * 0.5))


static func _timber(st: SurfaceTool, from: Vector3, to: Vector3, width: float) -> void:
	var along := to - from
	var up := Vector3.UP if absf(along.normalized().y) < 0.9 else Vector3.RIGHT
	_beam(st, Vector3(width, width, along.length()), Transform3D(Basis.looking_at(along, up), (from + to) * 0.5))


## The trestle, three metres tall at size one.
static func frame(figures: Node) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-0.85, 0.85]:
		_timber(st, Vector3(side * 1.25, 0, -1.6), Vector3(side, 3.0, 0), 0.26)
		_timber(st, Vector3(side * 1.25, 0, 1.6), Vector3(side, 3.0, 0), 0.26)
		_timber(st, Vector3(side * 1.25, 0.3, -1.7), Vector3(side * 1.25, 0.3, 1.7), 0.24)
		_timber(st, Vector3(side * 1.1, 1.4, -0.9), Vector3(side * 1.1, 1.4, 0.9), 0.18)
	for z: float in [-1.5, 1.5]:
		_timber(st, Vector3(-1.1, 0.3, z), Vector3(1.1, 0.3, z), 0.24)
	_timber(st, Vector3(-1.2, 3.0, 0), Vector3(1.2, 3.0, 0), 0.24)
	st.set_material(figures.ink(FUR, BONE, 0.13, false))
	return st.commit()


## The throwing arm, pivoting at the origin: long end along +Z, heads for a
## counterweight on the short one.
static func arm(figures: Node) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_timber(st, Vector3(0, 0, -1.5), Vector3(0, 0, 4.4), 0.26)
	for x: float in [-0.5, 0.5]:
		_timber(st, Vector3(x, 0, -1.4), Vector3(x, -1.0, -1.4), 0.14)
	_beam(st, Vector3(1.3, 0.8, 0.95), Transform3D(Basis.IDENTITY, Vector3(0, -1.2, -1.4)))
	_timber(st, Vector3(0, 0, 4.3), Vector3(0, -0.8, 4.9), 0.1)
	st.set_material(figures.ink(FUR, BONE, 0.13, false))
	st.commit(mesh)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 7:
		var skull := SphereMesh.new()
		skull.radius = 0.3
		skull.height = 0.56
		skull.radial_segments = 7
		skull.rings = 4
		st.append_from(skull, 0, Transform3D(Basis.IDENTITY, Vector3((k % 3 - 1) * 0.42, -0.74 + 0.12 * (k / 3), -1.75 + 0.36 * (k / 3))))
	st.set_material(figures.ink(BONE, INK, 0.05, false))
	st.commit(mesh)
	return mesh


## One engine facing `yaw`, `t` 0..1 through its throw. Returns where the sling
## hangs: the load is there while `t` is above 0.75, and leaves near 0.3.
static func draw(figures: Node, at: Vector3, yaw: float, size: float, t: float) -> Vector3:
	# Leaned back toward the top of the page, so the trestle shows its face.
	var stand := Basis(Vector3.RIGHT, -0.42) * Basis(Vector3.UP, yaw)
	figures.place("siege_frame", Transform3D(stand.scaled(Vector3.ONE * size), at))
	# Cocked back along the ground, then over the top in six drawings.
	t = floorf(t * 8.0) / 8.0
	var swing := lerpf(-0.5, 2.35, sin(minf(1.0, t * 1.6) * PI * 0.5)) if t < 0.62 else lerpf(2.35, -0.5, (t - 0.62) / 0.38)
	var pivot := at + stand.y * 3.0 * size
	var turn := stand * Basis(Vector3.RIGHT, -PI - swing)
	figures.place("siege_arm", Transform3D(turn.scaled(Vector3.ONE * size), pivot))
	return pivot + turn.z * 4.7 * size
