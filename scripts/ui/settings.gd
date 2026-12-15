## Player settings (autoload "Settings"), saved to user://plaag_settings.cfg,
## apart from the Run save so "New plague" never wipes them.
##
## Also tracks the last input device the player touched (`last_device`), so
## every prompt on screen can show the right glyph (UiKit.prompt()). A short
## grace period stops it flickering when a resting stick drifts.
##
## Everything reads these by property name; `changed` fires after any set().
## Debug: --reduce-motion, --no-numbers, --pad, --enemy-ink=name and --effects=reduced|full
## force those for the session (not saved), for screenshots.
extends Node

const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const PaletteScript := preload("res://scripts/style/palette.gd")

signal changed
signal device_changed(device: int)

enum Device { KEYBOARD_MOUSE, GAMEPAD }

const PATH := "user://plaag_settings.cfg"
## Seconds a new device must keep being used before the prompts switch.
const DEVICE_GRACE := 0.15
const STICK_DEADZONE := 0.35

## 0..1, scales every camera shake. 0 = off.
var screen_shake := 1.0
var cursor_speed := 1.0
## Damage numbers show Infection from every source in the street.
var damage_numbers := true
## Shorter, smaller UI animations: no punch scales, no shakes, no flying icons
## (they jump straight to the counter), fades kept.
var reduce_motion := false
var fullscreen := false
## Scales the in-Round HUD (0.8 .. 1.4) on top of the window stretch.
var hud_scale := 1.0
## World effects (VFX pass): 1 = Full, 0 = Reduced (half the particles, no
## flies, run dust or ambient mist).
var effects_level := 1
## The pigment of everything the enemy does in Endless (EnemyInk.INKS).
var enemy_ink := EnemyInk.FIRST
## Live whole-screen palette targets (scripts/style/palette.gd).
var palette_ink: Color = PaletteScript.DEFAULT_INK
var palette_bone: Color = PaletteScript.DEFAULT_BONE
var palette_red: Color = PaletteScript.DEFAULT_RED
var palette_enemy: Color = PaletteScript.DEFAULT_ENEMY
## Which default look the palette targets were saved under (PaletteScript.LOOK).
var palette_look := PaletteScript.LOOK

## A boss is announced over the whole page; off, its card alone is shown.
var boss_announcements := true

## Allow Pounce during a gorge.
var leaps_break_gorge := false

## Show the Colony's abbreviated count over the Lead Rat's crown.
var lead_count := true

## The telling (scenes/ui/story.tscn) has been shown: the first Play shows it once.
var story_seen := false

var last_device: int = Device.KEYBOARD_MOUSE
## Where settings are saved; checks point this at a disposable file.
var save_path := PATH

var _session_overrides := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	var args := OS.get_cmdline_user_args()
	if args.has("--reduce-motion"):
		_session_overrides["reduce_motion"] = true
		reduce_motion = true
	if args.has("--no-numbers"):
		_session_overrides["damage_numbers"] = false
		damage_numbers = false
	if args.has("--pad"):
		last_device = Device.GAMEPAD
	var cli_enemy := false
	for a in args:
		if a.begins_with("--effects="):
			effects_level = 0 if a.trim_prefix("--effects=") == "reduced" else 1
			_session_overrides["effects_level"] = effects_level
		elif a.begins_with("--enemy-ink="):
			enemy_ink = a.trim_prefix("--enemy-ink=")
			cli_enemy = true
	EnemyInk.choose(enemy_ink)
	if cli_enemy:
		palette_enemy = EnemyInk.bright()
	_apply_window()
	# The pads the game can see go in its log, so a pad that does nothing (Steam Input,
	# Remote Play) can be told from one the game never got.
	# (A method, not a lambda, and let go on exit: Input outlives the scripts, and a
	# lambda left on its signal crashes the engine as it shuts down.)
	var pads := Input.get_connected_joypads()
	var names := PackedStringArray()
	for d in pads:
		names.append("%d '%s'" % [d, Input.get_joy_name(d)])
	print("PADS %d %s" % [pads.size(), ", ".join(names)])
	Input.joy_connection_changed.connect(_on_pad)


func _exit_tree() -> void:
	if Input.joy_connection_changed.is_connected(_on_pad):
		Input.joy_connection_changed.disconnect(_on_pad)


func _on_pad(device: int, connected: bool) -> void:
	print("PAD %d '%s' %s" % [device, Input.get_joy_name(device), "connected" if connected else "gone"])


func _input(event: InputEvent) -> void:
	var dev := -1
	if event is InputEventJoypadButton and event.pressed:
		dev = Device.GAMEPAD
	elif event is InputEventJoypadMotion and absf(event.axis_value) > STICK_DEADZONE:
		dev = Device.GAMEPAD
	elif event is InputEventKey and event.pressed:
		dev = Device.KEYBOARD_MOUSE
	elif event is InputEventMouseButton and event.pressed:
		dev = Device.KEYBOARD_MOUSE
	elif event is InputEventMouseMotion and event.relative.length() > 4.0:
		dev = Device.KEYBOARD_MOUSE
	if dev >= 0 and dev != last_device:
		last_device = dev
		print("INPUT %s" % ("pad %d" % event.device if dev == Device.GAMEPAD else "keys and mouse"))
		device_changed.emit(dev)


func is_gamepad() -> bool:
	return last_device == Device.GAMEPAD


## Sets one setting by name, applies it and saves.
func set_value(key: String, value: Variant) -> void:
	if not key in self:
		push_warning("Settings: unknown key %s" % key)
		return
	set(key, value)
	_session_overrides.erase(key)
	if key == "fullscreen":
		_apply_window()
	elif key == "enemy_ink":
		EnemyInk.choose(enemy_ink)
		palette_enemy = EnemyInk.bright()
	save_settings()
	changed.emit()


