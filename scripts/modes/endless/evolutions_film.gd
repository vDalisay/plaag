## Opt-in film of the Breeds' Evolutions (--endless-probe --evolutions-film): the
## Swollen Dead thrown and bursting where they land, Black Fog over a packed
## swarm, a grown Sewer King among Brutes, a Black Lightning bolt across the
## screen, all four in the red Rage period, the four Evolutions' leaves and the
## Plague-bearer's new mark. Built on the Breeds' film (its staging helpers).
## Pictures and a contact sheet go to PLAAG_TEST_ROOT. --evolutions-look=<part,...>
## films only those parts (swollen, fog, kings, lightning, rage, marks, leaves).
extends "res://scripts/modes/endless/breeds_film.gd"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100
	_parts = PackedStringArray(["swollen", "fog", "kings", "lightning", "rage", "marks", "leaves"])
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--evolutions-look="):
			_parts = arg.get_slice("=", 1).split(",")


func _process(delta: float) -> void:
	super(delta)
	# The Lead Rat kept whole, so the low-health jaws stay off the pictures.
	if game != null and is_instance_valid(game._rat):
		game._rat.health = game._rat.max_health


func _run() -> void:
	var lead: Node3D = game._rat
	_clear_street()
	var home := _clear(lead.global_position, 10, 7)
	_put_lead(home)
	await _wait(0.5)
	var breeds: Node = game.effects.breeds
	# Every Evolution awake for the whole film; each part holds only its own Breed.
	breeds.evolve("swollen,fog,kings,lightning", game)
	if "marks" in _parts:
		await _marks(home)
	if "swollen" in _parts:
		await _swollen(home)
	if "fog" in _parts:
		await _fog(home)
	if "kings" in _parts:
		await _kings(home)
	if "lightning" in _parts:
		await _lightning(home)
	if "rage" in _parts:
		await _rage(home)
	if "leaves" in _parts:
		_evolution_leaves()
	_sheet_as("evolutions_sheet.jpg")
	_notes.append("chains=%d links=%d thrown=%d longest=%d fog_feeds=%d fog_ticks=%d fog_people=%d king_meals=%d bolts=%d bolt_leaps=%d bolt_bites=%d" % [
		breeds.chains, breeds.links, breeds.thrown, breeds.longest, breeds.fog_feeds, breeds.fog_ticks, breeds.fog_people,
		game._colony.sim.king_meals(), breeds.bolts, breeds.bolt_leaps, breeds.bolt_bites])
	print("EVOLUTIONS_FILM ok=%s %s" % [_ok, " ".join(_notes)])
	print("ENDLESS_SAMPLE {}")
	get_tree().quit(0 if _ok else 1)


## The Plague-bearer's new mark beside a plain Adult, close and at 34 m.
func _marks(home: Vector3) -> void:
	_reset_colony()
	game.effects.breeds.force("bearer:7")
	_put_lead(home)
	await _wait(0.2)
	_swarm(40)
	_view = 6.6
	await _wait(1.2)
	await _save("bearer_mark_6")
	_view = 34.0
	_reset_colony()
	_swarm(400)
	await _wait(1.0)
	await _save("bearer_mark_34")


## Bloaters at seven stacks against a mob: a blow kills a knot of them where the
## town is, their bursts throw the dead, and the dead burst where they land.
func _swollen(home: Vector3) -> void:
	var colony: Colony = game._colony
	_reset_colony()
	game.effects.breeds.force("bloater:7")
	_put_lead(home)
	await _wait(0.2)
	_swarm(90)
	_view = 13.0
	await _wait(1.0)
	var breeds: Node = game.effects.breeds
	var town := _crowd_at(home + Vector3(3.0, 0.0, 0.0), 34, 6.0)
	await _wait(0.6)
	Engine.time_scale = 0.25
	_sicken(town)
	var killed := colony.kill_followers_in_circle(_thickest(_town_near(game._rat.global_position, 8.0), 3.0), 2.2).size()
	var thrown: int = breeds.thrown
	var links: int = breeds.links
	await _until(func() -> bool: return breeds.thrown > thrown, 3.0)
	await _wait(0.5)
	await _save("swollen_thrown_13")
	await _until(func() -> bool: return breeds.links > links, 4.0)
	await _wait(0.12)
	await _save("swollen_land_13")
	_sicken(town)
	await _until(func() -> bool: return breeds.longest >= 2, 4.0)
	await _wait(0.2)
	await _save("swollen_chain_13")
	Engine.time_scale = 1.0
	_view = 7.0
	await _wait(0.3)
	Engine.time_scale = 0.25
	_sicken(town)
	links = breeds.links
	colony.kill_followers_in_circle(_thickest(_town_near(game._rat.global_position, 6.0), 3.0), 2.2)
	await _until(func() -> bool: return breeds.links > links, 4.0)
	await _wait(0.1)
	await _save("swollen_7")
	Engine.time_scale = 1.0
	_notes.append("swollen_killed=%d bursts=%d hits=%d" % [killed, breeds.bursts, breeds.burst_hits])
	_check(breeds.links > 0, "swollen_links=%d" % breeds.links)
	_dismiss(town)


