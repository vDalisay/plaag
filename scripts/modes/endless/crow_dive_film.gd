## Dev: --endless-probe --crow-awake --crow-dive-film saves four frames of one
## Murder crow dive (the top of its stoop, mid-dive, strike, recovering) plus a
## 4-panel sheet to PLAAG_TEST_ROOT, and prints the height/scale/parallax/shadow
## metrics: the drawn scale must fall through the dive from above the flock's.
## --crow-big-flock: then the Murder is grown to a big flock (Carrion Call and
## Black Wings capped, the Feast; no Great Crow) and the same four are filmed again
## as crow_dive_big_*, with a sheet of their own.
extends Node

const Murder := preload("res://scripts/modes/endless/murder.gd")
const Crowd := preload("res://scripts/modes/endless/crowd.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")

const CELL := Vector2i(640, 360)
const TAGS: PackedStringArray = [
	"crow_dive_1_high",
	"crow_dive_2_mid",
	"crow_dive_3_strike",
	"crow_dive_4_recover",
]
## What grows the Murder to a big flock without waking the Great Crow.
const BIG_FLOCK: PackedStringArray = ["crow_call", "crow_call", "crow_wings", "crow_wings", "crow_wings", "crow_feast", "crow_feast", "crow_feast"]
const TIMEOUT := 18.0

var game: Node
var probe: Node
var _elapsed := 0.0
var _staged := false
var _refill_left := 0.0
var _tracked: RefCounted
var _stage := 0                      # 0=wait high, 1=wait mid, 2=wait strike, 3=wait recover, 4=done
var _wait_dive := 0.0
var _shots: Array[Image] = []
var _metrics: Array[Dictionary] = []
var _big := false                    # --crow-big-flock: a second set follows
var _set := ""                       # "" the first set, "big_" the second
var _first_ok := true


func setup(of: Node, owner_probe: Node) -> void:
	game = of
	probe = owner_probe
	process_priority = 100
	process_mode = PROCESS_MODE_ALWAYS
	probe.set_process(false)
	game._rat.god_mode = true
	game.next_hand = INF
	game.quiet_until = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	_big = OS.get_cmdline_user_args().has("--crow-big-flock")
	if not game.effects.arms.murder.active():
		game._chosen("crow_call")


func _process(delta: float) -> void:
	if game == null or game.director == null:
		return
	_elapsed += delta
	if probe.hold_stage >= 0 and game.forms.has("great_crow"):
		var titan: Node = game.effects.arms.forms.great_crow
		titan.kills = 0 if probe.hold_stage == 0 else int(titan.STAGES[probe.hold_stage - 1]) + 1
		titan.stage = probe.hold_stage
	if _elapsed >= TIMEOUT * (2.0 if _big else 1.0):
		push_warning("Crow dive film timed out at stage %d" % _stage)
		_finish()
		return
	if game.awakening.playing() or game.announce.playing() or game.picker.visible:
		return
	var murder: RefCounted = game.effects.arms.murder
	if DisplayServer.get_name() != "headless" and not murder.ensure_pools():
		return
	if not _staged:
		_staged = true
		_refill_left = 1.5
		_ensure_targets()
		return

	_wait_dive += delta
	match _stage:
		0:
			_refill_left -= delta
			if _refill_left <= 0.0:
				_refill_left = 1.5
				_ensure_targets()
			var strict := _wait_dive < 3.0
			if _tracked == null or _tracked.state != Murder.DIVE:
				_tracked = _find_diving_bird(murder, strict)
			# High is the top of the stoop, once it has climbed out of the flock.
			if _tracked != null and _tracked.t >= Murder.PULL:
				await _capture(0, _tracked)
		1:
			if _tracked == null:
				_stage = 0
				return
			if _tracked.state == Murder.DIVE and _tracked.t >= 0.52:
				await _capture(1, _tracked)
			elif _tracked.state != Murder.DIVE:
				# Stepped straight past mid-dive; take whatever state we landed in.
				await _capture(1, _tracked)
		2:
			if _tracked == null:
				_finish()
				return
			if (_tracked.state == Murder.DIVE and _tracked.t >= 0.92) or _tracked.state != Murder.DIVE:
				await _capture(2, _tracked)
		3:
			var rec: RefCounted = null
			if _tracked != null and _tracked.state == Murder.RECOVER and _tracked.t >= 0.45:
				rec = _tracked
			elif _tracked == null or (_tracked.state != Murder.DIVE and _tracked.state != Murder.RECOVER):
				# Tracked crow chained onto a roof (Black Wings) or finished early; pick any recovering bird in view.
				rec = _find_recovering_bird(murder)
			if rec != null:
				await _capture(3, rec)


func _ensure_targets() -> void:
	var lead_pos: Vector3 = game._rat.position
	var nearby := 0
	for p: Person in game.crowd.people:
		if is_instance_valid(p) and not p.infection.is_dead() and p.global_position.distance_to(lead_pos) <= 10.0:
			nearby += 1
	if nearby < 4:
		var band := Crowd.Band.new()
		band.kind = "market"
		band.roles = ["baker", "carpenter", "market_seller"]
		band.speed = 1.2
		band.gain = 1.0
		band.home = lead_pos
		band.waiting = 6
		var nav: NavField = game._colony.nav
		for k in 6:
			var angle := -0.8 + 0.32 * float(k)
			var raw := lead_pos + Vector3(cos(angle) * 6.5, 0.0, sin(angle) * 5.0)
			var open: Vector2 = nav.resolve_xy(Vector2(raw.x, raw.z))
			game.crowd.recruit(band, Vector3(open.x, 0.0, open.y), Vector2(k % 3 - 1, k / 3))
	game.effects.arms._index()


