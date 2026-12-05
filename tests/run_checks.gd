extends SceneTree
## Quick contracts: boots the main scene and checks small real-state invariants.

const MAIN_SCENE := "res://scenes/main.tscn"
const SETTINGS_SCRIPT := preload("res://scripts/ui/settings.gd")
const PALETTE_SCRIPT := preload("res://scripts/style/palette.gd")
const SETTINGS_PANEL_SCENE := "res://scenes/ui/settings_panel.tscn"
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")

var failures := 0
var checks := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var started := Time.get_ticks_msec()
	await check_main_scene_boots()
	await check_palette()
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

	# SettingsPanel builds and closes cleanly with the Palette group.
	var panel_packed := load(SETTINGS_PANEL_SCENE) as PackedScene
	check(panel_packed != null, "settings_panel scene loads")
	if panel_packed != null:
		var panel := panel_packed.instantiate()
		root.add_child(panel)
		await process_frame
		check(panel.is_inside_tree(), "settings_panel enters tree cleanly")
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


func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)
