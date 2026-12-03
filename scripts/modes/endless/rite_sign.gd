extends MeshInstance3D
## A cut board that says what a place or a person holds: a gable for a Landmark, a
## crown for a Rat Altar, flames for a Plague Bonfire, a hide for a Trophy, and on
## it the emblem the picker prints. Drawn after the page, so it reads over roofs.
## Blood climbs it as whatever it asks for is done.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const SHADER := preload("res://shaders/ink/rite_sign.gdshader")
const BOX := Rect2(-10, -10, 120, 136)
const PX := 2.0
## shape -> [board, where the emblem sits, its scale]
const BOARDS := {
	"landmark": ["M4 43 L27 20 49 1 74 22 97 41 94 60 97 84 95 114 60 111 33 115 5 112 7 86 3 62Z", Vector2(50, 69), 0.90],
	"altar": ["M5 112 L9 82 3 30 25 52 34 8 50 44 67 6 76 51 97 27 92 80 96 113 62 110 40 114Z", Vector2(50, 78), 0.78],
	"bonfire": ["M16 114 Q-4 92 10 62 L17 74 Q20 44 40 26 L41 44 Q56 28 55 -1 Q80 20 79 52 L88 39 Q104 72 88 112 L60 110 40 115Z", Vector2(50, 78), 0.74],
	"trophy": ["M6 10 L22 2 33 9 50 4 68 9 81 1 95 11 91 34 98 58 88 82 75 77 68 101 58 88 49 116 41 90 30 100 25 78 12 84 3 57 10 34Z", Vector2(50, 48), 0.84],
}
## Carving at the border, clear of the emblem even on the smallest edge print.
const CUTS := {
	"landmark": "M9 43L49 7 61 19 50 14Z M67 22L89 40 77 35Z M9 86L13 103 10 108Z M66 107L89 103 87 108Z",
	"altar": "M10 40L23 55 18 58Z M35 18L41 40 36 36Z M67 17L72 43 66 40Z M18 103L36 107 20 109Z M73 104L87 99 84 106Z",
	"bonfire": "M14 82Q12 69 16 67L20 84Z M49 42Q59 28 59 17Q66 32 49 42Z M82 64L89 50 86 69Z M23 102L38 110 26 109Z",
	"trophy": "M11 12L19 7 23 12 16 17Z M78 11L86 6 90 12 84 16Z M12 56L17 63 13 71Z M65 82L58 100 59 85Z",
}
const FAMILY := {"Glutton": [["maw", 50, 50, 0.9]]}
const FRAME := 1.0 / 12.0

static var _cut := {}

var fill := 0.0:
	set(v):
		v = clampf(v, 0.0, 1.0)
		if not is_equal_approx(v, fill) and (absf(v - fill) > 0.004 or v == 0.0 or v == 1.0):
			fill = v
			(material_override as ShaderMaterial).set_shader_parameter("fill", v)
var texture: Texture2D
var size := 2.5                 # metres wide at the usual height of the page
var _shake := 0.0


static func emblem_of(family: String) -> Array:
	return Emblems.BY_ARCHETYPE.get(family, FAMILY.get(family, [["rat_face", 50, 50, 0.84]]))


## The print of a board with an emblem on it, cut once.
static func print_of(shape: String, key: String, items: Array) -> Texture2D:
	var id := shape + "/" + key
	if not _cut.has(id):
		var board: Array = BOARDS[shape]
		var body := '<path d="%s" fill="%s" stroke="%s" stroke-width="8" stroke-linejoin="bevel"/><path d="%s" fill="%s"/>' % [board[0], Emblems.BONE, Emblems.BONE, board[0], Emblems.INK]
		body += '<path d="%s" fill="%s"/>' % [CUTS[shape], Emblems.BONE]
		if shape == "trophy":
			# Scraped hide inside a dark hairy border. Its light face survives a
			# procession of black hats and matches the dropped and edge prints.
			body += '<path d="M12 19L27 12 41 16 53 12 67 15 83 11 89 21 86 41 91 56 84 70 72 66 66 84 56 75 49 97 41 77 32 84 28 68 17 74 10 54 15 37Z" fill="%s"/>' % Emblems.BONE
			body += Emblems.figure(items, board[1], board[2] * 0.89, Emblems.INK, Emblems.BONE, Emblems.RED)
		else:
			body += Emblems.figure(items, board[1], board[2], Emblems.BONE, Emblems.INK, Emblems.RED_LIT)
		_cut[id] = Emblems.raster(BOX, body, PX)
	return _cut[id]