func _find_diving_bird(murder: RefCounted, strict: bool) -> RefCounted:
	var lead_pos: Vector3 = game._rat.position
	var max_x := 9.5 if strict else 15.0
	var max_z := 5.5 if strict else 10.0
	var max_t := 0.24 if strict else 0.38
	for b: RefCounted in murder.birds:
		if b.state != Murder.DIVE or b.t > max_t:
			continue
		var s_dx := absf(b.start.x - lead_pos.x)
		var s_dz := absf(b.start.z - lead_pos.z)
		var g_dx := absf(b.goal.x - lead_pos.x)
		var g_dz := absf(b.goal.z - lead_pos.z)
		if s_dx <= max_x and s_dz <= max_z and g_dx <= max_x and g_dz <= max_z:
			return b
	return null


func _find_recovering_bird(murder: RefCounted) -> RefCounted:
	var lead_pos: Vector3 = game._rat.position
	for b: RefCounted in murder.birds:
		if b.state == Murder.RECOVER and b.t >= 0.45 and b.pos.distance_to(lead_pos) <= 13.0:
			return b
	return null


func _capture(idx: int, b: RefCounted) -> void:
	set_process(false)
	var alt := clampf(b.alt, 0.0, 1.0)
	var tag := TAGS[idx].replace("crow_dive_", "crow_dive_" + _set)
	var murder: RefCounted = game.effects.arms.murder
	var m := {
		"tag": tag,
		"birds": murder.birds.size(),
		"state": b.state,
		"t": snappedf(b.t, 0.01),
		"alt": snappedf(alt, 0.01),
		"scale": snappedf(murder.drawn_scale(b), 0.01),
		"circle": snappedf(Murder.circle_scale(murder.birds.size()), 0.01),
		"parallax": snappedf(Murder.height_parallax(alt), 0.01),
		"shadow_scale": snappedf(Murder.shadow_scale(alt), 0.01),
		"shadow_tier": Murder.shadow_tier(alt),
	}
	_metrics.append(m)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var root := OS.get_environment("PLAAG_TEST_ROOT")
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			if not root.is_empty():
				img.save_jpg(root.path_join(tag + ".jpg"), 0.90)
			var thumb := img.duplicate() as Image
			thumb.convert(Image.FORMAT_RGB8)
			thumb.resize(CELL.x, CELL.y, Image.INTERPOLATE_LANCZOS)
			_shots.append(thumb)
	_stage = idx + 1
	if _stage >= TAGS.size():
		_finish()
		return
	set_process(true)


func _finish() -> void:
	set_process(false)
	if DisplayServer.get_name() != "headless" and not _shots.is_empty():
		var root := OS.get_environment("PLAAG_TEST_ROOT")
		if not root.is_empty():
			var sheet := Image.create(CELL.x * _shots.size(), CELL.y, false, Image.FORMAT_RGB8)
			for i in _shots.size():
				sheet.blit_rect(_shots[i], Rect2i(Vector2i.ZERO, CELL), Vector2i(i * CELL.x, 0))
			sheet.save_jpg(root.path_join("crow_dive_%ssheet.jpg" % _set), 0.90)
	var ok := _metrics.size() == TAGS.size()
	if ok:
		var high_s: float = float(_metrics[0]["scale"])
		var mid_s: float = float(_metrics[1]["scale"])
		var strike_s: float = float(_metrics[2]["scale"])
		var rec_s: float = float(_metrics[3]["scale"])
		var high_sh: float = float(_metrics[0]["shadow_scale"])
		var strike_sh: float = float(_metrics[2]["shadow_scale"])
		var strike_par: float = float(_metrics[2]["parallax"])
		var flock_s: float = float(_metrics[0]["circle"])
		# The one that stoops climbs out of the flock before it drops.
		ok = high_s > mid_s and mid_s > strike_s and rec_s > strike_s and high_s > flock_s \
				and strike_sh > high_sh and strike_par <= 0.20
	print("CROW_DIVE_FILM %sok=%s frames=%d metrics=%s" % [_set, ok, _metrics.size(), JSON.stringify(_metrics)])
	if _big and _set == "":
		_grow_flock(ok)
		return
	print("ENDLESS_SAMPLE {}")
	get_tree().quit(0 if ok and _first_ok else 1)


## The second set: the same dive in a big flock.
func _grow_flock(first_ok: bool) -> void:
	_first_ok = first_ok
	_set = "big_"
	for id in BIG_FLOCK:
		game._chosen(id)
	_shots.clear()
	_metrics.clear()
	_tracked = null
	_stage = 0
	_wait_dive = 0.0
	_staged = false
	await get_tree().create_timer(2.5, false).timeout
	set_process(true)
