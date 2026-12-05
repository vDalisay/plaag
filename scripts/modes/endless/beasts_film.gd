## Opt-in film of the beasts (--endless-probe --beasts-film): the Prey and the
## Siege Cow side by side for scale, alive and dead; every drawing of the town dog
## beside a cat and a pig; a dog let loose on the Lead Rat; a cow thrown into the
## street, followed down, landing and lying under the Colony; and the Prey killed
## among the Colony, their carcasses gorged. --beasts-film=<scene>+<scene> films
## only those of: costs, lineup, dogs, hounds, fight, cow, dead. Each picture (beasts_NN_<tag>.jpg)
## and a contact sheet (beasts_sheet.jpg) go to PLAAG_TEST_ROOT.
extends Node

const SHEET_CELL := Vector2i(480, 270)
const Figures := preload("res://scripts/modes/endless/prey_figures.gd")
const BossFoundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
const ElitesFoundry := preload("res://scripts/modes/endless/elites/foundry.gd")
const COW_SIZE := 1.9
## The woodcut the cow is cut after: the Urus in Herberstein (1556).
const REFERENCE := "res://docs/work/modes/endless/cow/reference/urus_herberstein_1556.png"

var game: Node
var _started := false
var _view := 0.0                 # metres of street the page is high; 0: the game's own
var _focus := Vector3.INF        # where the page looks, when not at the Lead Rat
var _shots: Array[Image] = []
var _n := 0
var _notes := PackedStringArray()
var _ok := true
var _hint: Control
## Drawn over the street every frame: [kind, drawing, place, yaw, size, tilt].
var _staged: Array = []
## Cows drawn over the street every frame, as cows.gd draws them.
var _cows: Array[Dictionary] = []
## Street drawings held still over the street: [pool, transform].
var _placed: Array = []
## Full pictures kept by tag for the sheet beside the reference.
var _kept: Dictionary = {}
var _drawn_frame := -1
var _cows_shown := false
var _scenes := PackedStringArray(["costs", "lineup", "dogs", "hounds", "fight", "cow", "dead"])


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--beasts-film="):
			_scenes = arg.trim_prefix("--beasts-film=").split("+", false)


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
	var cam: Camera3D = game._camera
	if _view > 0.0:
		cam.swarm_view = false
		cam.max_swarm_zoom = 0.0
		cam.distance = _view / (2.0 * tan(deg_to_rad(cam.fov_deg) * 0.5))
		cam._cur_distance = cam.distance
	if _focus.is_finite():
		var lead: Vector3 = game._rat.global_position
		cam.global_position += Vector3(_focus.x - lead.x, 0.0, _focus.z - lead.z)
	_stage()
	if _hint == null:
		_hint = get_tree().root.find_child("SurgeHint", true, false) as Control
	if _hint != null:
		_hint.visible = false
	# The gorging mouth would frame the meal out of the picture.
	var mouth := game._colony.get_node_or_null(^"GorgeMouth") as CanvasLayer
	if mouth != null:
		mouth.visible = false
	if _started or game.director.elapsed < 1.2:
		return
	_started = true
	_run()


## What the film puts in the street itself, drawn once a physics frame after the
## Prey and the street weapons have drawn theirs.
func _stage() -> void:
	# The street weapons draw every frame, and only while they run; the film's cows
	# go on after theirs, and are wiped once when the film takes them away.
	var arms: Node = game.effects.arms
	if arms.figures and (not _cows.is_empty() or not _placed.is_empty() or _cows_shown):
		if not arms.active and arms.giants.mass <= 0:
			arms.figures.begin(game._rat.global_position)
		for cow: Dictionary in _cows:
			var drawn: Array = arms.cows.pose(cow)
			if not drawn.is_empty():
				arms.figures.place(drawn[0], drawn[1])
		for held: Array in _placed:
			arms.figures.place(held[0], held[1])
		arms.figures.finish()
		_cows_shown = not _cows.is_empty() or not _placed.is_empty()
	var frame := Engine.get_physics_frames()
	if frame == _drawn_frame or _staged.is_empty():
		return
	_drawn_frame = frame
	var figures: Node = game.prey.figures
	if figures:
		for s: Array in _staged:
			figures.draw(s[0], s[1], s[2], s[3], s[4], s[5] if s.size() > 5 else Vector3.ZERO)
		figures.finish(0.0)


