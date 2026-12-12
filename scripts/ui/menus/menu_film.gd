## Opt-in film of the title and the Endless pause (--menu-film=title, esc, loop, story
## or pad, add ,reduced for reduced motion). Started by the Endless probe; it lives on /root
## so it outlasts the scene changes. Pictures go to PLAAG_TEST_ROOT, numbers to the log.
## The ESC film poses a run (Perks granted, a Death Toll, a Chain, a time) so the
## half has something to show; nothing is saved.
## The loop film plays the whole game once as a player would: an older save loads,
## the title, Play, the run, the ESC menu, End the run, the results, Continue onto
## the Shire (the run is counted and saved) and back to the title.
## The story film: the first Play on a new save tells the cold open alone (each beat
## filmed across its match cuts) and leads into the run; every milestone is met and
## kept through a reload; the title's quiet entry tells all eight beats back to the
## title; a press cuts on, a held press and ESC skip it back to the title.
extends Node

const TITLE := "res://scenes/ui/title.tscn"
const ENTRIES := ["Play", "Settings", "Quit"]
const STORY := "res://scenes/ui/story.tscn"
const StoryCuts := preload("res://scripts/ui/menus/story_cuts.gd")

var game: Node
var what := "title"
var reduced := false
var _ok := true


func setup(g: Node, args: PackedStringArray) -> void:
	game = g
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in args:
		if a.begins_with("--menu-film="):
			var parts := a.trim_prefix("--menu-film=").split(",")
			what = parts[0]
			reduced = parts.has("reduced")


func _ready() -> void:
	if reduced:
		Settings.set("reduce_motion", true)
	if what == "esc":
		await _esc()
	elif what == "loop":
		await _loop()
	elif what == "story":
		await _story()
	elif what == "pad":
		await _pad()
	else:
		await _title()
	print("MENU_FILM ok=", _ok)
	get_tree().quit(0 if _ok else 1)


func _say(what_: String, good: bool) -> void:
	_ok = _ok and good
	print("MENU ", "ok   " if good else "FAIL ", what_)


func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func _expose(id: String) -> void:
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	var tag := "r_" if reduced else ""
	picture.save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join(tag + id + ".jpg"), 0.9)


func _next_drawing(page: Node) -> void:
	var at: int = page.step
	var guard := 0
	while page.step == at and guard < 60:
		await get_tree().process_frame
		guard += 1


## Pictures of every drawing of the Transition's swarm (or the fade) from now until
## it has left the screen, `prefix`_00.. Returns how long input was held, in ms of
## drawings at 12 a second (the film's own pauses for the pictures not counted).
func _film_swarm(prefix: String) -> int:
	var tr: Node = get_node_or_null("/root/Transition")
	if tr == null:
		return 0
	var guard := 0
	while not tr.is_running() and guard < 30:
		await get_tree().process_frame
		guard += 1
	var k := 0
	var held_drawings := 0
	var last := ""
	var t0 := Time.get_ticks_msec()
	while tr.is_running() and k < 24 and Time.get_ticks_msec() - t0 < 8000:
		var now := "%s %d" % [tr._phase, tr._drawing]
		if now != last or reduced:
			last = now
			if tr.is_busy():
				held_drawings += 1
			await _expose("%s_%02d" % [prefix, k])
			k += 1
			if reduced:
				await _wait(0.03)
		else:
			await get_tree().process_frame
	print("MENU swarm %s: %d pictures, input held %d drawings" % [prefix, k, held_drawings])
	return int(held_drawings * 1000.0 / 12.0) if not reduced else 240


