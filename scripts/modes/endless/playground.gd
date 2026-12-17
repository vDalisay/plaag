extends Node
## An opt-in driver of the actual Endless Round. Its own clock stops for
## announcements and pauses. The recorder keeps counting drawn frames.
var game: Node
var recorder: Node
var report_profile: Callable
var age := 0.0
var no_intro := false
var _roster: PackedStringArray
var _moves := PackedStringArray()
var _rats := 80
var _respawn := false
var _probe := false
var _circle := false
var _back_until := 0.0
var _backing := false
var _centre := Vector3.ZERO
var _limit := INF
var _first: Node3D
## The Elites it brings, if any (elites/playground_elites.gd).
var _elites: RefCounted
const Church := preload("res://scripts/modes/endless/church/playground_church.gd")
const Duel := preload("res://scripts/modes/endless/playground_duel.gd")
var _guest: RefCounted
## --playground-frame[=<metres>]: the view holds the first hunter and the Lead Rat
## together, at least so many metres high.
var _frame := false
var _frame_view := 0.0
## Where round the Lead Rat the first one stands at the start, in degrees from its right,
## turning up the page (--playground-from=; 90 above it, -90 below it).
var _from := 0.0
var _framed := false
## A forced `ward=<seconds>` is broken after so long, as `exhausted` breaks one at once.
var _ward_left := INF

const MOVES := {
	"executioner": ["arc", "block", "dash"],
	"catcher": ["whistle", "bait", "sweep", "rage"],
	"doctor": ["flask", "vapour", "bleed"],
	"piper": ["note", "curtsy"],
	# The Harbour's two. `boat` needs a boat: the Harbour's ground (--area=harbour).
	"quarantine_master": ["pen", "boat"],
	"net_caster": ["net"],
	# The Plague Pits' three. The Fumigator has no Barrage (barrage.gd TURNS), so the
	# move list below never offers him one.
	"fumigator": ["pot", "pots", "fumigate"],
	"gravedigger_captain": ["dig"],
	"bone_burner": ["lantern", "wall", "bones"],
	# The Countryside's three.
	"field_burner": ["gallop", "ring", "bale"],
	"mother_of_cats": ["pour"],
	"rat_knotter": ["swing", "slam", "throw"],
}
## The grounds it can stand on besides the Town's square (--area=<id>), and the
## streets they are built of: the Harbour's quays, with their boats and water; the
## Plague Pits' square, with its trenches, its great pyre and its gibbet; the
## Countryside's stubble, its ground without its hedges or stooks.
const GROUNDS := {"harbour": ["quay"], "pits": ["pits_square"], "countryside": ["stubble"]}
## Who has a Barrage to force (barrage.gd TURNS); the others refuse `barrage` by name.
const Barrages := preload("res://scripts/modes/endless/bosses/barrage.gd")
const MASTER_MOVES := {
	"catcher": ["drop", "snare"],
	"doctor": ["gape", "lance"],
	"piper": ["reel", "leap"],
	"quarantine_master": ["gavel", "cordon"],
	"net_caster": ["bolas", "trawl"],
	"fumigator": ["jet", "censer", "bellows"],
	"gravedigger_captain": ["tamp", "spadeful"],
	"mother_of_cats": ["claw", "tom"],
}


func _init(roster: String, args: PackedStringArray) -> void:
	_roster = roster.split(",")
	no_intro = args.has("--playground-no-intro")
	_respawn = args.has("--playground-respawn")
	_probe = args.has("--endless-probe")
	_circle = _probe and args.has("--playground-lead=circle")
	for arg in args:
		if arg == "--playground-frame" or arg.begins_with("--playground-frame="):
			_frame = true
			_frame_view = maxf(0.0, float(arg.get_slice("=", 1))) if "=" in arg else 0.0
		elif arg.begins_with("--playground-moves="):
			_moves = arg.trim_prefix("--playground-moves=").split(",")
		elif arg.begins_with("--playground-from="):
			_from = float(arg.trim_prefix("--playground-from="))
		elif arg.begins_with("--rats="):
			_rats = clampi(int(arg.trim_prefix("--rats=")), 0, ColonySim.MAX_RATS)
		elif _probe and arg.begins_with("--limit="):
			_limit = float(arg.trim_prefix("--limit="))
	if _probe and is_inf(_limit):
		_limit = maxf(45.0, 10.0 * _moves.size())


## The Area it stands in: the Town, or a ground of GROUNDS asked for by --area=.
func area_of(asked: String) -> String:
	return asked if GROUNDS.has(asked) else preload("res://scripts/modes/endless/areas.gd").first_id()


## The streets its ground is built of.
func streets(area: String) -> Array:
	return GROUNDS.get(area, ["square"])


## Stream only the Town's existing square floor. Skip buildings, yards,
## scrap, wanderers and residents, including at the edges of a long walk.
## A Harbour quay also keeps its waterside: the water, its walls and the boats; the
## Pits' square its trenches, pyre, gibbet and bell. A Countryside street keeps only
## its ground (the stubble's rows and the road's ruts): its hedges would wall the fight in.
func open_ground(chunk: Node) -> void:
	chunk.frontage.clear()
	chunk.dress_ground()
	chunk.pave()
	if chunk.has_method("quay_lines") or chunk.has_method("pit_list"):
		chunk.furnish()
		chunk.place_scenery()
	chunk.region.bake(chunk.bounds, chunk._blockers)


func _ready() -> void:
	game = get_parent()
	game._colony.follower_cap = _rats
	game.director.set_process(false)
	game._spawner.set_physics_process(false)
	game._spawner.exterminator_limit = _roster.size()
	game._spawner.exterminator_arrived.disconnect(game.crowd._guard)
	game.crowd.set_physics_process(false)
	game.vigil.set_physics_process(false)
	game.rites.paused = true
	game.rites.movement.offered = true
	game.finds.grace = INF
	# Ward objectives and warnings still need the Church's cast and light.
	game.church.next = game.church.HOURS.size()
	if _probe:
		game._rat.bot_mode = false
		game.director.round_ended.connect(_finish)
	_start.call_deferred()


func _start() -> void:
	# The HUD opens the Town title on a deferred call of its own.
	var hud := game.get_node("HUD")
	hud._card.hide()
	hud.set("_hint_done", true)
	const Elites := preload("res://scripts/modes/endless/elites/playground_elites.gd")
	var guests := []
	for entry in _roster:
		if Church.MOVES.has(entry) or Duel.knows(entry):
			var id := entry.get_slice(":", 0)
			if id in guests:
				_refuse("Only one %s at a time." % id)
				return
			guests.append(id)
			continue
		if Elites.knows(entry):
			if not _elites:
				_elites = Elites.new(self, game)
				_elites.wake()
			continue
		var kind := entry.get_slice(":", 0)
		if not game.hunters.SCENES.has(kind) or entry not in [kind, kind + ":journeyman"]:
			_refuse("Unknown playground hunter '%s'. Known hunters: %s; Elites: %s; Church: %s; gatewarden; wrath:<form>: %s" % [entry, ", ".join(game.hunters.SCENES.keys()), ", ".join(Elites.Elite.KINDS.keys()).to_lower(), ", ".join(Church.MOVES.keys()), ", ".join(game.Abominations.forms())])
			return
	var first := _roster[0].get_slice(":", 0)
	var known := ["ward", "bite", "exhausted", "death"]
	if first in guests:
		known = ["walk", "bite", "death"]
		known.append_array(Church.MOVES[first] if Church.MOVES.has(first) else Duel.moves(_roster[0]))
	elif Elites.knows(_roster[0]):
		known = Elites.moves(_roster[0])
	elif Barrages.TURNS.has(first):
		known.append("barrage")
	known.append_array(MOVES.get(first, []))
	if _roster[0] == first:
		known.append_array(MASTER_MOVES.get(first, []))
	for move_name in _moves:
		if move_name.begins_with("death@") and Elites.knows(_roster[0]):
			continue
		if move_name.begins_with("walk=") or ("ward" in known and move_name.begins_with("ward=")):
			var seconds := move_name.get_slice("=", 1)
			if seconds.is_valid_float() and is_finite(float(seconds)) and float(seconds) > 0.0:
				continue
		if move_name not in known:
			_refuse("Unknown playground move '%s' for %s. Known moves: walk=<seconds>, %s" % [move_name, _roster[0], ", ".join(known)])
			return
	const Cuts := preload("res://scripts/modes/endless/playground_cuts.gd")
	if Cuts.asked() and first not in guests:
		Cuts.measure(_roster[0])
	elif Cuts.asked():
		Cuts.church(first)
	_centre = game._rat.position - Vector3.RIGHT * 5.0
	_stock()
	game._camera.snap()
	game.crowd.view = game.view_rect()
	for slot in _roster.size():
		_spawn(slot)


