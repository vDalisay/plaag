## Opt-in film of the Nest (--nest-film or --nest-pan-film, add =reduced for reduced
## motion). Started by the Endless probe; it lives on /root so it outlasts the scene
## changes. --nest-film poses the zoomed Nest empty, part bought, full, then films a
## purchase drawing by drawing, a refused one, the keys moving the focus, and Play
## back to the Shire. --nest-pan-film films the zoomed start, panning to the street/shaft
## and each branch via drag/keys/wheel/stick/focus, a panned click purchase, cut-edge
## hit-test clipping, a purchase glide, and reopening on the last bought chamber.
## Pictures go to PLAAG_TEST_ROOT, numbers to the log. The probe's save slot takes
## the purchases; nothing of the player's is touched.
extends Node

const NEST := "res://scenes/nest.tscn"
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const Cuts := preload("res://scripts/ui/nest/nest_cuts.gd")
const PART := {
	"max_health": 2, "unlock_burrow": 1, "move_speed": 1, "unlock_rooftop": 1, "armour": 1,
	"magnet": 2, "unlock_bloaters": 1, "growth": 1,
	"might": 2, "unlock_tally": 1, "area": 1, "unlock_knot": 1,
	"reroll": 1, "wide_hand": 1,
	"unlock_danse": 1, "curse": 1,
}

var game: Node
var mode := "nest"
var reduced := false
var _ok := true


func setup(g: Node, args: PackedStringArray) -> void:
	game = g
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in args:
		if a.begins_with("--nest-pan-film"):
			mode = "pan"
			reduced = a.ends_with("reduced")
		elif a.begins_with("--nest-film"):
			mode = "lesson" if a.contains("lesson") else "nest"
			reduced = a.ends_with("reduced")


func _ready() -> void:
	if reduced:
		Settings.set("reduce_motion", true)
	if mode == "pan":
		await _pan_film()
		print("NEST_PAN_FILM ok=", _ok)
	elif mode == "lesson":
		await _lesson_film()
		print("NEST_LESSON_FILM ok=", _ok)
	else:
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
func _open(ranks: Dictionary, bones: int, keep_last := false) -> Control:
	Nest.forced = {}
	if not keep_last:
		Nest.last_bought = ""
	Run.mode_progress = ranks.duplicate()
	Run.mode_progress[Nest.MIGRATED] = 1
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


## The first visit's lesson (--nest-film=lesson): its line and its button centred on
## the warren, the right half of the page; a click on the button digs the chamber it
## offers; the button goes and Play takes the focus.
func _lesson_film() -> void:
	await _wait(0.5)
	Run.nest_taught = false
	var nest := await _open({}, 400)
	if nest == null:
		return
	var began := Time.get_ticks_msec()
	while nest.get("dig") == null and Time.get_ticks_msec() - began < 8000:
		await get_tree().process_frame
	var dig: Button = nest.get("dig")
	_say("the lesson offers a button to dig", dig != null)
	if dig == null:
		return
	await _wait(0.8)
	await _expose("lesson_dig")
	var k: float = nest.size.y / 720.0
	var mid: float = float(nest.call("_room_left_px")) + float(nest.page.room_w) * k * 0.5
	var r := dig.get_global_rect()
	_say("the button is centred on the warren (%.0f against %.0f)" % [r.get_center().x, mid], absf(r.get_center().x - mid) < 2.0)
	_say("the button is on the screen", nest.get_viewport_rect().encloses(r))
	_say("the button stands right of the words", r.position.x > float(nest.call("_room_left_px")))
	var id: String = nest.get("_dig_id")
	var before := Nest.rank(id)
	var at := r.get_center()
	var mm := InputEventMouseMotion.new()
	mm.position = at
	mm.global_position = at
	mm.relative = Vector2(3.0, 0.0)
	get_viewport().push_input(mm, true)
	await _wait(0.25)
	_say("the pointer lights the button", dig.is_hovered())
	_say("over the button, the chamber it digs keeps the focus (%s)" % str(nest.get("focus")), str(nest.get("focus")) == id)
	await _expose("lesson_dig_hover")
	if reduced:
		# Another affordable chamber receives key focus without moving the mouse.
		var keys: Dictionary = nest.get("_buttons")
		var first := id
		for other: String in Nest.UPGRADES:
			if other != first and Nest.can_buy(other):
				keys[other].grab_focus()
				await _wait(0.1)
				id = other
				before = Nest.rank(id)
				break
		_say("stationary pointer follows the new keyboard preview " + id, first != id and nest.get("_dig_id") == id and nest.get("focus") == id)
	await _click(at)
	await _wait(0.3)
	_say("a click on it digs %s (rank %d to %d)" % [id, before, Nest.rank(id)], Nest.rank(id) == before + 1)
	await _wait(0.9)
	_say("the button goes", not is_instance_valid(dig) or dig.disabled)
	_say("Play takes the focus", str(nest.get("focus")) == "play")
	await _expose("lesson_dug")


