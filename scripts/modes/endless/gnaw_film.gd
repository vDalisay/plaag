## Opt-in film of the Colony's three gnaws (--endless-probe --gnaw-film), in a
## real street with a Colony at the Lead Rat's heel: the least (a townsperson, a
## cat), the lesser (a Journeyman, an Elite), a busy street of twelve townspeople
## killed at once, and last the big one, an Executioner stunned with the Surge
## held on him until he shrugs it off. Each meal is filmed a frame every 0.1 s of
## the street's time, the street stopped while each is taken. Pictures go to
## PLAAG_TEST_ROOT: every frame whole (gnaw_<tag>_<nn>.jpg), a sheet a meal cut
## round it, and the meals side by side from their first frame
## (gnaw_side_by_side.jpg: boss, Journeyman, Elite, townsperson, cat).
extends Node

const Gnaws := preload("res://scripts/modes/endless/gnaws.gd")
## A cell of the sheets, and the street's time between frames.
const CELL := Vector2i(330, 236)
const STEP := 0.1
## The columns of the side-by-side sheet, and its rows (1.5 s).
const SIDE := ["boss", "lesser_journeyman", "lesser_elite", "least_person", "least_cat"]
const SIDE_ROWS := 16

var game: Node
var _started := false
var _view := 13.0
var _mark := Node3D.new()
var _focus := Vector3.INF
var _notes := PackedStringArray()
var _ok := true
var _hint: Control
var _spare: Node3D
var _reels := {}
var _called := []
## Where the Lead Rat is kept while a meal is filmed (staging: he would go to it).
var _lead_at := Vector3.INF


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100
	add_child(_mark)


func _process(_delta: float) -> void:
	if game == null or game.director == null:
		return
	# Nothing may end the street or stop it with a page while the film runs.
	game._rat.god_mode = true
	game.next_hand = INF
	game.quiet_until = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	game.prey._direct = 1e9
	if _hint == null:
		_hint = get_tree().root.find_child("SurgeHint", true, false) as Control
	if _hint != null:
		_hint.visible = false
	# The gorging mouth would frame the meal out of the picture.
	var mouth := game._colony.get_node_or_null(^"GorgeMouth") as CanvasLayer
	if mouth != null:
		mouth.visible = false
	# Setup, not proof: whoever is to be filmed lives until the film says.
	if is_instance_valid(_spare):
		var inf := _spare.get_node_or_null("Infection") as InfectionComponent
		if inf != null and inf.value > 30.0:
			inf._set_value(30.0)
	if _lead_at.is_finite():
		var lead: Node3D = game._rat
		lead.global_position = Vector3(_lead_at.x, lead.global_position.y, _lead_at.z)
		if lead is CharacterBody3D:
			(lead as CharacterBody3D).velocity = Vector3.ZERO
	var cam: Camera3D = game._camera
	cam.set("swarm_view", false)
	cam.set("max_swarm_zoom", 0.0)
	cam.set("distance", _view / (2.0 * tan(deg_to_rad(float(cam.get("fov_deg"))) * 0.5)))
	cam.set("_cur_distance", cam.get("distance"))
	if _started or game.director.elapsed < 6.0:
		return
	_started = true
	_run()


func _run() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	for c: Node3D in game.prey.creatures.duplicate():
		game.prey._leave(c)
	var home := _open(game._rat.global_position)
	_put_lead(home)
	_aim(home, 13.0)
	await _wait(0.5)
	await _least_person(_open(home + Vector3(4.0, 0.0, 0.0)))
	await _least_cat(_open(home + Vector3(-6.0, 0.0, 0.0)))
	await _lesser_journeyman(_open(home + Vector3(12.0, 0.0, 0.0)))
	await _lesser_elite(_open(home + Vector3(-14.0, 0.0, 0.0)))
	await _busy(_open(home + Vector3(20.0, 0.0, 0.0)))
	await _boss(_open(home + Vector3(-22.0, 0.0, 0.0)))
	Engine.time_scale = 1.0
	_sheets()
	var g: Node = Gnaws.of(get_tree())
	_notes.append("totals:lesser=%d,least=%d,dropped=%d,jolts=%d,peak_rats=%d" % [g.started[Gnaws.LESSER], g.started[Gnaws.LEAST], g.dropped, g.jolts, g.peak_rats])
	print("GNAW_FILM ok=%s %s" % [_ok, " ".join(_notes)])
	get_tree().quit(0 if _ok else 1)


