extends SceneTree
## Quick contracts: boots the main scene and checks small real-state invariants.

const MAIN_SCENE := "res://scenes/main.tscn"
const LOADING_SCENE := "res://scenes/ui/loading.tscn"
const SETTINGS_SCRIPT := preload("res://scripts/ui/settings.gd")
const PALETTE_SCRIPT := preload("res://scripts/style/palette.gd")
const SETTINGS_PANEL_SCENE := "res://scenes/ui/settings_panel.tscn"
const METER_SCRIPT := preload("res://scripts/modes/endless/meter.gd")
const STORY_SCRIPT := preload("res://scripts/ui/menus/story.gd")
const DROP_CARD_SCRIPT := preload("res://scripts/ui/hud_drop_card.gd")
const SKILL_SLOT_SCRIPT := preload("res://scripts/ui/hud_skill_slot.gd")
const GNAW_MENU_SCRIPT := preload("res://scripts/ui/menus/gnaw_menu.gd")
const GNAW_SWARM_SCRIPT := preload("res://scripts/ui/menus/gnaw_swarm.gd")
# The titles alone: ward.gd pulls in scripts that name autoloads.
const BOSS_TITLES := preload("res://scripts/modes/endless/bosses/boss_titles.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const NEST_SCRIPT := preload("res://scripts/modes/endless/nest_upgrades.gd")
const ARSENAL_SCRIPT := preload("res://scripts/modes/endless/arsenal.gd")
const NEST_CUTS := preload("res://scripts/ui/nest/nest_cuts.gd")

var failures := 0
var checks := 0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var started := Time.get_ticks_msec()
	await check_main_scene_boots()
	await check_palette()
	await check_ui_bits()
	check_nest()
	check_arsenal()
	check_count_abbreviation()
	await check_loading()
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

	# Telling: the cold open alone on a new save; earned beats slot in in story order,
	# are kept by the Run's save and come back after a reload.
	check(STORY_SCRIPT.beats_for([]) == ["star", "mud", "bite"], "Telling's cold open is its three beats on a fresh save")
	check(STORY_SCRIPT.beats_for(["rope", "crown"]) == ["star", "crown", "rope", "mud", "bite"], "Telling's earned beats slot in in story order")
	var every: Array = STORY_SCRIPT.beats_for(["crows", "daughter", "kneel", "rope", "crown"])
	check(every == STORY_SCRIPT.StoryCuts.ORDER and every.size() == 8, "Telling with every beat earned tells all eight")
	var beats_drawn := true
	for b: String in STORY_SCRIPT.StoryCuts.ORDER:
		var bt: Dictionary = STORY_SCRIPT.StoryCuts.BEATS.get(b, {})
		if bt.is_empty() or bt["frames"].is_empty() or int(bt["hold"]) >= bt["frames"].size():
			beats_drawn = false
		else:
			for fr: Array in bt["frames"]:
				for e: Array in fr:
					if not STORY_SCRIPT.StoryCuts.ART.has(str(e[0])):
						beats_drawn = false
	check(beats_drawn, "every Telling beat has drawings, a telling drawing and its pieces cut")
	var run_path := "user://plaag_telling_check_%d.cfg" % OS.get_process_id()
	var run_a: Node = load("res://scripts/game/run.gd").new()
	run_a.set("save_path", run_path)
	run_a.call("reset")
	check((run_a.get("telling") as Array).is_empty(), "a new Run has met no Telling beat")
	var first: bool = run_a.call("earn", "rope")
	var again: bool = run_a.call("earn", "rope")
	check(first and not again and not bool(run_a.call("earn", "star")), "Run.earn marks a beat once and only earned beats")
	var run_b: Node = load("res://scripts/game/run.gd").new()
	run_b.set("save_path", run_path)
	run_b.call("load_run")
	check(run_b.get("telling") == ["rope"] and STORY_SCRIPT.beats_for(run_b.get("telling")) == ["star", "rope", "mud", "bite"],
		"a met Telling beat is kept after a reload and told in its place")
	run_b.set("bests", {"toll": 120})
	run_b.call("save_run")
	run_b.set("telling", [])
	var cfg := ConfigFile.new()
	cfg.load(run_path)
	cfg.set_value("run", "telling", [])
	cfg.save(run_path)
	run_b.call("load_run")
	check("crown" in (run_b.get("telling") as Array), "an old save's Death Toll best earns the stone set in the crown")
	run_a.free()
	run_b.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(run_path))

	# Telling reveal: first press reveals whole line, second press cuts; reduced motion shows at once.
	var story: Control = STORY_SCRIPT.new() as Control
	story.page = Node2D.new()
	story.add_child(story.page)
	story.beats = ["star", "daughter", "mud"]
	story.index = 1
	story._want = 1
	story._age = STORY_SCRIPT.LINE_WAIT + 0.15
	story.reduced = false
	story.call("_update_reveal")
	check(not bool(story.call("_line_revealed")), "Telling line is mid-reveal shortly after LINE_WAIT")
	story.advance()
	check(bool(story.call("_line_revealed")) and int(story._want) == 1, "first press during reveal shows whole line without cutting")
	story.advance()
	check(int(story._want) == 2, "second press cuts to the next beat")
	story.index = 1
	story._want = 1
	story._age = 0.1
	story._line_forced = false
	story._laid_beat = -1
	story.reduced = true
	story.call("_update_reveal")
	check(bool(story.call("_line_revealed")) and int(story._shown_chars) == int(story._laid_chars), "reduced motion reveals the whole Telling line at once")
	check(int(story.call("drawing")) == int(STORY_SCRIPT.StoryCuts.BEATS["daughter"]["hold"]), "reduced motion holds a beat on its telling drawing")
	story.free()
	await process_frame
	# UI2: Boss drop card queueing and safe screen placement at 1.0x and 1.4x hud_scale.
	var drop_card: Control = DROP_CARD_SCRIPT.new() as Control
	drop_card.size = Vector2(1280.0, 720.0)
	var sample_perk := PerkDef.new()
	sample_perk.id = "tithe"
	sample_perk.title = "Blood Tithe"
	sample_perk.text = "Each Bone strengthens Colony Bites."
	sample_perk.rare = true
	drop_card.call("show_perk", sample_perk, 1)
	drop_card.call("show_find", "censer")
	drop_card.call("show_bones", 10)
	check(bool(drop_card.call("is_showing")) and String(drop_card.call("current_kind")) == "perk" and int(drop_card.call("queued_count")) == 2, "boss drop card shows first drop and queues the rest")
	var perk_r: Rect2 = drop_card.call("card_rect", "perk")
	check(not perk_r.intersects(Rect2(0, 0, 280, 260)) and not perk_r.intersects(Rect2(960, 610, 320, 110)), "boss drop card clears health mark and Death Toll at 1.0x scale")
	drop_card.size = Vector2(914.0, 514.0)
	var scaled_r: Rect2 = drop_card.call("card_rect", "perk")
	check(not scaled_r.intersects(Rect2(0, 0, 280, 260)) and scaled_r.end.y <= 514.0 - 140.0, "boss drop card clears health mark and Death Toll at 1.4x hud_scale")
	drop_card.set("_age", float(DROP_CARD_SCRIPT.TOTAL_TIME) + 0.1)
	drop_card.call("_process", 0.05)
	check(String(drop_card.call("current_kind")) == "find" and int(drop_card.call("queued_count")) == 1, "boss drop card advances to queued Find after 4 s")
	drop_card.set("_age", float(DROP_CARD_SCRIPT.TOTAL_TIME) + 0.1)
	drop_card.call("_process", 0.05)
	check(String(drop_card.call("current_kind")) == "bones" and int(drop_card.call("queued_count")) == 0, "boss drop card advances to queued Bones")
	drop_card.set("_age", float(DROP_CARD_SCRIPT.TOTAL_TIME) + 0.1)
	drop_card.call("_process", 0.05)
	check(not bool(drop_card.call("is_showing")), "boss drop card clears after queue empties")
	# Ultrawide 3440x1440 placement across hud_scale 0.8..1.4.
	var uw_ok := true
	for k: float in [0.8, 1.0, 1.4]:
		var uw_view := Vector2(1720.0, 720.0) / k
		drop_card.size = uw_view
		for kind_name: String in ["perk", "find"]:
			var r_uw: Rect2 = drop_card.call("card_rect", kind_name)
			uw_ok = uw_ok and r_uw.position.x > 280.0 and r_uw.end.x <= uw_view.x - 20.0 and r_uw.position.y >= float(DROP_CARD_SCRIPT.TOP_MIN) - 0.5 and r_uw.end.y <= uw_view.y - 140.0
	check(uw_ok, "drop card stays inside right edge and clear of HUD at 3440x1440 across hud_scale 0.8..1.4")
	# Queue shortening: when more than two cards are waiting, each waiting card holds for HOLD_FAST (~1.5 s).
	drop_card.size = Vector2(1280.0, 720.0)
	drop_card.call("show_perk", sample_perk, 1)
	drop_card.call("show_find", "censer")
	drop_card.call("show_find", "knell")
	drop_card.call("show_bones", 10)
	var fast_hold: float = float(DROP_CARD_SCRIPT.HOLD_FAST)
	var fast_total: float = float(DROP_CARD_SCRIPT.FADE_IN) + fast_hold + float(DROP_CARD_SCRIPT.FADE_OUT)
	var fast_first: bool = int(drop_card.call("queued_count")) == 3 and is_equal_approx(float(drop_card.call("current_hold")), fast_hold)
	drop_card.set("_age", fast_total + 0.05)
	drop_card.call("_process", 0.05)
	var fast_second: bool = String(drop_card.call("current_kind")) == "find" and is_equal_approx(float(drop_card.call("current_hold")), fast_hold)
	drop_card.set("_age", fast_total + 0.05)
	drop_card.call("_process", 0.05)
	var fast_third: bool = String(drop_card.call("current_kind")) == "find" and is_equal_approx(float(drop_card.call("current_hold")), fast_hold)
	drop_card.set("_age", fast_total + 0.05)
	drop_card.call("_process", 0.05)
	var fast_fourth: bool = String(drop_card.call("current_kind")) == "bones" and is_equal_approx(float(drop_card.call("current_hold")), fast_hold)
	drop_card.set("_age", fast_total + 0.05)
	drop_card.call("_process", 0.05)
	drop_card.call("show_find", "rind")
	var normal_again: bool = is_equal_approx(float(drop_card.call("current_hold")), float(DROP_CARD_SCRIPT.HOLD))
	check(fast_first and fast_second and fast_third and fast_fourth and normal_again, "drop card shortens hold to 1.5 s when >2 cards wait and restores 3.0 s after")
	drop_card.free()

	# UI2: Movement skill slot cooldown share, ready flash and bottom-centre layout.
	var slot: Control = SKILL_SLOT_SCRIPT.new() as Control
	slot.size = Vector2(1280.0, 720.0)
	check(String(slot.get("held")) == "" and not bool(slot.call("is_ready_flashing")), "movement skill slot starts hidden before a move is held")
	slot.call("apply_state", {"held": "scurry", "stamp": "move_scurry", "cooldown": 2.5, "cooldown_max": 5.0, "active": false, "action": "endless_movement"})
	check(is_equal_approx(float(slot.call("cooldown_share")), 0.5) and not bool(slot.call("is_ready_flashing")), "movement skill slot reports cooldown share while cooling")
	slot.call("apply_state", {"held": "scurry", "stamp": "move_scurry", "cooldown": 0.0, "cooldown_max": 5.0, "active": false, "action": "endless_movement"})
	check(bool(slot.call("is_ready_flashing")), "movement skill slot flashes red when cooldown finishes")
	var sr: Rect2 = slot.call("slot_rect")
	check(absf(sr.get_center().x - 640.0) < 1.0 and sr.position.y > 550.0, "movement skill slot sits at bottom centre")
	slot.free()

	# UI2: ESC menu swarm holds still at rest, Perk tokens explain and expand full screen.
	var menu: Control = GNAW_MENU_SCRIPT.new() as Control
	menu.size = Vector2(1280.0, 720.0)
	root.add_child(menu)
	await process_frame
	menu.visible = true
	menu.set("_state", "open")
	menu.set("_share", 1.0)
	menu.set("_acc", 0.0)
	menu.set("_swarm_step", 5)
	menu.set("_step", 5)
	menu.call("_process", 0.1)
	check(int(menu.get("_step")) == 6 and int(menu.get("_swarm_step")) == 5 and (menu.get("_chips") as Array).is_empty(), "ESC swarm holds its drawing and spawns no scraps while standing still")
	var swarm: RefCounted = GNAW_SWARM_SCRIPT.new()
	swarm.call("layout", Vector2(1280.0, 720.0), 660.0)
	var all_steady := true
	for i in mini(40, (swarm.get("_ed") as PackedFloat32Array).size()):
		if int(swarm.call("_lid", i, 17, "open", 6, false)) != 0:
			all_steady = false
			break
	check(all_steady, "ESC swarm eyes hold open without blinking at rest")
	menu.set("_perks", {sample_perk.id: sample_perk})
	menu.set("_stacks", {sample_perk.id: 1})
	menu.set("_recipes", {})
	menu.set("_leaves", [[sample_perk.id, 1, null]])
	menu.call("_rebuild_token_buttons")
	var notes: Array = menu.call("_perk_notes", sample_perk.id)
	check(notes.size() == 1 and String(notes[0][0]) == sample_perk.text, "ESC Perk token returns the picker explanation text")
	menu.call("_open_expanded", 0)
	check(String(menu.get("_expanded_id")) == sample_perk.id, "clicking a Perk token expands its card full screen")
	menu.call("_close_expanded", false)
	check(String(menu.get("_expanded_id")) == "" and menu.visible, "closing expanded card returns to the ESC menu")
	menu.queue_free()
	await process_frame

	# Boss bar: draining layers split at Ward thresholds, 1080p/3440p layout, two-boss stacking and titles.
	var s0 := HudMarks.layer_state(0.0, [40.0, 75.0])
	var s20 := HudMarks.layer_state(20.0, [40.0, 75.0])
	var s40 := HudMarks.layer_state(40.0, [40.0, 75.0])
	var s57 := HudMarks.layer_state(57.5, [40.0, 75.0])
	var s75 := HudMarks.layer_state(75.0, [40.0, 75.0])
	var s100 := HudMarks.layer_state(100.0, [40.0, 75.0])
	check(int(s0["total"]) == 3 and int(s0["layer"]) == 0 and int(s0["below"]) == 2 and is_equal_approx(float(s0["share"]), 1.0), "boss bar starts full on layer 1 with 2 layers beneath")
	check(int(s20["layer"]) == 0 and int(s20["below"]) == 2 and is_equal_approx(float(s20["share"]), 0.5), "boss bar drains as Infection rises within layer 1")
	check(int(s40["layer"]) == 1 and int(s40["below"]) == 1 and is_equal_approx(float(s40["share"]), 1.0), "boss bar steps to layer 2 at the 40% Ward threshold")
	check(int(s57["layer"]) == 1 and int(s57["below"]) == 1 and is_equal_approx(float(s57["share"]), 0.5), "boss bar drains within layer 2 (40-75%)")
	check(int(s75["layer"]) == 2 and int(s75["below"]) == 0 and is_equal_approx(float(s75["share"]), 1.0), "boss bar steps to final layer at the 75% Ward threshold")
	check(int(s100["layer"]) == 2 and int(s100["below"]) == 0 and is_equal_approx(float(s100["share"]), 0.0), "boss bar empties completely at 100% Infection")
	var single := HudMarks.layer_state(30.0, [])
	check(int(single["total"]) == 1 and int(single["below"]) == 0 and is_equal_approx(float(single["share"]), 0.7), "boss bar without Wards drains as one layer")
	var four := HudMarks.layer_state(50.0, [25.0, 50.0, 75.0])
	check(int(four["total"]) == 4 and int(four["layer"]) == 2 and int(four["below"]) == 1 and is_equal_approx(float(four["share"]), 1.0), "boss bar handles 4-layer Area bosses cleanly")

	var marks := HudMarks.new()
	marks.top_room = 14.0
	marks.size = Vector2(1280.0, 720.0)
	var r1080 := marks.primary_bar_rect()
	check(absf(r1080.get_center().x - 640.0) < 0.5 and r1080.position.y > 40.0 and r1080.size.x >= 600.0 and r1080.position.x > 250.0, "primary boss bar is long, centred, below Blight tail and clear of health mark at 1080p")
	marks.size = Vector2(1720.0, 720.0)
	var r3440 := marks.primary_bar_rect()
	check(absf(r3440.get_center().x - 860.0) < 0.5 and r3440.size.x <= HudMarks.BOSS_WIDTH_MAX + 0.5 and r3440.size.x > r1080.size.x, "primary boss bar widens and stays centred at 3440x1440")
	marks.size = Vector2(914.0, 514.0)
	var r14 := marks.primary_bar_rect()
	check(r14.position.x >= HudMarks.BOSS_SIDE_CLEAR - 1.0, "primary boss bar keeps side clearance at 1.4x hud_scale")
	marks.size = Vector2(1280.0, 720.0)
	var two: Array[Dictionary] = [
		{"id": 101, "kind": "catcher", "title": "The Rat-catcher", "value": 20.0, "thresholds": [40.0, 75.0], "ward_active": false, "ward_caption": "", "struck_until": 0, "open": false, "net": 0.0},
		{"id": 202, "kind": "executioner", "title": "The Executioner", "value": 55.0, "thresholds": [40.0, 75.0], "ward_active": false, "ward_caption": "", "struck_until": 0, "open": false, "net": 0.0},
	]
	marks.set_boss_bars(two)
	marks._slot_alphas[0] = 1.0
	marks._slot_alphas[1] = 1.0
	var pri_bot := marks._slot_bottom(0, r1080, two[0])
	var sec := marks.secondary_bar_rect(pri_bot)
	check(sec.size.y < r1080.size.y and sec.size.x < r1080.size.x and sec.position.y > pri_bot, "secondary boss bar is thinner, shorter and sits below the primary bar")
	check(marks.bottom_of_top() > sec.end.y, "bottom_of_top clears both stacked boss bars")
	# Promoting the secondary boss clears its duplicate ghost immediately.
	var promoted: Array[Dictionary] = [two[1]]
	marks.set_boss_bars(promoted)
	check(marks.primary_boss_id() == 202 and is_equal_approx(marks._slot_alphas[1], 0.0), "promoting secondary boss to primary clears the secondary slot immediately")
	marks.free()

	for pair: Array in [
		["catcher", "The Rat-catcher"], ["doctor", "The Plague Doctor"], ["executioner", "The Executioner"], ["piper", "The Piper"],
		["reliquary", "The Reliquary"], ["inquisitor", "The Inquisitor"], ["bell", "The Bell of Saint Roch"], ["archangel", "The Archangel"],
	]:
		check(BOSS_TITLES.of(null, String(pair[0])) == String(pair[1]), "boss title resolves %s" % pair[0])