# ---------------------------------------------------------------------- the title
func _title() -> void:
	Settings.set("story_seen", true)   # Play goes straight onto the Shire here
	await _wait(0.5)
	get_tree().change_scene_to_file(TITLE)
	await get_tree().process_frame
	await get_tree().process_frame
	var title: Control = get_tree().current_scene
	_say("the title is the scene", title != null and title.scene_file_path == TITLE)
	if title == null or title.get("page") == null:
		_say("the title builds its page", false)
		return
	var page: Node2D = title.page
	var began := Time.get_ticks_msec()
	while not page.ready_art and Time.get_ticks_msec() - began < 8000:
		await get_tree().process_frame
	print("MENU title art printed in %d ms, rats=%d" % [Time.get_ticks_msec() - began, page._x.size()])
	_say("the title's art is printed", page.ready_art)
	_say("the title offers the one game", title.get_script().ENTRIES == ENTRIES)
	await _wait(0.25)
	await _expose("title_00_eyes")
	await _wait(0.6)
	await _expose("title_01_fading")
	await _wait(1.2)
	await _expose("title_02_rest")
	# frame time at rest, over two seconds
	var frames: Array[float] = []
	var heap: Array[float] = []
	var last := Time.get_ticks_usec()
	var until := Time.get_ticks_msec() + 2000
	var seen := -1
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		frames.append((now - last) / 1000.0)
		last = now
		if page.step != seen:
			seen = page.step
			heap.append(page.draw_usec / 1000.0)
	frames.sort()
	heap.sort()
	var total := 0.0
	for f in frames:
		total += f
	print("MENU_TITLE_FRAME frames=%d avg_ms=%.2f p95_ms=%.2f worst_ms=%.2f heap_draw_p50_ms=%.2f heap_draw_worst_ms=%.2f process_ms=%.2f" % [
		frames.size(), total / frames.size(), frames[floori((frames.size() - 1) * 0.95)], frames[-1],
		heap[heap.size() / 2], heap[-1], Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0])
	await _next_drawing(page)
	await _expose("title_03_rest_b")
	await _next_drawing(page)
	await _next_drawing(page)
	await _expose("title_04_rest_c")
	# eight drawings in a row, for the pace of the hill
	for k in 8:
		await _next_drawing(page)
		await _expose("title_05_beat_%d" % k)
	# moving through the menu
	for i in range(1, title._buttons.size()):
		title._buttons[i].grab_focus()
		_say("focus on %s" % ENTRIES[i], title.focus == i)
		await _next_drawing(page)
		await _next_drawing(page)
		await _expose("title_1%d_focus_a" % i)
		await _wait(0.6)
		await _expose("title_1%d_focus_b" % i)
		await _wait(0.8)
		await _expose("title_1%d_focus_c" % i)
	# Settings, forward behind the swarm and back again
	title._buttons[1].grab_focus()
	await _wait(0.3)
	title.choose(1)
	var held := await _film_swarm("title_40_settings_open")
	_say("opening Settings holds input no more than 0.5 s", held < 500)
	await _wait(0.6)
	var panel: Node = title._settings_panel
	_say("Settings opens", panel != null and is_instance_valid(panel) and panel.is_inside_tree())
	await _expose("title_50_settings")
	if panel != null and panel.has_method("close"):
		panel.call("close")
	held = await _film_swarm("title_60_settings_close")
	_say("closing Settings holds input no more than 0.5 s", held < 500)
	await _wait(0.4)
	_say("Settings closes to the title", title._settings_panel == null and title.focus == 1)
	title._buttons[0].grab_focus()
	await _wait(1.4)
	await _expose("title_20_play_before")
	# Play: the crows go up and the swarm brings the Shire in (story_seen is set
	# above, so it is not the first Play)
	title.choose(0)
	held = await _film_swarm("title_21_play")
	_say("Play holds input no more than 0.5 s", held < 500)
	var shire: String = Run.SHIRE_SCENE
	var through: bool = await _until_scene(shire)
	await _wait(0.3)
	await _expose("title_32_shire")
	_say("Play opens the Shire", through)