func _run() -> void:
	var lead: Node3D = game._rat
	_clear_street()
	game.prey._kick_gap = 1e9
	var home := _clear(lead.global_position, 13, 6)
	_put_lead(home)
	await _wait(0.6)
	for scene: String in _scenes:
		match scene:
			"lineup": await _lineup(home)
			"dogs": await _dogs(home)
			"fight": await _fight(home)
			"cow": await _cow(home)
			"dead": await _dead(home)
			"costs": _costs()
			"hounds": await _hounds(home)
		_staged.clear()
		_cows.clear()
		_placed.clear()
		_focus = Vector3.INF
		Engine.time_scale = 1.0
	_sheet()
	_beside_reference()
	print("BEASTS_FILM ok=%s shots=%d %s" % [_ok, _n, " ".join(_notes)])
	get_tree().quit(0 if _ok else 1)


## What each drawing of the beasts costs: its inks (surfaces), the passes each ink
## is printed in (a draw call each, for every pose seen), and its vertices.
func _costs() -> void:
	var meshes := {}
	var prey_pools: Dictionary = game.prey.figures._pools
	for key: String in prey_pools:
		if not key.ends_with("!") and key.rstrip("0123456789") in ["dog", "pig", "chick", "pigeon", "hen", "rooster", "cat"]:
			meshes[key] = (prey_pools[key] as MultiMesh).mesh
	var street: Dictionary = game.effects.arms.figures.pools
	for key: String in street:
		if key.begins_with("cow"):
			meshes[key] = (street[key] as MultiMesh).mesh
	for key: String in meshes:
		var mesh: Mesh = meshes[key]
		var verts := 0
		var passes := 0
		for surface in mesh.get_surface_count():
			verts += (mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var pass_material := mesh.surface_get_material(surface) as Material
			while pass_material:
				passes += 1
				pass_material = pass_material.next_pass
		print("BEASTS_COST %s inks=%d passes=%d verts=%d" % [key, mesh.get_surface_count(), passes, verts])


## Every beast in a row, side on, at the size it is in the street: a rival rat, a
## chick, a pigeon, a hen, a rooster, a cat, the dog, the pig and the cow lying in
## its crater; the Lead Rat at the head of the row. Then the dead in the same row.
func _lineup(home: Vector3) -> void:
	var lead: Node3D = game._rat
	var row := home + Vector3(0.0, 0.0, 0.6)
	var side := PI * 0.5
	var sizes: Dictionary = {}
	for kind: String in game.prey.KINDS:
		sizes[kind] = float(game.prey.KINDS[kind][5])
	_put_lead(row + Vector3(-10.6, 0.0, 0.0))
	_staged = [
		["rat", 0, row + Vector3(-8.9, 0.0, 0.0), side, sizes["rat"]],
		["chick", 0, row + Vector3(-7.5, 0.0, 0.0), side, sizes["chick"]],
		["pigeon", 0, row + Vector3(-6.5, 0.0, 0.0), side, sizes["pigeon"]],
		["hen", 0, row + Vector3(-5.3, 0.0, 0.0), side, sizes["hen"]],
		["rooster", 0, row + Vector3(-3.9, 0.0, 0.0), side, sizes["rooster"]],
		["cat", Figures.CAT_WALK, row + Vector3(-2.2, 0.0, 0.0), side, sizes["cat"]],
		["dog", 0, row + Vector3(-0.1, 0.0, 0.0), side, sizes["dog"]],
		["pig", 0, row + Vector3(2.3, 0.0, 0.0), side, sizes["pig"]],
	]
	_cows = [_lying_cow(row + Vector3(7.4, 0.0, 0.0), side)]
	_focus = row + Vector3(0.5, 0.0, 0.0)
	_view = 14.0
	await _wait(1.4)
	await _save("lineup_14")
	_view = 34.0
	await _wait(0.6)
	await _save("lineup_34")
	_view = 14.0
	# The same row dead, as the street lays them out, and the living above it.
	_staged = _staged.map(func(s: Array) -> Array: return [s[0], s[1], (s[2] as Vector3) + Vector3(0.0, 0.0, -3.4), s[3], s[4]])
	var dead := 0
	for s: Array in _staged:
		if s[0] in ["rat"]:
			continue
		_carcass(s[0], (s[2] as Vector3) + Vector3(0.0, 0.0, 3.4), side, s[4])
		dead += 1
	await _wait(0.8)
	await _save("lineup_dead_14")
	_view = 7.0
	_focus = row + Vector3(-5.0, 0.0, -2.0)
	await _wait(0.5)
	await _save("lineup_close_small")
	_focus = row + Vector3(1.2, 0.0, -2.0)
	await _wait(0.5)
	await _save("lineup_close_large")
	_check(dead == 7, "dead_in_row %d" % dead)
	_clear_carcasses()


## Every drawing of the dog in a row, with a cat and a pig at the ends for scale;
## side on, three-quarters towards the page and turned away.
func _dogs(home: Vector3) -> void:
	var count: int = Figures.POSES["dog"]
	var yaws := [PI * 0.5, 2.6, -0.8]
	var names := ["side", "away", "toward"]
	_put_lead(home + Vector3(-9.0, 0.0, 3.0))
	for turn in yaws.size():
		_staged = [["cat", Figures.CAT_WALK, home + Vector3(-2.4 * count * 0.5 - 2.2, 0.0, 0.0), yaws[turn], 0.92]]
		for k in count:
			var at := home + Vector3((k - (count - 1) * 0.5) * 2.4, 0.0, 0.0)
			if k == Figures.DEAD["dog"][0]:
				# Dead, as the street lays it down.
				_staged.append(["dog", k, at + Vector3.UP * 0.17 * 0.92, yaws[turn], 0.92, Vector3(0.0, 0.0, PI * 0.5)])
			else:
				_staged.append(["dog", k, at, yaws[turn], 0.92])
		_staged.append(["pig", 0, home + Vector3(2.4 * count * 0.5 + 2.2, 0.0, 0.0), yaws[turn], 0.88])
		_focus = home
		_view = 12.0
		await _wait(0.8)
		await _save("dogs_%s" % names[turn])
	_staged.clear()


## The other dogs of the street beside the stray, to see that they are of one
## kind: the Rat-catcher's hound standing, running and lunging, and the
## Houndmaster holding his two on their leads (the strays he looses are the dog).
func _hounds(home: Vector3) -> void:
	var shown: Array[MeshInstance3D] = []
	var row := [["hound", "stand", 1.2], ["hound", "run0", 1.2], ["hound", "lunge", 1.2], ["Houndmaster", "hold0", 1.12]]
	for k in row.size():
		var mi := MeshInstance3D.new()
		var kind: String = row[k][0]
		mi.mesh = (ElitesFoundry.now(kind, row[k][1]) if kind == "Houndmaster" else BossFoundry.now(kind, row[k][1])) as Mesh
		game.add_child(mi)
		var x := 9.0 if kind == "Houndmaster" else -9.0 + 3.2 * k
		mi.global_transform = Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * float(row[k][2])), home + Vector3(x, 0.0, 0.0))
		shown.append(mi)
	_staged = [["dog", Figures.Dogs.STAND, home + Vector3(0.6, 0.0, 0.0), PI * 0.5, 0.92], ["dog", Figures.Dogs.BOUND, home + Vector3(3.2, 0.0, 0.0), PI * 0.5, 0.92]]
	_put_lead(home + Vector3(-1.0, 0.0, 4.0))
	_focus = home + Vector3(0.5, 0.0, 0.0)
	_view = 14.0
	await _wait(1.0)
	await _save("hounds_14")
	_focus = home + Vector3(5.0, 0.0, 0.0)
	_view = 8.0
	await _wait(0.5)
	await _save("hounds_close")
	for mi in shown:
		mi.queue_free()
	_staged.clear()