func _full() -> Dictionary:
	var out := {}
	for id: String in Nest.UPGRADES:
		out[id] = Nest.top(id)
	return out


func _film() -> void:
	# The repeat-visit film keeps keyboard focus on the bought rank. The
	# first-visit button and its hand-off to Play have their own lesson film.
	Run.nest_taught = true
	await _wait(0.5)
	var firsts := PackedStringArray()
	for id: String in Nest.UPGRADES:
		if Nest.parent(id) == "":
			firsts.append("%s=%d" % [id, Nest.price(id, 0)])
	print("NEST_PRICES total=%d ranks=%d roots %s" % [Nest.cost_total(), Nest.ranks_total(), " ".join(firsts)])
	# empty: after one poor run
	var nest := await _open({}, 300)
	if nest == null:
		return
	_say("the focus starts on a rank the Bones will buy", Nest.can_buy(nest.focus))
	_say("the Nest opens zoomed on the Lead Rat's chamber", nest.page.is_in_view(Cuts.HUB) and is_equal_approx(nest.page.tree_scale(), nest.page.expected_scale()))
	await _expose("nest_00_empty")
	nest.choose("revival")
	await _wait(0.3)
	await _expose("nest_01_empty_focus_revival")
	# part bought
	nest = await _open(PART, 40000)
	await _expose("nest_10_part")
	await _next_drawing(nest.page)
	await _next_drawing(nest.page)
	await _next_drawing(nest.page)
	await _expose("nest_11_part_b")
	for id in ["max_health", "growth", "revival", "reroll"]:
		nest._buttons[id].grab_focus()
		await _wait(0.3)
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
	nest._buttons["growth"].grab_focus()
	await _wait(0.3)
	await _expose("nest_20_buy_before")
	var bones := Run.bones
	var price := Nest.cost("growth")
	var pressed := Time.get_ticks_msec()
	nest.choose("growth")
	_say("a purchase spends its Bones and gives the rank", Run.bones == bones - price and Nest.rank("growth") == 2)
	_say("input is free at once after a purchase", not nest.leaving and nest.get_viewport().gui_get_focus_owner() == nest._buttons["growth"])
	await _expose("nest_21_buy_0")
	for k in 8:
		await _next_drawing(nest.page)
		await _expose("nest_2%d_buy_%d" % [2 + k, k + 1])
	print("NEST purchase filmed over %d ms" % (Time.get_ticks_msec() - pressed))
	# another at once, then one too dear
	nest.choose("reroll")
	await _wait(0.25)
	await _expose("nest_30_second_buy")
	nest._buttons["revival"].grab_focus()
	await _wait(0.3)
	var before := Run.bones
	nest.choose("revival")
	_say("Revival is refused while locked or too dear", Run.bones == before and Nest.rank("revival") == 0)
	await _next_drawing(nest.page)
	await _expose("nest_31_refused")
	# a first rank: the tunnel is dug, the chamber lights, the tunnel it opens is scratched
	_say("a chamber shut until its parent is bought", not Nest.can_buy("luck") and not Nest.is_open("luck"))
	nest._buttons["banish"].grab_focus()
	await _wait(0.3)
	nest.choose("banish")
	_say("a first rank opens what hangs from it", Nest.rank("banish") == 1 and Nest.is_open("luck"))
	await _expose("nest_32_dig_0")
	for k in 12:
		await _next_drawing(nest.page)
		await _expose("nest_3%d_dig_%02d" % [3, k + 1])
	# the keys move the focus by where things stand
	nest._buttons["magnet"].grab_focus()
	var path := [nest.focus]
	for side in [SIDE_RIGHT, SIDE_RIGHT, SIDE_BOTTOM, SIDE_LEFT, SIDE_LEFT, SIDE_LEFT]:
		var owner_: Control = nest.get_viewport().gui_get_focus_owner()
		var nxt: Control = owner_.find_valid_focus_neighbor(side)
		if nxt != null:
			nxt.grab_focus()
		path.append(nest.focus)
	print("NEST keys from magnet: ", path)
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
	nest._buttons["recovery"].grab_focus()
	await _wait(0.4)
	await _expose("nest_52_full_focus_recovery")
	nest = await _art()
	if nest == null:
		return
	# Play
	nest.choose("play")
	var t0 := Time.get_ticks_msec()
	# The Nest returns to the Shire before another Round.
	while (get_tree().current_scene == null or get_tree().current_scene.scene_file_path != Run.SHIRE_SCENE) and Time.get_ticks_msec() - t0 < 20000:
		await get_tree().process_frame
	await _wait(2.0)
	await _expose("nest_60_shire")
	await _wait(5.0)
	await _expose("nest_61_shire_later")
	_say("Play opens the Shire", get_tree().current_scene != null and get_tree().current_scene.scene_file_path == Run.SHIRE_SCENE)


