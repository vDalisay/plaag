extends MeshInstance3D
## A cut board that says what a place or a person holds (site_cuts.gd), and on it
## the emblem the picker prints. Drawn after the page, so it reads over roofs.
## Blood climbs it as whatever it asks for is done.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const SHADER := preload("res://shaders/ink/rite_sign.gdshader")
const BOX := Rect2(-10, -10, 120, 136)
const PX := 2.0
const Cuts := preload("res://scripts/modes/endless/site_cuts.gd")
const FAMILY := {"Glutton": [["maw", 50, 50, 0.9]]}
const FRAME := 1.0 / 12.0

static var _cut := {}
static var _quad: QuadMesh
static var _pending := {}       # id -> {task: int, img: Array, signs: Array}

var fill := 0.0:
	set(v):
		v = clampf(v, 0.0, 1.0)
		if not is_equal_approx(v, fill) and (absf(v - fill) > 0.004 or v == 0.0 or v == 1.0):
			fill = v
			(material_override as ShaderMaterial).set_shader_parameter("fill", v)
var prize := false:
	set(value):
		if prize == value:
			return
		prize = value
		(material_override as ShaderMaterial).set_shader_parameter("prize", value)
var texture: Texture2D
var size := 2.5                 # metres wide at the usual height of the page
var _shake_until := 0


static func emblem_of(family: String) -> Array:
	var id := preload("res://scripts/modes/endless/sources.gd").mark(family)
	if Emblems.EMBLEMS.has(id):
		return Emblems.EMBLEMS[id]
	return Emblems.BY_ARCHETYPE.get(family, FAMILY.get(family, [["rat_face", 50, 50, 0.84]]))


## A carving inset in the cellar mouth. Two noses break the leaning sill.
## The ears, eyes and teeth each have to survive a head only fifteen pixels wide.
static func cellar() -> Texture2D:
	if not _cut.has("cellar"):
		var cut := '<path d="M3 52L4 34 14 16 32 6 59 3 81 9 95 25 99 49 90 61 74 64 42 61 19 65Z" fill="%s"/>' % Emblems.BONE
		cut += '<path d="M8 50L10 32 22 17 42 9 65 9 80 15 91 28 93 47 84 54 68 56 40 54 19 58Z" fill="%s"/>' % Emblems.INK
		# The older rat turns towards the steps, the smaller one noses past it.
		cut += '<path d="M12 47L16 32 20 24 28 27 33 33 40 31 44 21 51 24 54 32 52 38 59 46 63 50 58 54 53 53 51 59 46 58 44 53 35 50 28 51 23 54Z M57 48L59 37 63 31 68 32 72 38 78 35 82 29 86 31 86 39 83 43 86 52 83 57 77 57 72 51 66 50 61 53Z" fill="%s"/>' % Emblems.BONE
		cut += '<path d="M19 33L22 27 27 33 24 37Z M44 32L47 25 50 27 49 34Z M30 40L38 38 42 41 36 44Z M44 43L49 40 50 43 46 46Z M53 48L60 49 58 52 54 52Z M20 44L28 46 21 47Z M59 40L64 34 66 39Z M73 43L78 41 80 44 75 46Z M80 51L85 52 82 55Z M4 55L18 60 41 55 58 60 42 62 18 65Z" fill="%s"/>' % Emblems.INK
		cut += '<path d="M36 40L39 40 37 42Z M76 43L79 42 77 45Z" fill="%s"/>' % Emblems.RED_LIT
		_cut.cellar = Emblems.raster(Rect2(0, 0, 102, 68), cut, 2.0)
	return _cut.cellar


## The print of a board with an emblem on it, cut once.
static func print_of(shape: String, key: String, items: Array) -> Texture2D:
	var id := shape + "/" + key
	if _pending.has(id):
		_finish(id, true)
	if not _cut.has(id):
		_cut[id] = Emblems.raster(BOX, board(shape, items), PX)
	return _cut[id]