## A stray let loose on the Lead Rat: it stalks, crouches, springs and lands; the
## street slowed to a fifth while it crouches and springs.
func _fight(home: Vector3) -> void:
	var prey: Node = game.prey
	_put_lead(home)
	_focus = home + Vector3(2.4, 0.0, 0.0)
	_view = 9.0
	# The page settles on the Lead Rat before the dog comes.
	await _wait(1.2)
	prey._flocks += 1
	var dog: Node3D = prey._put("dog", home + Vector3(6.5, 0.0, -1.0), 0.0)
	if dog == null:
		_check(false, "no dog")
		return
	dog.set_meta("kennel", true)
	dog.gap = 0.3
	_focus = home + Vector3(2.4, 0.0, 0.0)
	_view = 9.0
	var shot := 0
	var crouched := 0
	var sprang := 0
	var landed := 0
	var t := 0.0
	while t < 9.0 and landed < 3:
		var state: int = dog.state
		if state == prey.STALK and dog.velocity != Vector3.ZERO and shot == 0:
			await _save("fight_stalk")
			shot += 1
		elif state == prey.STARTLE:
			Engine.time_scale = 0.2
			if crouched in [0, 4]:
				await _save("fight_crouch_%d" % crouched)
			crouched += 1
		elif state == prey.SPRING:
			Engine.time_scale = 0.2
			await _save("fight_spring_%d" % sprang)
			sprang += 1
		elif sprang > 0:
			await _save("fight_landed_%d" % landed)
			landed += 1
		# One drawing of the street's own time.
		await _wait(1.0 / 12.0 / Engine.time_scale)
		t += 1.0 / 12.0
	Engine.time_scale = 1.0
	_check(sprang > 0, "dog_sprang %d" % sprang)
	prey._leave(dog)


