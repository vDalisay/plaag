extends Node3D
## The Living Tide as drawn: the Colony's own rats, every one of them, laid like
## shingles over a wave that is cut anew twelve times a second. The street's rats
## are put away while it stands; each is drawn from where it really is.

const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const RAT := preload("res://shaders/ink/ink_tide_rat.gdshader")
const BODY := preload("res://shaders/ink/ink_tide_body.gdshader")
const SLOTS := 2048             # rats on the wave
const POSES := 4
const CRESTS := 3
const CUT := 24                 # points of the outline
const ACROSS := 56
const ROOF := 96                # metres of street, a point each
const CLAWS := 96
const HEADS := 20

var figures: Node
var _mms: Array[MultiMesh] = []
var _nodes: Array[MultiMeshInstance3D] = []
var _meshes: Array[ArrayMesh] = []
var _inks: Array[ShaderMaterial] = []
var _body: MultiMeshInstance3D
var _ground := PackedByteArray()
var _ground_tex: ImageTexture
var _prof := PackedFloat32Array()
var _prof_tex: ImageTexture
var _roof := PackedFloat32Array()
var _roof_tex: ImageTexture
var _crests := [Vector4(), Vector4(), Vector4()]
var _drawing := -1
var roof_at := Vector2.ZERO
var count := 0


func setup(owner_figures: Node) -> void:
	figures = owner_figures
	_ground.resize(64 * SLOTS / 64 * 12)
	_ground_tex = ImageTexture.create_from_image(Image.create_from_data(64, SLOTS / 64, false, Image.FORMAT_RGBF, _ground))
	_prof.resize(CUT * CRESTS * 4)
	_prof_tex = ImageTexture.create_from_image(Image.create_from_data(CUT, CRESTS, false, Image.FORMAT_RGBAF, _prof.to_byte_array()))
	_roof.resize(ROOF * ROOF)
	_roof_tex = ImageTexture.create_from_image(Image.create_from_data(ROOF, ROOF, false, Image.FORMAT_RF, _roof.to_byte_array()))
	var fur := _ink(RAT)
	fur.set_shader_parameter("tint", Rats.BONE)
	fur.set_shader_parameter("edge", 0.40)
	var plain := _ink(RAT)
	for pose in POSES:
		var mesh: ArrayMesh = Rats.little(figures, Rats.RUN[pose], 1.0 if pose % 2 else -1.0)
		mesh.surface_set_material(0, fur)
		mesh.surface_set_material(1, plain)
		_meshes.append(mesh)
	for pose in POSES:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = _meshes[pose]
		mm.instance_count = SLOTS / POSES
		mm.visible_instance_count = 0
		for n in SLOTS / POSES:
			var i := n * POSES + pose
			mm.set_instance_transform(n, Transform3D.IDENTITY)
			# Any first n of them lie evenly over the whole wave.
			mm.set_instance_custom_data(n, Color(fmod(0.5 + i * 0.8191725134, 1.0), fmod(0.5 + i * 0.6710436067, 1.0), fmod(0.5 + i * 0.5497004779, 1.0), i))
		_mms.append(mm)
		_nodes.append(_place(mm))
	var body := MultiMesh.new()
	body.transform_format = MultiMesh.TRANSFORM_3D
	body.use_custom_data = true
	body.mesh = _sheet()
	body.instance_count = CRESTS
	for k in CRESTS:
		body.set_instance_transform(k, Transform3D.IDENTITY)
		body.set_instance_custom_data(k, Color(k, 0, 0, 0))
	_body = _place(body)
	_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	figures.add_pool("claw", _claw(), CLAWS)
	for k in 3:
		figures.add_pool("crest%d" % k, Rats.rat(figures, Rats.LUNGE[[0, 1, 1][k]], Rats.COATS[0], true, true, 0.085, 3.0), HEADS)
	hide()


func _ink(shader: Shader) -> ShaderMaterial:
	var ink := ShaderMaterial.new()
	ink.shader = shader
	ink.set_shader_parameter("ground", _ground_tex)
	ink.set_shader_parameter("prof", _prof_tex)
	ink.set_shader_parameter("roofs", _roof_tex)
	ink.set_shader_parameter("tint", Rats.INK)
	ink.set_shader_parameter("roof_span", float(ROOF))
	_inks.append(ink)
	return ink


func _place(mm: MultiMesh) -> MultiMeshInstance3D:
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 80, 2e5))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


func _sheet() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y in CUT:
		for x in ACROSS + 1:
			st.set_uv(Vector2(x / float(ACROSS), y / float(CUT - 1)))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(x, 0, y))
	for y in CUT - 1:
		for x in ACROSS:
			var a := y * (ACROSS + 1) + x
			for k: int in [a, a + 1, a + ACROSS + 1, a + 1, a + ACROSS + 2, a + ACROSS + 1]:
				st.add_index(k)
	st.set_material(_ink(BODY))
	return st.commit()


