extends Node3D
## Endless: what makes an Exterminator stand out of three hundred people, and from
## the other one, in the enemy's ink. The Plague Doctor is a tall black bell of a cloak that falls open
## on its lining; the Rat Catcher a squat ragged coat under a wide hat, with a
## sack on his back as big as he is, and tails hanging out of it. Each has his
## mark cut on the ground under him and, while his ward holds, a ring of stakes. All of it steps at the sheets' rate.

const TRIM := preload("res://scripts/style/enemy_ink.gd").KEY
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


## What is red on his model is in his own ink here.
## The dyed inks are kept on `model` as well, so they outlive its meshes (see Ink.apply).
static func dye(model: Node) -> void:
	var dyed: Array[Material] = []
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in part.mesh.get_surface_count() if part.mesh else 0:
			var was := part.get_active_material(i)
			if was and was.resource_name.ends_with("RED"):
				var now := Ink.convert_material(was).duplicate() as Material
				Ink.set_color(now, TRIM)
				part.set_surface_override_material(i, now)
				dyed.append(now)
	if not dyed.is_empty():
		model.set_meta(&"_dyed", dyed)


func setup(of: String, size: float) -> void:
	kind = of
	scale = Vector3.ONE * size
	for k in 2:
		_hems.append(_cloak(k) if kind == "doctor" else _coat(k))
		add_child(_hems[k])
	if kind == "catcher":
		_sack()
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
		# The band is a broad ring of it round a black crown.
		_mesh(on, _tube(0.60, 0.56, 0.20), TRIM, Vector3(0, 0.44, 0))
		_mesh(on, _star(0.60, 0.56, 14, 0.0), TRIM, Vector3(0, 0.55, 0))
		_mesh(on, _star(0.36, 0.33, 9, 0.0), BLACK, Vector3(0, 0.60, 0))
		for k in 2:
			_mesh(on, _spike(0.30, 1.25), TRIM if k == 0 else BONE, Vector3(0.42, 0.56 + 0.02 * k, -0.15 - 0.1 * k), Vector3(-1.15, 0.0, -0.75 + 0.35 * k))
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
		_quad(red, top[i], top[i + 1], hem[i + 1], hem[i])  # black outside
		# The rim lies over the last of the cloth.
		var lift := Vector3(0, 0.03, 0)
		_quad(rim, hem[i].lerp(top[i], 0.11) * 1.015 + lift, hem[i + 1].lerp(top[i + 1], 0.11) * 1.015 + lift, hem[i + 1] + lift, hem[i] + lift)
		if i % 3 == 1:
			# A fold, cut in black, widest at the hem.
			var base := hem[i].lerp(top[i], 0.16) * 1.02
			var side := (hem[i + 1] - hem[i]) * 0.20
			_tri(rim, base - side * 0.5, base + side * 0.5, hem[i].lerp(top[i], 0.72) * 1.03)
	# What the cloak is lined with: it falls open in two long facings and turns
	# up along the hem.
	var lining := PackedVector3Array()
	for s: float in [-1.0, 1.0]:
		var chin := Vector3(s * 0.16, 2.0, 0.42)
		var within := Vector3(s * 0.22, 0.30, 1.30)
		var outer := Vector3(s * (1.52 + 0.1 * variant), 0.34, 1.42)
		var shoulder := Vector3(s * 0.62, 1.74, 0.50)
		_quad(lining, chin, shoulder, outer, within)
		_quad(rim, shoulder + Vector3(s * 0.02, 0.03, 0.03), shoulder + Vector3(s * 0.14, 0.02, -0.02), outer + Vector3(s * 0.20, 0.02, -0.04), outer + Vector3(s * 0.02, 0.03, 0.03))
		_quad(rim, within + Vector3(0, 0.03, -0.02), outer + Vector3(0, 0.03, -0.02), outer + Vector3(0, 0.0, 0.16), within + Vector3(0, 0.0, 0.16))
		_tri(cut, within + Vector3(s * 0.42, 0.05, 0.02), within + Vector3(s * 0.66, 0.05, 0.02), chin.lerp(shoulder, 0.6) + Vector3(0, -0.2, 0.06))
	for i in points:
		if (i + variant) % 5 < 3:
			var up := Vector3(0, 0.06, 0)
			_quad(lining, hem[i].lerp(top[i], 0.30) * 1.04 + up, hem[i + 1].lerp(top[i + 1], 0.24 if i % 2 else 0.34) * 1.04 + up, hem[i + 1].lerp(top[i + 1], 0.10) * 1.04 + up, hem[i].lerp(top[i], 0.10) * 1.04 + up)
	# The collar, standing up behind the head.
	var collar := PackedVector3Array()
	for i in range(4, points - 4):
		var a0 := top[i] * Vector3(1.25, 1, 1.25)
		var a1 := top[i + 1] * Vector3(1.25, 1, 1.25)
		_quad(collar, a0, a1, a1 * Vector3(1.5, 1, 1.5) + Vector3(0, 0.34, 0), a0 * Vector3(1.5, 1, 1.5) + Vector3(0, 0.34 + 0.1 * float(i % 2), 0))
	for part: Array in [[red, BLACK], [lining, TRIM], [rim, BONE], [cut, BLACK], [collar, BONE]]:
		_surface(mesh, part[0], part[1])
	mi.mesh = mesh
	return mi