## A cow thrown into the street: followed down through the air, then its landing
## and bounce seen from the street, every drawing at a quarter of the time; then
## lying in its crater with the Colony and the Lead Rat at it.
func _cow(home: Vector3) -> void:
	var arms: Node = game.effects.arms
	var cows: RefCounted = arms.cows
	var lead: Node3D = game._rat
	if not arms.effects.amount("cow"):
		game._chosen("cow")
	cows.left = 1e9
	var spot := home + Vector3(3.0, 0.0, 0.0)
	_put_lead(home + Vector3(-6.0, 0.0, 2.0))
	await _wait(0.4)
	# Held in the air close up at two turns of her fall, for the sheet beside the
	# reference; turned as cows.gd turns her.
	_view = 12.0
	for k in 2:
		var u: float = [0.40, 0.74][k]
		var turn := Basis.from_euler(Vector3(4.0 * u * 2.0 + 0.4, 0.9, u * 3.0)).scaled(Vector3.ONE * COW_SIZE)
		var held := spot + Vector3.UP * 3.0
		_placed = [["cow_fall", Transform3D(turn, held)]]
		var look: Vector3 = -game._camera.global_transform.basis.z
		_focus = held + look * (held.y / maxf(0.01, -look.y))
		await _wait(0.5)
		await _save("cow_fall_close_%d" % k, true)
	_placed.clear()
	_focus = Vector3.INF
	await _wait(0.2)
	cows._drop(0.0)
	var cow: Dictionary = cows.cows[-1]
	cow.at = spot
	cow.yaw = 0.9
	(cow.zone as DangerZone).set_circle(spot, cows.RADIUS * 0.5, cows.FALL)
	(cow.zone as DangerZone).position = spot
	Engine.time_scale = 0.25
	_view = 16.0
	var drawing := -1
	while float(cow.t) < cows.FALL:
		var now := floori(float(cow.t) * 12.0)
		if now != drawing and now % 2 == 0 and now >= 2:
			drawing = now
			var drawn: Array = cows.pose(cow)
			if not drawn.is_empty():
				# The page follows it down: the street under it along the view.
				var xf: Transform3D = drawn[1]
				var ahead: Vector3 = -game._camera.global_transform.basis.z
				_focus = xf.origin + ahead * (xf.origin.y / maxf(0.01, -ahead.y))
				await _save("cow_fall_%02d" % now)
		await get_tree().process_frame
	_focus = spot
	_view = 20.0
	drawing = -1
	while float(cow.t) < cows.FALL + 0.6:
		var now := floori((float(cow.t) - cows.FALL) * 12.0)
		if now != drawing and now in [0, 1, 2, 4, 6]:
			drawing = now
			await _save("cow_land_%d" % now)
		await get_tree().process_frame
	Engine.time_scale = 1.0
	await _wait(0.6)
	await _save("cow_lying_20")
	_view = 13.0
	await _wait(0.4)
	await _save("cow_lying_13")
	_view = 11.0
	await _wait(0.4)
	await _save("cow_lying_close", true)
	_view = 13.0
	# The Colony at it, and the Lead Rat gorging.
	var colony: Colony = game._colony
	for i in 70:
		colony.spawn_adult_at(_open_near(spot + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (4.5 + sqrt(float(i)) * 0.55)))
	_put_lead(spot + Vector3(-2.6, 0.0, 1.2))
	await _wait(2.6)
	await _save("cow_gorged_13")
	_view = 34.0
	await _wait(0.6)
	await _save("cow_gorged_34")
	_check(cows.cows.size() > 0, "cow_lying")
	for c: Dictionary in cows.cows:
		c.t = cows.FALL + cows.LYING + 1.0
	await _wait(0.3)
	colony.kill_followers_in_circle(spot, 30.0)
	await _wait(1.0)