## Sets all four palette target colours together, saving and notifying once.
func set_palette(ink: Color, bone: Color, red: Color, enemy: Color) -> void:
	palette_ink = ink
	palette_bone = bone
	palette_red = red
	palette_enemy = enemy
	save_settings()
	changed.emit()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	for key in ["screen_shake", "cursor_speed", "damage_numbers", "reduce_motion", "fullscreen", "hud_scale", "effects_level", "enemy_ink", "boss_announcements", "leaps_break_gorge", "lead_count", "story_seen", "palette_ink", "palette_bone", "palette_red", "palette_enemy", "palette_look"]:
		cfg.set_value("settings", key, get(key))
	cfg.save(save_path)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return
	cursor_speed = clampf(float(cfg.get_value("settings", "cursor_speed", cursor_speed)), 0.5, 2.0)
	screen_shake = clampf(float(cfg.get_value("settings", "screen_shake", screen_shake)), 0.0, 1.0)
	damage_numbers = bool(cfg.get_value("settings", "damage_numbers", damage_numbers))
	reduce_motion = bool(cfg.get_value("settings", "reduce_motion", reduce_motion))
	fullscreen = bool(cfg.get_value("settings", "fullscreen", fullscreen))
	hud_scale = clampf(float(cfg.get_value("settings", "hud_scale", hud_scale)), 0.8, 1.4)
	effects_level = clampi(int(cfg.get_value("settings", "effects_level", effects_level)), 0, 1)
	enemy_ink = str(cfg.get_value("settings", "enemy_ink", enemy_ink))
	boss_announcements = bool(cfg.get_value("settings", "boss_announcements", boss_announcements))
	leaps_break_gorge = bool(cfg.get_value("settings", "leaps_break_gorge", leaps_break_gorge))
	lead_count = bool(cfg.get_value("settings", "lead_count", lead_count))
	story_seen = bool(cfg.get_value("settings", "story_seen", story_seen))
	if not EnemyInk.INKS.has(enemy_ink):
		enemy_ink = EnemyInk.FIRST
	palette_ink = _load_color(cfg, "palette_ink", palette_ink)
	palette_bone = _load_color(cfg, "palette_bone", palette_bone)
	palette_red = _load_color(cfg, "palette_red", palette_red)
	var enemy_fallback: Color = EnemyInk.INKS[enemy_ink][3] as Color if PaletteScript.DEFAULT_ENEMY == PaletteScript.SOURCE_ENEMY else PaletteScript.DEFAULT_ENEMY
	palette_enemy = _load_color(cfg, "palette_enemy", enemy_fallback)
	# Targets saved under the warm look were its untouched defaults, the source
	# inks themselves, unless moved by hand: those go on to the cold look.
	if int(cfg.get_value("settings", "palette_look", 1)) < PaletteScript.LOOK:
		if _near(palette_ink, PaletteScript.SOURCE_INK):
			palette_ink = PaletteScript.DEFAULT_INK
		if _near(palette_bone, PaletteScript.SOURCE_BONE):
			palette_bone = PaletteScript.DEFAULT_BONE
		if _near(palette_red, PaletteScript.SOURCE_RED):
			palette_red = PaletteScript.DEFAULT_RED
	palette_look = PaletteScript.LOOK


static func _near(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.004 and absf(a.g - b.g) < 0.004 and absf(a.b - b.b) < 0.004


## Parses "#RRGGBB" or "RRGGBB" (case-insensitive, surrounding whitespace ignored).
## Returns an opaque Color, or null when the input is not a 6-digit hex colour.
static func parse_hex(raw: String) -> Variant:
	var s := raw.strip_edges()
	if s.begins_with("#"):
		s = s.substr(1)
	if s.length() != 6:
		return null
	for i in 6:
		var ch := s.unicode_at(i)
		var ok := (ch >= 48 and ch <= 57) or (ch >= 65 and ch <= 70) or (ch >= 97 and ch <= 102)
		if not ok:
			return null
	var c := Color("#" + s)
	return Color(c.r, c.g, c.b, 1.0)


## Formats an opaque colour as "#rrggbb".
static func format_hex(c: Color) -> String:
	return "#" + c.to_html(false)


static func _load_color(cfg: ConfigFile, key: String, fallback: Color) -> Color:
	if not cfg.has_section_key("settings", key):
		return fallback
	var v: Variant = cfg.get_value("settings", key, fallback)
	if v is Color:
		var c := v as Color
		return Color(clampf(c.r, 0.0, 1.0), clampf(c.g, 0.0, 1.0), clampf(c.b, 0.0, 1.0), 1.0)
	if v is String and Color.html_is_valid(v as String):
		var c := Color(v as String)
		return Color(c.r, c.g, c.b, 1.0)
	return fallback


func _apply_window() -> void:
	if DisplayServer.get_name() == "headless" or OS.has_feature("web"):
		return
	get_window().title = "Black Death: Rise of the Rat King"
	# Launched with `-- --windowed` (tests, probes, screenshots): leave the
	# window as the command line made it, whatever the saved setting.
	if "--windowed" in OS.get_cmdline_user_args():
		return
	var want := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != want and (fullscreen or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN):
		DisplayServer.window_set_mode(want)
	# Only decorate a standalone Windows frame. Probes and embedded play
	# already own their borders, and fullscreen has no caption.
	if DisplayServer.get_name() == "Windows" and not get_window().borderless:
		var handle := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
		WindowCut.apply(0 if fullscreen else handle)