func _spawn(slot: int) -> void:
	var entry := _roster[slot]
	var kind := entry.get_slice(":", 0)
	var at: Vector3 = game._rat.position + Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(_from) + TAU * slot / _roster.size()) * 12.0
	if Church.MOVES.has(entry) or Duel.knows(entry):
		var guest: RefCounted = Church.new() if Church.MOVES.has(entry) else Duel.new()
		guest.spawn(self, entry, at, slot == 0)
		if slot == 0:
			_guest = guest
		print("PLAYGROUND spawn=%s age=%.3f rats=%d" % [entry, age, game._colony.sim.rat_count()])
		return
	if _elites and _elites.knows(entry):
		if not _elites.spawn(entry, at, slot == 0 and not _moves.is_empty()):
			_fail("Could not spawn " + entry)
			return
		print("PLAYGROUND spawn=%s age=%.3f rats=%d" % [entry, age, game._colony.sim.rat_count()])
		return
	var boss: Node3D
	if entry.ends_with(":journeyman"):
		boss = game.vigil.bring_journeyman(at, true, kind)
	else:
		game.squares.waiting = at
		boss = game.call_hunter(kind)
	if not boss:
		_fail("Could not spawn " + entry)
		return
	boss.wander_bounds = Rect2()
	if slot == 0 and not _moves.is_empty():
		_first = boss
		boss.playground_turn = _turn
	if _respawn:
		boss.beaten.connect(_fallen.bind(slot), CONNECT_ONE_SHOT)
	print("PLAYGROUND spawn=%s age=%.3f rats=%d" % [entry, age, game._colony.sim.rat_count()])


func _fallen(slot: int) -> void:
	print("PLAYGROUND fallen=%s age=%.3f" % [_roster[slot], age])
	get_tree().create_timer(3.0, false).timeout.connect(_spawn.bind(slot), CONNECT_ONE_SHOT)


func _turn(boss: Node3D) -> void:
	# A short normal walk retries an out-of-range turn without offering
	# the hunter an unscripted attack in the meantime.
	if not boss.raid.active:
		boss.enter("walk", 0.1)
	var move_name := _moves[0]
	var timed := move_name.begins_with("ward=")
	if not boss.playground_move("ward" if timed else move_name):
		return
	if timed:
		_ward_left = float(move_name.trim_prefix("ward="))
	took_move(boss.kind)
	if _moves.is_empty():
		boss.playground_turn = Callable()


func took_move(kind := "") -> void:
	var frame := " frame=%d" % recorder._n if recorder else ""
	print("PLAYGROUND move=%s boss=%s age=%.3f%s" % [_moves[0], kind if kind != "" else _roster[0], age, frame])
	if _guest and _moves[0].begins_with("walk"):
		_back_until = age + walk_time()
	_moves.remove_at(0)


func walk_time() -> float:
	return 2.0 if _moves[0] == "walk" else float(_moves[0].trim_prefix("walk="))


## In a stationary probe, give a pursuer room to walk after closing on the
## Lead Rat. The Inquisitor needs room for the chain before it hits the pyre.
func make_room(seconds: float) -> void:
	_back_until = age + seconds


func _stock() -> void:
	var sim: ColonySim = game._colony.sim
	var count := sim.rat_count()
	if count >= _rats:
		return
	for i in range(count, _rats):
		var offset := Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * sqrt(i) * 0.17
		sim.add_rat(false, game._rat.position + offset)
	sim.relayout()
	game._colony._emit_counts_changed()