## The Prey killed among a Colony, so their carcasses are tumbled, lie and are
## gorged; at 13 m and close.
func _dead(home: Vector3) -> void:
	var prey: Node = game.prey
	var colony: Colony = game._colony
	_clear_street()
	_put_lead(home + Vector3(-4.0, 0.0, 1.5))
	await _wait(0.4)
	for i in 34:
		colony.spawn_adult_at(_open_near(home + Vector3(-4.0, 0.0, 1.5) + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (1.2 + sqrt(float(i)) * 0.45)))
	await _wait(1.2)
	var kinds := ["chick", "pigeon", "hen", "rooster", "cat", "dog", "pig"]
	var fallen: Array[Node3D] = []
	prey._flocks += 1
	for k in kinds.size():
		var a := TAU * k / kinds.size() + 0.3
		var c: Node3D = prey._put(kinds[k], home + Vector3(2.0 + cos(a) * 3.2, 0.0, sin(a) * 2.6), 0.0)
		if c:
			c.state = prey.AWAY
			c.velocity = Vector3.ZERO
			c.yaw = a + PI * 0.5
			c.size = float(prey.KINDS[kinds[k]][5])
			fallen.append(c)
	_focus = home + Vector3(0.6, 0.0, 0.6)
	_view = 13.0
	await _wait(0.5)
	await _save("dead_alive_13")
	var before: int = prey._carcasses.size()
	for c in fallen:
		c.infection.bite(1000.0, 0.0)
	# A twelfth of a second of the street's time and the next: tumbling, then down.
	Engine.time_scale = 0.25
	await _wait(0.12 / 0.25)
	await _save("dead_tumble_13")
	await _wait(0.2 / 0.25)
	await _save("dead_bounce_13")
	Engine.time_scale = 1.0
	await _wait(0.9)
	await _save("dead_lying_13")
	_check(prey._carcasses.size() - before == kinds.size(), "carcasses %d" % (prey._carcasses.size() - before))
	await _wait(1.6)
	await _save("dead_gorged_13")
	_view = 7.5
	await _wait(0.4)
	await _save("dead_gorged_close")
	_view = 34.0
	await _wait(0.5)
	await _save("dead_gorged_34")
	colony.kill_followers_in_circle(home, 30.0)
	_clear_carcasses()


func _lying_cow(at: Vector3, yaw: float) -> Dictionary:
	var cows: RefCounted = game.effects.arms.cows
	return {"at": at, "t": cows.FALL + 2.0, "yaw": yaw, "spin": 4.0, "from": Vector3.ZERO}


## A carcass laid down as the Prey lay one, out of the reach of any meal.
func _carcass(kind: String, at: Vector3, yaw: float, size: float) -> void:
	game.prey._carcasses.append({"kind": kind, "pos": at, "vel": Vector3.ZERO, "yaw": yaw, "size": size, "t": 1.0,
		"spin": 0.0, "bounced": true, "life": 1e9, "meal": null, "generation": 0})


func _clear_carcasses() -> void:
	for f: Dictionary in game.prey._carcasses:
		f.life = minf(float(f.life), float(f.t))


func _put_lead(at: Vector3) -> void:
	var lead: Node3D = game._rat
	lead.global_position = Vector3(at.x, lead.global_position.y, at.z)
	if lead is CharacterBody3D:
		(lead as CharacterBody3D).velocity = Vector3.ZERO