# ---------------------------------------------------------------------- the ESC menu
func _esc() -> void:
	var tree := get_tree()
	game.next_hand = INF
	game._spawner._next_hunt = INF
	game.church.next = game.church.HOURS.size()
	while game.director.elapsed < 2.0 or tree.paused:
		if game.picker.visible and not game.picker.closing:
			game.picker.select("")
		await tree.process_frame
	# a run to show
	var given := 0
	for id: String in game.perks:
		var p: PerkDef = game.perks[id]
		if p.cursed or p.prerequisite != "" or given >= 11:
			continue
		game.grant_perk(id)
		if given % 3 == 0 and p.max_stacks > 1:
			game.grant_perk(id)
		given += 1
	game.director.dead_count = 1349
	game.director.elapsed = 754.0
	if game.chain != null and "longest" in game.chain:
		game.chain.longest = 23
	var settle := Time.get_ticks_msec() + 2500
	while Time.get_ticks_msec() < settle or game.picker.visible or tree.paused:
		if game.picker.visible and not game.picker.closing:
			var offers: Array = game.picker.offers
			game.picker.select(offers[0].id if not offers.is_empty() else "")
		await tree.process_frame
		if Time.get_ticks_msec() > settle + 8000:
			break
	await _expose("esc_00_street")
	var hud: Node = game.get_node("HUD")
	var menu: Control = hud._pause
	_say("Endless pauses on the gnawed half", menu.get_script() == preload("res://scripts/ui/menus/gnaw_menu.gd"))
	var pressed := Time.get_ticks_msec()
	hud.open_pause()
	_say("the street is frozen", tree.paused)
	await _expose("esc_01_open_0")
	if not reduced:
		for k in 6:
			var at: int = menu._step
			while menu._step == at:
				await tree.process_frame
			await _expose("esc_0%d_open_%d" % [k + 2, k + 1])
	print("MENU esc open %d ms" % (Time.get_ticks_msec() - pressed))
	await _wait(0.5)
	await _expose("esc_10_rest_a")
	await _wait(0.25)
	await _expose("esc_11_rest_b")
	await _wait(0.6)
	await _expose("esc_12_rest_c")
	# six drawings running at rest, so the swarm's eyes are seen blinking
	for k in 6:
		var at: int = menu._step
		while menu._step == at:
			await tree.process_frame
		await _expose("esc_17_beat_%d" % k)
	# each item in focus, unarmed
	menu._buttons[3].grab_focus()
	await _wait(0.35)
	await _expose("esc_16_focus_quit")
	menu._buttons[2].grab_focus()
	await _wait(0.35)
	await _expose("esc_15_focus_endrun")
	menu._buttons[2].pressed.emit()
	await _wait(0.3)
	await _expose("esc_13_armed")
	_say("End the run asks twice", menu.visible and menu._armed == 2)
	menu._buttons[1].grab_focus()
	await _wait(0.3)
	await _expose("esc_14_settings_focus")
	menu._buttons[0].grab_focus()
	await _wait(0.4)
	var closing := Time.get_ticks_msec()
	menu.close()
	if not reduced:
		for k in 4:
			var at: int = menu._step
			while menu._step == at and menu.visible:
				await tree.process_frame
			await _expose("esc_2%d_resume_%d" % [k, k + 1])
	while menu.visible and Time.get_ticks_msec() - closing < 3000:
		await tree.process_frame
	print("MENU esc resume %d ms" % (Time.get_ticks_msec() - closing))
	await _wait(0.3)
	await _expose("esc_30_after")
	_say("Resume runs the street again", not tree.paused and not menu.visible)
	# Settings from the ESC menu, and back; then Quit to the title, the swarm running back
	hud.open_pause()
	await _wait(1.0)
	menu._buttons[1].grab_focus()
	menu._choose(1)
	await _film_swarm("esc_40_settings_open")
	await _wait(0.4)
	await _expose("esc_50_settings")
	var panel: Node = menu._settings_panel
	_say("Settings opens over the frozen street", panel != null and panel != menu and is_instance_valid(panel) and tree.paused)
	if panel != null and panel != menu and is_instance_valid(panel):
		await _film_settings(panel, "esc_5")
	if panel != null and panel.has_method("close"):
		panel.call("close")
	await _film_swarm("esc_60_settings_close")
	await _wait(0.3)
	_say("Settings closes to the ESC menu", menu._settings_panel == null and menu.visible)
	menu._choose(3)
	await _wait(0.3)
	await _expose("esc_70_quit_armed")
	menu._choose(3)
	await _film_swarm("esc_71_quit")
	var t0 := Time.get_ticks_msec()
	while not (get_tree().current_scene != null and get_tree().current_scene.scene_file_path == TITLE) and Time.get_ticks_msec() - t0 < 10000:
		await tree.process_frame
	await _wait(0.6)
	await _expose("esc_80_title")
	_say("Quit goes back to the title", get_tree().current_scene != null and get_tree().current_scene.scene_file_path == TITLE and not tree.paused)


## Each part of the Settings page in focus (a slider, a toggle, the pigments, Back, a
## Palette swatch, its hex field, a strip, Reset), then the colour picker open on the
## Red row with each of its two fields in focus. Nothing is changed.
func _film_settings(panel: Node, prefix: String) -> void:
	var controls: Dictionary = panel._controls
	var inks: Array = (panel._inks as Dictionary).values()
	var shots: Array = [
		["1_slider", controls.get("hud_scale")],
		["2_toggle", controls.get("damage_numbers")],
		["3_inks", inks[1] if inks.size() > 1 else null],
		["4_back", panel._back],
		["5_swatch", panel._pal_swatches.get("palette_ink")],
		["6_hex", panel._pal_hexes.get("palette_bone")],
		["7_strip", (panel._pal_sliders.get("palette_red", []) as Array)[1] if panel._pal_sliders.has("palette_red") else null],
		["8_reset", panel._reset],
	]
	for s: Array in shots:
		var c: Control = s[1]
		if c == null or not is_instance_valid(c):
			_say("Settings has its %s" % s[0], false)
			continue
		c.grab_focus()
		await _wait(0.35)
		await _expose("%s%s_settings" % [prefix, s[0]])
	var swatch: Control = panel._pal_swatches.get("palette_red")
	if swatch == null:
		return
	swatch.grab_focus()
	await _wait(0.2)
	panel._toggle_picker("palette_red")
	await _wait(0.35)
	_say("the colour picker opens on a Palette row", panel._picker_key == "palette_red" and (panel._picker_sv as Control).has_focus())
	await _expose("%s9_picker_sv" % prefix)
	(panel._picker_hue as Control).grab_focus()
	await _wait(0.35)
	await _expose("%s9_picker_hue" % prefix)
	panel._close_picker()
	await _wait(0.2)
	_say("the colour picker closes to its swatch", panel._picker_key == "" and swatch.has_focus())


