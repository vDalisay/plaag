extends SceneTree
## Quick contracts: boots the main scene and checks small real-state invariants.

const MAIN_SCENE := "res://scenes/main.tscn"
const SETTINGS_SCRIPT := preload("res://scripts/ui/settings.gd")
const PALETTE_SCRIPT := preload("res://scripts/style/palette.gd")
const SETTINGS_PANEL_SCENE := "res://scenes/ui/settings_panel.tscn"
const METER_SCRIPT := preload("res://scripts/modes/endless/meter.gd")
const STORY_SCRIPT := preload("res://scripts/ui/menus/story.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")

var failures := 0
var checks := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var started := Time.get_ticks_msec()
	await check_main_scene_boots()
	await check_palette()
	await check_ui_bits()
	print("CHECKS_QUICK checks=%d failures=%d elapsed_ms=%d" % [checks, failures, Time.get_ticks_msec() - started])
	quit(failures)


func check_main_scene_boots() -> void:
	var packed := load(MAIN_SCENE) as PackedScene
	check(packed != null, "main scene loads")
	if packed == null:
		return
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	check(main.is_inside_tree(), "main scene stays in the tree after two frames")
	main.queue_free()
	await process_frame


func check_palette() -> void:
	var tmp_path := "user://plaag_palette_check_%d.cfg" % OS.get_process_id()
	var own_settings := root.get_node_or_null("Settings") == null
	var settings: Node = root.get_node_or_null("Settings")
	var prev_save_path := ""
	if own_settings:
		settings = SETTINGS_SCRIPT.new()
		settings.name = "Settings"
		settings.set("save_path", tmp_path)
		root.add_child(settings)
	else:
		prev_save_path = str(settings.get("save_path"))
		settings.set("save_path", tmp_path)
	var own_palette := root.get_node_or_null("Palette") == null
	var pal: CanvasLayer = root.get_node_or_null("Palette") as CanvasLayer
	if own_palette:
		pal = PALETTE_SCRIPT.new() as CanvasLayer
		pal.name = "Palette"
		root.add_child(pal)
	await process_frame

	check(pal != null and pal.layer == PALETTE_SCRIPT.LAYER, "Palette sits on CanvasLayer 129 above Transition")
	var mat: Variant = pal.get("_material") if pal != null else null
	check(mat is ShaderMaterial and (mat as ShaderMaterial).shader != null, "Palette remap shader loads")
	check((settings.get("palette_ink") as Color).is_equal_approx(PALETTE_SCRIPT.DEFAULT_INK), "default ink target is the cold look's ink")
	check((settings.get("palette_bone") as Color).is_equal_approx(PALETTE_SCRIPT.DEFAULT_BONE), "default bone target is the cold look's bone")
	check((settings.get("palette_red") as Color).is_equal_approx(PALETTE_SCRIPT.DEFAULT_RED), "default red target is the cold look's red")
	check((settings.get("palette_enemy") as Color).is_equal_approx(EnemyInk.bright()), "default enemy target tracks the enemy pigment")
	check(not pal.has_method("begin_run") and not ("palette_fade_at_start" in settings), "no whole-screen fade at the start of a Run")

	# A file saved under the warm look moves its untouched inks on, keeps a moved one.
	var old := ConfigFile.new()
	old.set_value("settings", "palette_ink", PALETTE_SCRIPT.SOURCE_INK)
	old.set_value("settings", "palette_bone", PALETTE_SCRIPT.SOURCE_BONE)
	old.set_value("settings", "palette_red", Color(0.85, 0.25, 0.10))
	old.save(tmp_path)
	var warm: Node = SETTINGS_SCRIPT.new()
	warm.set("save_path", tmp_path)
	warm.call("load_settings")
	check((warm.get("palette_ink") as Color).is_equal_approx(PALETTE_SCRIPT.DEFAULT_INK), "an old saved default ink becomes the cold ink")
	check((warm.get("palette_bone") as Color).is_equal_approx(PALETTE_SCRIPT.DEFAULT_BONE), "an old saved default bone becomes the cold bone")
	check((warm.get("palette_red") as Color).is_equal_approx(Color(0.85, 0.25, 0.10)), "a red moved by hand is kept")
	warm.free()

	# set_defaults, custom override, save/load round-trip, and reset.
	var cold_ink := Color(0.08, 0.10, 0.13)
	var cold_bone := Color(0.88, 0.91, 0.94)
	var cold_red := Color(0.68, 0.14, 0.22)
	var cold_enemy := Color(0.18, 0.54, 0.72)
	pal.call("set_defaults", cold_ink, cold_bone, cold_red, cold_enemy)
	check((settings.get("palette_ink") as Color).is_equal_approx(cold_ink), "set_defaults updates untouched ink target")
	var custom_red := Color(0.85, 0.25, 0.10)
	settings.call("set_value", "palette_red", custom_red)

	var reloaded: Node = SETTINGS_SCRIPT.new()
	reloaded.set("save_path", tmp_path)
	reloaded.call("load_settings")
	check((reloaded.get("palette_red") as Color).is_equal_approx(custom_red), "palette_red persists in settings file")
	check(int(reloaded.get("palette_look")) == PALETTE_SCRIPT.LOOK, "the look a palette was saved under persists")
	reloaded.free()

	pal.call("reset_to_defaults")
	check((settings.get("palette_red") as Color).is_equal_approx(cold_red), "reset_to_defaults restores default red")

	# Hex parsing / formatting contracts.
	var parsed_hash: Variant = SETTINGS_SCRIPT.parse_hex("#12abEF")
	var parsed_bare: Variant = SETTINGS_SCRIPT.parse_hex("12abef")
	check(parsed_hash is Color and (parsed_hash as Color).is_equal_approx(Color("#12abef")), "parse_hex accepts #RRGGBB")
	check(parsed_bare is Color and (parsed_bare as Color).is_equal_approx(Color("#12abef")), "parse_hex accepts RRGGBB")
	check(SETTINGS_SCRIPT.format_hex(Color("#12abef")) == "#12abef", "format_hex prints #rrggbb")
	for bad: String in ["", "#fff", "12345", "#gggggg", "#12345678", "nothex"]:
		check(SETTINGS_SCRIPT.parse_hex(bad) == null, "parse_hex rejects bad input: %s" % bad)

	# SettingsPanel builds, syncs hex + picker + sliders live, and closes cleanly.
	var panel_packed := load(SETTINGS_PANEL_SCENE) as PackedScene
	check(panel_packed != null, "settings_panel scene loads")
	if panel_packed != null:
		var panel := panel_packed.instantiate()
		root.add_child(panel)
		await process_frame
		check(panel.is_inside_tree(), "settings_panel enters tree cleanly")
		var hex_red: LineEdit = panel._pal_hexes["palette_red"] as LineEdit
		check(hex_red != null and hex_red.text == SETTINGS_SCRIPT.format_hex(cold_red), "hex field shows current palette colour")
		# Live hex edit syncs settings, Palette target, and sliders.
		hex_red.text = "aabbcc"
		hex_red.text_changed.emit("aabbcc")
		var expected_hex := Color("#aabbcc")
		check((settings.get("palette_red") as Color).is_equal_approx(expected_hex), "valid hex edit updates setting live")
		check((pal.call("target_color", "palette_red") as Color).is_equal_approx(expected_hex), "valid hex edit updates Palette live")
		# Bad hex input is ignored and reverts on commit.
		hex_red.text = "zzzzzz"
		hex_red.text_changed.emit("zzzzzz")
		check((settings.get("palette_red") as Color).is_equal_approx(expected_hex), "bad hex input leaves setting untouched")
		panel.call("_on_hex_commit", "palette_red", hex_red)
		check(hex_red.text == "#aabbcc", "bad hex input reverts to current hex on commit")
		# Clicking the swatch opens the plain SV/H picker on Layer 130 and syncs back.
		(panel._pal_swatches["palette_red"] as Button).pressed.emit()
		check(str(panel._picker_key) == "palette_red" and (panel._picker_layer as CanvasLayer).visible, "swatch click opens colour picker")
		check((panel._picker_layer as CanvasLayer).layer == PALETTE_SCRIPT.LAYER + 1, "colour picker sits above Palette remap")
		panel.call("_apply_picker_hsv", 0.5, 0.8, 0.6)
		var picked := Color.from_hsv(0.5, 0.8, 0.6, 1.0)
		check((settings.get("palette_red") as Color).is_equal_approx(picked), "picker updates setting live")
		check(hex_red.text == SETTINGS_SCRIPT.format_hex(picked), "picker syncs hex field")
		var sliders: Array = panel._pal_sliders["palette_red"]
		check(absf((sliders[0] as HSlider).value - 0.5) < 0.01 and absf((sliders[1] as HSlider).value - 0.8) < 0.01 and absf((sliders[2] as HSlider).value - 0.6) < 0.01, "picker syncs HSV sliders")
		panel.call("_close_picker", false)
		check(str(panel._picker_key) == "" and not (panel._picker_layer as CanvasLayer).visible, "picker closes cleanly")
		pal.call("reset_to_defaults")
		check(hex_red.text == SETTINGS_SCRIPT.format_hex(cold_red), "reset_to_defaults syncs hex field back to default")
		panel.queue_free()
		await process_frame

	# Clean up disposable config and temporary nodes.
	if FileAccess.file_exists(tmp_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
	EnemyInk.choose(EnemyInk.FIRST)
	if not own_settings:
		settings.set("save_path", prev_save_path)
	if own_palette and is_instance_valid(pal):
		pal.queue_free()
	if own_settings and is_instance_valid(settings):
		settings.queue_free()
	await process_frame


func check_ui_bits() -> void:
	# Blight tail growth curve: thinner at level 0, grows clearly with level, caps cleanly.
	var meter: Control = METER_SCRIPT.new() as Control
	meter.level = 0
	var t0: float = float(meter.call("_thick", 500.0, 1000.0))
	meter.level = 1
	var t1: float = float(meter.call("_thick", 500.0, 1000.0))
	meter.level = 5
	var t5: float = float(meter.call("_thick", 500.0, 1000.0))
	meter.level = 11
	var t11: float = float(meter.call("_thick", 500.0, 1000.0))
	meter.level = 12
	var t12: float = float(meter.call("_thick", 500.0, 1000.0))
	meter.level = 20
	var t20: float = float(meter.call("_thick", 500.0, 1000.0))
	check(t0 < 6.0 and t0 < t1 and t1 < t5 and t5 < t11 and t11 < t12, "Blight tail starts thin at level 0 and grows with each level")
	check(t12 > t0 * 2.5 and is_equal_approx(t12, t20), "Blight tail grows strongly and caps at LEVEL_CAP")
	meter.free()

	# Telling *heavy* parser and two-line wrapping.
	var runs: Array = STORY_SCRIPT.parse_marked("The crows took his *eyes*.")
	check(runs.size() == 3 and runs[0]["text"] == "The crows took his " and not bool(runs[0]["heavy"])
		and runs[1]["text"] == "eyes" and bool(runs[1]["heavy"])
		and runs[2]["text"] == "." and not bool(runs[2]["heavy"]), "parse_marked isolates *heavy* word from punctuation")
	var unmatched: Array = STORY_SCRIPT.parse_marked("An unmatched *star")
	check(unmatched.size() == 1 and unmatched[0]["text"] == "An unmatched *star" and not bool(unmatched[0]["heavy"]), "parse_marked keeps unmatched * literal")
	var explicit_two: Array = STORY_SCRIPT.layout_lines("The crows came down\nand took his *eyes*.", UiKit.body_font(), STORY_SCRIPT.LINE_SIZE, 860.0)
	check(explicit_two.size() == 2, "explicit newline splits Telling text into two lines")
	var long_raw := "The crows came from the dark sky and took his *eyes*."
	var long_plain := "The crows came from the dark sky and took his eyes."
	var wrapped: Array = STORY_SCRIPT.layout_lines(long_raw, UiKit.body_font(), STORY_SCRIPT.LINE_SIZE, 400.0)
	var measured_w: float = UiKit.body_font().get_string_size(long_plain, HORIZONTAL_ALIGNMENT_LEFT, -1, STORY_SCRIPT.LINE_SIZE).x
	if measured_w > 400.0:
		check(wrapped.size() == 2, "long Telling line wraps into two balanced lines")
		var combined := str(wrapped[0]["plain"]) + " " + str(wrapped[1]["plain"])
		check(combined == long_plain, "wrapped Telling line preserves full plain text")
	var last_line: Dictionary = wrapped[wrapped.size() - 1]
	var last_plain: String = last_line["plain"]
	var last_heavy: PackedByteArray = last_line["heavy"]
	check(last_plain.ends_with("eyes.") and last_heavy[last_plain.length() - 2] == 1 and last_heavy[last_plain.length() - 1] == 0, "wrapped line keeps heavy flags aligned with characters")

	# Telling reveal: first press reveals whole line, second press advances; reduced motion shows at once.
	var story: Control = STORY_SCRIPT.new() as Control
	story.page = Node2D.new()
	story.add_child(story.page)
	story.plate = 5
	story._phase = "stand"
	story._age = 0.6
	story.reduced = false
	story.call("_update_reveal")
	check(not bool(story.call("_line_revealed")), "Telling line is mid-reveal shortly after LINE_WAIT")
	story.advance()
	check(bool(story.call("_line_revealed")) and str(story._phase) == "stand", "first press during reveal shows whole line without advancing")
	story.advance()
	check(str(story._phase) == "out", "second press advances to the next plate")
	story.plate = 5
	story._phase = "stand"
	story._age = 0.1
	story._line_forced = false
	story._laid_plate = -1
	story.reduced = true
	story.call("_update_reveal")
	check(bool(story.call("_line_revealed")) and int(story._shown_chars) == int(story._laid_chars), "reduced motion reveals the whole Telling line at once")
	story.free()
	await process_frame


func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)
