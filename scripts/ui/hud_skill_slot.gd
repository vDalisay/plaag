## Bottom-centre skill slot for the Lead Rat's Movement ability (Endless).
## Lives inside HUD._root so it scales with Settings.hud_scale. Displays the
## ability's woodcut mark, its input prompt (live keyboard/mouse or gamepad),
## a draining cooldown overlay with the time remaining, and a short red flash
## when the ability comes off cooldown.
extends Control

const SLOT_SIZE := 62.0
const CAP_GAP := 6.0
const CAP_HEIGHT := 20.0
const BOTTOM_MARGIN := 18.0
const READY_FLASH_TIME := 0.42
const FLASH_RED := Color("#c4432f")

var held := ""
var stamp := ""
var cooldown := 0.0
var cooldown_max := 0.0
var active := false
var action := "endless_movement"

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


func apply_state(state: Dictionary) -> void:
	var next_held := String(state.get("held", ""))
	if next_held == "":
		clear()
		return
	var next_stamp := String(state.get("stamp", ""))
	var next_cd := maxf(0.0, float(state.get("cooldown", 0.0)))
	var next_max := maxf(0.0, float(state.get("cooldown_max", 0.0)))
	var next_active := bool(state.get("active", false))
	var next_action := String(state.get("action", "endless_movement"))
	var changed := next_held != held or next_stamp != stamp or next_active != active \
		or next_action != action or not is_equal_approx(next_cd, cooldown) or not is_equal_approx(next_max, cooldown_max)
	if next_held != _last_held:
		_last_held = next_held
		_was_cooling = next_cd > 0.0
		_ready_flash = 0.0
		if next_stamp != "" and Woodcut.STAMPS.has(next_stamp) and DisplayServer.get_name() != "headless" and is_inside_tree():
			Woodcut.warm(self, next_stamp, 1.4)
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


## Screen-space rect (in HUD._root coordinates) of the icon box at bottom centre.
func slot_rect() -> Rect2:
	var view := size if size.x > 1.0 and size.y > 1.0 else Vector2(1280.0, 720.0)
	var x := (view.x - SLOT_SIZE) * 0.5
	var y := view.y - BOTTOM_MARGIN - CAP_HEIGHT - CAP_GAP - SLOT_SIZE
	return Rect2(Vector2(x, y), Vector2(SLOT_SIZE, SLOT_SIZE))


func _draw() -> void:
	if held == "":
		return
	var calm := UiKit.reduce_motion()
	var flash := clampf(_ready_flash / READY_FLASH_TIME, 0.0, 1.0)
	var punch := 1.0 + (0.09 * flash * flash if not calm else 0.0)
	var base_box := slot_rect()
	var box := Rect2(base_box.get_center() - base_box.size * 0.5 * punch, base_box.size * punch)
	var cooling := cooldown > 0.0
	var rim_col := Woodcut.BONE_COLOR.lerp(FLASH_RED, flash)
	if active:
		rim_col = FLASH_RED
	# Outer woodcut rim and slot well.
	draw_rect(box.grow(2.6), rim_col)
	draw_rect(box, Color("#4a3e33") if cooling else Woodcut.BONE_COLOR)
	# Movement woodcut mark (stand-in: existing Woodcut.STAMPS["move_*"] or "rat").
	var icon_name := stamp if Woodcut.STAMPS.has(stamp) else "rat"
	var icon_sz := Woodcut.size(icon_name)
	var fit := minf((box.size.x * 0.76) / maxf(1.0, icon_sz.x), (box.size.y * 0.76) / maxf(1.0, icon_sz.y))
	var icon_at := box.get_center() - icon_sz * fit * 0.5
	var icon_tint := Color(0.76, 0.72, 0.68, 0.85) if cooling else Color.WHITE
	Woodcut.draw(self, icon_name, icon_at, fit, icon_tint)
	# Draining cooldown fill and remaining time.
	if cooling:
		var share := cooldown_share()
		var fill_h := box.size.y * share
		if fill_h > 0.5:
			var top_y := box.end.y - fill_h
			draw_rect(Rect2(Vector2(box.position.x, top_y), Vector2(box.size.x, fill_h)), Color(Woodcut.INK_COLOR, 0.76))
			draw_line(Vector2(box.position.x, top_y), Vector2(box.end.x, top_y), Color(Woodcut.BONE_COLOR, 0.85), 1.8)
		var text := "%.1f" % cooldown if cooldown < 1.0 else str(ceili(cooldown))
		var num_font := UiKit.body_font()
		var num_size := 22
		var baseline := box.get_center().y + float(num_size) * 0.34
		draw_string_outline(num_font, Vector2(box.position.x, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, num_size, 6, Woodcut.INK_COLOR)
		draw_string(num_font, Vector2(box.position.x, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, num_size, Woodcut.BONE_COLOR)
	# Inner ink border so the woodcut frame stays crisp over the cooldown fill.
	draw_rect(box, Woodcut.INK_COLOR, false, 2.2)
	# Short red ready flash when the ability comes off cooldown.
	if flash > 0.0:
		draw_rect(box, Color(FLASH_RED, 0.50 * flash))
		var expand := 2.6 + (4.0 * (1.0 - flash) if not calm else 0.0)
		draw_rect(box.grow(expand), Color(FLASH_RED, 0.92 * flash), false, 3.0)
	# Input prompt badge centred below the slot.
	var prompt := UiKit.prompt(action)
	var cap_font := UiKit.body_font()
	var cap_size := 13
	var tw := cap_font.get_string_size(prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, cap_size).x
	var cap_w := maxf(34.0, tw + 14.0)
	var cap := Rect2(Vector2(base_box.get_center().x - cap_w * 0.5, base_box.end.y + CAP_GAP), Vector2(cap_w, CAP_HEIGHT))
	draw_rect(cap.grow(1.5), Woodcut.BONE_COLOR)
	draw_rect(cap, Woodcut.INK_COLOR)
	draw_string(cap_font, Vector2(cap.position.x, cap.position.y + CAP_HEIGHT * 0.76), prompt, HORIZONTAL_ALIGNMENT_CENTER, cap_w, cap_size, Woodcut.BONE_COLOR)
