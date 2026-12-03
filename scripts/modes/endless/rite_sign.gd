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
const FAMILY := {"Glutton": [["maw", 50, 50, 0.9]]}
const FRAME := 1.0 / 12.0

static var _cut := {}

var fill := 0.0:
	set(v):
		v = clampf(v, 0.0, 1.0)
		if absf(v - fill) > 0.004 or v == 0.0 or v == 1.0:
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
		var body := '<path d="%s" fill="%s" stroke="%s" stroke-width="11" stroke-linejoin="round"/><path d="%s" fill="%s"/>' % [board[0], Emblems.BONE, Emblems.BONE, board[0], Emblems.INK]
		body += Emblems.figure(items, board[1], board[2], Emblems.BONE, Emblems.INK, Emblems.RED_LIT)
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