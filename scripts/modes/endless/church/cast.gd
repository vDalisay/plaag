extends "res://scripts/modes/endless/cut_figures.gd"
## The Church's players: black blocks with the light cut out, inked by the page
## like everyone else in the street. The enemy's ink is cut in its key colour and
## the page prints it in the player's pigment.

const Pigment := preload("res://scripts/style/enemy_ink.gd")
const EXT_BODY := preload("res://shaders/ink/ink_exterminator.gdshader")
const EXT_RIM := preload("res://shaders/ink/ink_exterminator_rim.gdshader")
const PRINT := preload("res://shaders/ink/ink_exterminator_print.gdshader")
const PRINT_EDGE := preload("res://shaders/ink/ink_exterminator_print_rim.gdshader")
const K_INK := INK
const K_DARK := Color("2b241e")
const K_GREY := Color("6b6157")
const K_LINEN := Color("ebdcb6")
const K_BONE := BONE
const K_FOE := Pigment.KEY
# The palest thing on the page is bone, also where holy light is meant.
const K_WHITE := BONE
const K_LIT := Pigment.KEY
## A pose nobody has cut yet is played with one that is.
const STAND_IN := {"inq_ward": "inq_pray0", "inq_exhausted": "inq_stagger1", "inq_": "inq_stand", "angel_ward": "angel_hover0", "angel_exhausted": "angel_kneel0",
	"angel_": "angel_hover0", "shrine_exhausted": "shrine1", "shrine": "shrine0", "bell": "bell", "ring": "ring2", "ward": "kneel", "tired": "kneel"}

var _cuts := {}
var _missing := {}
var _far := 1.0
var _pigment := ""


## Struck, the Church prints as the hunters do: the drawing the other way round.
func _init() -> void:
	struck_print = 2.0


## The enemy ink where it must shine: cut on black, or in the light itself.
static func bright() -> Color:
	var m := Pigment.mark()
	return Color.from_hsv(m.h, clampf(m.s * 0.95, 0.0, 1.0), clampf(m.v * 1.75, 0.0, 0.86))


## `rim_key`: 0 an ink line round it, 1 a bone one. `printed`: printed once more over
## the finished page from far off, as the foundry's hunters are (foundry.gd), so that
## his bone is bone there and not a lit grey the page hatches to black.
func cut(rim_key: int, width: float, lift := 1.2, _layer := 0, flat_tones := false, printed := false) -> ShaderMaterial:
	var key := [rim_key, width, lift, flat_tones, printed]
	if not _cuts.has(key):
		var body := ink(Color.WHITE, BONE if rim_key == 1 else INK, width)
		body.shader = EXT_BODY
		if body.next_pass:
			var edge := body.next_pass as ShaderMaterial
			edge.shader = EXT_RIM
			edge.set_shader_parameter("rim_pixels", 0.0)
		for m: ShaderMaterial in ([body, body.next_pass] if body.next_pass else [body]):
			m.set_shader_parameter("lift", lift)
			m.set_shader_parameter("flat_tones", flat_tones)
		if printed:
			_print(body)
		_cuts[key] = body
		_far = 1.0
	return _cuts[key]


## Every ink of it printed again over the page, and its line (foundry.gd's `_print`).
func _print(m: ShaderMaterial) -> void:
	var edge := m.next_pass as ShaderMaterial
	var last := edge if edge else m
	for from: ShaderMaterial in ([m, edge] if edge else [m]):
		var again := from.duplicate() as ShaderMaterial
		again.next_pass = null
		again.shader = PRINT_EDGE if from == edge else PRINT
		again.render_priority = 5
		again.set_shader_parameter("pigment", Pigment.printed())
		last.next_pass = again
		last = again


func open(_lead: Vector3) -> void:
	zoom(get_viewport().get_camera_3d())
	begin()


## The line round a figure is as thick on the page from far off as from near (the
## page inks two pixels of every edge, so it must be fat to be left over); the black
## one round bone goes, for the page draws its own.
func zoom(cam: Camera3D) -> void:
	if cam == null:
		return
	if _pigment != Pigment.current:
		_pigment = Pigment.current
		for key: Array in _cuts:
			if key[4]:
				var m: ShaderMaterial = (_cuts[key] as ShaderMaterial).next_pass
				while m:
					m.set_shader_parameter("pigment", Pigment.printed())
					m = m.next_pass as ShaderMaterial
	var far := clampf(cam.size / 16.0, 1.0, 4.4)
	if absf(far - _far) < 0.05:
		return
	_far = far
	for key: Array in _cuts:
		var edge: ShaderMaterial = (_cuts[key] as ShaderMaterial).next_pass
		if edge:
			var width := float(key[1]) * (far if key[0] == 1 else 1.0 / far)
			# A printed bone line is bone over the page's own ink, so it need not be
			# fat to be left over: a third as much broader, or it prints as a sticker.
			if key[4] and key[0] == 1:
				width = float(key[1]) * lerpf(1.0, far, 0.35)
			edge.set_shader_parameter("rim_width", width)
			# Its print's line, two passes on (`_print`).
			if key[4] and edge.next_pass and edge.next_pass.next_pass:
				(edge.next_pass.next_pass as ShaderMaterial).set_shader_parameter("rim_width", width)


## For a cast that is only drawn twelve times a second (the Archangel).
func lead_at(_p: Vector3) -> void:
	pass


func start() -> void:
	begin()


## One drawing cut the other way round: bone all over.
func set_blank(on: bool) -> void:
	for body: ShaderMaterial in _cuts.values():
		body.set_shader_parameter("vertex_tones", not on)
		body.set_shader_parameter("tint", BONE if on else Color.WHITE)


## The same block printed in paper inside an ink line `heavier` times as broad: the
## Archangel's shades of the Church's dead, which must hold on its lit street. The
## line round the cuts stays as it is (none), so the paper is whole inside it.
func ghost(key: String, heavier := 2.4) -> String:
	var named := key + "/ghost"
	if _pools.has(named):
		return named
	if not _pools.has(key):
		key = known(key)
		if not _pools.has(key):
			return key
	var from: Mesh = (_pools[key] as MultiMesh).mesh
	var mesh := ArrayMesh.new()
	for i in from.get_surface_count():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, from.surface_get_arrays(i))
		var m: Material = from.surface_get_material(i)
		for k: Array in _cuts:
			if _cuts[k] == m and float(k[1]) > 0.0:
				m = cut(k[0], float(k[1]) * heavier, k[2], 0, k[3], k[4])
				break
		mesh.surface_set_material(i, m)
	pool(named, mesh, int(_slots[key]), false)
	_instances[named].set_instance_shader_parameter(&"flash", 1.0)
	return named


func place(key: String, xf: Transform3D, flash := false) -> void:
	super.place(key if _counts.has(key) else known(key), xf, flash)


func known(key: String) -> String:
	if not _missing.has(key):
		_missing[key] = ""
		for start_of: String in STAND_IN:
			if key.begins_with(start_of) and _counts.has(STAND_IN[start_of]):
				_missing[key] = STAND_IN[start_of]
				break
		if _missing[key] == "" and not _counts.is_empty():
			_missing[key] = "kneel" if _counts.has("kneel") else _counts.keys()[0]
	return _missing[key]
