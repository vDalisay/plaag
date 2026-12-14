extends "res://scripts/modes/endless/cut_figures.gd"
## Draws the archer companies, their shields and flags, and every arrow: in the
## air, its shadow under it, and standing in the street afterwards.

const Meshes := preload("res://scripts/modes/endless/archer_meshes.gd")
const LEAN := 0.40              # thrown back, to be seen from over the roofs
const SIZE := 1.28
## Captain pose -> [body pose, where his hand is from the shoulder].
const CAPTAIN := {"c_stand": [{}, Vector3(-0.18, -0.10, 0.34)], "c_up": [{"lean": -0.16, "step": 0.3}, Vector3(-0.20, 0.62, 0.10)],
	"c_cut": [{"lean": 0.30, "step": 0.42}, Vector3(-0.22, 0.10, 0.62)], "c_walk0": [{"step": 0.4, "lean": 0.1}, Vector3(-0.18, -0.06, 0.34)],
	"c_walk1": [{"step": -0.4, "lean": 0.1, "bob": 0.08}, Vector3(-0.18, -0.06, 0.34)]}


static var _mesh_cache := {}


static func clear_cache() -> void:
	_mesh_cache.clear()


func _cached(key: String, make: Callable) -> ArrayMesh:
	if not _mesh_cache.has(key):
		_mesh_cache[key] = make.call() as ArrayMesh
	return _mesh_cache[key] as ArrayMesh


func _ready() -> void:
	for key: String in Meshes.POSES:
		pool(key, _cached(key, func() -> ArrayMesh: return Meshes.archer(self, Meshes.POSES[key])), 44, true)
	for key: String in CAPTAIN:
		var spec: Array = CAPTAIN[key]
		pool(key, _cached(key, func() -> ArrayMesh: return Meshes.captain(self, spec[0], spec[1])), 8, true)
	for wave in 2:
		var fkey := "flag%d" % wave
		pool(fkey, _cached(fkey, func() -> ArrayMesh: return Meshes.flag(self, wave)), 10, true)
	pool("pavise", _cached("pavise", func() -> ArrayMesh: return Meshes.pavise(self)), 48, true)
	pool("arrow", _cached("arrow", func() -> ArrayMesh: return Meshes.arrow(self)), 360)
	pool("stuck_arrow", _cached("stuck_arrow", func() -> ArrayMesh: return Meshes.stuck_arrow(self)), 360)
	pool("streak", _cached("streak", _streak_mesh), 120)


func _streak_mesh() -> ArrayMesh:
	var streak := BoxMesh.new()
	streak.size = Vector3(0.16, 0.01, 1.0)
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, streak.get_mesh_arrays())
	mesh.surface_set_material(0, flat(Meshes.TRIM))
	return mesh


static func stand(yaw: float, size: float) -> Basis:
	return (Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, yaw)).scaled(Vector3.ONE * size * SIZE)


func figure(key: String, at: Vector3, yaw: float, size: float, roll := 0.0, flash := false) -> void:
	var turn := stand(yaw, size)
	if roll != 0.0:
		turn = turn * Basis(Vector3.RIGHT, roll)
	place(key, Transform3D(turn, at), flash)


## His flag: carried, raised before they draw, cut down when they loose.
func banner(pose: String, at: Vector3, yaw: float, size: float, beat: int) -> void:
	var key: String = {"c_up": "c_up", "c_cut": "c_cut"}.get(pose, "c_stand")
	var hand := at + stand(yaw, size) * Meshes.hand_of(CAPTAIN[key][1])
	var over := -1.0 if sin(yaw) < 0.0 else 1.0
	var tilt: float = {"c_up": 0.05, "c_cut": 1.35}.get(key, 0.32)
	var turn := Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.BACK, -tilt * over)
	if over < 0.0:
		turn = turn * Basis(Vector3.UP, PI)
	place("flag%d" % ((beat / 2) % 2), Transform3D(turn.scaled(Vector3.ONE * size * SIZE * (1.0 if key == "c_up" else 0.85)), hand))