func check_nest() -> void:
	const NEW_IDS: Array[String] = [
		"wide_hand", "lock", "lean", "start_rats", "first_hand",
		"rage_start", "rage_fill", "rage_burn", "running_feed", "fetch", "rage_auto",
	]
	const EXPECTED_FIRST := {
		"wide_hand": 600, "lock": 800, "lean": 500, "start_rats": 240, "first_hand": 320,
		"rage_start": 320, "rage_fill": 400, "rage_burn": 500,
		"running_feed": 400, "fetch": 350, "rage_auto": 600,
	}
	check(NEST_SCRIPT.UPGRADES.size() == 46, "Nest holds 46 upgrades (29 existing + Grasp + 16 Arsenal unlocks)")
	check(NEST_SCRIPT.ranks_total() == 96, "Nest holds 96 ranks total (%d)" % NEST_SCRIPT.ranks_total())
	check(NEST_SCRIPT.cost_total() == 57827800, "Nest total price matches curve (%d)" % NEST_SCRIPT.cost_total())
	check(NEST_CUTS.NODES.size() == NEST_SCRIPT.UPGRADES.size() and NEST_CUTS.PATHS.size() == NEST_SCRIPT.UPGRADES.size(),
		"Nest cuts define a node and tunnel for every upgrade")
	var tree_ok := true
	var curve_ok := true
	var roots_by_chamber := {}
	for ch: String in NEST_SCRIPT.CHAMBERS:
		roots_by_chamber[ch] = 0
	for id: String in NEST_SCRIPT.UPGRADES:
		var spec: Array = NEST_SCRIPT.UPGRADES[id]
		var top: int = (spec[3] as Array).size()
		var parent: String = str(NEST_SCRIPT.PARENTS.get(id, "__missing__"))
		if parent == "":
			roots_by_chamber[String(spec[0])] = int(roots_by_chamber.get(String(spec[0]), 0)) + 1
		tree_ok = tree_ok and NEST_SCRIPT.CHAMBERS.has(spec[0]) and str(spec[1]) != "" and str(spec[2]) != "" and top >= 1
		tree_ok = tree_ok and NEST_SCRIPT.PRICE.has(id) and (id == "recovery" or float(NEST_SCRIPT.STEP.get(id, 0.0)) > 0.0)
		tree_ok = tree_ok and (parent == "" or NEST_SCRIPT.UPGRADES.has(parent))
		tree_ok = tree_ok and NEST_CUTS.NODES.has(id) and NEST_CUTS.PATHS.has(id) and str(NEST_CUTS.NODES[id][2]) == parent
		var path: Array = NEST_CUTS.PATHS[id]
		var node: Array = NEST_CUTS.NODES[id]
		var from_pt: Vector2 = NEST_CUTS.HUB if parent == "" else Vector2(float(NEST_CUTS.NODES[parent][0]), float(NEST_CUTS.NODES[parent][1]))
		var to_pt := Vector2(float(node[0]), float(node[1]))
		tree_ok = tree_ok and path.size() >= 4 and path.size() % 2 == 0
		tree_ok = tree_ok and Vector2(float(path[0]), float(path[1])).is_equal_approx(from_pt)
		tree_ok = tree_ok and Vector2(float(path[path.size() - 2]), float(path[path.size() - 1])).is_equal_approx(to_pt)
		# No cycles in PARENTS.
		var cur := parent
		var hops := 0
		while cur != "" and hops < 12:
			cur = str(NEST_SCRIPT.PARENTS.get(cur, ""))
			hops += 1
		tree_ok = tree_ok and cur == ""
		# Strictly rising prices across multi-rank upgrades.
		var prev := 0
		for r in top:
			var p: int = NEST_SCRIPT.price(id, r)
			curve_ok = curve_ok and p > prev
			prev = p
	check(tree_ok, "Every Nest upgrade has a valid chamber, step, acyclic parent, node and tunnel")
	check(curve_ok, "Every Nest upgrade's prices rise cleanly across its ranks")
	var one_root_each := true
	for ch: String in NEST_SCRIPT.CHAMBERS:
		one_root_each = one_root_each and int(roots_by_chamber[ch]) == 1
	check(one_root_each, "Every Nest chamber has exactly one root (%s)" % [roots_by_chamber])
	check(NEST_SCRIPT.top("wide_hand") == 2 and NEST_SCRIPT.price("wide_hand", 0) == 600 and NEST_SCRIPT.price("wide_hand", 1) == 3600,
		"Wide Hand has two ranks at 600 and 3,600")
	check(NEST_SCRIPT.UPGRADES.has("grasp") and NEST_SCRIPT.top("grasp") == 2 and NEST_SCRIPT.parent("grasp") == "wide_hand"
		and NEST_SCRIPT.price("grasp", 0) == 1500 and NEST_SCRIPT.price("grasp", 1) == 9000,
		"Grasp sits under Wide Hand with two ranks at 1,500 and 9,000")
	var conv_prices_ok := true
	for id in NEW_IDS:
		conv_prices_ok = conv_prices_ok and NEST_SCRIPT.UPGRADES.has(id) and NEST_SCRIPT.price(id, 0) == int(EXPECTED_FIRST[id])
		conv_prices_ok = conv_prices_ok and NEST_SCRIPT.price(id, 0) <= 800
		conv_prices_ok = conv_prices_ok and NEST_SCRIPT.rank(id) == 0 and is_equal_approx(NEST_SCRIPT.boost(id), 0.0)
	check(conv_prices_ok and NEST_SCRIPT.chosen_lean() == "", "All 11 conveniences have cheap first ranks and are neutral at rank 0")
	# Probe flag parsing for new ids and --nest-lean=.
	NEST_SCRIPT.probe_ranks(PackedStringArray(["--nest=wide_hand:1,lock:1,lean:2,fetch:2", "--nest-lean=Carrion"]))
	check(NEST_SCRIPT.rank("wide_hand") == 1 and NEST_SCRIPT.rank("lock") == 1 and NEST_SCRIPT.rank("lean") == 2
		and is_equal_approx(NEST_SCRIPT.boost("lean"), 0.5) and is_equal_approx(NEST_SCRIPT.boost("fetch"), 16.0)
		and NEST_SCRIPT.chosen_lean() == "Carrion", "probe_ranks parses convenience ranks and --nest-lean=")
	NEST_SCRIPT.probe_ranks(PackedStringArray())
	check(NEST_SCRIPT.ranks_bought() == 0 and NEST_SCRIPT.chosen_lean() == "", "empty probe_ranks clears forced ranks and lean")