## Everyone of `town` still standing a breath from death, so a burst kills them.
func _sicken(town: Array) -> void:
	for p: Variant in town:
		if is_instance_valid(p) and not p.infection.is_dead():
			p.infection._set_value(92.0)


## Waits (real time) until `done` holds, `most` seconds at most.
func _until(done: Callable, most: float) -> void:
	var waited := 0.0
	while not done.call() and waited < most:
		await _wait(0.03)
		waited += 0.03


## Plague-bearers at seven stacks among a market: their Bites feed one fog that
## follows the swarm, open over the pool and hatched at its edges.
func _fog(home: Vector3) -> void:
	_reset_colony()
	game.effects.breeds.force("bearer:7")
	_put_lead(home)
	await _wait(0.2)
	_swarm(140)
	_view = 13.0
	await _wait(0.6)
	var town := _crowd_at(home + Vector3(0.0, 0.0, 0.0), 50, 12.0)
	await _wait(4.0)
	await _save("fog_13")
	_view = 7.0
	await _wait(0.4)
	await _save("fog_7")
	# A packed swarm: the fog over its edges, the pool and the street open.
	_view = 34.0
	_swarm(800)
	town.append_array(_crowd_at(home + Vector3(4.0, 0.0, 0.0), 60, 18.0))
	await _wait(4.0)
	await _save("fog_34")
	_check(game.effects.breeds.fog().size() > 0, "fog_patches=%d" % game.effects.breeds.fog().size())
	_dismiss(town)


## Sewer Brutes with grown Kings among them, close and at 13 m, and a King's Bite
## knocking a band flat.
func _kings(home: Vector3) -> void:
	var sim: ColonySim = game._colony.sim
	_reset_colony()
	game.effects.breeds.force("brute:7")
	_put_lead(home)
	await _wait(0.2)
	_swarm(70)
	await _wait(0.3)
	var ids := sim.rat_ids()
	for k in mini(ids.size(), 9):
		sim.set_rat_grown(ids[k * 7 % ids.size()], [6, 4, 2, 5, 3, 1, 6, 2, 4][k])
	_view = 13.0
	await _wait(1.0)
	await _save("kings_13")
	var town := _mob_at(home + Vector3(8.0, 0.0, 0.5), 24)
	Engine.time_scale = 0.25
	var knocks: int = game.effects.breeds.knocks
	var waited := 0.0
	while game.effects.breeds.knocks - knocks < 3 and waited < 2.5:
		await _wait(0.05)
		waited += 0.05
	await _wait(0.05)
	await _save("kings_knock_13")
	Engine.time_scale = 1.0
	_view = 6.6
	await _wait(0.3)
	await _save("kings_6")
	_view = 34.0
	await _wait(0.3)
	await _save("kings_34")
	_check(sim.grown_counts()[6] >= 1, "kings=%s" % [sim.grown_counts()])
	_dismiss(town)


