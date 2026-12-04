## Opt-in film of the Nest (--nest-film, add =reduced for reduced motion). Started by
## the Endless probe; it lives on /root so it outlasts the scene changes. It poses
## the Nest empty (one poor run's Bones), part bought, full, then films a purchase
## drawing by drawing, a refused one, the keys moving the focus, and Play into the
## run. Pictures go to PLAAG_TEST_ROOT, numbers to the log. The probe's save slot
## takes the purchases; nothing of the player's is touched.
extends Node

const NEST := "res://scenes/nest.tscn"
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const PART := {"health": 2, "speed": 1, "bite": 1, "start": 2, "litter": 1, "feed": 1, "reach": 2, "reroll": 1, "drop": 1, "unlock": 1, "weapons": 1, "bones": 1}

var game: Node
var reduced := false
var _ok := true


func setup(g: Node, args: PackedStringArray) -> void:
	game = g
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in args:
		if a.begins_with("--nest-film"):
			reduced = a.ends_with("reduced")


func _ready() -> void:
	if reduced:
		Settings.set("reduce_motion", true)
	await _film()
	print("NEST_FILM ok=", _ok)
	get_tree().quit(0 if _ok else 1)


func _say(what: String, good: bool) -> void:
	_ok = _ok and good
	print("NEST ", "ok   " if good else "FAIL ", what)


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


## Opens the Nest on these ranks and Bones and waits for its art.
func _open(ranks: Dictionary, bones: int) -> Control:
	Nest.forced = {}
	Run.mode_progress = ranks.duplicate()
	Run.bones = bones
	get_tree().change_scene_to_file(NEST)
	await get_tree().process_frame
	await get_tree().process_frame
	var nest: Control = get_tree().current_scene
	if nest == null or nest.scene_file_path != NEST:
		_say("the Nest opens", false)
		return null
	var began := Time.get_ticks_msec()
	while not nest.page.ready_art and Time.get_ticks_msec() - began < 15000:
		await get_tree().process_frame
	print("NEST art printed in %d ms" % (Time.get_ticks_msec() - began))
	_say("the Nest's art is printed", nest.page.ready_art)
	await _wait(1.4)
	return nest


func _full() -> Dictionary:
	var out := {}
	for id: String in Nest.UPGRADES:
		out[id] = Nest.top(id)
	return out