func check_arsenal() -> void:
	NEST_SCRIPT.probe_ranks(PackedStringArray())
	ARSENAL_SCRIPT.all_open = false
	# Every Arsenal unlock exists in Nest with 1 rank and has at least one child on the trunk.
	var children_of := {}
	for id: String in NEST_SCRIPT.PARENTS:
		var p: String = String(NEST_SCRIPT.PARENTS[id])
		if p != "":
			children_of[p] = int(children_of.get(p, 0)) + 1
	var trunk_ok := true
	for item_id: String in ARSENAL_SCRIPT.LOCKS:
		var nid: String = String(ARSENAL_SCRIPT.LOCKS[item_id])
		trunk_ok = trunk_ok and NEST_SCRIPT.UPGRADES.has(nid) and NEST_SCRIPT.top(nid) == 1 and int(children_of.get(nid, 0)) >= 1
	check(trunk_ok and ARSENAL_SCRIPT.LOCKS.size() == 16,
		"All 16 Arsenal unlocks exist in the Nest with 1 rank and sit on the trunk with a child")
	# The Black Mother is the first Abomination unlock in the Ossuary, ahead of the other four.
	check(NEST_SCRIPT.parent("unlock_danse") == "" and NEST_SCRIPT.parent("curse") == "unlock_danse" and NEST_SCRIPT.parent("unlock_hellmouth") == "unlock_danse"
		and NEST_SCRIPT.parent("unlock_clock") == "unlock_hellmouth" and NEST_SCRIPT.parent("unlock_ship") == "unlock_clock"
		and NEST_SCRIPT.parent("unlock_great_crow") == "unlock_ship" and NEST_SCRIPT.parent("revival") == "unlock_great_crow",
		"The Black Mother is the Ossuary root, ahead of the other four Abominations, Revival and the optional Curse")
	# Open/closed table on an empty save: 6 base Abominations and 3 base moves open; 16 locked items closed.
	var base_ok := true
	for id: String in ARSENAL_SCRIPT.BASE_ABOMINATIONS + ARSENAL_SCRIPT.BASE_MOVES:
		base_ok = base_ok and ARSENAL_SCRIPT.open(id)
	var locked_ok := true
	for id: String in ARSENAL_SCRIPT.LOCKS:
		locked_ok = locked_ok and not ARSENAL_SCRIPT.open(id)
	check(base_ok and locked_ok and ARSENAL_SCRIPT.open_count() == 0,
		"Base-set Arsenal opens starting Abominations/moves and locks all 16 unlockables")
	# Buying/forcing each unlock opens its item and leaves the rest closed.
	var single_ok := true
	for id: String in ARSENAL_SCRIPT.LOCKS:
		var nid: String = String(ARSENAL_SCRIPT.LOCKS[id])
		NEST_SCRIPT.forced = {nid: 1}
		single_ok = single_ok and ARSENAL_SCRIPT.open(id) and ARSENAL_SCRIPT.open_count() == 1
	NEST_SCRIPT.forced = {}
	check(single_ok, "Each Arsenal unlock opens its own item and nothing else")
	# Probe mode defaults to all open, --arsenal=base enforces base set, --nest=full opens everything.
	ARSENAL_SCRIPT.probe_mode(PackedStringArray())
	var probe_all: bool = ARSENAL_SCRIPT.all_open and ARSENAL_SCRIPT.open("danse") and ARSENAL_SCRIPT.open("burrow") and ARSENAL_SCRIPT.open("bloaters") and ARSENAL_SCRIPT.open("glass")
	ARSENAL_SCRIPT.probe_mode(PackedStringArray(["--arsenal=base"]))
	var probe_base: bool = not ARSENAL_SCRIPT.all_open and not ARSENAL_SCRIPT.open("danse") and not ARSENAL_SCRIPT.open("burrow") and not ARSENAL_SCRIPT.open("bloaters") and not ARSENAL_SCRIPT.open("glass")
	NEST_SCRIPT.probe_ranks(PackedStringArray(["--nest=full"]))
	var full_opens: bool = ARSENAL_SCRIPT.open_count() == ARSENAL_SCRIPT.LOCKS.size()
	NEST_SCRIPT.probe_ranks(PackedStringArray())
	ARSENAL_SCRIPT.all_open = false
	check(probe_all and probe_base and full_opens,
		"probe_mode opens all by default, respects --arsenal=base, and --nest=full opens every unlock")


