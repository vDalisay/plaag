extends Node3D
## The working door of one House, cut over the one drawn on its front: a dark
## doorway, a leaf on its hinge, the light that falls out of it and the planks
## nailed across it. It steps at the sheets' rate and is only built the first
## time somebody uses the door.

const WIDTH := 1.08
const HEIGHT := 1.95
const OPEN := -1.9
const SWING := [0.0, 0.16, 0.5, 0.85, 1.0]
const BANG := [1.0, 0.45, 0.0, 0.1, 0.0]
const FRAME := 1.0 / 12.0

static var _meshes := {}

var _leaf: Node3D
var _hole: MeshInstance3D
var _light: MeshInstance3D
var _pane: Node3D
var _planks: Node3D
var _step := 0                  # where the leaf is in SWING
var _bang := -1
var _hold := 0.0
var _tick := 0.0
var _flicker := 0
var _barred := 0.0
var _rattle := 0


func _ready() -> void:
	_hole = _flat_box(self, Vector3(WIDTH, HEIGHT, 0.03), Vector3(0, HEIGHT * 0.5, 0.02), Ink.INK)
	_light = _wedge()
	_leaf = Node3D.new()
	_leaf.position = Vector3(-WIDTH * 0.5, 0, 0.06)
	add_child(_leaf)
	_box(_leaf, Vector3(WIDTH, HEIGHT, 0.09), Vector3(WIDTH * 0.5, HEIGHT * 0.5, 0), Ink.BROWN_DARK, &"Wood")
	for y: float in [0.45, 1.5]:
		_box(_leaf, Vector3(WIDTH * 0.8, 0.12, 0.13), Vector3(WIDTH * 0.45, y, 0), Ink.INK, &"Ink")
	_pane = Node3D.new()
	_pane.position = Vector3(0, HEIGHT + 0.28, 0.05)
	add_child(_pane)
	_flat_box(_pane, Vector3(0.74, 0.36, 0.03), Vector3.ZERO, Woodcut.BONE_COLOR)
	for x: float in [-0.12, 0.12]:
		_flat_box(_pane, Vector3(0.05, 0.4, 0.05), Vector3(x, 0, 0.01), Ink.INK)
	_planks = Node3D.new()
	_planks.position = Vector3(0, 1.0, 0.16)
	add_child(_planks)
	for tilt: float in [0.5, -0.42]:
		var plank := _box(_planks, Vector3(1.75, 0.24, 0.08), Vector3(0, 0.1 * signf(tilt), 0.04 * signf(tilt)), Color("f4e6c3"), &"Wood")
		plank.rotation.z = tilt
	_show()


func open(hold: float) -> void:
	_hold = maxf(_hold, hold)
	_bang = -1
	set_process(true)


func slam() -> void:
	_hold = 0.0
	_bang = 0
	_step = 0
	_flicker = 14
	set_process(true)


func shut() -> void:
	_hold = 0.0
	_flicker = maxi(_flicker, 10)
	set_process(true)


func bar(time: float) -> void:
	_barred = maxf(_barred, time)
	set_process(true)


func rattle() -> void:
	_rattle = 5
	set_process(true)


func barred() -> bool:
	return _barred > 0.0


func _process(delta: float) -> void:
	_hold = maxf(0.0, _hold - delta)
	_barred = maxf(0.0, _barred - delta)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = FRAME
	_flicker = maxi(0, _flicker - 1)
	_rattle = maxi(0, _rattle - 1)
	if _bang >= 0:
		_bang += 1
		if _bang >= BANG.size():
			_bang = -1
	elif _hold > 0.0:
		_step = mini(_step + 1, SWING.size() - 1)
	else:
		_step = maxi(_step - 1, 0)
	_show()
	if _hold <= 0.0 and _step == 0 and _bang < 0 and _flicker == 0 and _barred <= 0.0 and _rattle == 0:
		set_process(false)


func _show() -> void:
	var share: float = BANG[_bang] if _bang >= 0 else SWING[_step]
	if _rattle > 0:
		share += 0.05 * (_rattle % 2)
	_leaf.rotation.y = OPEN * share
	_hole.visible = share > 0.02
	_light.visible = share > 0.4
	# Somebody in there walks past the candle.
	_pane.visible = share > 0.1 or _flicker > 0 and (_flicker % 5 != 2 or UiKit.reduce_motion())
	_planks.visible = _barred > 0.0


func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color, slot: StringName) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _shape(size)
	mi.material_override = Ink.material(color, slot)
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _flat_box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mi := _box(parent, size, at, color, &"Ink")
	mi.material_override = _plain(color)
	return mi


## The light on the ground, cut with a jagged edge.
func _wedge() -> MeshInstance3D:
	if not _meshes.has("wedge"):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rim: Array[Vector3] = [Vector3(0.5, 0, 0.1), Vector3(0.72, 0, 0.9), Vector3(0.62, 0, 1.0), Vector3(0.95, 0, 1.75),
			Vector3(0.4, 0, 1.6), Vector3(0.1, 0, 2.0), Vector3(-0.3, 0, 1.62), Vector3(-0.9, 0, 1.8), Vector3(-0.6, 0, 0.95),
			Vector3(-0.72, 0, 0.85), Vector3(-0.5, 0, 0.1)]
		st.set_normal(Vector3.UP)
		for i in rim.size():
			for v: Vector3 in [Vector3(0, 0, 0.9), rim[(i + 1) % rim.size()], rim[i]]:
				st.add_vertex(v)
		_meshes["wedge"] = st.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = _meshes["wedge"]
	mi.material_override = _plain(Woodcut.BONE_COLOR)
	mi.position.y = 0.07
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


static func _shape(size: Vector3) -> BoxMesh:
	if not _meshes.has(size):
		var box := BoxMesh.new()
		box.size = size
		_meshes[size] = box
	return _meshes[size]


static func _plain(color: Color) -> StandardMaterial3D:
	if not _meshes.has(color):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = color
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_meshes[color] = m
	return _meshes[color]