# ------------------------------------------------------------------ the meals
## Each meal on its own patch of street, the Lead Rat `back` metres off it with a
## fresh Colony of `rats` at his heel (the last scene's sent away).
func _scene(spot: Vector3, back: float, rats: int) -> void:
	var colony: Colony = game._colony
	for id: int in colony.sim.rat_ids():
		colony.sim.kill_rat(id)
	colony.settle()
	_put_lead(spot + Vector3(-back, 0.0, 0.5))
	_aim(spot, 13.0)
	await _wait(0.4)
	var lead: Vector3 = game._rat.global_position
	for i in rats:
		colony.spawn_adult_at(_open(lead + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (0.8 + sqrt(float(i)) * 0.36)))
	await _wait(1.4)


func _least_person(spot: Vector3) -> void:
	await _scene(spot, 4.0, 36)
	var p: Variant = _people(spot, 1)[0]
	await _wait(0.3)
	await _meal("least_person", [p], Gnaws.LEAST, 16)


func _least_cat(spot: Vector3) -> void:
	var prey: Node = game.prey
	await _scene(spot, 2.6, 36)
	prey._flocks += 1
	var c: Node3D = prey._put("cat", spot, 0.0)
	if c == null:
		_check(false, "cat_put")
		return
	c.state = prey.AWAY
	c.velocity = Vector3.ZERO
	c.size = float(prey.KINDS["cat"][5])
	await _wait(0.2)
	# Thrown away from the Lead Rat; it lies about a metre and a half off.
	var away: Vector3 = (c.position - game._rat.global_position)
	away.y = 0.0
	_aim(c.position + away.normalized() * 1.4, 13.0)
	var g: Node = Gnaws.of(get_tree())
	var before: int = g.started[Gnaws.LEAST]
	c.infection.bite(1000.0, 0.0)
	await _reel("least_cat", 16)
	_check(g.started[Gnaws.LEAST] == before + 1 and int(g.last.step) == Gnaws.LEAST, "least_cat_piled")
	_notes.append("least_cat:rats=%d" % int(g.last.get("rats", 0)))


func _lesser_journeyman(spot: Vector3) -> void:
	await _scene(spot, 4.2, 44)
	var j: Node3D = game.vigil.bring_journeyman(spot, true, "catcher")
	if j == null:
		_check(false, "journeyman_came")
		return
	_spare = j
	var id := j.get_instance_id()
	await _until(func() -> bool: return not is_instance_id_valid(id) or str(j.get("action")) not in ["walk_in", "entrance"], 10.0)
	await _wait(0.4)
	if not is_instance_id_valid(id):
		_check(false, "journeyman_lived")
		return
	j.global_position = spot
	_put_lead(spot + Vector3(-4.2, 0.0, 0.5))
	await _wait(0.15)
	_aim(j.global_position, 13.0)
	_spare = null
	var g: Node = Gnaws.of(get_tree())
	var before: int = g.started[Gnaws.LESSER]
	var inf := j.get_node("Infection") as InfectionComponent
	inf.gain_cap = 0.0
	inf.bite(100000, 1000)
	await _reel("lesser_journeyman", 18)
	_check(g.started[Gnaws.LESSER] == before + 1 and int(g.last.step) == Gnaws.LESSER, "lesser_journeyman_piled")
	_notes.append("lesser_journeyman:rats=%d" % int(g.last.get("rats", 0)))
	await _until(func() -> bool: return not is_instance_id_valid(id), 3.0)


func _lesser_elite(spot: Vector3) -> void:
	await _scene(spot, 4.2, 44)
	var t: RefCounted = game.rites.roster.bring(spot, false)
	if t == null or t.person == null:
		_check(false, "elite_came")
		return
	var p: Variant = t.person
	p.infection.ward_left = INF
	await _wait(0.5)
	p.position = spot
	_put_lead(spot + Vector3(-4.2, 0.0, 0.5))
	await _meal("lesser_elite", [p], Gnaws.LESSER, 18)


