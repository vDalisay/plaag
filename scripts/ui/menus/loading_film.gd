## Opt-in film of the loading screen (--loading-film, --loading-film=reduced, or
## --loading-film=twice). Started by the Endless probe; it lives on /root so it
## outlasts the scene changes. Default: from the title it starts a run in the Town
## three times (a, b, c), as a threshold bitten on the Shire does. With --loading-film=frames it keeps every frame drawn from Play to the
## street (half size, frames/ in PLAAG_TEST_ROOT), to see what flickers. With --loading-film=twice: skips screenshots, clears the street caches
## once at the title so "first" measures an uncached Play and "second" measures the
## cached Play right after returning to the title, printing LOADING_TIMES,
## STREET_BUILD step lines, and a LOADING_TWICE comparison line.
extends Node

const TITLE := "res://scenes/ui/title.tscn"
const LOADING := "res://scenes/ui/loading.tscn"
const RoundScript := preload("res://scripts/modes/endless/round.gd")

var game: Node
var reduced := false
var twice := false
var frames := false
var _frame_no := 0
var _ok := true


func setup(g: Node, args: PackedStringArray) -> void:
	game = g
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in args:
		if a.begins_with("--loading-film"):
			reduced = a.contains("reduced")
			twice = a.contains("twice")
			frames = a.contains("frames")


func _ready() -> void:
	if reduced:
		Settings.set("reduce_motion", true)
	Settings.set("story_seen", true)   # Play goes into the Shire here
	await _wait(0.5)
	get_tree().node_added.connect(_added)
	if twice:
		get_tree().change_scene_to_file(TITLE)
		await _until_scene(TITLE, 8000)
		await get_tree().process_frame
		await get_tree().process_frame
		RoundScript.clear_street_caches()
		await _play("first")
		get_tree().change_scene_to_file(TITLE)
		await _play("second")
		var first_ms: int = int(_ready_ms.get("first", 0))
		var second_ms: int = int(_ready_ms.get("second", 0))
		var second_bt: Dictionary = _build_times.get("second", {})
		var all_hit: bool = bool(second_bt.get("glbs_cached", false)) and bool(second_bt.get("arms_cached", false)) and bool(second_bt.get("lead_cached", false)) and bool(second_bt.get("crowd_cached", false)) and bool(second_bt.get("prey_cached", false))
		_say("second: street caches hit", all_hit)
		print("LOADING_TWICE first_ready_ms=%d second_ready_ms=%d saved_ms=%d" % [first_ms, second_ms, first_ms - second_ms])
	else:
		get_tree().change_scene_to_file(TITLE)
		await _play("a")
		get_tree().change_scene_to_file(TITLE)
		await _play("b")
		get_tree().change_scene_to_file(TITLE)
		await _play("c")   # no pictures: the times as a player has them
	print("LOADING_FILM ok=", _ok)
	get_tree().quit(0 if _ok else 1)


func _say(what_: String, good: bool) -> void:
	_ok = _ok and good
	print("LOADING ", "ok   " if good else "FAIL ", what_)


func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func _expose(id: String) -> void:
	if twice:
		return
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	var tag := "r_" if reduced else ""
	picture.save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join("%sloading_%s_%dx%d.jpg" % [tag, id, picture.get_width(), picture.get_height()]), 0.9)


func _scene_is(path: String) -> bool:
	return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == path


func _until_scene(path: String, limit_ms := 20000) -> bool:
	var t0 := Time.get_ticks_msec()
	while not _scene_is(path) and Time.get_ticks_msec() - t0 < limit_ms:
		await get_tree().process_frame
	return _scene_is(path)