## The foam of it: a tail flung over the lip and hooked, pale as spray.
func _claw() -> ArrayMesh:
	var tail := Shrouds.Block.new()
	var path: Array[Vector3] = []
	var widths: Array[float] = []
	for k in 9:
		var t := k / 8.0
		var turn := t * t * 3.6
		var last: Vector3 = path[-1] if k else Vector3.ZERO
		path.append(last + (Vector3(0, -sin(turn), -cos(turn)) * 0.19 if k else Vector3.ZERO))
		widths.append(lerpf(0.13, 0.02, pow(t, 1.3)))
	tail.tube(path, widths, Rats.BONE, 6)
	var mesh := ArrayMesh.new()
	var ink: ShaderMaterial = figures.ink(Color.WHITE, Rats.INK, 0.06)
	ink.set_shader_parameter("flat_tones", true)
	tail.commit(mesh, ink)
	return mesh


## The outline of crest `k`: forward, up and the way it runs, from the foot of its
## back over the top to the lip.
func outline(k: int, points: PackedVector2Array) -> void:
	for i in CUT:
		var along := (points[mini(i + 1, CUT - 1)] - points[maxi(i - 1, 0)]).normalized()
		var at := (k * CUT + i) * 4
		_prof[at] = points[i].x
		_prof[at + 1] = points[i].y
		_prof[at + 2] = along.x
		_prof[at + 3] = along.y


func crest(k: int, ahead: float, width: float, gathered: float, height: float) -> void:
	_crests[k] = Vector4(ahead, width, gathered, height)


## The street as the wave finds it: `put` sets what stands in it, metre by metre.
func street(at: Vector3, boxes: Array) -> void:
	roof_at = Vector2(floorf(at.x), floorf(at.z))
	_roof.fill(0.0)
	var half := ROOF * 0.5
	for b: Array in boxes:
		var into: Transform3D = b[0]
		var size: Vector2 = b[1] * 0.5
		var middle := into.affine_inverse().origin
		var far := ceilf(size.length()) + 1.0
		for z in range(floori(middle.z - far), ceili(middle.z + far) + 1):
			for x in range(floori(middle.x - far), ceili(middle.x + far) + 1):
				var gx := int(x - roof_at.x + half)
				var gz := int(z - roof_at.y + half)
				if gx < 0 or gz < 0 or gx >= ROOF or gz >= ROOF:
					continue
				var p := into * Vector3(x + 0.5, 0, z + 0.5)
				# The slope of it: two metres up over the edge.
				var out := maxf(absf(p.x) - size.x, absf(p.z) - size.y)
				if out < 1.2:
					var n := gz * ROOF + gx
					_roof[n] = maxf(_roof[n], float(b[2]) * smoothstep(1.2, -0.8, out))
	_roof_tex.update(Image.create_from_data(ROOF, ROOF, false, Image.FORMAT_RF, _roof.to_byte_array()))


func roof(at: Vector3) -> float:
	var x := int(floorf(at.x) - roof_at.x + ROOF * 0.5)
	var z := int(floorf(at.z) - roof_at.y + ROOF * 0.5)
	return _roof[z * ROOF + x] if x >= 0 and z >= 0 and x < ROOF and z < ROOF else 0.0


## Where every rat is now.
func rats(adults: PackedVector3Array, pups: PackedVector3Array) -> void:
	count = mini(SLOTS, adults.size() + pups.size())
	var bytes := adults.to_byte_array()
	bytes.append_array(pups.to_byte_array())
	bytes.resize(SLOTS * 12)
	_ground_tex.update(Image.create_from_data(64, SLOTS / 64, false, Image.FORMAT_RGBF, bytes))
	for pose in POSES:
		_mms[pose].visible_instance_count = (count + POSES - 1 - pose) / POSES
	for ink in _inks:
		ink.set_shader_parameter("adults", float(adults.size()))


## Once for each drawing.
func draw(at: Vector3, heading: Vector3, lead: Vector3, clock: float, flow: float, share: Vector2, way: float, rat_size: float) -> void:
	_prof_tex.update(Image.create_from_data(CUT, CRESTS, false, Image.FORMAT_RGBAF, _prof.to_byte_array()))
	_drawing = floori(clock * 12.0)
	for ink in _inks:
		ink.set_shader_parameter("crest", _crests)
		ink.set_shader_parameter("share", share)
		ink.set_shader_parameter("origin", at)
		ink.set_shader_parameter("heading", Vector2(heading.x, heading.z))
		ink.set_shader_parameter("roof_at", roof_at)
		ink.set_shader_parameter("beat", clock)
		ink.set_shader_parameter("flow", flow)
		ink.set_shader_parameter("way", way)
		ink.set_shader_parameter("lead_at", lead)
		ink.set_shader_parameter("rat_size", rat_size)
	for pose in POSES:
		_mms[pose].mesh = _meshes[(pose + _drawing) % POSES]