## The Catcher's coat: short, patched, hung with the skins of what he caught.
func _coat(variant: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := ArrayMesh.new()
	var points := 16
	var body := PackedVector3Array()
	var rim := PackedVector3Array()
	var patch := PackedVector3Array()
	var top: Array[Vector3] = []
	var hem: Array[Vector3] = []
	for i in points + 1:
		var a := lerpf(0.30, TAU - 0.30, float(i) / points)
		var out := Vector3(sin(a), 0, cos(a))
		var rag := -0.26 * float((i * 5 + variant * 2) % 3) * 0.5
		top.append(out * 0.46 + Vector3(0, 1.94, 0))
		hem.append(out * (1.30 + rag + 0.07 * sin(i * 1.7 + variant * PI)) + Vector3(0, 0.52 + 0.14 * float((i + variant) % 2), 0))
	for i in points:
		var lift := Vector3(0, 0.03, 0)
		_quad(body, top[i], top[i + 1], hem[i + 1], hem[i])
		_quad(rim, hem[i].lerp(top[i], 0.12) * 1.02 + lift, hem[i + 1].lerp(top[i + 1], 0.12) * 1.02 + lift, hem[i + 1] + lift, hem[i] + lift)
		if i % 4 == 2:
			# A bone patch, sewn on askew.
			var low := hem[i].lerp(top[i], 0.34) * 1.05
			var high := hem[i + 1].lerp(top[i + 1], 0.66) * 1.06
			_quad(patch, low, hem[i + 1].lerp(top[i + 1], 0.30) * 1.05, high, hem[i].lerp(top[i], 0.60) * 1.06)
		elif i % 4 == 0:
			_tri(patch, hem[i].lerp(top[i], 0.9) * 1.04, hem[i].lerp(top[i], 0.2) * 1.05 - (hem[i + 1] - hem[i]) * 0.1, hem[i].lerp(top[i], 0.2) * 1.05 + (hem[i + 1] - hem[i]) * 0.12)
	# The strap of the sack across his chest.
	_quad(rim, Vector3(-0.52, 1.98, 0.10), Vector3(-0.30, 2.02, 0.14), Vector3(0.66, 1.06, 0.98), Vector3(0.44, 0.98, 1.0))
	for part: Array in [[body, BLACK], [rim, BONE], [patch, BONE]]:
		_surface(mesh, part[0], part[1])
	mi.mesh = mesh
	return mi


## On his back, tied with a rope, and not everything in it is dead.
func _sack() -> void:
	var on := Node3D.new()
	on.position = Vector3(-0.50, 1.72, -0.86)
	add_child(on)
	var lumps := [[Vector3.ZERO, 0.86], [Vector3(0.34, -0.36, 0.06), 0.66], [Vector3(-0.36, -0.32, -0.08), 0.62], [Vector3(0.05, 0.62, 0.22), 0.40]]
	for lump: Array in lumps:
		for skin: Array in [[0.0, TRIM, false], [0.09, BLACK, true], [0.19, BONE, true]]:
			var ball := SphereMesh.new()
			ball.radius = lump[1] + skin[0]
			ball.height = ball.radius * 1.9
			ball.radial_segments = 9
			ball.rings = 5
			var mi := MeshInstance3D.new()
			mi.mesh = ball
			mi.position = lump[0]
			mi.material_override = _plain(skin[1])
			if skin[2]:
				mi.material_override = _plain(skin[1]).duplicate()
				(mi.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_FRONT
			on.add_child(mi)
	_mesh(on, _tube(0.36, 0.30, 0.16), BONE, Vector3(0.04, 0.84, 0.28), Vector3(0.3, 0, 0))
	for k in 5:
		# Creases in the cloth, and tails out of its mouth.
		var a := TAU * k / 5.0
		_mesh(on, _spike(0.20, 0.95), BLACK, Vector3(cos(a) * 0.52, 0.42, sin(a) * 0.52 + 0.06), Vector3(-0.9 * sin(a), 0, 0.9 * cos(a) + PI))
		_mesh(on, _spike(0.13, 0.95), BONE if k % 2 else BLACK, Vector3(0.04 + cos(a) * 0.22, 1.0, 0.30 + sin(a) * 0.22), Vector3(1.2 * sin(a) + 0.2, 0, -1.2 * cos(a)))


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