## The title, Play, the loading screen filmed across the load, the street.
func _play(run: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not await _until_scene(TITLE, 8000):
		_say("%s: the title is the scene" % run, false)
		return
	var title: Control = get_tree().current_scene
	var page: Node = title.get("page")
	var began := Time.get_ticks_msec()
	while page != null and not bool(page.get("ready_art")) and Time.get_ticks_msec() - began < 8000:
		await get_tree().process_frame
	await _wait(1.6)
	var through_title := frames and run == "a"
	var round_path := Run.SHIRE_SCENE if through_title else str(Run.config.round_scene)
	var cached := ResourceLoader.has_cached(round_path)
	print("LOADING %s: the street cached before Play=%s" % [run, cached])
	await _expose("%s_00_title" % run)
	var pressed := Time.get_ticks_msec()
	_street_in = 0
	_street_ready = 0
	_street_node = null
	# Play opens the Shire now (docs/adr/0011); a run is begun from there, through
	# this screen, as Run.start_in does on a bitten threshold.
	if through_title:
		title.call("play")
	else:
		Run.start_in("town")
	if frames and run == "a":
		DirAccess.make_dir_recursive_absolute(OS.get_environment("PLAAG_TEST_ROOT").path_join("frames"))
		RenderingServer.frame_post_draw.connect(_keep_frame)
	# the swarm covering the title
	var tr: Node = get_node_or_null("/root/Transition")
	var k := 0
	var last := ""
	while not _scene_is(LOADING) and Time.get_ticks_msec() - pressed < 3000:
		var now := "%s %d" % [tr._phase, tr._drawing] if tr != null else ""
		if now != last and k < 4 and run == "a" and tr != null:
			last = now
			await _expose("%s_01_cover_%d" % [run, k])
			k += 1
		else:
			await get_tree().process_frame
	_say("%s: Play opens the loading screen" % run, _scene_is(LOADING))
	if not _scene_is(LOADING):
		return
	var loading: Node = get_tree().current_scene
	var gone: WeakRef = weakref(loading)
	var entered := Time.get_ticks_msec()
	loading.tree_exiting.connect(func() -> void: _record(loading, run))
	# the ring and the groove across the load: a picture every few drawings, and one at
	# each change of its state
	var n := 0
	var seen_state := ""
	var next_at := 0
	var budget: int = {"a": 40, "b": 12}.get(run, 0)
	while gone.get_ref() != null:
		var l: Node = gone.get_ref()
		var st := str(l.get("state"))
		var at := Time.get_ticks_msec() - entered
		if (at >= next_at or st != seen_state) and n < budget:
			seen_state = st
			next_at = at + (160 if run == "a" else 400)
			await _expose("%s_1%02d_%s_%03d" % [run, n, st, int(100.0 * float(l.get("shown")))])
			n += 1
			if gone.get_ref() != null:
				print("LOADING %s: picture %d at %d ms state=%s progress=%.2f shown=%.2f step=%d" % [run, n, at, st, float(l.get("progress")), float(l.get("shown")), int(l.get("step"))])
		else:
			await RenderingServer.frame_post_draw   # also the ring's drawings while the street sets itself up
		if Time.get_ticks_msec() - entered > 30000:
			break
	var arrived := Time.get_ticks_msec()
	_say("%s: the loading screen reaches its destination" % run, _scene_is(round_path))
	await get_tree().process_frame
	_say("%s: the loading screen is freed" % run, gone.get_ref() == null and get_tree().root.find_child("Loading", false, false) == null)
	# the swarm running off the street
	var j := 0
	last = ""
	var t0 := Time.get_ticks_msec()
	while tr != null and tr.is_running() and Time.get_ticks_msec() - t0 < 3000:
		var now := "%s %d" % [tr._phase, tr._drawing]
		if now != last and j < 6 and run == "a":
			last = now
			await _expose("%s_20_reveal_%d" % [run, j])
			j += 1
		else:
			await get_tree().process_frame
	var settled := Time.get_ticks_msec()
	await _wait(0.8)
	if RenderingServer.frame_post_draw.is_connected(_keep_frame):
		RenderingServer.frame_post_draw.disconnect(_keep_frame)
	await _expose("%s_30_street" % run)
	var m: Dictionary = _marks.get(run, {})
	var ready_ms := _street_ready - _street_in
	_ready_ms[run] = ready_ms
	if _street_node != null and is_instance_valid(_street_node):
		var bt: Variant = _street_node.get("build_times")
		if bt is Dictionary:
			_build_times[run] = (bt as Dictionary).duplicate()
	print("LOADING_TIMES run=%s reduced=%s cached_before=%s play_to_loading_ms=%d loading_to_street_ms=%d play_to_street_ms=%d play_to_swarm_off_ms=%d marks=%s worst=%s street_in_after_play_ms=%d street_ready_ms=%d" % [
		run, reduced, cached, entered - pressed, arrived - entered, arrived - pressed, settled - pressed, m, _worst.get(run, ""),
		_street_in - pressed, ready_ms])


## One drawn frame, half size, named by its order and its ms since start.
func _keep_frame() -> void:
	var picture := get_viewport().get_texture().get_image()
	picture.resize(picture.get_width() / 2, picture.get_height() / 2)
	_frame_no += 1
	picture.save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join("frames/%04d_%06d.jpg" % [_frame_no, Time.get_ticks_msec()]), 0.8)


var _marks := {}
var _worst := {}
var _ready_ms := {}
var _build_times := {}
## When the street's root entered the tree and when its _ready was done (ms ticks).
var _street_in := 0
var _street_ready := 0
var _street_node: Node


func _added(node: Node) -> void:
	if node.scene_file_path in [str(Run.config.round_scene), Run.SHIRE_SCENE] and node.get_parent() == get_tree().root:
		_street_in = Time.get_ticks_msec()
		_street_node = node
		node.ready.connect(func() -> void: _street_ready = Time.get_ticks_msec(), CONNECT_ONE_SHOT)


func _record(l: Node, run: String) -> void:
	_marks[run] = (l.get("marks") as Dictionary).duplicate()
	_worst[run] = "reading %.0f ms, building: held at most %.0f ms, %d drawings" % [float(l.get("worst_frame_ms")), float(l.get("worst_hold_ms")), int(l.get("built_drawings"))]
