extends "res://scripts/modes/endless/pool_figures.gd"
## Everything of the deep as drawn: the limbs, the black water with its eyes, the
## holes they break in the paving, the water they throw up, and the kneeling.

const Meshes := preload("res://scripts/modes/endless/deep_meshes.gd")
const Tentacles := preload("res://scripts/modes/endless/tentacles.gd")
const WATER := preload("res://shaders/ink/ink_deep_water.gdshader")
const EYE := preload("res://shaders/ink/ink_deep_eye.gdshader")
const POOLS := 28
const CROWD_RIM := preload("res://shaders/ink/ink_wet_crowd.gdshader")
const Crowd := preload("res://shaders/ink/ink_crowd.gdshader")
const LIFE := 32
const EYES := 14

## Immutable meshes cached across Runs; _sea, _eye and _rims stay per-Run.
static var _mesh_cache := {}

var limbs: Tentacles
var _water: MeshInstance3D
var _sea: ShaderMaterial
var _eye: ShaderMaterial
var _eye_foe: ShaderMaterial          # a Wrath's (eye(foe)), made when it first looks
var _gone: Array[Dictionary] = []
var _rims: Array[ShaderMaterial] = []


static func clear_cache() -> void:
	_mesh_cache.clear()


func setup(ink: Node, tentacles: Tentacles) -> void:
	limbs = tentacles
	add_child(limbs)
	limbs.build()
	if not _mesh_cache.has("hole"):
		_mesh_cache["hole"] = Meshes.hole(ink)
	add("hole", _mesh_cache["hole"] as ArrayMesh, 30)
	for k in 3:
		var key := "collar%d" % k
		if not _mesh_cache.has(key):
			_mesh_cache[key] = Meshes.collar(ink, k)
		add(key, _mesh_cache[key] as ArrayMesh, 40)
	for k in 4:
		var key := "cult%d" % k
		if not _mesh_cache.has(key):
			_mesh_cache[key] = Meshes.cultist(ink, k)
		add(key, _mesh_cache[key] as ArrayMesh, 30, true)
	_sea = ShaderMaterial.new()
	_sea.shader = WATER
	_water = MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(120, 90)
	_water.mesh = sheet
	_water.material_override = _sea
	_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_water.hide()
	add_child(_water)
	_eye = ShaderMaterial.new()
	_eye.shader = EYE
	var leaf := PlaneMesh.new()
	leaf.size = Vector2(2.0, 1.44)
	leaf.material = _eye
	add("eye", leaf, EYES, false, true)


var _was_active := false


func is_idle() -> bool:
	return _gone.is_empty() and not _water.visible and not _was_active


func start(lead: Vector3, clock: float) -> void:
	_was_active = true
	begin()
	limbs.begin(lead)
	var beat := floorf(clock * 12.0) / 12.0
	_sea.set_shader_parameter("beat", beat)
	_eye.set_shader_parameter("beat", beat)
	if _eye_foe:
		_eye_foe.set_shader_parameter("beat", beat)


func stop(delta: float) -> void:
	for i in range(_gone.size() - 1, -1, -1):
		var g := _gone[i]
		g.t += delta
		if g.t >= g.life:
			_gone.remove_at(i)
			continue
		var u: float = floorf(float(g.t) * 12.0) / 12.0 / float(g.life)
		var tall: float = float(g.tall) * sin(PI * clampf(0.22 + 0.78 * u, 0.0, 1.0))
		var wide: float = float(g.size) * (0.75 + 0.6 * u)
		place("collar%d" % (posmod(int(float(g.t) * 12.0) + int(g.k), 3)), Transform3D(Basis(Vector3.UP, float(g.k) * 1.7 + floorf(u * 4.0)) * Basis.from_scale(Vector3(wide, tall, wide)), g.at))
	finish()
	limbs.flush()
	if _gone.is_empty() and not _water.visible and (limbs._mm == null or limbs._mm.visible_instance_count == 0):
		_was_active = false


## Water thrown up once, and fallen back.
func splash(at: Vector3, size: float, tall: float, life := 0.5) -> void:
	if _gone.size() < 26:
		_gone.append({"at": Vector3(at.x, 0.1, at.z), "size": size, "tall": tall, "life": life, "t": 0.0, "k": randi() % 9})


## The water that always stands round a limb.
func ring(at: Vector3, size: float, clock: float, k: int) -> void:
	var drawing := floori(clock * 12.0 / 2.0) + k
	place("collar%d" % posmod(drawing, 3), Transform3D(Basis(Vector3.UP, k * 2.1 + 0.4 * posmod(drawing, 3)) * Basis.from_scale(Vector3(size, size * 0.62, size)), Vector3(at.x, 0.08, at.z)))


## `foe`: the Drowned God turned on the Colony (Wrath), none of our red in its eye
## (ink_deep_eye.gdshader `foe`).
func eye(at: Vector3, size: float, open: float, look: Vector2, seed_value: float, tilt := 0.0, foe := false) -> void:
	var key := "eye"
	if foe:
		key = "eye_foe"
		if not pools.has(key):
			_eye_foe = _eye.duplicate()
			_eye_foe.set_shader_parameter("foe", true)
			var leaf := PlaneMesh.new()
			leaf.size = Vector2(2.0, 1.44)
			leaf.material = _eye_foe
			add(key, leaf, 2, false, true)
	place(key, Transform3D(Basis(Vector3.UP, -tilt).scaled(Vector3(size, 1, size)), Vector3(at.x, 0.17, at.z)), Color(open, look.x, look.y, seed_value))


## Black on black is lost: whoever stands in the water has a bone rim, the Crowd and
## the Colony alike, and only there.
func wet(scene: Node) -> void:
	if not _rims.is_empty():
		return
	var rim: ShaderMaterial
	for mm: MultiMesh in scene.crowd.figures._live.values():
		var coat := mm.mesh.surface_get_material(0) as ShaderMaterial
		if coat and coat.shader == Crowd:
			rim = ShaderMaterial.new()
			rim.shader = CROWD_RIM
			for key: String in ["pose_points", "pose_normals", "pose_rows"]:
				rim.set_shader_parameter(key, coat.get_shader_parameter(key))
			coat.next_pass = rim
			_rims.append(rim)


func flood(lead: Vector3, dry: PackedVector3Array, pools_now: PackedVector4Array, eyes_now: PackedVector4Array, life_now: PackedVector4Array) -> void:
	_water.visible = pools_now.size() > 0
	if not _water.visible:
		return
	for m: ShaderMaterial in _rims + [_sea]:
		m.set_shader_parameter("dry", dry)
	_water.position = Vector3(snappedf(lead.x, 1.0), 0.12, snappedf(lead.z, 1.0))
	for row: Array in [["pool", pools_now, POOLS], ["eye", eyes_now, EYES], ["life", life_now, LIFE]]:
		var data: PackedVector4Array = row[1]
		_sea.set_shader_parameter(row[0] + "_count", mini(data.size(), row[2]))
		data.resize(row[2])
		if row[0] == "pool":
			for m in _rims:
				m.set_shader_parameter("pool_count", mini(pools_now.size(), row[2]))
				m.set_shader_parameter("pools", data)
		_sea.set_shader_parameter("life" if row[0] == "life" else row[0] + "s", data)
