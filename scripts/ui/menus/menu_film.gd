## Opt-in film of the title and the Endless pause (--menu-film=title or esc, add
## ,reduced for reduced motion). Started by the Endless probe; it lives on /root so
## it outlasts the scene changes. Pictures go to PLAAG_TEST_ROOT, numbers to the log.
## The ESC film poses a run (Perks granted, a Death Toll, a Chain, a time) so the
## half has something to show; nothing is saved.
extends Node

const TITLE := "res://scenes/ui/title.tscn"
const ENTRIES := ["Play", "The Nest", "Settings", "Quit"]
const WAVE_DRAWINGS := 6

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


# ---------------------------------------------------------------------- the title
func _title() -> void:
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
	_say("the title offers Endless only", Run.mode == "endless" and title.get_script().ENTRIES == ENTRIES)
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
	title._buttons[0].grab_focus()
	await _wait(1.4)
	await _expose("title_20_play_before")
	# Play
	var pressed := Time.get_ticks_msec()
	title.choose(0)
	var n := 0
	if reduced:
		for k in 4:
			await _wait(0.08)
			await _expose("title_2%d_play" % (k + 1))
	else:
		await _expose("title_21_play_0")
		while is_instance_valid(page) and page.wave_step >= 0 and page.wave_step <= WAVE_DRAWINGS and n < 8:
			await _next_drawing(page)
			n += 1
			await _expose("title_2%d_play_%d" % [1 + n, n])
	print("MENU play to covered: %d drawings (%.2f s at 12 a second; %d ms with the film's pauses)" % [n, n / 12.0, Time.get_ticks_msec() - pressed])
	_say("the wave holds input no more than 0.5 s", reduced or n <= 6)
	# the run comes in behind it
	var t0 := Time.get_ticks_msec()
	while (get_tree().current_scene == null or get_tree().current_scene.scene_file_path == TITLE) and Time.get_ticks_msec() - t0 < 10000:
		await get_tree().process_frame
	await _wait(0.05)
	await _expose("title_30_reveal_a")
	await _wait(0.25)
	await _expose("title_31_reveal_b")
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
	menu._buttons[2].grab_focus()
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