## Twelve come to market and die at once: the street keeps to a few piles and one jolt.
func _busy(spot: Vector3) -> void:
	await _scene(spot, 3.0, 70)
	var folk := _people(spot + Vector3(-1.6, 0.0, -0.5), 6) + _people(spot + Vector3(1.6, 0.0, -0.5), 6)
	await _wait(0.4)
	_aim(spot, 21.0)
	await _wait(0.2)
	var g: Node = Gnaws.of(get_tree())
	var jolts: int = g.jolts
	var dropped: int = g.dropped
	var started: int = g.started[Gnaws.LEAST]
	var most := [0, 0]
	var dead := 0
	for p: Variant in folk:
		if is_instance_valid(p) and not p.infection.is_dead():
			p.infection._set_value(100.0)
			dead += 1
	var sample := func() -> void:
		most[0] = maxi(int(most[0]), g.count(Gnaws.LEAST))
		most[1] = maxi(int(most[1]), g.drawn())
	await _reel("busy", 16, sample, 12.0)
	var piled: int = g.started[Gnaws.LEAST] - started
	_check(dead >= 10 and piled >= 2 and int(most[0]) <= int(Gnaws.STEPS[Gnaws.LEAST].most) and g.jolts - jolts <= 1,
		"busy_street_calm")
	_notes.append("busy:dead=%d,piles=%d,dropped=%d,most_at_once=%d,rats_at_once=%d,jolts=%d" % [dead, piled, g.dropped - dropped, most[0], most[1], g.jolts - jolts])


## The big one: an Executioner's ward broken, the Surge held on him, the Colony
## rung round him until he shrugs it off.
func _boss(spot: Vector3) -> void:
	await _scene(spot, 3.0, 90)
	var boss: Node3D = game.call_hunter("executioner")
	if boss == null:
		_check(false, "boss_came")
		return
	_spare = boss
	var id := boss.get_instance_id()
	await _until(func() -> bool: return not is_instance_id_valid(id) or (bool(boss.get("has_arrived")) and str(boss.get("action")) not in ["walk_in", "entrance"]), 14.0)
	if not is_instance_id_valid(id):
		_check(false, "boss_lived")
		return
	boss.global_position = spot
	_put_lead(spot + Vector3(-1.6, 0.0, 0.5))
	await _wait(0.8)
	_aim(spot, 13.0)
	Input.action_press(&"surge")
	await _wait(0.3)
	boss.raid.engaged = true
	boss.raid._break_ward()
	var most := [0]
	var sample := func() -> void:
		most[0] = maxi(int(most[0]), int(game._colony.query_crowd(spot, 1.9).count))
	await _reel("boss", 50, sample)
	Input.action_release(&"surge")
	_spare = null
	_check(int(most[0]) > int(Gnaws.STEPS[Gnaws.LESSER].rats), "boss_pile_biggest")
	_notes.append("boss:rats_within_1.9m=%d,shrugs=%d" % [most[0], int(boss.raid.shrug.strikes) if is_instance_id_valid(id) else -1])


## `who` die at once, the view on the first of them, and the reel runs; the pile
## is checked to be of `step`.
func _meal(tag: String, who: Array, step: int, frames: int) -> void:
	var g: Node = Gnaws.of(get_tree())
	var before: int = g.started[step]
	_aim(who[0].position, 13.0)
	for p: Variant in who:
		if is_instance_valid(p) and not p.infection.is_dead():
			p.infection._set_value(100.0)
	await _reel(tag, frames)
	_check(g.started[step] == before + who.size() and int(g.last.step) == step, tag + "_piled")
	_notes.append("%s:rats=%d" % [tag, int(g.last.get("rats", 0))])

# ------------------------------------------------------------------ filming
## A frame every STEP s of the street's time, `count` of them from now, the street
## stopped while each is taken; `during` is called after each. Kept whole, and cut
## down round the meal (`metres` of it tall) for the sheets.
func _reel(tag: String, count: int, during := Callable(), metres := 7.5) -> void:
	var cells: Array[Image] = []
	for i in count:
		Engine.time_scale = 0.0
		var img: Image = await _grab()
		if img != null:
			img.save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join("gnaw_%s_%02d.jpg" % [tag, i]), 0.85)
			cells.append(_cell(img, metres))
		Engine.time_scale = 1.0
		await get_tree().create_timer(STEP, true, false, false).timeout
		if during.is_valid():
			during.call()
	_reels[tag] = cells


