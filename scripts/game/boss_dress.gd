extends Node3D
## Endless: what makes an Exterminator stand out of three hundred people. A solid
## red cloak with a bone rim, the only block of red that size in the street, his
## own hat over it, his mark cut on the ground under him and, while his ward
## holds, a ring of bone stakes. All of it steps at the sheets' rate.

const RED := Color(0.95, 0.05, 0.04)  # bright enough to stay red where the page darkens
const BLACK := Color("1a1410")
const BONE := Color("f4e6c3")
const FRAME := 1.0 / 12.0
const SEAL := 3.3
const STAKES := 16

static var _mats := {}

var kind := "catcher"
var warded := false
var lean := 0.0
var pace := 0.0                 # how fast he walks, 0 to 1

var _hems: Array[MeshInstance3D] = []
var _seal: Node3D
var _stakes: Node3D
var _tick := 0.0
var _beat := 0
var _turn := 0.0


func setup(of: String, size: float) -> void:
	kind = of
	scale = Vector3.ONE * size
	for k in 2:
		_hems.append(_cloak(k))
		add_child(_hems[k])
	_seal = Node3D.new()
	_seal.top_level = true
	add_child(_seal)
	_cut_seal()
	_stakes = Node3D.new()
	_stakes.top_level = true
	add_child(_stakes)
	for i in STAKES:
		var stake := Node3D.new()
		stake.rotation.y = TAU * i / STAKES
		_stakes.add_child(stake)
		# Outside the cloak, leaning out, cut both ways so that none is edge on.
		for turn: float in [0.0, PI * 0.5]:
			var blade := Node3D.new()
			blade.position = Vector3(0, 0.1, 3.75)
			blade.rotation = Vector3(0.5, turn, 0)
			stake.add_child(blade)
			_mesh(blade, _spike(0.66, 2.7), BLACK, Vector3(0, -0.1, 0))
			for face: float in [-0.05, 0.05]:
				_mesh(blade, _spike(0.46, 2.4), BONE, Vector3(0, 0, face))
	_stakes.visible = false
	_pose()


## The hat on his head: a wide ragged brim, or a tall mitre behind the beak.
func hat(socket: Node3D, size: float) -> void:
	var on := Node3D.new()
	on.scale = Vector3.ONE * size * 0.8
	socket.add_child(on)
	if kind == "catcher":
		_mesh(on, _star(0.98, 0.86, 13, 0.0), BONE, Vector3(0, 0.30, 0))
		_mesh(on, _star(0.88, 0.76, 13, 0.0), BLACK, Vector3(0, 0.34, 0))
		_mesh(on, _star(0.42, 0.40, 9, 0.0), RED, Vector3(0, 0.56, 0))
		_mesh(on, _tube(0.40, 0.34, 0.26), BLACK, Vector3(0, 0.46, 0))
	else:
		_mesh(on, _star(0.66, 0.62, 12, 0.0), BONE, Vector3(0, 0.30, 0))
		_mesh(on, _star(0.57, 0.53, 12, 0.0), BLACK, Vector3(0, 0.34, 0))
		_mesh(on, _tube(0.36, 0.30, 0.62), BLACK, Vector3(0, 0.62, 0))
		_mesh(on, _star(0.31, 0.31, 12, 0.0), BONE, Vector3(0, 0.94, 0))
		_mesh(on, _star(0.22, 0.22, 12, 0.0), BLACK, Vector3(0, 0.96, 0))


func fall() -> void:
	_seal.visible = false
	_stakes.visible = false
	var tw := create_tween()
	for y: float in [0.6, 0.3, 0.12]:
		tw.tween_callback(func() -> void:
			scale.y = scale.x * y)
		tw.tween_interval(FRAME)


func _process(delta: float) -> void:
	var at := (get_parent() as Node3D).global_position
	_seal.global_position = Vector3(at.x, 0.045, at.z)
	_stakes.global_position = Vector3(at.x, 0.0, at.z)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = FRAME
	_beat += 1
	_pose()


func _pose() -> void:
	var moving := pace > 0.05
	var flap := (_beat / (2 if moving else 5)) % 2
	_hems[0].visible = flap == 0
	_hems[1].visible = flap == 1
	rotation.x = lean - 0.10 * pace
	rotation.z = (0.05 if flap else -0.05) * minf(pace, 1.0)
	if _beat % 3 == 0:
		_turn += 0.05
		_seal.rotation.y = 0.0 if kind == "doctor" else _turn
	_stakes.visible = warded
	if warded and not UiKit.reduce_motion():
		_stakes.rotation.y -= 0.10
		_stakes.position.y = 0.12 * float(_beat % 2)


# ------------------------------------------------------------------ the cutting
## Open in front, ragged below; `variant` is where the hem blows to.
func _cloak(variant: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := ArrayMesh.new()
	var points := 22
	var top: Array[Vector3] = []
	var hem: Array[Vector3] = []
	for i in points + 1:
		# From one side of the chest round the back to the other.
		var a := lerpf(0.62, TAU - 0.62, float(i) / points)
		var out := Vector3(sin(a), 0, cos(a))
		var rag := (0.0 if i % 2 == 0 else -0.16) - 0.12 * float((i * 7 + variant * 3) % 3)
		var sway := 0.12 * sin(i * 1.3 + variant * PI)
		top.append(out * 0.36 + Vector3(0, 2.02, 0))
		hem.append(out * (1.62 + rag + sway + 0.3 * maxf(0.0, -out.z)) + Vector3(0, 0.14 + 0.16 * float(i % 2) + 0.05 * variant, 0))
	var red := PackedVector3Array()
	var rim := PackedVector3Array()
	var cut := PackedVector3Array()
	for i in points:
		_quad(red, top[i], top[i + 1], hem[i + 1], hem[i])
		# The rim lies over the last of the cloth.
		var lift := Vector3(0, 0.03, 0)
		_quad(rim, hem[i].lerp(top[i], 0.11) * 1.015 + lift, hem[i + 1].lerp(top[i + 1], 0.11) * 1.015 + lift, hem[i + 1] + lift, hem[i] + lift)
		if i % 3 == 1:
			# A fold, cut in black, widest at the hem.
			var base := hem[i].lerp(top[i], 0.16) * 1.02
			var side := (hem[i + 1] - hem[i]) * 0.20
			_tri(cut, base - side, base + side, hem[i].lerp(top[i], 0.82) * 1.03)
	# The collar, standing up behind the head.
	var collar := PackedVector3Array()
	for i in range(4, points - 4):
		var a0 := top[i] * Vector3(1.25, 1, 1.25)
		var a1 := top[i + 1] * Vector3(1.25, 1, 1.25)
		_quad(collar, a0, a1, a1 * Vector3(1.5, 1, 1.5) + Vector3(0, 0.34, 0), a0 * Vector3(1.5, 1, 1.5) + Vector3(0, 0.34 + 0.1 * float(i % 2), 0))
	for part: Array in [[red, RED], [rim, BONE], [cut, BLACK], [collar, BONE]]:
		_surface(mesh, part[0], part[1])
	mi.mesh = mesh
	return mi


func _cut_seal() -> void:
	var dark := PackedVector3Array()
	var pale := PackedVector3Array()
	if kind == "catcher":
		# The jaws of a trap.
		for i in 24:
			var a := TAU * i / 24.0
			var b := TAU * (i + 1) / 24.0
			_quad(dark, _at(a, SEAL), _at(b, SEAL), _at(b, SEAL - 0.34), _at(a, SEAL - 0.34))
			_tri(pale, _at(lerpf(a, b, 0.15), SEAL - 0.34), _at(lerpf(a, b, 0.85), SEAL - 0.34), _at((a + b) * 0.5, SEAL - 0.95))
	else:
		# A cross in a broken ring.
		for i in 32:
			if i % 4 == 3:
				continue
			var a := TAU * i / 32.0
			var b := TAU * (i + 1) / 32.0
			_quad(dark, _at(a, SEAL), _at(b, SEAL), _at(b, SEAL - 0.3), _at(a, SEAL - 0.3))
		for k in 4:
			var a := TAU * k / 4.0
			_quad(pale, _at(a - 0.07, SEAL + 0.5), _at(a + 0.07, SEAL + 0.5), _at(a + 0.16, 1.35), _at(a - 0.16, 1.35))
	var mesh := ArrayMesh.new()
	_surface(mesh, dark, BLACK)
	_surface(mesh, pale, BONE)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_seal.add_child(mi)


func _at(a: float, r: float) -> Vector3:
	return Vector3(sin(a) * r, 0, cos(a) * r)


func _star(out: float, within: float, teeth: int, y: float) -> ArrayMesh:
	var points := PackedVector3Array()
	for i in teeth * 2:
		var a := TAU * i / (teeth * 2.0)
		var b := TAU * (i + 1) / (teeth * 2.0)
		_tri(points, Vector3(0, y, 0), _at(a, out if i % 2 == 0 else within), _at(b, within if i % 2 == 0 else out))
	var mesh := ArrayMesh.new()
	_surface(mesh, points, Color.WHITE)
	return mesh


func _tube(low: float, high: float, tall: float) -> Mesh:
	var tube := CylinderMesh.new()
	tube.bottom_radius = low
	tube.top_radius = high
	tube.height = tall
	tube.radial_segments = 10
	tube.rings = 1
	return tube


func _spike(wide: float, tall: float) -> ArrayMesh:
	var points := PackedVector3Array()
	_quad(points, Vector3(-wide * 0.6, 0, 0), Vector3(wide * 0.6, 0, 0), Vector3(wide * 0.5, tall * 0.75, 0), Vector3(-wide * 0.5, tall * 0.68, 0))
	_tri(points, Vector3(-wide * 0.5, tall * 0.68, 0), Vector3(wide * 0.5, tall * 0.75, 0), Vector3(wide * 0.1, tall, 0))
	var mesh := ArrayMesh.new()
	_surface(mesh, points, Color.WHITE)
	return mesh


func _quad(out: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tri(out, a, b, c)
	_tri(out, a, c, d)


func _tri(out: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3) -> void:
	out.append(a)
	out.append(b)
	out.append(c)


func _surface(mesh: ArrayMesh, points: PackedVector3Array, color: Color) -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(mesh.get_surface_count() - 1, _plain(color))


func _mesh(parent: Node3D, mesh: Mesh, color: Color, at: Vector3, turn := Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _plain(color)
	mi.position = at
	mi.rotation = turn
	parent.add_child(mi)


static func _plain(color: Color) -> StandardMaterial3D:
	if not _mats.has(color):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_color = color
		_mats[color] = m
	return _mats[color]