## Three cuts of one fire. The long tongue splits and curls back as the
## short one gutters. Open paper between the tongues lets the town show through.
const FIRE := [
	"M6 110Q-2 92 8 73L15 85Q19 67 11 50Q28 56 33 72Q34 54 46 39Q57 24 48 7Q76 18 67 44Q63 56 68 64Q80 48 80 32Q97 48 86 76L94 65Q101 88 88 106L70 111 47 108 28 115Z",
	"M7 108Q-1 88 13 61Q11 75 20 80Q28 68 19 48Q40 56 37 74Q44 60 41 45Q39 29 62 3Q56 24 68 34Q77 46 67 62Q85 57 87 38Q96 51 86 74Q83 82 90 84L96 72Q101 99 84 108L66 114 43 109 26 114Z",
	"M5 109Q0 94 9 75L18 88Q15 70 23 62Q30 49 23 35Q44 49 34 68L38 75Q52 64 48 48Q43 30 55 18L69 5Q64 21 70 31Q81 47 69 63Q81 64 86 44Q99 58 86 82L95 73Q101 93 86 109L62 113 40 109 27 115Z",
]

static func fire(drawing: int) -> Texture2D:
	var id := "fire/%d" % drawing
	if not _cut.has(id):
		var path: String = FIRE[drawing]
		var body := '<path d="%s" fill="%s" stroke="%s" stroke-width="4" stroke-linejoin="bevel"/>' % [path, Emblems.INK, Emblems.BONE]
		body += '<path transform="translate(6 16) scale(.88 .84)" d="%s" fill="%s"/>' % [path, Emblems.RED_LIT]
		body += '<path d="M22 104Q18 95 25 86L27 98Q38 91 33 77Q47 82 44 97Q51 88 50 74Q49 64 61 53Q57 66 64 73Q70 83 61 95Q74 91 78 76Q84 89 73 102L61 108 50 102 37 108Z" fill="%s"/>' % Emblems.BONE
		body += '<path d="M13 109Q25 99 36 105L52 94 47 108 62 104 67 98 68 107 85 102 77 113 61 117 45 113 27 118Z" fill="%s"/>' % Emblems.INK
		_cut[id] = Emblems.raster(BOX, body, PX)
	return _cut[id]


func _init(print_: Texture2D = null) -> void:
	texture = print_
	mesh = QuadMesh.new()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.render_priority = Layers.SIGN
	m.set_shader_parameter("board", print_)
	m.set_shader_parameter("red", Color(Emblems.RED))
	material_override = m
	ignore_occlusion_culling = true


func rattle() -> void:
	_shake = 0.5


## Stands at `at`, facing the page. `zoom` keeps it readable when the page widens.
func stand(at: Vector3, camera: Camera3D, zoom := 1.0, swing := 0.0) -> void:
	var t := floorf(Time.get_ticks_msec() * 0.012)
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - get_process_delta_time())
		swing += (0.16 if int(t) % 2 else -0.16) * (0.0 if UiKit.reduce_motion() else 1.0)
	var wide := size * zoom
	global_transform = Transform3D(camera.global_basis.orthonormalized() * Basis(Vector3.BACK, swing) * Basis.from_scale(Vector3(wide, wide * BOX.size.y / BOX.size.x, 1.0)), at)