## Attaches a board print without blocking the main thread when it is not cached yet.
static func attach(sign_node: MeshInstance3D, shape: String, key: String, items: Array) -> void:
	var id := shape + "/" + key
	if _cut.has(id):
		sign_node.call("set_board", _cut[id])
		return
	if _pending.has(id):
		(_pending[id].signs as Array).append(sign_node)
		return
	var source := Emblems.svg(BOX, board(shape, items))
	var job := {"img": [null], "signs": [sign_node], "task": -1}
	job.task = WorkerThreadPool.add_task(func() -> void: job.img[0] = Emblems.image(source, PX))
	_pending[id] = job


## Uploads any finished worker-thread prints (or waits for all when `wait` is true).
static func flush(wait := false) -> void:
	if _pending.is_empty():
		return
	for id: String in _pending.keys():
		_finish(id, wait)


static func _finish(id: String, wait: bool) -> bool:
	var job: Dictionary = _pending[id]
	var task: int = job.task
	if not wait and not Run.task_done(task):
		return false
	WorkerThreadPool.wait_for_task_completion(task)
	_pending.erase(id)
	var tex: Texture2D = _cut.get(id)
	if tex == null:
		tex = ImageTexture.create_from_image(job.img[0] as Image)
		_cut[id] = tex
	for node: Variant in job.signs:
		# A sign can be freed while its print is cut; check before casting.
		if is_instance_valid(node):
			(node as MeshInstance3D).call("set_board", tex)
	return true


## A whole bone edge first, then the block and what is cut into it.
static func board(shape: String, items: Array) -> String:
	var cut: Array = Cuts.BOARDS[shape]
	var edge := ""
	var body := ""
	for layer: Array in cut[0]:
		var ink: String = {"k": Emblems.INK, "b": Emblems.BONE, "r": Emblems.RED_LIT}[layer[0]]
		if layer[0] != "b":
			edge += '<path d="%s" fill="%s" stroke="%s" stroke-width="%d" stroke-linejoin="bevel"/>' % [layer[1], Emblems.BONE, Emblems.BONE, 8 if layer[0] == "k" else 4]
		body += '<path d="%s" fill="%s"/>' % [layer[1], ink]
	# A Trophy and a prize are scraped hide and paper: black on bone.
	if shape == "trophy":
		body += Emblems.figure(items, cut[1], cut[2], Emblems.INK, Emblems.BONE, Emblems.RED)
	else:
		body += Emblems.figure(items, cut[1], cut[2], Emblems.BONE, Emblems.INK, Emblems.RED_LIT)
	return '<g transform="translate(50 58) scale(0.86) translate(-50 -52)">%s%s</g>' % [edge, body]

func _init(print_: Texture2D = null) -> void:
	if _quad == null:
		_quad = QuadMesh.new()
	texture = print_
	mesh = _quad
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.render_priority = Layers.SIGN
	m.set_shader_parameter("board", print_)
	m.set_shader_parameter("red", Color(Emblems.RED))
	material_override = m
	ignore_occlusion_culling = true


func set_board(print_: Texture2D) -> void:
	texture = print_
	(material_override as ShaderMaterial).set_shader_parameter("board", print_)


func rattle() -> void:
	_shake_until = Run.now_ms() + 500


## Stands at `at`, facing the page. `zoom` keeps it readable when the page widens.
func stand(at: Vector3, camera: Camera3D, zoom := 1.0, swing := 0.0) -> void:
	var t := floorf(Run.now_ms() * 0.012)
	if Run.now_ms() < _shake_until:
		swing += (0.16 if int(t) % 2 else -0.16) * (0.0 if UiKit.reduce_motion() else 1.0)
	var wide := size * zoom
	global_transform = Transform3D(camera.global_basis.orthonormalized() * Basis(Vector3.BACK, swing) * Basis.from_scale(Vector3(wide, wide * BOX.size.y / BOX.size.x, 1.0)), at)