## The most open street round `around` (`half_x` either way, `half_z` towards
## the page), well away from anyone of the town; the nearest of the best.
func _clear(around: Vector3, half_x: int, half_z: int) -> Vector3:
	var best := around
	var best_open := -1
	for ring in 20:
		for k in 12:
			var a := TAU * k / 12.0
			var p := around + Vector3(cos(a), 0.0, sin(a)) * ring * 4.0
			var near_person := false
			for person: Node3D in get_tree().get_nodes_in_group("townsfolk"):
				near_person = near_person or (not person.is_in_group("prey") and person.global_position.distance_to(p) < 12.0)
			if near_person:
				continue
			var open := 0
			for x in range(-half_x, half_x + 1):
				for z in range(-half_z, half_z + 1):
					open += 0 if game._colony.nav.is_blocked_xy(p.x + x, p.z + z) else 1
			if open > best_open:
				best_open = open
				best = p
	_notes.append("patch_open=%d/%d" % [best_open, (2 * half_x + 1) * (2 * half_z + 1)])
	return best


## Prey out of the way, and none coming, so that what is staged is what is seen.
func _clear_street() -> void:
	for c: Node3D in game.prey.creatures.duplicate():
		game.prey._leave(c)
	game.prey._direct = 1e9


func _open_near(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


func _check(pass_: bool, note: String) -> void:
	_notes.append(("" if pass_ else "FAIL:") + note.replace(" ", "_"))
	_ok = _ok and pass_


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _save(tag: String, keep := false) -> void:
	_n += 1
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(root.path_join("beasts_%02d_%s.jpg" % [_n, tag]), 0.92)
	if keep:
		var whole := img.duplicate() as Image
		whole.convert(Image.FORMAT_RGB8)
		_kept[tag] = whole
	img.resize(SHEET_CELL.x, roundi(SHEET_CELL.x * float(img.get_height()) / img.get_width()), Image.INTERPOLATE_BILINEAR)
	img.convert(Image.FORMAT_RGB8)
	_shots.append(img)


func _sheet() -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if _shots.is_empty() or root.is_empty():
		return
	var cols := 6
	var cell := Vector2i(SHEET_CELL.x, _shots[0].get_height())
	var rows := ceili(_shots.size() / float(cols))
	var sheet := Image.create(cell.x * cols, cell.y * rows, false, Image.FORMAT_RGB8)
	for i in _shots.size():
		sheet.blit_rect(_shots[i], Rect2i(Vector2i.ZERO, cell), Vector2i(i % cols, i / cols) * cell)
	sheet.save_jpg(root.path_join("beasts_sheet.jpg"), 0.9)

## The reference beside the cow (beasts_cow_reference.jpg): the Urus on the left,
## on the right the cow lying close up, and below it two turns of her fall.
func _beside_reference() -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty() or not _kept.has("cow_lying_close"):
		return
	var ref := Image.load_from_file(ProjectSettings.globalize_path(REFERENCE))
	if ref == null or ref.is_empty():
		_notes.append("no_reference")
		return
	var h := 540
	ref.convert(Image.FORMAT_RGB8)
	ref.resize(roundi(ref.get_width() * 2.0 * h / ref.get_height()), 2 * h, Image.INTERPOLATE_LANCZOS)
	var sheet := Image.create(ref.get_width() + 960, 2 * h, false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.85, 0.79, 0.64))
	sheet.blit_rect(ref, Rect2i(Vector2i.ZERO, ref.get_size()), Vector2i.ZERO)
	var cells := [["cow_lying_close", Vector2i(960, h), Vector2i(0, 0)], ["cow_fall_close_0", Vector2i(480, h), Vector2i(0, h)], ["cow_fall_close_1", Vector2i(480, h), Vector2i(480, h)]]
	for cell: Array in cells:
		if not _kept.has(cell[0]):
			continue
		var img: Image = _kept[cell[0]]
		var size: Vector2i = cell[1]
		# The middle of the picture, as wide as the cell is.
		var wide := mini(img.get_width(), roundi(img.get_height() * float(size.x) / size.y))
		var part := img.get_region(Rect2i((img.get_width() - wide) / 2, 0, wide, img.get_height()))
		part.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(part, Rect2i(Vector2i.ZERO, size), Vector2i(ref.get_width(), 0) + (cell[2] as Vector2i))
	sheet.save_jpg(root.path_join("beasts_cow_reference.jpg"), 0.92)
