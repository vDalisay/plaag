## Opt-in film of the Vigilance director's late cards (--endless-probe
## --director-film): an Anointed Elite and a Journeyman are forced in beside the
## Lead Rat (free here), filmed coming in, casting and falling, and what they
## leave is checked; then a real Exterminator needs a Journeyman's place, and the
## Hourglass is checked to stop the purse. Pictures and a contact sheet go to
## PLAAG_TEST_ROOT; a headless run still checks everything.
extends Node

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
	# Nothing else comes or stops the street: the purse buys nothing of its own.
	game._rat.god_mode = true
	game.next_hand = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	# No Find is laid in a Run's first GRACE seconds (finds.gd): opened here, so
	# what the Anointed and the Journeyman leave can be checked from the start.
	game.finds.grace = 0.0
	if game.director.elapsed < 1.2:
		return
	_started = true
	set_process(false)
	_run()


func _run() -> void:
	var lead: LeadRat = game._rat
	var colony: Colony = game._colony
	var vigil: Node = game.vigil
	var d: RoundDirector = game.director
	_check(vigil.on, "director on")
	for i in 12:
		colony.spawn_adult_at(lead.global_position + Vector3(cos(i * 0.52), 0.0, sin(i * 0.52)) * 1.3)

	# The Anointed: two kinds' attacks by turns, three times the Infection.
	var t: RefCounted = vigil.bring_elite(_open_near(lead.global_position + Vector3(8.0, 0.0, -3.0)), true, true)
	_check(t != null and t.anointed and t.fight.second != "" and t.fight.second != t.kind, "anointed %s+%s" % [t.kind if t else "", t.fight.second if t else ""])
	if t == null:
		_finish()
		return
	var plain: float = 0.12 / (1.0 + 0.30 * d.town_minutes())
	_check(t.person.infection.gain_multiplier < plain * 0.4, "anointed gain %.4f of %.4f" % [t.person.infection.gain_multiplier, plain])
	await _wait(0.8)
	await _save("director_1_anointed_in")
	var kinds: Array[String] = []
	var waited := 0.0
	var shot_warning := false
	while kinds.size() < 2 and waited < 30.0 and t.state == "worn":
		if t.fight.phase == "warning" and kinds.size() == t.fight.casts:
			kinds.append(t.fight.kind)
			if not shot_warning:
				shot_warning = true
				await _wait(0.3)
				await _save("director_2_anointed_warning")
				waited += 0.3
				continue
		await _wait(0.05)
		waited += 0.05
	_check(kinds.size() == 2 and kinds[0] != kinds[1], "anointed blows %s" % ",".join(kinds))
	await _save("director_3_anointed_second_blow")
	var before: Dictionary = game.finds.sources.duplicate()
	t.person.infection.apply_direct(100.0)
	await _wait(0.8)
	var finds: Dictionary = game.finds.sources
	_check(int(finds.get("anointed", 0)) == int(before.get("anointed", 0)) + 1 and int(finds.get("elite", 0)) == int(before.get("elite", 0)) + 1, "anointed left two Finds %s" % str(finds))
	_check(vigil.anointed_killed == 1 and t.state in ["falls", "lies"], "anointed fell %s" % t.state)
	await _save("director_4_anointed_fallen")

	# The Journeyman: walks in from the street, half the Infection, no Ward.
	var bounty := d.bounty
	var j: Node3D = vigil.bring_journeyman(_open_near(lead.global_position + Vector3(-11.0, 0.0, 4.0)), true)
	var raid: Node = j.get("raid")
	_check(j.has_meta("journeyman") and str(j.get("title")).begins_with("Journeyman of the "), "journeyman %s" % str(j.get("title")))
	_check(raid.meter.ward_at.is_empty(), "journeyman has no Ward")
	_check(game.hunters_out() == 0 and get_tree().get_node_count_in_group("exterminator") == 1, "journeyman is not a hunt")
	var figure: Node = j.get("figure")
	_check(figure == null or is_equal_approx(float(figure.scale_by), 0.8), "journeyman drawn at 0.8")
	var trophy: RefCounted = null
	for each: RefCounted in game.rites.trophies:
		if each.journeyman and each.boss == j:
			trophy = each
	_check(trophy != null, "journeyman wears a Trophy")
	await _until(func() -> bool: return j.get("action") != "walk_in", 8.0)
	await _save("director_5_journeyman_in")
	await _wait(2.0)
	await _save("director_6_journeyman_fights")
	before = game.finds.sources.duplicate()
	var inf := j.get_node("Infection") as InfectionComponent
	inf.gain_cap = 0.0
	inf.bite(100000, 1000)
	await _wait(3.0)
	finds = game.finds.sources
	_check(vigil.journeymen_killed == 1 and d.bounty == bounty, "journeyman beaten, bounty %d" % d.bounty)
	_check(int(finds.get("journeyman", 0)) == int(before.get("journeyman", 0)) + 1, "journeyman left one Find")
	_check(trophy != null and trophy.state in ["falls", "lies"], "journeyman's Trophy lies")
	await _save("director_7_journeyman_fallen")

	# A real Exterminator needs the place a Journeyman holds: he gives way.
	var second: Node3D = vigil.bring_journeyman(_open_near(lead.global_position + Vector3(-14.0, 0.0, -6.0)), true)
	var real: Node3D = game._spawner.spawn_exterminator()
	_check(real != null and get_tree().get_node_count_in_group("exterminator") == 2, "real one beside the Journeyman")
	var other: Node3D = game._spawner.spawn_exterminator()
	await _wait(0.1)
	_check(other != null and vigil.dismissed == 1 and not is_instance_valid(second) and game.hunters_out() == 2, "Journeyman gave way")

	# The Hourglass holds the purse too.
	Hourglass.start()
	var earned: float = vigil.earned
	await _wait(1.0)
	_check(is_equal_approx(vigil.earned, earned), "purse held")
	Hourglass.stop()
	_finish()


func _finish() -> void:
	_sheet()
	print("DIRECTOR_FILM ok=%s %s summary=%s" % [_ok, " ".join(_notes), JSON.stringify(game.vigil.summary())])
	get_tree().quit(0 if _ok else 1)


func _until(test: Callable, most: float) -> void:
	var waited := 0.0
	while not test.call() and waited < most:
		await _wait(0.05)
		waited += 0.05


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
	sheet.save_jpg(root.path_join("director_sheet.jpg"), 0.9)
