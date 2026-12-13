## Bottom-centre skill slot for the Lead Rat's Movement ability (Endless).
## Lives inside HUD._root so it scales with Settings.hud_scale. A cut black block
## (Woodcut "skill_block") with the move on it as a rat in that motion, cut in
## bone ("skill_<move>"). While it cools the rat goes grey and the bone rises up it
## from the feet, the whole seconds left printed beside the block; when it is ready
## again the block prints red on drawings 0, 1 and 3 at twelve a second, the first
## cut large. The input prompt sits under it in plain words, with no box.
extends Control

const CAP_GAP := 6.0
const CAP_HEIGHT := 20.0
const PROMPT_WIDTH := 200.0
const BOTTOM_MARGIN := 18.0
const READY_FLASH_TIME := 0.42
const BLOCK := Vector2(84, 70)
const ICON := Vector2(60, 46)
## HUD units per stamp unit.
const UNIT := 0.92
## The rat while its move cools.
const GREY := Color(0.42, 0.39, 0.36)
## The ready flash's drawings that print red (twelve a second).
const RED_BEATS := [0, 1, 3]

var held := ""
var stamp := ""
var cooldown := 0.0
var cooldown_max := 0.0
var active := false
var action := "endless_movement"
var caption := ""
var _side := 0

var _last_held := ""
var _was_cooling := false
var _ready_flash := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var s := UiKit.settings()
	if s != null and s.has_signal("device_changed"):
		s.connect("device_changed", _on_device_changed)


func _on_device_changed(_device: int) -> void:
	queue_redraw()


func clear() -> void:
	if held == "" and _ready_flash <= 0.0:
		return
	held = ""
	stamp = ""
	cooldown = 0.0
	cooldown_max = 0.0
	active = false
	_last_held = ""
	_was_cooling = false
	_ready_flash = 0.0
	queue_redraw()


func is_ready_flashing() -> bool:
	return _ready_flash > 0.0


func cooldown_share() -> float:
	if cooldown <= 0.0 or cooldown_max <= 0.0:
		return 0.0
	return clampf(cooldown / cooldown_max, 0.0, 1.0)


func apply_state(state: Dictionary, side := 0) -> void:
	var next_held := String(state.get("held", ""))
	if next_held == "":
		clear()
		return
	var next_stamp := String(state.get("stamp", ""))
	var next_cd := maxf(0.0, float(state.get("cooldown", 0.0)))
	var next_max := maxf(0.0, float(state.get("cooldown_max", 0.0)))
	var next_active := bool(state.get("active", false))
	var next_action := String(state.get("action", "endless_movement"))
	var next_caption := String(state.get("title", "")) if next_held in ["sacrifice", "pounce"] else ""
	var changed := _side != side or caption != next_caption or next_held != held or next_stamp != stamp or next_active != active \
		or next_action != action or not is_equal_approx(next_cd, cooldown) or not is_equal_approx(next_max, cooldown_max)
	if next_held != _last_held:
		_last_held = next_held
		_was_cooling = next_cd > 0.0
		_ready_flash = 0.0
		if DisplayServer.get_name() != "headless" and is_inside_tree():
			for key in ["skill_block", "skill_block_red", _icon(next_stamp)]:
				Woodcut.warm(self, key, UNIT)
	else:
		if _was_cooling and next_cd <= 0.0:
			_ready_flash = READY_FLASH_TIME
			changed = true
		_was_cooling = next_cd > 0.0
	held = next_held
	stamp = next_stamp
	cooldown = next_cd
	cooldown_max = next_max if next_max > 0.0 else maxf(cooldown_max, next_cd)
	active = next_active
	action = next_action
	caption = next_caption
	_side = side
	if changed:
		queue_redraw()


func _process(delta: float) -> void:
	if held == "":
		return
	if is_inside_tree() and get_tree().paused:
		return
	if _ready_flash > 0.0:
		_ready_flash = maxf(0.0, _ready_flash - delta)
		queue_redraw()


## Screen-space rect (in HUD._root coordinates) of the block at bottom centre.
func slot_rect() -> Rect2:
	var view := size if size.x > 1.0 and size.y > 1.0 else Vector2(1280.0, 720.0)
	var wide := BLOCK * UNIT
	var x := (view.x - wide.x) * 0.5 + _side * (PROMPT_WIDTH * 0.5 + 6.0)
	var y := view.y - BOTTOM_MARGIN - CAP_HEIGHT - CAP_GAP - wide.y
	return Rect2(Vector2(x, y), wide)


## The rat cut for `print_name` (movement.gd PRINT: "move_<id>"), or the plain rat.
static func _icon(print_name: String) -> String:
	var key := "skill_" + print_name.trim_prefix("move_")
	return key if Woodcut.STAMPS.has(key) else "skill_scurry"


func _draw() -> void:
	if held == "":
		return
	var calm := UiKit.reduce_motion()
	# Which drawing of the ready flash this is, twelve a second.
	var beat := floori((READY_FLASH_TIME - _ready_flash) * 12.0) if _ready_flash > 0.0 else -1
	var red := active or (beat >= 0 and (beat <= 2 if calm else beat in RED_BEATS))
	var big := 1.12 if beat == 0 and not calm else 1.0
	var base_box := slot_rect()
	var s := UNIT * big
	var at := base_box.get_center() - BLOCK * s * 0.5
	Woodcut.draw(self, "skill_block_red" if red else "skill_block", at, s)
	var icon := _icon(stamp)
	var icon_at := at + (BLOCK - ICON) * 0.5 * s
	var cooling := cooldown > 0.0
	if cooling:
		# Grey, with the bone rising up it from the feet as it comes back.
		Woodcut.draw(self, icon, icon_at, s, GREY)
		Woodcut.draw_below(self, icon, icon_at, ICON.y * cooldown_share(), s)
		var text := str(maxi(1, ceili(cooldown)))
		var ns := 0.72
		Woodcut.number(self, text, Vector2(base_box.end.x + 10.0, base_box.get_center().y - 15.0 * ns), ns)
	else:
		Woodcut.draw(self, icon, icon_at, s)
	# The input prompt under it, plain words on the street.
	var prompt := UiKit.prompt(action)
	if caption != "":
		prompt = caption + " · " + prompt
	var cap_font := UiKit.body_font()
	var cap_size := 14
	var baseline := base_box.end.y + CAP_GAP + CAP_HEIGHT * 0.72
	var from := Vector2(base_box.get_center().x - PROMPT_WIDTH * 0.5, baseline)
	draw_string_outline(cap_font, from, prompt, HORIZONTAL_ALIGNMENT_CENTER, PROMPT_WIDTH, cap_size, 5, Woodcut.INK_COLOR)
	draw_string(cap_font, from, prompt, HORIZONTAL_ALIGNMENT_CENTER, PROMPT_WIDTH, cap_size, Woodcut.BONE_COLOR)