func _physics_process(delta: float) -> void:
	age += delta
	_stock()
	# A scripted break can also end a Ward with player-only objectives.
	if not _moves.is_empty() and _moves[0] == "exhausted" and is_instance_valid(_first) and _first.raid.active:
		_turn(_first)
	if is_finite(_ward_left):
		_ward_left -= delta
		if _ward_left <= 0.0:
			_ward_left = INF
			if is_instance_valid(_first) and _first.raid.active:
				_first.raid.finish_ward()
	if is_instance_valid(_first) and not _first.is_queued_for_deletion():
		see(_first.global_position, _first.action)
	# The crowd normally supplies the camera bounds used by the charge lane.
	game.crowd.view = game.view_rect()
	if _guest:
		_guest.step(delta)
		if _probe and not _circle:
			var away := Vector3.ZERO
			if age < _back_until and is_instance_valid(_guest.boss):
				var off: Vector3 = game._rat.position - _guest.boss.position
				off.y = 0.0
				if off.length() < 10.0:
					away = off.normalized() if not off.is_zero_approx() else Vector3.LEFT
			if _backing or away != Vector3.ZERO:
				_steer(away)
				_backing = away != Vector3.ZERO
	if _elites:
		_elites.step()
	if _circle:
		var target := _centre + Vector3.RIGHT.rotated(Vector3.UP, age * 0.45) * 5.0
		_steer((target - game._rat.position).limit_length(1.0))
	if not recorder and age >= _limit:
		_finish("limit")


## Halfway to the boss's middle. A film also reports where to cut a contact sheet.
func see(at: Vector3, phase: String, height := 1.6, room := 0.0) -> void:
	if _frame:
		game._camera.hold_at = at + Vector3.FORWARD * (height * 2.5 / 1.6)
		game._camera.hold = 0.5
		game._camera.least_view = maxf(room, _frame_view)
		if _guest and not _framed:
			# Some guests cast on frame one. Start on the two of them without
			# waiting for the camera to ease away from its Lead Rat close-up.
			_framed = true
			game._camera.snap()
			game._camera._focus = game._camera._flat(game._rat.position.lerp(game._camera.hold_at, 0.5))
			game._camera._place()
	if recorder:
		var cam: Camera3D = game.get_viewport().get_camera_3d()
		var seen := cam.unproject_position(at + Vector3.UP * height)
		print("PLAYGROUND seen frame=%d x=%d y=%d phase=%s" % [recorder._n, seen.x, seen.y, phase])


func _steer(wish: Vector3) -> void:
	for pair in [["move_right", wish.x], ["move_left", -wish.x], ["move_down", wish.z], ["move_up", -wish.z]]:
		if pair[1] > 0.0:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])


func _exit_tree() -> void:
	if _circle or _backing:
		_steer(Vector3.ZERO)


func _finish(reason: String) -> void:
	if not _moves.is_empty():
		_fail("Playground ended before moves: " + ", ".join(_moves))
		return
	# The Elites it brought and their helpers belong to the square, and so do the people a
	# guest calls in itself (playground_church.gd: the Archangel's lull); nobody else may come.
	var strangers: int = _elites.strangers() if _elites else game.crowd.count()
	if _guest and _guest.has_method("own_people"):
		strangers -= int(_guest.call("own_people"))
	var report := "reason=%s age=%.2f clock=%.2f rats=%d crowd=%d finds=%d" % [
		reason, age, game.director.elapsed, game._colony.sim.rat_count(), strangers, game.finds.count()]
	if _circle:
		report += " radius=%.2f" % _centre.distance_to(game._rat.position)
	if game.director.elapsed != 0.0 or strangers or game.finds.count():
		_fail("Playground was interrupted: " + report)
		return
	if report_profile.is_valid():
		report_profile.call()
	print("PLAYGROUND PASS " + report)
	get_tree().quit()


func _refuse(message: String) -> void:
	print("PLAYGROUND REFUSED " + message)
	set_physics_process(false)
	await get_tree().create_timer(1.0).timeout
	get_tree().quit()


func _fail(message: String) -> void:
	push_error(message)
	set_physics_process(false)
	# A bad flag can arrive during startup. Let the Round collect its workers.
	await get_tree().create_timer(1.0).timeout
	get_tree().quit(1)
