## Opt-in film of the title and the Endless pause (--menu-film=title, esc, loop or story,
## add ,reduced for reduced motion). Started by the Endless probe; it lives on /root
## so it outlasts the scene changes. Pictures go to PLAAG_TEST_ROOT, numbers to the log.
## The ESC film poses a run (Perks granted, a Death Toll, a Chain, a time) so the
## half has something to show; nothing is saved.
## The loop film plays the whole game once as a player would: an older save loads,
## the title, Play, the run, the ESC menu, End the run, the results, Continue into
## the Nest (the run is counted and saved) and back to the title.
## The story film: the first Play shows the telling's eight plates (each filmed at its
## drawings), a press goes on a plate, the last plate leads into the run; then the
## title's quiet entry shows it again, a held press and ESC skip it back to the title.
extends Node

const TITLE := "res://scenes/ui/title.tscn"
const ENTRIES := ["Play", "The Nest", "Settings", "Quit"]
const STORY := "res://scenes/ui/story.tscn"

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
	Settings.set("story_seen", true)   # Play goes straight into the run here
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
	for i in [1, 2, 3]:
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
	title._buttons[2].grab_focus()
	await _wait(0.3)
	title.choose(2)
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
	_say("Settings closes to the title", title._settings_panel == null and title.focus == 2)
	title._buttons[0].grab_focus()
	await _wait(1.4)
	await _expose("title_20_play_before")
	# Play: the crows go up and the swarm brings the run in
	title.choose(0)
	held = await _film_swarm("title_21_play")
	_say("Play holds input no more than 0.5 s", held < 500)
	await _wait(0.6)
	await _expose("title_32_run")
	_say("Play opens the Endless round", get_tree().current_scene != null and get_tree().current_scene.scene_file_path == Run.config.round_scene)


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
	await _film_swarm("loop_051_to_nest")
	_say("Continue opens the Nest", await _until_scene(Run.config.nest_scene))
	_say("the run is counted", Run.rounds_played == played + 1)
	var saved := ConfigFile.new()
	_say("the run is saved", saved.load(Run.save_path) == OK and int(saved.get_value("run", "rounds_played", -1)) == played + 1 and not saved.has_section_key("run", "year"))
	await _wait(1.5)
	await _expose("loop_06_nest")
	get_tree().current_scene.choose("back")
	await _film_swarm("loop_061_to_title")
	_say("the Nest goes back to the title", await _until_scene(TITLE))
	await _wait(1.5)
	await _expose("loop_07_title_again")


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


## Films plate `n` of the telling: its fade-in, then a picture every `every`
## drawings while it stands, `shots` of them.
func _film_plate(story: Node, n: int, shots: int, every: int) -> void:
	var tag := "story_%d" % (n + 1)
	var began := Time.get_ticks_msec()
	_say("plate %d prints" % (n + 1), await _until(func() -> bool: return is_instance_valid(story) and story.plate == n and story._phase != "wait", 12000))
	print("MENU story plate %d printed in %d ms" % [n + 1, Time.get_ticks_msec() - began])
	await _until(func() -> bool: return story._alpha >= 0.45, 4000)
	await _expose(tag + "_0_fading")
	await _until(func() -> bool: return story._phase == "stand", 4000)
	for k in shots:
		if not is_instance_valid(story) or story.plate != n or story._phase == "out":
			break
		var at: int = story.step
		while is_instance_valid(story) and story.step < at + every and story.plate == n:
			await get_tree().process_frame
		if is_instance_valid(story) and story.plate == n and story._phase != "out":
			await _expose("%s_%d_%02d" % [tag, 1, k])


