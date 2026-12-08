extends RefCounted
## Opt-in film of the announcements (--announce-film=<kind,kind,...>, each one
## posed at fixed seconds, or `flow` for the corner mark, the cards, the queue and the
## settings row). Pictures go to PLAAG_TEST_ROOT, what was found to the log.

const TITLES := {"catcher": "The Rat-catcher", "doctor": "The Plague Doctor", "executioner": "The Executioner", "piper": "The Piper",
		"quarantine_master": "The Quarantine Master", "net_caster": "The Net-Caster", "fumigator": "The Fumigator",
		"gravedigger_captain": "The Gravedigger Captain", "bone_burner": "The Bone-Burner", "field_burner": "The Field-Burner",
		"mother_of_cats": "The Mother of Cats", "rat_knotter": "The Rat-Knotter"}

var probe: Node
var game: Node
var tree: SceneTree
var announce: Control
var times: Array = [0.1, 0.5, 0.95, 1.3, 1.55, 1.8, 2.2, 2.6, 2.95, 3.1]
var _ok := true


func start(p: Node, g: Node, args: PackedStringArray) -> void:
	probe = p
	game = g
	tree = g.get_tree()
	announce = g.announce
	probe.set_meta(&"film", self)
	game.next_hand = INF
	game._spawner._next_hunt = INF
	game.church.next = game.church.HOURS.size()
	var kinds := PackedStringArray()
	for a in args:
		if a.begins_with("--announce-film="):
			kinds = a.trim_prefix("--announce-film=").split(",")
		if a.begins_with("--announce-times="):
			times = Array(a.trim_prefix("--announce-times=").split_floats(","))
	while game.director.elapsed < 3.0 or tree.paused:
		if game.picker.visible and not game.picker.closing:
			game.picker.select("")
		await tree.process_frame
	for kind in kinds:
		if kind == "cut":
			_cut_all()
		elif kind == "flow":
			await _flow()
		else:
			await _plate(kind)
	print("ANNOUNCE_FILM ok=", _ok)
	tree.quit(0 if _ok else 1)


## Every drawing of every plate, with no screen: what they cost the thread.
func _cut_all() -> void:
	for kind: String in announce.PLATES:
		var art: GDScript = announce.PLATES[kind]
		for half: float in [640.0, 860.0]:
			var from := Time.get_ticks_usec()
			var worst := 0
			var most := 0
			var count: int = floori(art.TEAR * 12.0) + 1
			for f in count:
				var began := Time.get_ticks_usec()
				var k: RefCounted = announce.Cutter.new()
				k.half = half
				art.draw(k, (f + 0.02) / 12.0, f)
				worst = maxi(worst, Time.get_ticks_usec() - began)
				most = maxi(most, k.faces.size() / 3)
			var pieces: Array = art.pieces(half)
			for i in pieces.size():
				art.away(i, art.TEAR + 0.1, half)
			print("ANNOUNCE_CUT %s half=%d all_ms=%.0f worst_ms=%.1f triangles=%d pieces=%d" % [kind, half, (Time.get_ticks_usec() - from) / 1000.0, worst / 1000.0, most, pieces.size()])


func _say(what: String, good: bool) -> void:
	_ok = _ok and good
	print("ANNOUNCE ", "ok   " if good else "FAIL ", what)


func _frames(n: int) -> void:
	for i in n:
		await tree.process_frame


func _expose(id: String) -> void:
	await probe._expose(id)


func _raise(kind: String) -> void:
	game.requests.clear()
	if TITLES.has(kind):
		# The card's head is the one his figure wears (figure.gd STAND_IN).
		var head: String = str(announce.PLATES[kind].get("HEAD")) if announce.PLATES.has(kind) and announce.PLATES[kind].get("HEAD") != null else kind
		announce.arrive(kind, TITLES[kind], game._rat, game.plates.exterminator.bind(head, TITLES[kind]))
	else:
		game.church.spawn(kind)
	if announce._due.size():
		announce._due[-1].waited = 99.0


func _lower(kind: String) -> void:
	if game.church.active.has(kind):
		game.church.active[kind].queue_free()
		game.church.active.erase(kind)


## Until the page is up (or down); false if it never was.
func _until(up: bool, seconds := 12.0) -> bool:
	var from := Time.get_ticks_msec()
	while announce.playing() != up:
		if Time.get_ticks_msec() - from > seconds * 1000.0:
			return false
		await tree.process_frame
	return true


func _plate(kind: String) -> void:
	var from := Time.get_ticks_usec()
	announce.held = 0.02
	_raise(kind)
	if not await _until(true):
		_say(kind + " never came", false)
		return
	var first := Time.get_ticks_usec() - from
	var most := 0
	for t: float in times:
		announce.held = t
		for i in 400:
			await tree.process_frame
			if announce._shown == mini(floori(t * 12.0 + 0.01), floori(announce._art.TEAR * 12.0)) or announce.calm:
				break
		await _frames(2)
		most = maxi(most, announce._drawings[maxi(announce._shown, 0)].faces.size() / 3)
		await _expose("%s-%04d" % [kind, roundi(t * 1000.0)])
		if announce.calm:
			break
	print("ANNOUNCE_COST %s first_ms=%.1f triangles=%d" % [kind, first / 1000.0, most])
	announce.held = -1.0
	announce.leave()
	await _until(false)
	_lower(kind)
	# As it is played, with the clock running.
	_raise(kind)
	var worst := 0.0
	if await _until(true):
		var last := Time.get_ticks_usec()
		var began := last
		while announce.playing():
			await tree.process_frame
			var now := Time.get_ticks_usec()
			worst = maxf(worst, (now - last) / 1000.0)
			last = now
		print("ANNOUNCE_PLAY %s seconds=%.2f worst_frame_ms=%.1f paused_after=%s" % [kind, (last - began) / 1000000.0, worst, tree.paused])
	_lower(kind)
	await _frames(20)


