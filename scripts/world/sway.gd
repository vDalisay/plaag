extends Node3D

const WorldMesh := preload("res://scripts/world/world_mesh.gd")
const Props := preload("res://scripts/town_props.gd")

## Pale linen, cream and grey wool.
const CLOTHS: Array[Color] = [Color(0.93, 0.90, 0.82), Color(0.84, 0.80, 0.72), Color(0.74, 0.71, 0.65),
	Color(0.95, 0.93, 0.88)]
const ROPE_SEGMENTS := 4
## The line folds away while the Lead Rat is closer than this (ground plan).
const CLEAR_RADIUS := 3.2


var _rng := RandomNumberGenerator.new()
var _lead: Node3D
# Each line owns a contiguous range of sheets in the MultiMesh.
var _lines: Array[Dictionary] = []
var _ropes: MultiMesh
var _cloth: MultiMesh
# Per cloth piece, attachment along the rope and rest dimensions.
var _c_t := PackedFloat32Array()
var _c_size := PackedVector2Array()
var _min_x := INF
var _max_x := -INF
var _min_z := INF
var _max_z := -INF
var _settled := false
static var _cloth_mat: ShaderMaterial
static var _cloth_sheet: QuadMesh


## `lines`: Array of [a: Vector3, b: Vector3] world end points (rope height
## included). `signs`: Array of [root: Node3D, pivot: Vector3 (root frame)].
func setup(kit: Props, lines: Array, signs: Array, seed_value: int) -> void:
	_rng.seed = seed_value
	if not lines.is_empty():
		_build_laundry(kit, lines)
	if not signs.is_empty():
		_build_signs(kit, signs)


func _build_laundry(kit: Props, lines: Array) -> void:
	var cloth_colors: Array[Color] = []
	for l: Array in lines:
		var a: Vector3 = l[0]
		var b: Vector3 = l[1]
		_min_x = minf(_min_x, minf(a.x, b.x) - CLEAR_RADIUS)
		_max_x = maxf(_max_x, maxf(a.x, b.x) + CLEAR_RADIUS)
		_min_z = minf(_min_z, minf(a.z, b.z) - CLEAR_RADIUS)
		_max_z = maxf(_max_z, maxf(a.z, b.z) + CLEAR_RADIUS)
		var n := clampi(int(a.distance_to(b) / 0.75), 2, 5)
		var line := {"dirty": true, "a": a, "b": b, "fold": 1.0, "first_cloth": _c_size.size(), "cloths": n}
		var used := 0.1
		for k in n:
			var w := _rng.randf_range(0.32, 0.55)
			var t := clampf(used + w * 0.5 / maxf(a.distance_to(b), 0.1) + _rng.randf_range(0.0, 0.08), 0.1, 0.9)
			used = t + w * 0.5 / maxf(a.distance_to(b), 0.1) + 0.04
			if used > 0.95:
				break
			_c_t.append(t)
			_c_size.append(Vector2(w, _rng.randf_range(0.38, 0.72)))
			_rng.randf() # Preserve seeded linen sizes and colours.
			cloth_colors.append(CLOTHS[_rng.randi() % CLOTHS.size()])
		line["cloths"] = _c_size.size() - int(line["first_cloth"])
		_lines.append(line)
	_ropes = WorldMesh.multimesh(self, kit.box(Vector3(1.0, 0.035, 0.035)), _lines.size() * ROPE_SEGMENTS,
		kit.mat(Props.TIMBER), false, "LaundryRopes").multimesh
	if _cloth_mat == null:
		var cm := StandardMaterial3D.new()
		cm.vertex_color_use_as_albedo = true
		cm.vertex_color_is_srgb = true
		cm.roughness = 1.0
		cm.cull_mode = BaseMaterial3D.CULL_DISABLED
		_cloth_mat = Ink.wind_material(cm, 0, true)
	if _cloth_sheet == null:
		var sheet := QuadMesh.new()
		sheet.size = Vector2.ONE
		sheet.subdivide_width = 8
		sheet.subdivide_depth = 8
		_cloth_sheet = sheet
	_cloth = WorldMesh.multimesh(self, _cloth_sheet, _c_size.size(), _cloth_mat, true, "Laundry").multimesh
	for i in _c_size.size():
		_cloth.set_instance_color(i, cloth_colors[i])