func _story() -> void:
	Settings.set("story_seen", false)
	await _wait(0.5)
	get_tree().change_scene_to_file(TITLE)
	_say("the title opens", await _until_scene(TITLE))
	var title: Control = get_tree().current_scene
	await _until(func() -> bool: return title.page.ready_art, 8000)
	await _wait(2.2)
	title._buttons[4].grab_focus()
	await _wait(0.6)
	await _expose("story_00_title_quiet_entry")
	_say("the quiet entry is under Quit", title.focus == 4 and title.get_script().ENTRIES == ENTRIES)
	title._buttons[0].grab_focus()
	await _wait(0.4)
	# The first Play: the telling, then the run.
	var t0 := Time.get_ticks_msec()
	title.choose(0)
	await _film_swarm("story_01_play")
	_say("the first Play opens the telling", await _until_scene(STORY))
	var story: Node = _story_scene()
	if story == null:
		return
	var saved := ConfigFile.new()
	_say("the telling is saved as seen", saved.load(Settings.PATH) == OK and bool(saved.get_value("settings", "story_seen", false)))
	# Each plate stands 3 to 4.2 s (36 to 50 drawings): the shots fit inside the stand.
	await _film_plate(story, 0, 4 if not reduced else 2, 8 if not reduced else 14)
	await _film_plate(story, 1, 3 if not reduced else 1, 10 if not reduced else 20)
	await _film_plate(story, 2, 3 if not reduced else 1, 8 if not reduced else 20)
	# a press goes on to the next plate
	await _wait(0.4)
	var pressed := Time.get_ticks_msec()
	_press(true)
	await get_tree().process_frame
	_press(false)
	_say("a press goes on to the next plate", await _until(func() -> bool: return story.plate == 3, 3000))
	print("MENU story press to next plate %d ms" % (Time.get_ticks_msec() - pressed))
	await _film_plate(story, 3, 4 if not reduced else 1, 7 if not reduced else 20)
	await _film_plate(story, 4, 4 if not reduced else 1, 8 if not reduced else 20)
	await _film_plate(story, 5, 5 if not reduced else 1, 6 if not reduced else 20)
	await _film_plate(story, 6, 7 if not reduced else 2, 6 if not reduced else 20)
	await _film_plate(story, 7, 6 if not reduced else 1, 6 if not reduced else 20)
	await _until(func() -> bool: return story.done, 12000)
	print("MENU story told in %d ms (one plate pressed on)" % (Time.get_ticks_msec() - t0))
	await _film_swarm("story_60_into_run")
	_say("the telling leads into the run", await _until_scene(Run.config.round_scene))
	await _wait(0.6)
	await _expose("story_61_run")
	# Again from the title's quiet entry; a held press skips it back to the title.
	get_tree().change_scene_to_file(TITLE)
	_say("back at the title", await _until_scene(TITLE))
	title = get_tree().current_scene
	await _until(func() -> bool: return title.page.ready_art, 8000)
	await _wait(1.5)
	title.choose(4)
	await _film_swarm("story_70_again")
	_say("the quiet entry tells it again", await _until_scene(STORY))
	story = _story_scene()
	if story == null:
		return
	await _until(func() -> bool: return story._phase == "stand", 8000)
	_press(true)
	await _wait(0.35)
	await _expose("story_71_held")
	var held_from := Time.get_ticks_msec()
	_say("holding a press skips the telling", await _until(func() -> bool: return story.done, 3000))
	print("MENU story hold skipped after %d ms more" % (Time.get_ticks_msec() - held_from))
	_press(false)
	await _film_swarm("story_72_back")
	_say("the telling told again goes back to the title", await _until_scene(TITLE))
	title = get_tree().current_scene
	await _until(func() -> bool: return title.page.ready_art, 8000)
	await _wait(1.0)
	title.choose(4)
	_say("the quiet entry opens it once more", await _until_scene(STORY))
	story = _story_scene()
	if story == null:
		return
	await _until(func() -> bool: return story.plate == 0 and story._phase != "wait", 8000)
	await _wait(0.8)
	await _cancel()
	_say("ESC skips the telling", await _until(func() -> bool: return story.done, 2000))
	_say("ESC goes back to the title", await _until_scene(TITLE))
	title = get_tree().current_scene
	await _wait(1.2)
	await _expose("story_80_title")
	_say("Play now goes straight into the run", not bool(title.get("leaving")) and bool(Settings.get("story_seen")))