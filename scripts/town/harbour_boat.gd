## A moored boat of the Harbour (harbour_chunk.gd) as a node of its own: its
## hull, deck, cargo, rig and mooring lines are one mesh, cut in the street's
## frame and hung from a pivot at the boat's middle on the waterline, so the
## boat can char, heel and go down where it lies. What may be walked of it is
## the street's, not the boat's: the deck and its gangplanks stay in the nav
## whatever the hull does (docs/work/modes/endless/harbour_hunt/HULL.md).
##
## Its stages: "moored"; "list", the stern settling and the hull heeling over
## as it fills; "gone", going under until the water closes over the place.
extends Node3D

## It has begun to go down: the water within its waterline is open water.
signal sinking
## The water has closed over it: its waterline may leave the water's foam.
signal closed
## It lies under the water and is hidden.
signal settled

const Kit := preload("res://scripts/town/harbour_kit.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Areas := preload("res://scripts/vfx/vfx_areas.gd")

const LIST_TIME := 1.5
const GONE_TIME := 2.0
const HEEL := 15.0               # degrees by the end of its list, the near side down
const TRIM := 8.0                # degrees by the end of its list, the stern (+x) down
const LIST_DROP := 0.45          # metres it settles while it lists
const GONE_HEEL := 26.0
const GONE_TRIM := 16.0
const CLOSE_AT := 0.78           # of the way under when the ring of water closes over it
## The stand-in char: the ink surface's blotches grown over the wood, and the
## wood itself darkened.
const CHAR_BLOT := 0.82
const CHAR_TINT := Color(0.56, 0.53, 0.49)

var index := 0
var kind := ""
var cell := Vector2i.ZERO
var stage := "moored"
## 0 clean wood .. 1 burnt black.
var charred := 0.0
## True once it has settled under and is hidden.
var under := false

var _length := 0.0
var _beam := 0.0
var _cam := 1.0
var _rest := Vector3.ZERO
var _depth := 0.0
var _t := 0.0
var _char_rate := 0.0
var _rang := false
var _hull: MeshInstance3D
var _material: ShaderMaterial
var _wood := Color.WHITE


## `mesh` is cut in the street's frame; `at` is the boat's middle there.
func setup(mesh: ArrayMesh, at: Vector2, length: float, beam: float, cam: float) -> void:
	_rest = Vector3(at.x, Kit.WATER_Y, at.y)
	position = _rest
	_length = length
	_beam = beam
	_cam = cam
	_hull = MeshInstance3D.new()
	_hull.name = "Hull"
	_hull.mesh = mesh
	_hull.material_override = Kit.material()
	# At rest the hull stands where the waterside's mesh had it: the same
	# local coordinates and the same origin, so the same look.
	_hull.position = -_rest
	add_child(_hull)
	var top := mesh.get_aabb().end.y if mesh != null else 1.0
	var reach := maxf(length, beam) * 0.5
	_depth = top - Kit.WATER_Y + reach * sin(deg_to_rad(GONE_TRIM)) + beam * 0.5 * sin(deg_to_rad(GONE_HEEL)) + 0.4
	set_process(false)


func hull() -> MeshInstance3D:
	return _hull


## The fire on its deck chars it black over `seconds`.
func char_over(seconds: float) -> void:
	if stage != "moored" or charred >= 1.0:
		return
	_char_rate = 1.0 / maxf(seconds, 0.05)
	set_process(true)


## The fire was put out before it burned through: it stays as charred as it is.
func quench() -> void:
	_char_rate = 0.0


## As charred as `amount` at once (a street built again after it burned).
func set_char(amount: float) -> void:
	charred = clampf(amount, 0.0, 1.0)
	if charred > 0.0:
		_paint()


## The fire has burnt out: it lists, then goes under. False if it already has.
func sink() -> bool:
	if stage != "moored":
		return false
	stage = "list"
	_t = 0.0
	_char_rate = 0.0
	set_char(1.0)
	# Moving, the object's own wash would flicker with its origin.
	_material.set_shader_parameter("mottle", 0.0)
	sinking.emit()
	if DisplayServer.get_name() != "headless":
		var mid := global_position + Vector3.UP * 0.4
		var along := global_basis.x
		for u: float in [-0.3, 0.05, 0.35]:
			Vfx.play(get_tree(), &"smoke", mid + along * (_length * u), Vector3.UP, 1.1)
	set_process(true)
	return true


func _process(delta: float) -> void:
	if stage == "moored":
		if _char_rate > 0.0:
			charred = minf(1.0, charred + _char_rate * delta)
			_paint()
			if charred >= 1.0:
				_char_rate = 0.0
		if _char_rate <= 0.0:
			set_process(false)
		return
	_t += delta
	if stage == "list":
		var u := clampf(_t / LIST_TIME, 0.0, 1.0)
		var e := 1.0 - (1.0 - u) * (1.0 - u)
		# It rocks once as the water comes in, less as it settles.
		var rock := sin(u * PI * 2.0) * 2.2 * (1.0 - u)
		_pose(HEEL * e + rock, TRIM * e, LIST_DROP * e)
		if u >= 1.0:
			stage = "gone"
			_t = 0.0
		return
	if stage == "gone" and not under:
		var u := clampf(_t / GONE_TIME, 0.0, 1.0)
		var e := u * u
		_pose(lerpf(HEEL, GONE_HEEL, e), lerpf(TRIM, GONE_TRIM, e), LIST_DROP + _depth * e)
		if not _rang and u >= CLOSE_AT:
			_rang = true
			_ring()
			closed.emit()
		if u >= 1.0:
			under = true
			visible = false
			set_process(false)
			settled.emit()


func _pose(heel: float, trim: float, drop: float) -> void:
	rotation = Vector3(deg_to_rad(heel) * _cam, 0.0, -deg_to_rad(trim))
	position = _rest - Vector3(0.0, drop, 0.0)


func _paint() -> void:
	if _material == null:
		_material = (Kit.material().duplicate() as ShaderMaterial)
		_material.set_shader_parameter("plague_seed", fposmod(float(hash([cell, index])) * 0.000123, 10.0))
		var wood: Variant = _material.get_shader_parameter("albedo_color")
		_wood = wood if wood is Color else Color.WHITE
		_hull.material_override = _material
	var e := 1.0 - pow(1.0 - charred, 1.6)
	_material.set_shader_parameter("plague", CHAR_BLOT * e)
	_material.set_shader_parameter("albedo_color", _wood.lerp(CHAR_TINT, e))


## The water closes over the place: a ring of bone on it (a stand-in).
func _ring() -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	var v := Vfx.get_vfx(get_tree())
	if v == null:
		return
	var areas: Areas = v.get("areas") as Areas
	if areas == null:
		return
	var mid := global_transform * Vector3.ZERO
	areas.add(Areas.Kind.WAVE, Vector3(mid.x, 0.0, mid.z), maxf(_length, _beam) * 0.42, 1.6, Areas.BONE, Vector3.ZERO, 0.0, true)