# ---------------------------------------------------------------------- the art
## Sets the film's lens (1.0 the game's zoom) and waits for the print at that size.
func _lens(nest: Control, z: float) -> void:
	nest.page.view_zoom = z
	nest._lay_out()
	await get_tree().process_frame
	var began := Time.get_ticks_msec()
	while nest.page._baking and Time.get_ticks_msec() - began < 15000:
		await get_tree().process_frame
	await _wait(0.2)


## The lens that shows the whole warren in the room.
func _fit(nest: Control) -> float:
	var b: Rect2 = nest.page.bounds_rect()
	var s := minf(nest.page.room_w / b.size.x, 720.0 / b.size.y)
	return s / nest.page.expected_scale()


## A mouse over a chamber, as a player moves it there.
func _hover(nest: Control, id: String) -> void:
	var at: Vector2 = nest.tree_to_control(_node_pt(id))
	for k in 3:
		var mv := InputEventMouseMotion.new()
		mv.position = at + Vector2(6.0 - 3.0 * k, 4.0 - 2.0 * k)
		mv.global_position = mv.position
		mv.relative = Vector2(-3.0, -2.0)
		get_viewport().push_input(mv, true)
		await get_tree().process_frame


## Every drawing of what follows, the one showing now first, slowed so none is missed
## while a frame is saved.
func _drawings(page: Node, tag: String, count: int) -> void:
	Engine.time_scale = 0.2
	for k in count:
		if k > 0:
			var at: int = page.step
			var guard := 0
			while page.step == at and guard < 600:
				await get_tree().process_frame
				guard += 1
		await _expose("%s_%02d" % [tag, k + 1])
	Engine.time_scale = 1.0