func _grab() -> Image:
	if DisplayServer.get_name() == "headless" or OS.get_environment("PLAAG_TEST_ROOT").is_empty():
		return null
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _cell(img: Image, metres: float) -> Image:
	var cam: Camera3D = game._camera
	var px := get_viewport().get_visible_rect().size
	var at := cam.unproject_position(_focus) * Vector2(img.get_width() / px.x, img.get_height() / px.y)
	var h := int(img.get_height() * metres / _view)
	var w := int(h * float(CELL.x) / CELL.y)
	var box := Rect2i(int(at.x) - w / 2, int(at.y) - h / 2, w, h).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	var out := img.get_region(box)
	out.resize(CELL.x, CELL.y, Image.INTERPOLATE_BILINEAR)
	out.convert(Image.FORMAT_RGB8)
	return out


func _sheets() -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty() or _reels.is_empty():
		return
	for tag: String in _reels:
		var cells: Array = _reels[tag]
		if cells.is_empty():
			continue
		var cols := 8
		var rows := ceili(cells.size() / float(cols))
		var sheet := Image.create(CELL.x * cols, CELL.y * rows, false, Image.FORMAT_RGB8)
		for i in cells.size():
			sheet.blit_rect(cells[i], Rect2i(Vector2i.ZERO, CELL), Vector2i(i % cols, i / cols) * CELL)
		sheet.save_jpg(root.path_join("gnaw_%s_sheet.jpg" % tag), 0.9)
	var side := Image.create(CELL.x * SIDE.size(), CELL.y * SIDE_ROWS, false, Image.FORMAT_RGB8)
	for c in SIDE.size():
		var cells: Array = _reels.get(SIDE[c], [])
		for r in mini(SIDE_ROWS, cells.size()):
			side.blit_rect(cells[r], Rect2i(Vector2i.ZERO, CELL), Vector2i(c, r) * CELL)
	side.save_jpg(root.path_join("gnaw_side_by_side.jpg"), 0.9)


# ------------------------------------------------------------------ the street
## `n` people come to market round `at`, warded until the film kills them.
func _people(at: Vector3, n: int) -> Array:
	var crowd: Node = game.crowd
	var band: RefCounted = crowd.new_band("market")
	band.home = at
	band.anchor = at
	band.waiting = n
	crowd.bands.append(band)
	var out := []
	for i in n:
		var a := i * 2.39996
		var p: Variant = crowd.recruit(band, _open(at + Vector3(cos(a), 0.0, sin(a)) * (0.4 + 0.45 * i)), Vector2.ZERO)
		p.infection.ward_left = INF
		_called.append(p)
		out.append(p)
	game.effects.arms.place(out)
	return out


## Adults about `at` until the Colony has `n` within six metres of it.
func _top_up(at: Vector3, n: int) -> void:
	var colony: Colony = game._colony
	var have: int = int(colony.query_crowd(at, 6.0).count)
	for i in maxi(0, n - have):
		colony.spawn_adult_at(_open(at + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (1.0 + sqrt(float(i)) * 0.42)))


func _aim(at: Vector3, view: float) -> void:
	var cam: Camera3D = game._camera
	_focus = Vector3(at.x, 0.0, at.z)
	_mark.global_position = _focus
	cam.set("_target", _mark)
	_view = view
	cam.set("distance", _view / (2.0 * tan(deg_to_rad(float(cam.get("fov_deg"))) * 0.5)))
	cam.call("snap")


func _put_lead(at: Vector3) -> void:
	var lead: Node3D = game._rat
	var flat := _open(at)
	_lead_at = flat
	lead.global_position = Vector3(flat.x, lead.global_position.y, flat.z)
	if lead is CharacterBody3D:
		(lead as CharacterBody3D).velocity = Vector3.ZERO


func _open(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


func _until(test: Callable, most: float) -> void:
	var waited := 0.0
	while not test.call() and waited < most:
		await _wait(0.05)
		waited += 0.05


func _check(pass_: bool, note: String) -> void:
	if not pass_:
		_notes.append("FAIL:" + note.replace(" ", "_"))
	_ok = _ok and pass_


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout
