## Opt-in film of the Finds (--endless-probe --finds-film): each of the eight is
## laid beside the Lead Rat, filmed before and after it is taken, and what it did
## is checked; the Hourglass is filmed again mid-freeze with an Elite and the
## Crowd held round it. Pictures, and a contact sheet of them, go to
## PLAAG_TEST_ROOT; a headless run still checks everything.
extends Node

const Finds := preload("res://scripts/modes/endless/finds.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const SHEET_CELL := Vector2i(480, 270)

var game: Node
var _started := false
var _shots: Array[Image] = []
var _notes: PackedStringArray = []
var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if _started or game == null or game.director == null:
		return
	# Nothing may end the street or stop it with a page before the film is done:
	# the Lead Rat is spared from the first frame (Prey bite before the film starts).
	game._rat.god_mode = true
	game.next_hand = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	if game.director.elapsed < 1.2:
		return
	_started = true
	set_process(false)
	_run()


func _run() -> void:
	var lead: LeadRat = game._rat
	var colony: Colony = game._colony
	var finds: Node3D = game.finds
	lead.god_mode = true
	for i in 10:
		colony.spawn_adult_at(lead.global_position + Vector3(cos(i * 0.63), 0.0, sin(i * 0.63)) * 1.2)
	# The Crowd only comes after the first minute: call a column in, so the
	# Hourglass has marching people of the Crowd to hold as well.
	var sent: bool = game.crowd.send("pilgrims", 20)
	await _wait(1.5)
	_notes.append("crowd_sent=%s_people=%d" % [sent, game.crowd.people.size()])

	for n in Finds.KINDS.size():
		var kind: String = Finds.KINDS[n]
		finds.clear()
		var trophy: RefCounted = null
		match kind:
			"knell":
				for k in 4:
					game.motes.drop(_open_near(lead.global_position + Vector3(cos(k * 1.7), 0.0, sin(k * 1.7)) * 8.0), 2.0)
			"hourglass":
				var perk: PerkDef = game.perks.values()[0]
				trophy = game.rites.wear(null, perk, "Miller", _open_near(lead.global_position + Vector3(-4.5, 0.0, 1.5)))
				await _wait(1.2)
			"rind":
				lead.health = 1.0
		var a := 0.6 + TAU * n / Finds.KINDS.size()
		var f: RefCounted = finds.drop(kind, _open_near(lead.global_position + Vector3(cos(a), 0.0, sin(a)) * 3.2), "film", true)
		var before := _state()
		await _wait(0.35)
		await _save("finds_%d_%s_before" % [n, kind])
		lead.global_position = Vector3(f.pos.x, lead.global_position.y, f.pos.z)
		await _wait(0.12)
		var took: bool = int(finds.taken[kind]) == 1 and finds.last_effect.get("kind", "") == kind
		_check(took, "%s taken" % kind)
		_check_effect(kind, before, finds.last_effect, lead, colony)
		if kind == "hourglass":
			await _hold_check(trophy)
		await _wait(0.4)
		await _save("finds_%d_%s_after" % [n, kind])
		if kind == "hourglass":
			Hourglass.stop()
			if trophy and is_instance_valid(trophy.person):
				trophy.person.infection.apply_direct(100.0)

	# Luck: read by name from the Nest (boost() once NEST STATS is in), so check
	# that a static call by name reaches the Nest at all, and what Luck reads now.
	var nest := load(Finds.NEST_PATH) as Script
	_check(int(nest.call("rank", "luck")) == Finds.Nest.rank("luck"), "nest_call_by_name")
	_notes.append("luck=%.2f_odds=%.4f" % [Finds.luck(), finds.death_odds()])
	_sheet()
	print("FINDS_FILM ok=%s %s summary=%s" % [_ok, " ".join(_notes), JSON.stringify(finds.summary())])
	get_tree().quit(0 if _ok else 1)


func _state() -> Dictionary:
	return {"health": game._rat.health, "bones": game.director.bones, "rats": game._colony.sim.rat_count(),
		"motes": game.motes.active_count()}


func _check_effect(kind: String, before: Dictionary, did: Dictionary, lead: LeadRat, colony: Colony) -> void:
	match kind:
		"knell":
			_check(int(did.get("motes", 0)) >= 1, "knell pulled %d" % int(did.get("motes", 0)))
		"censer":
			_check(int(did.get("common", 0)) + int(did.get("strong", 0)) > 0, "censer struck %d+%d" % [int(did.get("common", 0)), int(did.get("strong", 0))])
		"hourglass":
			_check(Hourglass.held(), "hourglass holds")
		"rind":
			_check(is_equal_approx(lead.health, minf(lead.max_health, 3.0)), "rind %.1f->%.1f" % [float(before.health), lead.health])
		"tithe_purse":
			var want := roundi(Finds.TITHE + Finds.TITHE_PER_MINUTE * float(game.director.elapsed) / 60.0)
			var paid := int(did.get("bones", 0))
			var got: int = game.director.bones - int(before.bones)
			_check(absi(paid - want) <= 1 and got >= paid, "tithe +%d" % paid)
		"plague_cart":
			_check(int(did.get("pups", 0)) == Finds.CART_PUPS, "cart %d pups" % int(did.get("pups", 0)))
		"black_candle":
			_check(game.finds.blight_mult() == 2.0, "candle x%.0f" % game.finds.blight_mult())
		"rat_bell":
			_check(colony.surging and not lead.surging and colony.surge_range() > colony.surge_radius, "bell surging=%s range=%.1f" % [colony.surging, colony.surge_range()])


## Mid-freeze: nobody of the town still standing moves for a second and the
## Elite's blow waits.
func _hold_check(trophy: RefCounted) -> void:
	await _wait(0.5)
	var people := _town_positions()
	var walkers := _crowd_positions()
	var fight_left: float = trophy.fight.left if trophy else 0.0
	var phase: String = trophy.fight.phase if trophy else ""
	await _wait(1.0)
	await _save("finds_hourglass_mid")
	var walked := 0.0
	var stayed := 0
	var still := _crowd_positions()
	for i: int in walkers:
		if still.has(i):
			stayed += 1
			walked = maxf(walked, (still[i] as Vector3).distance_to(walkers[i]))
	_check(stayed >= 3 and walked < 0.05, "crowd held %d/%d moved %.3f" % [stayed, walkers.size(), walked])
	var moved := 0.0
	var kept := 0
	var now := _town_positions()
	for key: Variant in people:
		if now.has(key):
			kept += 1
			var then: Vector3 = people[key]
			var at: Vector3 = now[key]
			moved = maxf(moved, at.distance_to(then))
	_check(kept >= 1 and moved < 0.05, "town held %d moved %.3f" % [kept, moved])
	if trophy:
		_check(is_equal_approx(trophy.fight.left, fight_left) and trophy.fight.phase == phase, "elite held %s %.2f" % [phase, fight_left])
	_check(Hourglass.held() and Hourglass.left < Hourglass.SECONDS - 1.4, "hourglass left %.1f" % Hourglass.left)


func _town_positions() -> Dictionary:
	var out := {}
	for node: Node in get_tree().get_nodes_in_group("townsfolk"):
		var body := node as Node3D
		if body == null or body.is_in_group("prey") or not game.crowd.in_sight(body.global_position):
			continue
		var inf := body.get_node_or_null("Infection") as InfectionComponent
		if inf != null and inf.is_dead():
			continue
		out[body] = body.global_position
	return out


## The Crowd's living, by their instance id.
func _crowd_positions() -> Dictionary:
	var out := {}
	for p: StreetWalker in game.crowd.people:
		out[p.get_instance_id()] = p.position
	return out


func _check(pass_: bool, note: String) -> void:
	_notes.append(("" if pass_ else "FAIL:") + note.replace(" ", "_"))
	_ok = _ok and pass_


func _open_near(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _save(tag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(root.path_join(tag + ".jpg"), 0.9)
	img.resize(SHEET_CELL.x, SHEET_CELL.y, Image.INTERPOLATE_BILINEAR)
	img.convert(Image.FORMAT_RGB8)
	_shots.append(img)


func _sheet() -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if _shots.is_empty() or root.is_empty():
		return
	var cols := 4
	var rows := ceili(_shots.size() / float(cols))
	var sheet := Image.create(SHEET_CELL.x * cols, SHEET_CELL.y * rows, false, Image.FORMAT_RGB8)
	for i in _shots.size():
		sheet.blit_rect(_shots[i], Rect2i(Vector2i.ZERO, SHEET_CELL), Vector2i(i % cols, i / cols) * SHEET_CELL)
	sheet.save_jpg(root.path_join("finds_sheet.jpg"), 0.9)
