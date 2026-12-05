## Whole-screen four-ink palette remap (autoload "Palette").
##
## Sits on CanvasLayer 129 (above Transition at 128, DevMenu at 120, picker at 2,
## HUD at 1 and root UI at 0) with a single full-screen ColorRect running
## shaders/palette_remap.gdshader. Every pixel is remapped once at the end of the
## frame — 3D page, HUD, menus, story plates and Transition alike — so 3D ink
## shaders and rite boards never double-apply it.
##
## The default targets are the cold look of 2026-12-05 (its notes are the palette
## LOOK in the Endless work notes): every warm ink of the woodcuts and the page is
## printed in a harder, colder set, and the Settings sliders start there. The early
## street's soft colour is not made here but at its source (Ink.EARLY_CHROMA).
extends CanvasLayer

const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const SHADER := preload("res://shaders/palette_remap.gdshader")

## Render layer: strictly above Transition (128).
const LAYER := 129

## Exact source inks printed by Plaag's woodcuts, UI and four-ink page.
## Enemy source tracks the active EnemyInk.bright() pigment.
const SOURCE_INK := Color("#191512")
const SOURCE_BONE := Color("#fff1cf")
const SOURCE_RED := Color("#98291f")
const SOURCE_ENEMY := Color(0.16, 0.66, 0.60)  # EnemyInk.INKS["verdigris"][3]

## Default target inks, the cold look. OKLCH (L C H):
## ink   0.165 0.010 250  a blue-black, darker than the old brown-black (0.199)
## bone  0.948 0.009 235  a cold off-white: paper, never pure white
## red   0.435 0.162 20   blood turned from brick toward crimson, as hard as before
## The enemy's ink is not moved: it tracks the chosen EnemyInk pigment.
const DEFAULT_INK := Color("#0b0f13")
const DEFAULT_BONE := Color("#e8eff3")
const DEFAULT_RED := Color("#961429")
const DEFAULT_ENEMY := SOURCE_ENEMY
## Settings saved before this look hold the old warm defaults; they are moved on.
const LOOK := 2

var default_ink: Color = DEFAULT_INK
var default_bone: Color = DEFAULT_BONE
var default_red: Color = DEFAULT_RED
var default_enemy: Color = DEFAULT_ENEMY

var _enemy_default_custom := DEFAULT_ENEMY != SOURCE_ENEMY
var _dst_ink: Color = SOURCE_INK
var _dst_bone: Color = SOURCE_BONE
var _dst_red: Color = SOURCE_RED
var _dst_enemy: Color = SOURCE_ENEMY

var _rect: ColorRect
var _material: ShaderMaterial


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_rect = ColorRect.new()
	_rect.name = "PaletteRemap"
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.focus_mode = Control.FOCUS_NONE
	_rect.color = Color.WHITE
	_rect.material = _material
	add_child(_rect)
	var settings := _settings()
	if settings != null and settings.has_signal("changed"):
		settings.connect("changed", _sync_from_settings)
	_sync_from_settings()


## Sets the default target palette used on first launch and by Settings -> Reset.
## Any channel still sitting at the previous default updates live immediately.
func set_defaults(ink: Color, bone: Color, red: Color, enemy: Color) -> void:
	var old_ink := default_ink
	var old_bone := default_bone
	var old_red := default_red
	var old_enemy := current_default_enemy()
	default_ink = ink
	default_bone = bone
	default_red = red
	default_enemy = enemy
	_enemy_default_custom = true
	var settings := _settings()
	if settings != null:
		var updated := false
		var pairs := [
			["palette_ink", old_ink, default_ink],
			["palette_bone", old_bone, default_bone],
			["palette_red", old_red, default_red],
			["palette_enemy", old_enemy, default_enemy],
		]
		for p: Array in pairs:
			var key: String = p[0]
			var cur: Variant = settings.get(key)
			if cur is Color and _same_color(cur as Color, p[1] as Color):
				settings.set(key, p[2])
				updated = true
		if updated and settings.has_signal("changed"):
			settings.emit_signal("changed")
	_sync_from_settings()


## Default target for Enemy: tracks the active EnemyInk preset unless overridden
## by set_defaults().
func current_default_enemy() -> Color:
	return default_enemy if _enemy_default_custom else EnemyInk.bright()


## Source ink for a slot ("ink", "bone", "red", "enemy" or "palette_*").
## Used by the Settings swatches so the screen pass maps each swatch to its exact target.
func source_color(slot: String) -> Color:
	match slot:
		"ink", "palette_ink":
			return SOURCE_INK
		"bone", "palette_bone":
			return SOURCE_BONE
		"red", "palette_red":
			return SOURCE_RED
		"enemy", "palette_enemy":
			return EnemyInk.bright()
	return SOURCE_INK


## Default target ink for a slot.
func default_color(slot: String) -> Color:
	match slot:
		"ink", "palette_ink":
			return default_ink
		"bone", "palette_bone":
			return default_bone
		"red", "palette_red":
			return default_red
		"enemy", "palette_enemy":
			return current_default_enemy()
	return default_ink


## Live target ink currently printed for a slot.
func target_color(slot: String) -> Color:
	match slot:
		"ink", "palette_ink":
			return _dst_ink
		"bone", "palette_bone":
			return _dst_bone
		"red", "palette_red":
			return _dst_red
		"enemy", "palette_enemy":
			return _dst_enemy
	return _dst_ink


## Resets all four target inks in Settings back to the defaults.
func reset_to_defaults() -> void:
	var settings := _settings()
	var enemy_def := current_default_enemy()
	if settings != null and settings.has_method("set_palette"):
		settings.call("set_palette", default_ink, default_bone, default_red, enemy_def)
	else:
		_dst_ink = default_ink
		_dst_bone = default_bone
		_dst_red = default_red
		_dst_enemy = enemy_def
		_push_palette_uniforms()


func _sync_from_settings() -> void:
	var settings := _settings()
	if settings != null:
		var c_ink: Variant = settings.get("palette_ink")
		var c_bone: Variant = settings.get("palette_bone")
		var c_red: Variant = settings.get("palette_red")
		var c_enemy: Variant = settings.get("palette_enemy")
		_dst_ink = c_ink as Color if c_ink is Color else default_ink
		_dst_bone = c_bone as Color if c_bone is Color else default_bone
		_dst_red = c_red as Color if c_red is Color else default_red
		_dst_enemy = c_enemy as Color if c_enemy is Color else current_default_enemy()
	else:
		_dst_ink = default_ink
		_dst_bone = default_bone
		_dst_red = default_red
		_dst_enemy = current_default_enemy()
	_push_palette_uniforms()


func _push_palette_uniforms() -> void:
	if _material == null:
		return
	_material.set_shader_parameter("src_ink", _vec3(SOURCE_INK))
	_material.set_shader_parameter("src_bone", _vec3(SOURCE_BONE))
	_material.set_shader_parameter("src_red", _vec3(SOURCE_RED))
	_material.set_shader_parameter("src_enemy", _vec3(EnemyInk.bright()))
	_material.set_shader_parameter("dst_ink", _vec3(_dst_ink))
	_material.set_shader_parameter("dst_bone", _vec3(_dst_bone))
	_material.set_shader_parameter("dst_red", _vec3(_dst_red))
	_material.set_shader_parameter("dst_enemy", _vec3(_dst_enemy))


func _settings() -> Node:
	return get_node_or_null("/root/Settings")


static func _vec3(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


static func _same_color(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.002 and absf(a.g - b.g) < 0.002 and absf(a.b - b.b) < 0.002