# ---------------------------------------------------------------------- the loop
## The telling again, as the Starstone on the Shire tells it (the title's quiet
## entry went there, docs/adr/0011), but back to the title for this film.
func _tell_again() -> void:
	get_tree().root.set_meta(&"story_after", "title")
	Run.go(STORY, true)


func _scene_is(path: String) -> bool:
	return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == path


func _until_scene(path: String, limit_ms := 15000) -> bool:
	var t0 := Time.get_ticks_msec()
	while not _scene_is(path) and Time.get_ticks_msec() - t0 < limit_ms:
		await get_tree().process_frame
	await _wait(0.3)
	return _scene_is(path)


## Lets the run play for `seconds`, taking the first offer of every picker.
func _play_on(game_: Node, seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		var picker: Variant = game_.get("picker") if is_instance_valid(game_) else null
		if picker != null and picker.visible and not picker.closing:
			var offers: Array = picker.offers
			picker.select(offers[0].id if not offers.is_empty() else "")
		await get_tree().process_frame


func _loop() -> void:
	# A save written by the game before it was one: the Year, the District, Upgrade
	# Tree levels and best Rounds beside the wallet and the Nest's ranks.
	var old := ConfigFile.new()
	old.set_value("run", "version", 2)
	old.set_value("run", "year", 1351)
	old.set_value("run", "pestilence", 17)
	old.set_value("run", "bones", 40)
	old.set_value("run", "rounds_played", 5)
	old.set_value("run", "district", "merchant")
	old.set_value("run", "levels", {"rat_speed_1": 2})
	old.set_value("run", "beaten", {"slums": true})
	old.set_value("run", "best_stats", {"slums": {"outcry": 1.0}})
	old.set_value("mode", "progress", {"start": 1})
	old.save(Run.save_path)
	Run.load_run()
	_say("an older save loads its wallet and Nest ranks", Run.bones == 40 and Run.pestilence == 17 and int(Run.mode_progress.get("start", 0)) == 1 and Run.rounds_played == 5)
	var played := Run.rounds_played
	await _wait(0.5)
	get_tree().change_scene_to_file(TITLE)
	_say("the title opens", await _until_scene(TITLE))
	var title: Control = get_tree().current_scene
	var began := Time.get_ticks_msec()
	while not title.page.ready_art and Time.get_ticks_msec() - began < 8000:
		await get_tree().process_frame
	await _wait(1.0)
	await _expose("loop_00_title")
	Settings.set("story_seen", false)
	title.choose(0)
	await _film_swarm("loop_001_play")
	_say("the first Play tells the story first", await _until_scene(STORY))
	await _wait(2.0)
	await _expose("loop_002_story")
	await _cancel()
	await _film_swarm("loop_003_story_skipped")
	_say("Play opens a run", await _until_scene(Run.config.round_scene))
	_say("the story is told once", bool(Settings.get("story_seen")))
	var round_: Node = get_tree().current_scene
	var lives := "--loop-mortal" not in OS.get_cmdline_user_args()
	if lives:
		round_._rat.god_mode = true  # the film ends the run itself, from the ESC menu
	await _play_on(round_, 6.0)
	print("MENU loop: the Lead Rat %s after %.1f s of play" % ["is alive" if not round_._rat.is_dead else "died", round_.director.elapsed])
	await _expose("loop_01_run")
	var hud: Node = round_.get_node("HUD")
	hud.open_pause()
	await _wait(1.2)
	await _expose("loop_02_esc")
	var menu: Control = hud._pause
	_say("ESC opens the gnawed pause", not lives or get_tree().paused and menu.visible)
	menu._choose(2)
	await _wait(0.4)
	await _expose("loop_03_esc_armed")
	menu._choose(2)
	var results: Control = hud._results
	var t0 := Time.get_ticks_msec()
	while not results.visible and Time.get_ticks_msec() - t0 < 20000:
		await get_tree().process_frame
	_say("ending the run shows the results", results.visible)
	await _wait(1.0)
	await _expose("loop_04_results")
	results.skip()
	await _wait(0.5)
	await _expose("loop_05_results_tallied")
	results._on_continue_pressed()
	await _film_swarm("loop_051_to_shire")
	_say("Continue goes back to the Shire", await _until_scene(Run.SHIRE_SCENE))
	_say("the run is counted", Run.rounds_played == played + 1)
	var saved := ConfigFile.new()
	_say("the run is saved", saved.load(Run.save_path) == OK and int(saved.get_value("run", "rounds_played", -1)) == played + 1 and not saved.has_section_key("run", "year"))
	await _wait(1.5)
	await _expose("loop_06_shire")
	get_tree().change_scene_to_file(TITLE)
	_say("back at the title", await _until_scene(TITLE))
	await _wait(1.5)
	await _expose("loop_07_title_again")


# ---------------------------------------------------------------------- the pad
## A pad alone, with real joypad events as a Steam Deck sends them: the d-pad and
## the stick move the title's focus, A chooses, B backs out of Settings. A tap on the
## page's ground takes the focus first (the Deck's screen is a mouse), and A must still
## work. Then the Shire (the stick walks, RT gnaws the threshold through) and the run
## (the stick walks, Start pauses, B unpauses).
func _pad() -> void:
	Settings.set("story_seen", true)
	Run.first_night_done = true
	Run.shire_at = "town"
	for a: String in ["ui_accept", "ui_cancel", "ui_up", "ui_down", "ui_left", "ui_right"]:
		var on_pad: Array = InputMap.action_get_events(a).filter(func(e: InputEvent) -> bool:
			return e is InputEventJoypadButton or e is InputEventJoypadMotion)
		print("MENU pad %s: %s" % [a, ", ".join(on_pad.map(func(e: InputEvent) -> String: return e.as_text()))])
		_say("%s has a pad binding" % a, not on_pad.is_empty())
	await _wait(0.5)
	get_tree().change_scene_to_file(TITLE)
	_say("the title opens", await _until_scene(TITLE))
	var title: Control = get_tree().current_scene
	var began := Time.get_ticks_msec()
	while not title.page.ready_art and Time.get_ticks_msec() - began < 8000:
		await get_tree().process_frame
	await _wait(1.0)
	var view := get_viewport()
	_say("Play has the focus at the start", view.gui_get_focus_owner() == title._buttons[0])
	await _pad_button(JOY_BUTTON_DPAD_DOWN)
	_say("the d-pad moves the focus down", title.focus == 1)
	await _pad_stick(JOY_AXIS_LEFT_Y, 1.0)
	_say("the stick moves the focus down", title.focus == 2)
	await _pad_button(JOY_BUTTON_DPAD_UP)
	_say("the d-pad moves the focus up", title.focus == 1)
	await _expose("pad_00_title_settings_lit")
	# A tap on the black beside the words, as the Deck's screen sends it.
	await _tap(view.get_visible_rect().size * Vector2(0.75, 0.85))
	print("MENU pad: after a tap on the ground the focus is on ", view.gui_get_focus_owner())
	view.gui_release_focus()
	await _pad_button(JOY_BUTTON_A)
	_say("with the focus gone, A still chooses the lit word", await _until(func() -> bool:
		return title._settings_panel != null and is_instance_valid(title._settings_panel) and title._settings_panel.is_inside_tree(), 5000))
	var panel: Node = title._settings_panel
	await _wait(1.2)
	var rows: Array = panel.get("_rows") if panel != null else []
	var screen := Rect2(Vector2.ZERO, view.get_visible_rect().size)
	var off: Array[String] = []
	if panel != null:
		for c: Control in panel.find_children("*", "Control", true, false):
			if c.is_visible_in_tree() and c.focus_mode != Control.FOCUS_NONE and not screen.encloses(c.get_global_rect()):
				off.append(str(c.name))
	_say("every Settings control is on the screen %s %s" % [screen.size, ", ".join(off)], panel != null and off.is_empty())
	var row := view.gui_get_focus_owner()
	_say("Settings takes the pad's focus", row != null and rows.has(row))
	await _pad_button(JOY_BUTTON_DPAD_DOWN)
	_say("the d-pad moves through Settings", view.gui_get_focus_owner() != row and view.gui_get_focus_owner() != null)
	await _expose("pad_01_settings")
	view.gui_release_focus()
	await _pad_button(JOY_BUTTON_DPAD_DOWN)
	_say("a pad gives Settings its focus back", rows.has(view.gui_get_focus_owner()))
	await _pad_button(JOY_BUTTON_B)
	_say("B closes Settings", await _until(func() -> bool: return title._settings_panel == null, 5000))
	await _wait(0.6)
	_say("back on Settings", title.focus == 1 and view.gui_get_focus_owner() == title._buttons[1])
	await _pad_button(JOY_BUTTON_DPAD_UP)
	await _pad_button(JOY_BUTTON_A)
	_say("A on Play leaves the title", title.leaving)
	_say("Play opens the Shire", await _until_scene(Run.SHIRE_SCENE))
	var shire: Node = get_tree().current_scene
	await _until(func() -> bool: return shire.is_processing() and shire.revealing == "" and shire.ravaging == "", 15000)
	await _wait(1.0)
	var rat: Node3D = shire._rat
	var from := rat.global_position
	await _pad_stick(JOY_AXIS_LEFT_X, -1.0, 0.5)
	var walked := rat.global_position.distance_to(from)
	print("MENU pad: the stick walked the Lead Rat %.2f m on the Shire" % walked)
	_say("the stick walks the Lead Rat on the Shire", walked > 0.5)
	await _pad_stick(JOY_AXIS_LEFT_X, 1.0, 0.5)
	await _wait(0.3)
	print("MENU pad: on the Shire the Lead Rat stands at '%s'" % shire.over)
	await _expose("pad_02_shire")
	# The plate says "Hold R stick to enter": the right stick, tilted any way, gnaws.
	_pad_axis(JOY_AXIS_RIGHT_Y, -1.0)
	await _wait(0.6)
	var bitten: float = float(shire.gnawed)
	_pad_axis(JOY_AXIS_RIGHT_Y, 0.0)
	_say("the right stick gnaws the threshold too (%.0f%% in 0.6 s)" % (bitten * 100.0), bitten > 0.1)
	_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	var broke: bool = await _until(func() -> bool: return shire.broke != "", 6000)
	_pad_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_say("RT gnaws the threshold through", broke)
	_say("the threshold opens a run", await _until_scene(Run.config.round_scene, 25000))
	var round_: Node = get_tree().current_scene
	round_._rat.god_mode = true
	await _play_on(round_, 4.0)
	from = round_._rat.global_position
	await _pad_stick(JOY_AXIS_LEFT_X, 1.0, 0.8)
	walked = round_._rat.global_position.distance_to(from)
	print("MENU pad: the stick walked the Lead Rat %.2f m in the run" % walked)
	_say("the stick walks the Lead Rat in the run", walked > 0.5)
	# The right stick alone sends the Adults: a circle that glides out to where it
	# points, no faster than SURGE_PAD_GLIDE, and home again when let go.
	var lead: Node3D = round_._rat
	_say("the swarm is home with the right stick at rest", not bool(lead.surging))
	_pad_axis(JOY_AXIS_RIGHT_X, 1.0)
	await _wait(0.25)
	var early: float = (lead.pad_circle as Vector3).length()
	_say("the right stick alone Surges", bool(lead.surging))
	var k: float = lead.pad_scale()
	_say("the circle glides, not jumps (%.1f m in a quarter second)" % early, early > 0.5 and early <= float(lead.SURGE_PAD_GLIDE) * k * 0.25 + 0.6)
	await _wait(2.2)
	var reach: float = (lead.pad_circle as Vector3).length()
	var point: Vector3 = lead.surge_point
	_say("held, the circle stands at the stick's reach (%.1f m of %.1f)" % [reach, float(lead.SURGE_PAD_REACH) * k], absf(reach - float(lead.SURGE_PAD_REACH) * lead.pad_scale()) < 0.6 and is_finite(point.x))
	# Drawn back as over a great Colony, the stick reaches as far across the screen.
	var cam: Camera3D = get_viewport().get_camera_3d()
	cam.set_process(false)
	var was := cam.size
	cam.size = 39.0
	await _wait(2.6)
	var far: float = (lead.pad_circle as Vector3).length()
	var share_near := reach / was
	var share_far := far / cam.size
	_say("drawn back to a 39 m view, the circle reaches as far across it (%.2f of the view against %.2f)" % [share_far, share_near], absf(share_far - share_near) < 0.05)
	cam.size = was
	cam.set_process(true)
	await _wait(2.6)
	await _expose("pad_03_run_circle")
	_pad_axis(JOY_AXIS_RIGHT_X, 0.6)
	await _wait(1.6)
	var fine: float = (lead.pad_circle as Vector3).length()
	_say("half a tilt sets it near, not at the edge (%.1f m)" % fine, fine > 1.0 and fine < float(lead.SURGE_PAD_REACH) * lead.pad_scale() * 0.45)
	_pad_axis(JOY_AXIS_RIGHT_X, 0.0)
	_say("let go, the circle comes home and the Adults with it", await _until(func() -> bool: return not bool(lead.surging), 4000))
	var colony: Node = round_._colony
	var bite: float = float(lead._bite.chunk)
	print("MENU pad: the Lead Rat bites %.1f, an Adult %.1f; Ratters (gain 1.05) die in %.1f of its Bites" % [bite, float(colony.bite_chunk), 100.0 / (bite * 1.05)])
	_say("the Lead Rat bites well over the Adults", bite >= float(colony.bite_chunk) + 14.0)
	await _expose("pad_03_run")
	await _pad_button(JOY_BUTTON_START)
	await _wait(1.2)
	var hud: Node = round_.get_node("HUD")
	var menu: Control = hud._pause
	_say("Start pauses the run", get_tree().paused and menu != null and menu.visible)
	var lit: int = menu.focus if menu != null else -1
	await _pad_button(JOY_BUTTON_DPAD_DOWN)
	_say("the d-pad moves through the pause", menu != null and menu.focus != lit)
	await _expose("pad_04_pause")
	await _pad_button(JOY_BUTTON_B)
	_say("B unpauses", await _until(func() -> bool: return not get_tree().paused, 5000))


func _pad_button(button: JoyButton) -> void:
	for down: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = down
		e.pressure = 1.0 if down else 0.0
		Input.parse_input_event(e)
		await get_tree().process_frame
		await get_tree().process_frame


func _pad_axis(axis: JoyAxis, value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	Input.parse_input_event(e)


## Tilts a stick for `hold` seconds and lets it back.
func _pad_stick(axis: JoyAxis, value: float, hold := 0.12) -> void:
	_pad_axis(axis, value)
	await _wait(hold)
	_pad_axis(axis, 0.0)
	await get_tree().process_frame
	await get_tree().process_frame


func _tap(at: Vector2) -> void:
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = at
		e.global_position = at
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame


# ---------------------------------------------------------------------- the telling
func _press(down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_SPACE
	e.physical_keycode = KEY_SPACE
	e.pressed = down
	Input.parse_input_event(e)


func _cancel() -> void:
	var e := InputEventAction.new()
	e.action = &"ui_cancel"
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().process_frame
	var up := InputEventAction.new()
	up.action = &"ui_cancel"
	up.pressed = false
	Input.parse_input_event(up)


## Waits until `cond` holds or `limit_ms` passes; true when it held.
func _until(cond: Callable, limit_ms := 15000) -> bool:
	var t0 := Time.get_ticks_msec()
	while not cond.call() and Time.get_ticks_msec() - t0 < limit_ms:
		await get_tree().process_frame
	return cond.call()


func _story_scene() -> Node:
	var s := get_tree().current_scene
	return s if s != null and s.scene_file_path == STORY else null


## Films the telling `story` from beat `from` to its end: for each beat the cut's first
## drawing, `shots` more spread over its drawings and its last drawing before the
## cut, so each match cut is seen from both sides. Time runs at FILM_PACE meanwhile so
## the pictures fall on the drawings. Returns the beats seen.
const FILM_PACE := 0.3


func _film_telling(story: Node, prefix: String, shots: int, from := 0) -> Array:
	var seen := []
	Engine.time_scale = FILM_PACE
	for i in range(from, story.beats.size()):
		var name_: String = story.beats[i]
		var began := Time.get_ticks_msec()
		if not await _until(func() -> bool: return not is_instance_valid(story) or story.done or story.index >= i, 20000):
			_say("beat %s prints" % name_, false)
			break
		if not is_instance_valid(story) or story.done or story.index != i:
			break
		print("MENU telling beat %s on the page after %d ms" % [name_, Time.get_ticks_msec() - began])
		seen.append(name_)
		var tag := "%s_%02d_%s" % [prefix, i, name_]
		await _expose(tag + "_a_cut")
		var frames: int = StoryCuts.BEATS[name_]["frames"].size()
		for k in shots:
			var at := int(float(frames - 1) * float(k + 1) / float(shots + 1))
			await _until(func() -> bool: return not is_instance_valid(story) or story.index != i or story.step >= at or reduced, 8000)
			if not is_instance_valid(story) or story.index != i:
				break
			await _expose("%s_b%d_%02d" % [tag, k, story.drawing()])
		await _until(func() -> bool: return not is_instance_valid(story) or story.index != i or story.step >= frames - 1, 8000)
		if is_instance_valid(story) and story.index == i:
			await _expose(tag + "_z_last")
	Engine.time_scale = 1.0
	return seen


func _story() -> void:
	Settings.set("story_seen", false)
	await _wait(0.5)
	get_tree().change_scene_to_file(TITLE)
	_say("the title opens", await _until_scene(TITLE))
	var title: Control = get_tree().current_scene
	await _until(func() -> bool: return title.page.ready_art, 8000)
	await _wait(2.2)
	_say("the title offers Play, Settings and Quit", title.get_script().ENTRIES == ENTRIES)
	title._buttons[0].grab_focus()
	await _wait(0.4)
	# The first Play on a new save: the cold open alone, then the run.
	_say("a new save has met no beat", Run.telling.is_empty())
	var t0 := Time.get_ticks_msec()
	title.choose(0)
	await _film_swarm("story_01_play")
	_say("the first Play opens the telling", await _until_scene(STORY))
	var story: Node = _story_scene()
	if story == null:
		return
	var saved := ConfigFile.new()
	_say("the telling is saved as seen", saved.load(Settings.PATH) == OK and bool(saved.get_value("settings", "story_seen", false)))
	_say("the cold open is its three beats", story.beats == ["star", "mud", "bite"])
	var seen := await _film_telling(story, "story_1", 3 if not reduced else 1)
	_say("the cold open is told whole", seen == ["star", "mud", "bite"])
	await _until(func() -> bool: return story.done, 12000)
	print("MENU cold open told in %d ms" % (Time.get_ticks_msec() - t0))
	await _film_swarm("story_19_into_run")
	_say("the telling leads into the run", await _until_scene(Run.config.round_scene))
	await _wait(0.6)
	await _expose("story_19_run")
	# Every milestone met: each earned beat is kept through a reload.
	for b: String in Run.TELLING_BEATS:
		Run.earn(b)
	Run.load_run()
	_say("every met beat is kept after a reload", Run.telling.size() == Run.TELLING_BEATS.size())
	# The title's quiet entry tells it again with every beat earned, back to the title.
	get_tree().change_scene_to_file(TITLE)
	_say("back at the title", await _until_scene(TITLE))
	title = get_tree().current_scene
	await _until(func() -> bool: return title.page.ready_art, 8000)
	await _wait(1.5)
	t0 = Time.get_ticks_msec()
	_tell_again()
	await _film_swarm("story_20_again")
	_say("the quiet entry tells it again", await _until_scene(STORY))
	story = _story_scene()
	if story == null:
		return
	_say("with every beat earned it tells all eight in story order", story.beats == StoryCuts.ORDER)
	# the first beats filmed; a press shows the mud's line whole, the next cuts
	seen = await _film_telling(story, "story_2", 3 if not reduced else 1)
	_say("the full telling is told whole", seen == StoryCuts.ORDER)
	await _until(func() -> bool: return story.done, 12000)
	print("MENU full telling told in %d ms" % (Time.get_ticks_msec() - t0))
	await _film_swarm("story_29_back")
	_say("the telling told again goes back to the title", await _until_scene(TITLE))
	# Once more: a press goes on, a held press skips.
	title = get_tree().current_scene
	await _until(func() -> bool: return title.page.ready_art, 8000)
	await _wait(1.0)
	_tell_again()
	_say("the quiet entry opens it once more", await _until_scene(STORY))
	story = _story_scene()
	if story == null:
		return
	await _until(func() -> bool: return story.index == 0, 8000)
	await _wait(0.6)
	_press(true)
	await get_tree().process_frame
	_press(false)
	_say("a press cuts to the next beat", await _until(func() -> bool: return story.index == 1, 4000))
	await _expose("story_30_pressed_on")
	await _wait(0.6)
	_press(true)
	await _wait(0.35)
	await _expose("story_31_held")
	var held_from := Time.get_ticks_msec()
	_say("holding a press skips the telling", await _until(func() -> bool: return story.done, 3000))
	print("MENU story hold skipped after %d ms more" % (Time.get_ticks_msec() - held_from))
	_press(false)
	await _film_swarm("story_32_back")
	_say("the held telling goes back to the title", await _until_scene(TITLE))
	title = get_tree().current_scene
	await _until(func() -> bool: return title.page.ready_art, 8000)
	await _wait(1.0)
	_tell_again()
	_say("the quiet entry opens it again", await _until_scene(STORY))
	story = _story_scene()
	if story == null:
		return
	await _until(func() -> bool: return story.index == 0, 8000)
	await _wait(0.8)
	await _cancel()
	_say("ESC skips the telling", await _until(func() -> bool: return story.done, 2000))
	_say("ESC goes back to the title", await _until_scene(TITLE))
	title = get_tree().current_scene
	await _wait(1.2)
	await _expose("story_80_title")
	_say("Play now goes straight into the run", not bool(title.get("leaving")) and bool(Settings.get("story_seen")))