## The sagging rope's point at t (0..1).
func _rope_point(line: Dictionary, t: float) -> Vector3:
	var a: Vector3 = line["a"]
	var b: Vector3 = line["b"]
	return a.lerp(b, t) - Vector3(0, sin(PI * t) * 0.28 * float(line["fold"]), 0)


func _build_signs(kit: Props, signs: Array) -> void:
	var board := Props.WOOD
	var ink := Props.INK
	var mesh := WorldMesh.bake([
		[kit.box(Vector3(0.035, 0.16, 0.035)), Transform3D(Basis(), Vector3(-0.34, -0.08, 0)), ink],
		[kit.box(Vector3(0.035, 0.16, 0.035)), Transform3D(Basis(), Vector3(0.34, -0.08, 0)), ink],
		[kit.box(Vector3(0.95, 0.62, 0.07)), Transform3D(Basis(), Vector3(0, -0.47, 0)), board],
		[kit.box(Vector3(1.0, 0.07, 0.09)), Transform3D(Basis(), Vector3(0, -0.17, 0)), Props.TIMBER],
		[kit.box(Vector3(1.0, 0.07, 0.09)), Transform3D(Basis(), Vector3(0, -0.77, 0)), Props.TIMBER],
		[kit.cyl(0.16, 0.16, 0.09, 12), Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.47, 0)), ink],
	])
	var mat := Ink.wind_material(WorldMesh.vc_material(), 2, true)
	for sign_info: Array in signs:
		var board_node := MeshInstance3D.new()
		board_node.mesh = mesh
		board_node.material_override = mat
		board_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sign_info[0].add_child(board_node)
		board_node.position = sign_info[1]


func _process(delta: float) -> void:
	if _cloth:
		_update_laundry(delta)


func _update_laundry(delta: float) -> void:
	if _lead == null or not is_instance_valid(_lead):
		_lead = get_tree().get_first_node_in_group("lead_rat") as Node3D
	var lp := _lead.global_position if _lead else Vector3.INF
	if _settled and (not lp.is_finite() or lp.x < _min_x or lp.x > _max_x or lp.z < _min_z or lp.z > _max_z):
		return
	var all_open := true
	for li in _lines.size():
		var line := _lines[li]
		var a: Vector3 = line["a"]
		var b: Vector3 = line["b"]
		var near := lp.is_finite() and _dist_to_segment_2d(lp, a, b) < CLEAR_RADIUS
		var fold := move_toward(float(line["fold"]), 0.0 if near else 1.0, delta * 4.0)
		if fold < 1.0:
			all_open = false
		if fold == float(line["fold"]) and not line["dirty"]:
			continue
		line["dirty"] = false
		line["fold"] = fold
		for k in ROPE_SEGMENTS:
			var p0 := _rope_point(line, float(k) / ROPE_SEGMENTS)
			var p1 := _rope_point(line, float(k + 1) / ROPE_SEGMENTS)
			var d := p1 - p0
			var xf := Transform3D(Basis(), (p0 + p1) * 0.5)
			if fold > 0.01:
				var up := Vector3.UP if absf(d.normalized().y) < 0.95 else Vector3.RIGHT
				xf.basis = Basis.looking_at(d, up) * Basis(Vector3.UP, PI * 0.5)
				xf.basis = xf.basis * Basis.from_scale(Vector3(d.length() + 0.02, fold, fold))
			else:
				xf.basis = Basis.from_scale(Vector3.ZERO)
			_ropes.set_instance_transform(li * ROPE_SEGMENTS + k, xf)
		var along := Vector3(b.x-a.x, 0, b.z-a.z).normalized()
		var base := Basis(along, Vector3.UP, along.cross(Vector3.UP))
		var first := int(line["first_cloth"])
		for i in range(first, first + int(line["cloths"])):
			var size := _c_size[i]
			var p := _rope_point(line, _c_t[i]) - Vector3.UP * size.y * fold * 0.5
			var scale_factor := Vector3(size.x, size.y * maxf(fold,.0001), 1)
			if fold <= .01:
				p.y = -50
			_cloth.set_instance_transform(i, Transform3D(base * Basis.from_scale(scale_factor), p))
	_settled = all_open


static func _dist_to_segment_2d(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ap := Vector2(p.x - a.x, p.z - a.z)
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var t := clampf(ap.dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return (ap - ab * t).length()