func _film() -> void:
	await _wait(0.5)
	# empty: after one poor run
	var nest := await _open({}, 14)
	if nest == null:
		return
	_say("the focus starts on a rank the Bones will buy", Nest.can_buy(nest.focus))
	await _expose("nest_00_empty")
	nest.choose("forms")
	await _wait(0.3)
	await _expose("nest_01_empty_focus_forms")
	# part bought
	nest = await _open(PART, 940)
	await _expose("nest_10_part")
	await _next_drawing(nest.page)
	await _next_drawing(nest.page)
	await _next_drawing(nest.page)
	await _expose("nest_11_part_b")
	for id in ["health", "litter", "weapons", "reroll"]:
		nest._buttons[id].grab_focus()
		await _wait(0.25)
		await _expose("nest_12_part_focus_%s" % id)
	# frame time at rest
	var frames: Array[float] = []
	var draws: Array[float] = []
	var last := Time.get_ticks_usec()
	var until := Time.get_ticks_msec() + 2000
	var seen := -1
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		frames.append((now - last) / 1000.0)
		last = now
		if nest.page.step != seen:
			seen = nest.page.step
			draws.append(nest.page.draw_usec / 1000.0)
	frames.sort()
	draws.sort()
	print("NEST_FRAME frames=%d p50_ms=%.2f p95_ms=%.2f worst_ms=%.2f draw_p50_ms=%.2f draw_worst_ms=%.2f" % [
		frames.size(), frames[frames.size() / 2], frames[floori((frames.size() - 1) * 0.95)], frames[-1], draws[draws.size() / 2], draws[-1]])
	# a purchase, drawing by drawing
	nest._buttons["litter"].grab_focus()
	await _wait(0.3)
	await _expose("nest_20_buy_before")
	var bones := Run.bones
	var price := Nest.cost("litter")
	var pressed := Time.get_ticks_msec()
	nest.choose("litter")
	_say("a purchase spends its Bones and gives the rank", Run.bones == bones - price and Nest.rank("litter") == 2)
	_say("input is free at once after a purchase", not nest.leaving and nest.get_viewport().gui_get_focus_owner() == nest._buttons["litter"])
	await _expose("nest_21_buy_0")
	for k in 8:
		await _next_drawing(nest.page)
		await _expose("nest_2%d_buy_%d" % [2 + k, k + 1])
	print("NEST purchase filmed over %d ms" % (Time.get_ticks_msec() - pressed))
	# another at once, then one too dear
	nest.choose("reroll")
	await _next_drawing(nest.page)
	await _next_drawing(nest.page)
	await _expose("nest_30_second_buy")
	nest._buttons["gift"].grab_focus()
	var before := Run.bones
	nest.choose("gift")
	_say("a rank too dear is refused", Run.bones == before and Nest.rank("gift") == 0)
	await _next_drawing(nest.page)
	await _expose("nest_31_refused")
	# a first rank: the tunnel is dug, the chamber lights, the tunnel it opens is scratched
	_say("a chamber shut until its parent is bought", not Nest.can_buy("hide") and not Nest.is_open("hide"))
	nest._buttons["growth"].grab_focus()
	await _wait(0.3)
	nest.choose("growth")
	_say("a first rank opens what hangs from it", Nest.rank("growth") == 1 and Nest.is_open("hide"))
	await _expose("nest_32_dig_0")
	for k in 12:
		await _next_drawing(nest.page)
		await _expose("nest_3%d_dig_%02d" % [3, k + 1])
	# the keys move the focus by where things stand
	nest._buttons["start"].grab_focus()
	var path := [nest.focus]
	for side in [SIDE_RIGHT, SIDE_RIGHT, SIDE_BOTTOM, SIDE_LEFT, SIDE_LEFT, SIDE_LEFT]:
		var owner_: Control = nest.get_viewport().gui_get_focus_owner()
		var nxt: Control = owner_.find_valid_focus_neighbor(side)
		if nxt != null:
			nxt.grab_focus()
		path.append(nest.focus)
	print("NEST keys from start: ", path)
	# From every upgrade, left and left again comes out to Play or Back.
	var stuck := []
	for id: String in Nest.UPGRADES:
		var at: Control = nest._buttons[id]
		for i in 14:
			var nxt: Control = at.find_valid_focus_neighbor(SIDE_LEFT)
			if nxt == null or nxt == at:
				break
			at = nxt
			if at == nest._buttons["play"] or at == nest._buttons["back"]:
				break
		if at != nest._buttons["play"] and at != nest._buttons["back"]:
			stuck.append(id)
	_say("the keys reach Play or Back from every upgrade %s" % [stuck], stuck.is_empty())
	await _wait(0.3)
	await _expose("nest_40_keys")
	# full
	nest = await _open(_full(), 6200)
	await _expose("nest_50_full")
	await _next_drawing(nest.page)
	await _next_drawing(nest.page)
	await _next_drawing(nest.page)
	await _next_drawing(nest.page)
	await _expose("nest_51_full_b")
	nest._buttons["move"].grab_focus()
	await _wait(0.4)
	await _expose("nest_52_full_focus_move")
	# Play
	nest.choose("play")
	var t0 := Time.get_ticks_msec()
	while (get_tree().current_scene == null or get_tree().current_scene.scene_file_path == NEST) and Time.get_ticks_msec() - t0 < 10000:
		await get_tree().process_frame
	await _wait(2.0)
	await _expose("nest_60_run")
	await _wait(5.0)
	await _expose("nest_61_run_later")
	_say("Play opens the Endless round", get_tree().current_scene != null and get_tree().current_scene.scene_file_path == Run.config.round_scene)