func check_count_abbreviation() -> void:
	var cases := [
		[0, "0"],
		[1, "1"],
		[999, "999"],
		[1000, "1K"],
		[1049, "1K"],
		[1099, "1K"],
		[1100, "1.1K"],
		[9999, "9.9K"],
		[10000, "10K"],
		[312999, "312K"],
		[999999, "999K"],
		[1000000, "1M"],
		[1099999, "1M"],
		[1200000, "1.2M"],
		[9999999, "9.9M"],
		[10000000, "10M"],
	]
	for pair: Array in cases:
		var n := int(pair[0])
		var want := String(pair[1])
		var got := Woodcut.abbreviate_count(n)
		check(got == want, "abbreviate_count(%d) == %s (got %s)" % [n, want, got])
	var tmp_path := "user://plaag_fights_settings_%d.cfg" % OS.get_process_id()
	var s: Node = SETTINGS_SCRIPT.new()
	s.set("save_path", tmp_path)
	check(bool(s.get("leaps_break_gorge")) == false and bool(s.get("lead_count")) == true,
		"Settings defaults: leaps_break_gorge=false, lead_count=true")
	s.set("leaps_break_gorge", true)
	s.set("lead_count", false)
	s.call("save_settings")
	var s2: Node = SETTINGS_SCRIPT.new()
	s2.set("save_path", tmp_path)
	s2.call("load_settings")
	check(bool(s2.get("leaps_break_gorge")) == true and bool(s2.get("lead_count")) == false,
		"Settings round-trips leaps_break_gorge and lead_count")
	s.free()
	s2.free()
	var abs_tmp := ProjectSettings.globalize_path(tmp_path)
	if FileAccess.file_exists(abs_tmp):
		DirAccess.remove_absolute(abs_tmp)


## The loading screen loads the scene on the root's meta "loading_to" on its threads,
## changes to it and is freed by the change. No autoloads here, so no street and no
## swarm: the main scene stands in for the street.
func check_loading() -> void:
	var packed := load(LOADING_SCENE) as PackedScene
	check(packed != null, "the loading screen loads")
	if packed == null:
		return
	root.set_meta(&"loading_to", MAIN_SCENE)
	var loading := packed.instantiate()
	root.add_child(loading)
	current_scene = loading
	var gone: WeakRef = weakref(loading)
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 10000 and (gone.get_ref() != null or current_scene == null):
		await process_frame
	var to := current_scene
	check(not root.has_meta(&"loading_to"), "the loading screen takes its target off the root")
	check(gone.get_ref() == null, "the loading screen is freed once its scene is in")
	check(to != null and to.scene_file_path == MAIN_SCENE, "the loading screen changes to the scene it loaded")
	print("CHECKS_LOADING ms=%d" % (Time.get_ticks_msec() - t0))
	if to != null:
		to.queue_free()
		await process_frame


func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)