## The art shots: the whole warren, each branch, a hover, a purchase drawing by
## drawing, a chamber opening close, the tunnel rats close. Returns the Nest it ends in.
func _art() -> Control:
	var nest := await _open(PART, 40000)
	if nest == null:
		return null
	await _lens(nest, _fit(nest))
	await _expose("art_00_whole_part")
	nest = await _open(_full(), 6200)
	await _lens(nest, _fit(nest))
	await _expose("art_01_whole_full")
	nest = await _open({}, 300)
	await _lens(nest, _fit(nest))
	await _expose("art_02_whole_empty")
	# each branch at the game's zoom
	nest = await _open(PART, 40000)
	nest._clear_focus()
	var k := 0
	for ch: String in ["larder", "brood", "throne", "heap", "ossuary"]:
		var mid := Vector2.ZERO
		var n := 0
		for id: String in Nest.UPGRADES:
			if Nest.chamber(id) == ch:
				mid += _node_pt(id)
				n += 1
		nest.page.glide_to(mid / float(maxi(1, n)), true)
		await _wait(0.4)
		await _expose("art_1%d_branch_%s" % [k, ch])
		k += 1
	# hovers: open and dear enough, bought and buyable, too dear, shut
	k = 0
	for id: String in ["greed", "growth", "cooldown", "amount"]:
		nest.page.center_on_chamber(id, true)
		await get_tree().process_frame
		await _hover(nest, id)
		_say("a hover focuses %s" % id, nest.focus == id)
		await _expose("art_2%d_hover_%s_0" % [k, id])
		await _next_drawing(nest.page)
		await _next_drawing(nest.page)
		await _expose("art_2%d_hover_%s_2" % [k, id])
		await _wait(0.5)
		await _expose("art_2%d_hover_%s_9" % [k, id])
		k += 1
	# a first rank bought: the rats dig the route, the chamber opens
	nest.page.center_on_chamber("banish", true)
	await _hover(nest, "banish")
	await _wait(0.4)
	await _expose("art_30_buy_00")
	nest.choose("banish")
	_say("the film's first rank is bought", Nest.rank("banish") == 1)
	await _drawings(nest.page, "art_31_buy", 20)
	# a later rank of a chamber already dug
	nest.page.center_on_chamber("growth", true)
	await _hover(nest, "growth")
	await _wait(0.4)
	await _expose("art_40_rank_00")
	nest.choose("growth")
	_say("the film's second rank is bought", Nest.rank("growth") == 2)
	await _drawings(nest.page, "art_41_rank", 14)
	# a chamber opening, close
	nest.page.center_on_chamber("greed", true)
	await _lens(nest, 2.2)
	nest.page.center_on_chamber("greed", true)
	await _hover(nest, "greed")
	await _wait(0.4)
	await _expose("art_50_open_00")
	nest.choose("greed")
	await _drawings(nest.page, "art_51_open", 20)
	# the tunnel rats close: along the Larder's long tunnel, then the shaft
	nest._clear_focus()
	await _lens(nest, 3.0)
	nest.page.glide_to(nest.page.rat_spot("magnet"), true)
	await _drawings(nest.page, "art_60_rats", 6)
	await _lens(nest, 1.0)
	nest.page.center_on_hub(true)
	await _wait(0.3)
	await _drawings(nest.page, "art_61_rats_game", 4)
	return nest


# ---------------------------------------------------------------------- pan film
func _node_pt(id: String) -> Vector2:
	var n: Array = Cuts.NODES[id]
	return Vector2(float(n[0]), float(n[1]))


func _click(pos: Vector2) -> void:
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = pos
		ev.global_position = pos
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
		await get_tree().process_frame


func _drag(from: Vector2, to: Vector2, steps := 8) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = from
	down.global_position = from
	down.pressed = true
	get_viewport().push_input(down, true)
	await get_tree().process_frame
	var prev := from
	for i in range(1, steps + 1):
		var cur := from.lerp(to, float(i) / float(steps))
		var mv := InputEventMouseMotion.new()
		mv.position = cur
		mv.global_position = cur
		mv.relative = cur - prev
		mv.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(mv, true)
		prev = cur
		await get_tree().process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = to
	up.global_position = to
	up.pressed = false
	get_viewport().push_input(up, true)
	await get_tree().process_frame


