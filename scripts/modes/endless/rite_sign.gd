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
var _shake_until := 0


static func emblem_of(family: String) -> Array:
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
		# A bound figure cuts across the bright belly. The fire gutters
		# behind the bowed head and the striped edge of the winding sheet.
		body += '<path d="M53 72L55 66 62 64 67 67 68 73 66 78 71 80 75 85 79 90 84 89 87 92 79 95 71 91 69 88 71 99 77 108 63 111 53 103 48 110 40 112 44 104 50 96 49 90 44 95 36 97 33 94 41 91 47 81 53 78 51 75 49 75Z" fill="%s"/>' % Emblems.INK
		body += '<path d="M52 72L55 68 61 67 64 70 60 70 59 72 56 72 55 74 52 75Z M53 77L58 76 57 79Z M51 83L68 88 68 91 50 85Z M51 88L66 91 58 92Z M54 98L60 103 66 107 58 104Z M36 94L43 92 40 95Z" fill="%s"/>' % Emblems.BONE
		body += '<path d="M9 112L39 108 68 113 91 106 86 112 68 118 36 114 17 117Z M17 90L21 99 17 96Z M81 76L78 86 76 87Z" fill="%s"/>' % Emblems.INK
		body += '<path d="M18 113L33 110 30 113Z M65 115L85 109 78 113Z" fill="%s"/>' % Emblems.RED_LIT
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
	_shake_until = Time.get_ticks_msec() + 500


## Stands at `at`, facing the page. `zoom` keeps it readable when the page widens.
func stand(at: Vector3, camera: Camera3D, zoom := 1.0, swing := 0.0) -> void:
	var t := floorf(Time.get_ticks_msec() * 0.012)
	if Time.get_ticks_msec() < _shake_until:
		swing += (0.16 if int(t) % 2 else -0.16) * (0.0 if UiKit.reduce_motion() else 1.0)
	var wide := size * zoom
	global_transform = Transform3D(camera.global_basis.orthonormalized() * Basis(Vector3.BACK, swing) * Basis.from_scale(Vector3(wide, wide * BOX.size.y / BOX.size.x, 1.0)), at)
