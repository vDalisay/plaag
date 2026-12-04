## Whole-screen four-ink palette remap and start-of-Run fade (autoload "Palette").
##
## Sits on CanvasLayer 129 (above Transition at 128, DevMenu at 120, picker at 2,
## HUD at 1 and root UI at 0) with a single full-screen ColorRect running
## shaders/palette_remap.gdshader. Every pixel is remapped once at the end of the
## frame — 3D page, HUD, menus, story plates and Transition alike — so 3D ink
## shaders and rite boards never double-apply it.
##
## Defaults equal the source inks until Opus calls set_defaults() or edits the
## default constants here. At the start of every Run fade begins at 1 and eases
## to 0 over RUN_FADE_DURATION seconds (smoothstep) when Settings.palette_fade_at_start
## is on; menus use fade 0. Pass `--palette-fade=<0..1>` (after `--`) to pin the
## fade everywhere for films.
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

## Fade tuning constants (single home for Opus to tune).
## At fade = 1: chroma is scaled by FADE_CHROMA_MIN, and contrast is compressed
## toward the midpoint of the target INK-BONE axis by FADE_CONTRAST_COMPRESS.
const FADE_CHROMA_MIN := 0.45
const FADE_CONTRAST_COMPRESS := 0.25
## Seconds from the start of a Run until fade eases to 0 (smoothstep).
const RUN_FADE_DURATION := 180.0

## Default target inks. Equal to the source inks until Opus edits these constants
## or calls Palette.set_defaults(ink, bone, red, enemy).
const DEFAULT_INK := SOURCE_INK
const DEFAULT_BONE := SOURCE_BONE
const DEFAULT_RED := SOURCE_RED
const DEFAULT_ENEMY := SOURCE_ENEMY

var default_ink: Color = DEFAULT_INK
var default_bone: Color = DEFAULT_BONE
var default_red: Color = DEFAULT_RED
var default_enemy: Color = DEFAULT_ENEMY

var _enemy_default_custom := DEFAULT_ENEMY != SOURCE_ENEMY
var _dst_ink: Color = SOURCE_INK
var _dst_bone: Color = SOURCE_BONE
var _dst_red: Color = SOURCE_RED
var _dst_enemy: Color = SOURCE_ENEMY
var _fade_at_start := true
var _in_run := false
var _run_elapsed := 0.0
var _menu_depth := 0
var _pinned_fade := -1.0
var _last_fade := -1.0

var _rect: ColorRect
var _material: ShaderMaterial


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_parse_args()
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter("fade_chroma_min", FADE_CHROMA_MIN)
	_material.set_shader_parameter("fade_contrast_compress", FADE_CONTRAST_COMPRESS)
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
	_apply_fade(true)


func _parse_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--palette-fade="):
			var raw := arg.trim_prefix("--palette-fade=")
			if raw.is_valid_float():
				_pinned_fade = clampf(float(raw), 0.0, 1.0)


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


## Called when an Endless Run enters the tree.
func begin_run() -> void:
	_in_run = true
	_run_elapsed = 0.0
	_apply_fade(true)


## Updates the Run's elapsed time in seconds (called each frame by Endless round.gd).
func set_run_elapsed(seconds: float) -> void:
	if not _in_run:
		_in_run = true
	_run_elapsed = maxf(0.0, seconds)
	_apply_fade(false)


## Called when an Endless Run leaves the tree (back to Title / Nest).
func end_run() -> void:
	_in_run = false
	_run_elapsed = 0.0
	_apply_fade(true)


## Called when a full-screen menu overlay (such as Settings) opens over a Run so
## colours can be judged without start-of-Run fade.
func push_menu() -> void:
	_menu_depth += 1
	_apply_fade(true)


func pop_menu() -> void:
	_menu_depth = maxi(0, _menu_depth - 1)
	_apply_fade(true)


## Smoothstep easing from 1.0 at t = 0 to 0.0 at t = RUN_FADE_DURATION.
static func fade_for_elapsed(seconds: float) -> float:
	if RUN_FADE_DURATION <= 0.0:
		return 0.0
	var t := clampf(seconds / RUN_FADE_DURATION, 0.0, 1.0)
	return 1.0 - smoothstep(0.0, 1.0, t)


## Effective fade value (0..1) currently applied to the screen.
func current_fade() -> float:
	if _pinned_fade >= 0.0:
		return _pinned_fade
	if _menu_depth > 0 or not _in_run or not _fade_at_start:
		return 0.0
	return fade_for_elapsed(_run_elapsed)


func _sync_from_settings() -> void:
	var settings := _settings()
	if settings != null:
		var c_ink: Variant = settings.get("palette_ink")
		var c_bone: Variant = settings.get("palette_bone")
		var c_red: Variant = settings.get("palette_red")
		var c_enemy: Variant = settings.get("palette_enemy")
		var fade_on: Variant = settings.get("palette_fade_at_start")
		_dst_ink = c_ink as Color if c_ink is Color else default_ink
		_dst_bone = c_bone as Color if c_bone is Color else default_bone
		_dst_red = c_red as Color if c_red is Color else default_red
		_dst_enemy = c_enemy as Color if c_enemy is Color else current_default_enemy()
		_fade_at_start = bool(fade_on) if fade_on != null else true
	else:
		_dst_ink = default_ink
		_dst_bone = default_bone
		_dst_red = default_red
		_dst_enemy = current_default_enemy()
		_fade_at_start = true
	_push_palette_uniforms()
	_apply_fade(true)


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


func _apply_fade(force: bool) -> void:
	if _material == null:
		return
	var f := current_fade()
	if not force and absf(f - _last_fade) < 0.0005 and f > 0.0 and f < 1.0:
		return
	_last_fade = f
	_material.set_shader_parameter("fade", f)


func _settings() -> Node:
	return get_node_or_null("/root/Settings")


static func _vec3(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


static func _same_color(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.002 and absf(a.g - b.g) < 0.002 and absf(a.b - b.b) < 0.002