func _wheel(button: MouseButton, shift := false, count := 1) -> void:
	for _i in count:
		var ev := InputEventMouseButton.new()
		ev.button_index = button
		ev.shift_pressed = shift
		ev.factor = 1.0
		ev.pressed = true
		get_viewport().push_input(ev, true)
		await get_tree().process_frame


func _hold_key(code: Key, seconds: float) -> void:
	var down := InputEventKey.new()
	down.keycode = code
	down.physical_keycode = code
	down.pressed = true
	Input.parse_input_event(down)
	await _wait(seconds)
	var up := InputEventKey.new()
	up.keycode = code
	up.physical_keycode = code
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().process_frame


func _set_stick(dir: Vector2) -> void:
	var evx := InputEventJoypadMotion.new()
	evx.axis = JOY_AXIS_RIGHT_X
	evx.axis_value = dir.x
	get_viewport().push_input(evx, true)
	var evy := InputEventJoypadMotion.new()
	evy.axis = JOY_AXIS_RIGHT_Y
	evy.axis_value = dir.y
	get_viewport().push_input(evy, true)


func _pan_film() -> void:
	await _wait(0.5)
	# A returning player. The first-visit lesson focuses a purchase of its own.
	Run.nest_taught = true
	var nest := await _open(PART, 20000)
	if nest == null:
		return
	var page: Node2D = nest.page
	print("NEST_PAN scale=%.4f zoom=%.2f room=%.1f view=%s" % [page.tree_scale(), page.ZOOM, page.room_w, page.view_rect()])
	_say("starts at expected zoom scale", is_equal_approx(page.tree_scale(), page.expected_scale()))
	_say("starts centred on Lead Rat's chamber", page.is_in_view(Cuts.HUB) and absf(page.cam.x - Cuts.HUB.x) < 1.0)
	await _expose("pan_00_start")

	# Top bounds: street cobbles and shaft down to the Lead Rat's chamber are reachable.
	await _wheel(MOUSE_BUTTON_WHEEL_UP, false, 4)
	await _wait(0.28)
	_say("street and shaft top are reachable", page.is_in_view(Vector2(26.0, Cuts.STREET)) and page.is_in_view(Vector2(26.0, 42.0)))
	await _expose("pan_01_street_shaft")

	# Larder branch (left): drag on empty ground (the Lead Rat's chamber has no button).
	var before_drag: Vector2 = page.cam
	var hub_px: Vector2 = nest.tree_to_control(Cuts.HUB)
	await _drag(hub_px, hub_px + Vector2(360.0, -160.0), 10)
	_say("mouse drag on empty ground pans left and down", page.cam.x < before_drag.x - 100.0 and page.cam.y > before_drag.y + 40.0)
	_say("empty ground drag clears chamber focus", nest.focus == "")
	_say("Larder branch in view after drag", page.is_in_view(_node_pt("magnet")) and page.is_in_view(_node_pt("growth")))
	await _expose("pan_10_larder_drag")

	# Brood branch (bottom-left): keyboard arrows/WASD when no chamber has focus.
	var before_keys: Vector2 = page.cam
	await _hold_key(KEY_RIGHT, 0.20)
	await _hold_key(KEY_S, 0.55)
	_say("arrows and WASD pan when no chamber has focus", page.cam.x > before_keys.x + 30.0 and page.cam.y > before_keys.y + 80.0)
	_say("Brood deep branch in view after key pan", page.is_in_view(_node_pt("cooldown")) and page.is_in_view(_node_pt("amount")))
	await _expose("pan_11_brood_keys")

	# Throne branch (centre): Shift+wheel horizontal and wheel vertical.
	var before_wheel: Vector2 = page.cam
	await _wheel(MOUSE_BUTTON_WHEEL_DOWN, true, 2)
	await _wheel(MOUSE_BUTTON_WHEEL_UP, false, 2)
	await _wait(0.28)
	_say("wheel and Shift+wheel pan the tree", page.cam.x > before_wheel.x + 80.0 and page.cam.y < before_wheel.y - 40.0)
	_say("Throne branch in view after wheel pan", page.is_in_view(_node_pt("move_speed")) and page.is_in_view(_node_pt("armour")))
	await _expose("pan_12_throne_wheel")

	# Bone Heap branch (right-centre): gamepad right stick.
	var before_stick: Vector2 = page.cam
	_set_stick(Vector2(0.95, 0.25))
	await _wait(0.50)
	_set_stick(Vector2.ZERO)
	await get_tree().process_frame
	_say("gamepad right stick pans the tree", page.cam.x > before_stick.x + 80.0)
	_say("Bone Heap branch in view after right stick", page.is_in_view(_node_pt("reroll")) and page.is_in_view(_node_pt("luck")))
	await _expose("pan_13_heap_stick")

	# Ossuary branch (rightmost deep): focus navigation glides to keep chamber in view.
	nest._buttons["revival"].grab_focus()
	if reduced:
		await get_tree().process_frame
		_say("reduced motion focus glide is an instant jump", not page.is_gliding() and page.is_in_view(_node_pt("revival"), 20.0))
	else:
		await _wait(0.3)
		_say("focus change glides Ossuary chamber into view", page.is_in_view(_node_pt("revival"), 20.0))
	await _expose("pan_14_ossuary_focus")

	# Cut-edge hit-test clipping: a chamber panned behind the words column ignores clicks.
	var hidden_id := ""
	for id: String in Nest.UPGRADES:
		if not Nest.can_buy(id):
			continue
		var ctrl: Vector2 = nest.tree_to_control(_node_pt(id))
		if ctrl.x > 8.0 and ctrl.x < nest._room_left_px() - 8.0 and ctrl.y > 8.0 and ctrl.y < nest.size.y - 8.0:
			if not nest._buttons["play"].get_global_rect().has_point(ctrl) and not nest._buttons["back"].get_global_rect().has_point(ctrl):
				hidden_id = id
				break
	if hidden_id != "":
		var hidden_rank := Nest.rank(hidden_id)
		await _click(nest.tree_to_control(_node_pt(hidden_id)))
		_say("chamber behind words column is clipped from clicks (%s)" % hidden_id, Nest.rank(hidden_id) == hidden_rank)

	# Panned + zoomed click hit-test: pan to "greed" and buy it with a real mouse click.
	page.center_on_chamber("greed", true)
	await get_tree().process_frame
	var growth_px: Vector2 = nest.tree_to_control(_node_pt("greed"))
	var bones_before := Run.bones
	await _click(growth_px)
	_say("mouse click buys chamber under panned and zoomed transform", Nest.rank("greed") == 1 and Run.bones < bones_before and Nest.last_bought == "greed")
	await _next_drawing(page)
	await _next_drawing(page)
	await _expose("pan_20_buy_click_dig")
	for _k in 6:
		await _next_drawing(page)
	await _expose("pan_21_buy_click_lit")

	# Purchase glide: pan away to Ossuary then buy "duration" -> glides to frame the purchase.
	page.center_on_chamber("revival", true)
	await get_tree().process_frame
	nest.buy("duration")
	if reduced:
		await get_tree().process_frame
	else:
		await _wait(0.3)
	_say("purchase glides chamber into view", Nest.rank("duration") == 1 and page.is_in_view(_node_pt("duration"), 20.0))
	for _k in 5:
		await _next_drawing(page)
	await _expose("pan_22_buy_glide")

	# Reopen Nest in the same session: opens centred on last chamber bought ("duration").
	var saved_ranks := Run.mode_progress.duplicate()
	var saved_bones := Run.bones
	nest = await _open(saved_ranks, saved_bones, true)
	if nest == null:
		return
	var blight_pt := _node_pt("duration")
	_say("reopening Nest centres on last chamber bought this session", Nest.last_bought == "duration" and nest.page.cam.distance_to(nest.page._clamp_cam(blight_pt)) < 2.0)
	await _expose("pan_30_reopen_last_bought")