func _press(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)
	await _frames(2)


func _pad(button: JoyButton) -> void:
	for down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
	await _frames(2)


func _stored() -> bool:
	var cfg := ConfigFile.new()
	cfg.load("user://plaag_settings.cfg")
	return bool(cfg.get_value("settings", "boss_announcements", true))


func _wait(seconds: float) -> void:
	await tree.create_timer(seconds, true, false, true).timeout


func _flow() -> void:
	var settings: Node = UiKit.settings()
	_say("on to begin with", settings.boss_announcements)
	# Behind an Awakening.
	game.awakening.play("maw", "The Maw")
	_raise("executioner")
	await _wait(0.6)
	_say("an Awakening first", game.awakening.playing() and not announce.playing())
	await _expose("flow-1-awakening-first")
	while game.awakening.playing():
		await tree.process_frame
	_say("then the announcement", await _until(true, 3.0))
	_say("the street waits", tree.paused)
	await _wait(0.1)
	await _press(KEY_SPACE)
	_say("deaf at first", announce.playing() and announce._stopped < 0)
	# An Awakening due now waits for it.
	game._awaken_plate("hellmouth", "The Hellmouth")
	await _wait(1.5)
	_say("an Awakening waits for it", not game.awakening.playing() and announce.playing())
	await _expose("flow-2-unticked")
	await _press(KEY_X)
	_say("the mark is made and it goes on", announce.playing() and announce._stopped < 0 and not settings.boss_announcements)
	_say("and it is stored", not _stored())
	await _expose("flow-3-ticked")
	await _press(KEY_SPACE)
	_say("a button ends it", announce._stopped >= 0)
	_say("it is gone", await _until(false, 2.0))
	await _wait(0.4)
	_say("and the Awakening has come", game.awakening.playing())
	while game.awakening.playing():
		await tree.process_frame
	# The next boss has its card alone.
	_raise("piper")
	await _wait(0.9)
	_say("the next has only its card", not announce.playing() and game.plates._boss_t >= 0.0)
	await _expose("flow-4-card")
	await _wait(3.2)
	game.church.spawn("inquisitor")
	await _wait(1.2)
	_say("the Church's too", not announce.playing() and game.church.page.visible)
	await _expose("flow-5-church-card")
	await _wait(3.4)
	_lower("inquisitor")
	# The row in Settings, and back on from there.
	var panel: Control = load("res://scenes/ui/settings_panel.tscn").instantiate()
	game.get_node("HUD").add_child(panel)
	await _wait(0.4)
	await _expose("flow-6-settings-off")
	settings.boss_announcements = true
	settings.load_settings()
	_say("off when loaded again", not settings.boss_announcements)
	settings.set_value("boss_announcements", true)
	await _wait(0.2)
	await _expose("flow-7-settings-on")
	_say("on when loaded again", _stored())
	panel.close()
	await _wait(0.3)
	# On a pad, and with the mouse.
	_raise("doctor")
	_say("announced again", await _until(true, 6.0))
	await _wait(1.6)
	await _pad(JOY_BUTTON_Y)
	_say("the pad ticks it", announce.playing() and not settings.boss_announcements)
	await _expose("flow-8-pad")
	await _pad(JOY_BUTTON_Y)
	_say("and unticks it", settings.boss_announcements)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = announce.get_global_transform_with_canvas() * announce._mark.get_center()
	announce._input(click)
	_say("the mouse ticks it", not settings.boss_announcements and announce.playing() and announce._stopped < 0)
	announce._input(click)
	await _pad(JOY_BUTTON_A)
	_say("a pad ends it", await _until(false, 2.0))
	# A hand is never covered.
	game.banked = 1
	game.next_hand = 0.0
	game.quiet_until = 0.0
	var from := Time.get_ticks_msec()
	while not game.picker.visible and Time.get_ticks_msec() - from < 6000:
		await tree.process_frame
	_raise("catcher")
	await _wait(1.0)
	_say("a hand first", game.picker.visible and not announce.playing())
	if game.picker.visible:
		game.next_hand = INF
		game.picker.select(game.picker.offers[0].id)
	_say("then the Rat-catcher", await _until(true, 8.0))
	await _until(false, 6.0)
	# And a real one, let into the street by the game itself.
	game.quiet_until = 0.0
	await _wait(1.0)
	game._spawner.spawn_exterminator()
	_say("a real hunter is announced", await _until(true, 30.0))
	await _wait(1.6)
	await _expose("flow-9-real-hunter")
	_say("and it ends by itself", await _until(false, 6.0))
	await _wait(0.8)
	_say("the street goes on", not tree.paused or game.picker.visible)
	await _expose("flow-10-after")
