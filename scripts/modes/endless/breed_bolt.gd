extends MeshInstance3D
## Black Lightning's drawing (breeds.gd, the Runners' Evolution). The Runners
## themselves are the bolt: each leaps nose first in its own drawing (the sim's
## leap pose, render_pack.cpp). This adds only the knife's line behind each one,
## a long stroke and a short one tapering along its arc, printed after the page
## (shaders/vfx_bolt.gdshader) and stepped at twelve drawings a second. The
## stroke runs a little behind the rat and is cut back from its tail for five
## drawings after it lands, so the hops before stay on the page for a breath and
## a bolt reads as one zigzag of leaping rats.

const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const SHADER := preload("res://shaders/vfx_bolt.gdshader")
const FPS := 12.0
## Seconds a stroke stays after its rat lands, and the most at once.
const AFTER := 5.0 / FPS
const MOST := 96
## Strokes' widest (m) and how far behind the rat's body each ends (share of the leap).
const WIDE := 0.17
const SECOND_WIDE := 0.11
const LAG := 0.14
const STEPS := 7

var _leaps: Array[Dictionary] = []
var _mat: ShaderMaterial
var _mesh: ImmediateMesh
var _clock := 0.0


func _ready() -> void:
	_mesh = ImmediateMesh.new()
	mesh = _mesh
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.render_priority = Layers.MARK
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 16384.0
	ignore_occlusion_culling = true


## One Runner leaps from `from` to `to` in `air` s, `height` m at the top.
func leap(from: Vector3, to: Vector3, air: float, height: float) -> void:
	if _leaps.size() >= MOST:
		_leaps.pop_front()
	_leaps.append({"from": Vector3(from.x, 0.0, from.z), "to": Vector3(to.x, 0.0, to.z), "t0": _clock, "air": maxf(0.05, air), "h": height,
		"side": -1.0 if randf() < 0.5 else 1.0})


func _process(delta: float) -> void:
	_clock += delta
	_mesh.clear_surfaces()
	for i in range(_leaps.size() - 1, -1, -1):
		if _clock - float(_leaps[i].t0) > float(_leaps[i].air) + AFTER + 0.05:
			_leaps.remove_at(i)
	if _leaps.is_empty():
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var view := -cam.global_basis.z
	var began := false
	for leap in _leaps:
		var air := float(leap.air)
		var t := floorf((_clock - float(leap.t0)) * FPS) / FPS
		var head := clampf(t / air - LAG, 0.0, 1.0)
		var tail := maxf(0.0, head - 0.85)
		if t > air:
			tail = lerpf(tail, head, clampf((t - air) / AFTER, 0.0, 1.0))
		if head - tail < 0.06:
			continue
		if not began:
			_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _mat)
			began = true
		_stroke(leap, tail, head, WIDE, 0.0, view)
		# The short one, under the long, from the middle on.
		_stroke(leap, lerpf(tail, head, 0.45), head - 0.04, SECOND_WIDE, 0.2 * float(leap.side), view)
	if began:
		_mesh.surface_end()


## A tapering ribbon along the leap's arc from `u0` to `u1`, `wide` m at its
## fullest, set `off` m to the side of the arc as the camera sees it.
func _stroke(leap: Dictionary, u0: float, u1: float, wide: float, off: float, view: Vector3) -> void:
	if u1 - u0 < 0.03:
		return
	var points: Array[Vector3] = []
	for k in STEPS + 1:
		points.append(_arc(leap, lerpf(u0, u1, float(k) / STEPS)))
	var way: Vector3 = points[-1] - points[0]
	var side := way.cross(view)
	if side.length_squared() < 1e-6:
		return
	side = side.normalized()
	var shift := side * off
	var half := side * wide
	for k in STEPS:
		var a: Vector3 = points[k] + shift
		var b: Vector3 = points[k + 1] + shift
		var sa := float(k) / STEPS
		var sb := float(k + 1) / STEPS
		_mesh.surface_set_uv(Vector2(sa, 0.0))
		_mesh.surface_add_vertex(a - half)
		_mesh.surface_set_uv(Vector2(sb, 0.0))
		_mesh.surface_add_vertex(b - half)
		_mesh.surface_set_uv(Vector2(sb, 1.0))
		_mesh.surface_add_vertex(b + half)
		_mesh.surface_set_uv(Vector2(sa, 0.0))
		_mesh.surface_add_vertex(a - half)
		_mesh.surface_set_uv(Vector2(sb, 1.0))
		_mesh.surface_add_vertex(b + half)
		_mesh.surface_set_uv(Vector2(sa, 1.0))
		_mesh.surface_add_vertex(a + half)


## Where the leaping rat's body is at `u` of its leap (as render_pack.cpp lifts it).
func _arc(leap: Dictionary, u: float) -> Vector3:
	var from: Vector3 = leap.from
	var to: Vector3 = leap.to
	var at := from.lerp(to, u)
	at.y = 0.25 + 4.0 * float(leap.h) * u * (1.0 - u)
	return at