## Runners at seven stacks, the Lead Rat running down a street of people: a bolt
## leaps from person to person across the screen.
func _lightning(home: Vector3) -> void:
	var breeds: Node = game.effects.breeds
	_reset_colony()
	game.effects.breeds.force("runner:7")
	_put_lead(home)
	await _wait(0.2)
	_swarm(160)
	_view = 34.0
	var town := _crowd_at(home + Vector3(12.0, 0.0, 0.0), 70, 22.0)
	await _wait(1.0)
	# At a run: the bolt reaches farthest.
	_steer(Vector3.RIGHT)
	await _wait(0.8)
	var bolts: int = breeds.bolts
	breeds._kills = 99
	breeds._bolt_after = 0.0
	Engine.time_scale = 0.2
	var waited := 0.0
	while breeds.bolts == bolts and waited < 1.0:
		await _wait(0.02)
		waited += 0.02
	# A hop each 0.045 s of the street: a fifth of that here.
	await _wait(1.2)
	await _save("bolt_34_a")
	await _wait(1.2)
	await _save("bolt_34_b")
	Engine.time_scale = 1.0
	_view = 13.0
	await _wait(0.6)
	bolts = breeds.bolts
	breeds._kills = 99
	breeds._bolt_after = 0.0
	Engine.time_scale = 0.2
	waited = 0.0
	while breeds.bolts == bolts and waited < 1.0:
		await _wait(0.02)
		waited += 0.02
	await _wait(0.6)
	await _save("bolt_13")
	await _wait(0.6)
	await _save("bolt_13_b")
	Engine.time_scale = 1.0
	_steer(Vector3.ZERO)
	_check(breeds.bolts > 0 and breeds.bolt_bites > 0, "bolts=%d bites=%d" % [breeds.bolts, breeds.bolt_bites])
	_dismiss(town)


## All four Breeds and their Evolutions in one swarm, and the red Rage period over it.
func _rage(home: Vector3) -> void:
	var breeds: Node = game.effects.breeds
	var sim: ColonySim = game._colony.sim
	_reset_colony()
	breeds.force("bloater:3,bearer:3,brute:3,runner:3")
	_put_lead(home)
	await _wait(0.2)
	_swarm(600)
	var ids := sim.rat_ids()
	var grown := 0
	for id in ids:
		if grown < 6 and sim.rat_breed(id) == 3:
			sim.set_rat_grown(id, 4 + grown % 3)
			grown += 1
	_view = 13.0
	await _wait(0.8)
	var town := _crowd_at(home + Vector3(2.0, 0.0, 0.0), 40, 12.0)
	await _wait(3.0)
	breeds._kills = 99
	breeds._bolt_after = 0.0
	var rage: Node = game.rage
	rage.level = 1.0
	rage.pending = 0.0
	Engine.time_scale = 0.1
	rage.fire()
	await _wait(0.03)
	await _save("rage_strike_13")
	Engine.time_scale = 1.0
	await _wait(0.6)
	await _save("rage_burn_13")
	_view = 34.0
	await _wait(0.3)
	await _save("rage_burn_34")
	_dismiss(town)


## The four Evolutions' leaves as the picker prints a leaf that wakes one.
func _evolution_leaves() -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	var sheet := Image.create_empty(284 * 4, 450, false, Image.FORMAT_RGBA8)
	sheet.fill(Woodcut.INK_COLOR)
	var i := 0
	for id: String in Breeds.PERKS.slice(1):
		var p: PerkDef = game.perks[id]
		var other: PerkDef = game.perks[p.partner]
		var info := {"perk": p, "have": p.max_stacks - 1, "need": p.max_stacks, "partner": other, "partner_have": 1, "partner_need": 1, "awakens": p.evolution}
		var block := Emblems.image(Emblems.leaf_svg(info), 1.0)
		sheet.blend_rect(block, Rect2i(Vector2i.ZERO, block.get_size()), Vector2i(i * 284, 0))
		i += 1
	sheet.save_jpg(root.path_join("evolutions_leaves.jpg"), 0.94)


func _save(tag: String) -> void:
	_n += 1
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(root.path_join("evolutions_%02d_%s.jpg" % [_n, tag]), 0.85)
	img.resize(SHEET_CELL.x, SHEET_CELL.y, Image.INTERPOLATE_BILINEAR)
	img.convert(Image.FORMAT_RGB8)
	_shots.append(img)


func _sheet_as(file: String) -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if _shots.is_empty() or root.is_empty():
		return
	var cols := 4
	var rows := ceili(_shots.size() / float(cols))
	var sheet := Image.create(SHEET_CELL.x * cols, SHEET_CELL.y * rows, false, Image.FORMAT_RGB8)
	for i in _shots.size():
		sheet.blit_rect(_shots[i], Rect2i(Vector2i.ZERO, SHEET_CELL), Vector2i(i % cols, i / cols) * SHEET_CELL)
	sheet.save_jpg(root.path_join(file), 0.9)
