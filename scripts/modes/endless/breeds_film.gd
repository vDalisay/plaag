## Opt-in film of the Colony's Breeds (--endless-probe --breeds-film): the four
## beside a plain Adult, the Lead Rat and the town; each Breed alone in a swarm
## doing its one thing among people; a mixed swarm; a thousand packed at close
## and far views; the red Rage period over them; and the four Perks' leaves.
## Pictures and a contact sheet go to PLAAG_TEST_ROOT. --breeds-look=<part,...>
## films only those parts (lineup, alone, mixed, packed, rage, leaves).
extends Node

const SHEET_CELL := Vector2i(573, 240)
const Breeds := preload("res://scripts/modes/endless/breeds.gd")
const Cut := preload("res://scripts/modes/endless/colony_cut.gd")
const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")

var game: Node
var _started := false
var _view := 0.0                 # metres of street the page is high; 0: the game's own
var _shots: Array[Image] = []
var _n := 0
var _notes := PackedStringArray()
var _ok := true
var _hint: Control
var _parts := PackedStringArray(["lineup", "alone", "mixed", "packed", "rage", "leaves"])


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--breeds-look="):
			_parts = arg.get_slice("=", 1).split(",")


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
	if _view > 0.0:
		var cam: Camera3D = game._camera
		cam.swarm_view = false
		cam.max_swarm_zoom = 0.0
		cam.distance = _view / (2.0 * tan(deg_to_rad(cam.fov_deg) * 0.5))
		cam._cur_distance = cam.distance
	if _hint == null:
		_hint = get_tree().root.find_child("SurgeHint", true, false) as Control
	if _hint != null:
		_hint.visible = false
	if _started or game.director.elapsed < 1.2:
		return
	_started = true
	_run()


func _run() -> void:
	var lead: Node3D = game._rat
	_clear_street()
	var home := _clear(lead.global_position, 10, 7)
	_put_lead(home)
	await _wait(0.5)
	if "lineup" in _parts:
		await _lineup(home)
	if "alone" in _parts:
		for b in [Breeds.BLOATER, Breeds.BEARER, Breeds.BRUTE, Breeds.RUNNER]:
			await _alone(home, b)
	if "mixed" in _parts:
		await _mixed(home)
	if "packed" in _parts or "rage" in _parts:
		await _packed(home)
	if "leaves" in _parts:
		_leaves()
	_sheet()
	var breeds: Node = game.effects.breeds
	_notes.append("bursts=%d hits=%d clouds=%d cloud_hits=%d knocks=%d drags=%d darts=%d dress_ms=%.1f" % [breeds.bursts, breeds.burst_hits,
		breeds.clouds, breeds.cloud_hits, breeds.knocks, breeds.drags, game._colony.sim.darts(), float(game._colony.get("dress_ms"))])
	print("BREEDS_FILM ok=%s %s" % [_ok, " ".join(_notes)])
	print("ENDLESS_SAMPLE {}")
	get_tree().quit(0 if _ok else 1)


## The four beside a plain Adult, side on, standing and at the gallop, with the
## Lead Rat and three of the town behind them.
func _lineup(home: Vector3) -> void:
	var colony: Colony = game._colony
	for b in range(1, Breeds.COUNT):
		colony.dress_breed(b)
	var middle := home + Vector3(0.0, 0.0, 1.6)
	var row: Array[Array] = []
	var x := -4.6
	for b in Breeds.COUNT:
		var size := 0.92 * float(Breeds.SIZE[b])
		x += 0.62 * size + 0.5
		row.append([b, x, size])
		x += 0.62 * size + 0.5
	var shift := -(x - 4.6) * 0.5
	var batches: Array[MultiMesh] = []
	var sources: Array[MultiMeshInstance3D] = [colony._adult_mmi]
	sources.append_array(colony._breed_mmis)
	var placed: Array[Array] = []
	for cell: Array in row:
		var b: int = cell[0]
		var source: MultiMeshInstance3D = sources[b] if b < sources.size() else colony._adult_mmi
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = source.multimesh.mesh
		mm.instance_count = 2
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = source.material_override
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-1e4, -10, -1e4), Vector3(2e4, 40, 2e4))
		game.add_child(node)
		batches.append(mm)
		var at := middle + Vector3(float(cell[1]) + shift, 0.0, 0.0)
		var colour := Cut.coat(0.25 + 0.13 * b, 0.0)
		mm.visible_instance_count = 1
		mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, -PI * 0.5).scaled(Vector3.ONE * float(cell[2])), Vector3(at.x, 0.02, at.z)))
		mm.set_instance_color(0, colour)
		placed.append([mm, colour, node])
	var town := _crowd_at(middle + Vector3(x + shift + 1.0, 0.0, -0.3), 3, 0.9)
	_put_lead(middle + Vector3(-1.0, 0.0, -2.3))
	_view = 6.6
	await _wait(1.4)
	await _save("lineup_standing_6")
	for p: Array in placed:
		var colour: Color = p[1]
		colour.a = 0.9
		var mm: MultiMesh = p[0]
		var turned := mm.get_instance_transform(0)
		turned.basis = Basis(Vector3.UP, PI) * turned.basis
		mm.set_instance_transform(0, turned)
		mm.set_instance_color(0, colour)
	await _wait(0.3)
	await _save("lineup_gallop_6")
	_view = 13.0
	await _wait(0.3)
	await _save("lineup_gallop_13")
	_view = 34.0
	await _wait(0.3)
	await _save("lineup_gallop_34")
	for p: Array in placed:
		(p[2] as Node).queue_free()
	_dismiss(town)
	_put_lead(home)
	await _wait(0.3)


## One Breed alone in a swarm of seventy, a mob of the town charging into it.
func _alone(home: Vector3, breed: int) -> void:
	var colony: Colony = game._colony
	var name_of: String = Breeds.NAMES[breed]
	_reset_colony()
	game.effects.breeds.force("%s:7" % name_of)
	_put_lead(home)
	await _wait(0.2)
	_swarm(70)
	_view = 13.0
	await _wait(1.0)
	var town := _mob_at(home + Vector3(9.0, 0.0, 0.5), 18)
	var lead: Node3D = game._rat
	match breed:
		Breeds.BLOATER:
			await _wait(1.6)
			await _save("bloaters_13")
			# A blow among them where the town is: the Bloaters it kills burst,
			# every drawing slowed.
			var at := _thickest(_town_near(lead.global_position, 7.0), 3.0)
			Engine.time_scale = 0.1
			var dead := colony.kill_followers_in_circle(at, 1.8).size()
			_notes.append("bloaters_killed=%d" % dead)
			# (The clock is real: a tenth of it passes in the street.)
			await _wait(1.6)
			await _save("bloaters_burst_a")
			await _wait(1.0)
			await _save("bloaters_burst_b")
			Engine.time_scale = 1.0
			_view = 6.6
			await _wait(0.3)
			await _save("bloaters_6")
		Breeds.BEARER:
			await _wait(2.0)
			await _save("bearers_13")
			_view = 7.5
			await _wait(0.5)
			await _save("bearers_clouds_7")
		Breeds.BRUTE:
			await _wait(1.6)
			await _save("brutes_13")
			Engine.time_scale = 0.25
			var knocks: int = game.effects.breeds.knocks
			var waited := 0.0
			while game.effects.breeds.knocks == knocks and waited < 1.5:
				await _wait(0.05)
				waited += 0.05
			await _wait(0.04)
			await _save("brutes_knock_13")
			Engine.time_scale = 1.0
			_view = 6.6
			await _wait(0.3)
			await _save("brutes_6")
		Breeds.RUNNER:
			await _wait(1.0)
			await _save("runners_13")
			Engine.time_scale = 0.25
			var drags: int = game.effects.breeds.drags
			var waited := 0.0
			while game.effects.breeds.drags == drags and waited < 1.5:
				await _wait(0.05)
				waited += 0.05
			await _save("runners_drag_13")
			Engine.time_scale = 1.0
			_view = 6.6
			await _wait(0.2)
			await _save("runners_6")
	var counts: PackedInt32Array = game.effects.breeds.counts()
	_check(counts[breed] >= 40, "%s_count=%d" % [name_of, counts[breed]])
	_dismiss(town)


## All four in one swarm with plain rats, a mob charging into it.
func _mixed(home: Vector3) -> void:
	_reset_colony()
	game.effects.breeds.force("bloater:1,bearer:1,brute:1,runner:1")
	_put_lead(home)
	await _wait(0.2)
	_swarm(160)
	_view = 13.0
	await _wait(1.0)
	var town := _mob_at(home + Vector3(9.0, 0.0, 0.5), 20)
	await _wait(2.0)
	await _save("mixed_13")
	_view = 34.0
	await _wait(0.3)
	await _save("mixed_34")
	_dismiss(town)

## A thousand packed, close and far, and the red Rage period over them.
func _packed(home: Vector3) -> void:
	var colony: Colony = game._colony
	_reset_colony()
	game.effects.breeds.force("bloater:2,bearer:1,brute:1,runner:2")
	_put_lead(home)
	_swarm(1000)
	_view = 13.0
	await _wait(1.4)
	_mob_at(home + Vector3(11.0, 0.0, 1.0), 24)
	await _wait(1.6)
	_notes.append("packed=%s" % [str(game.effects.breeds.counts())])
	if "packed" in _parts:
		_view = 8.0
		await _wait(0.3)
		await _save("packed_8")
		_view = 13.0
		await _wait(0.3)
		await _save("packed_13")
		_view = 34.0
		await _wait(0.3)
		await _save("packed_34")
		_view = 55.0
		await _wait(0.3)
		await _save("packed_55")
		_view = 70.0
		await _wait(0.3)
		await _save("packed_70")
	if "rage" in _parts:
		var rage: Node = game.rage
		_view = 13.0
		await _wait(0.3)
		rage.level = 1.0
		rage.pending = 0.0
		Engine.time_scale = 0.1
		rage.fire()
		await _wait(0.02)
		await _save("rage_strike_13")
		Engine.time_scale = 1.0
		await _wait(0.7)
		await _save("rage_burn_13")
		_view = 34.0
		await _wait(0.3)
		await _save("rage_burn_34")
		_view = 8.0
		await _wait(0.3)
		await _save("rage_burn_8")
	_check(colony.sim.rat_count() >= 900, "packed_rats=%d" % colony.sim.rat_count())


## The four Perks' leaves as the picker prints them.
func _leaves() -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	var sheet := Image.create_empty(284 * 4, 450, false, Image.FORMAT_RGBA8)
	sheet.fill(Woodcut.INK_COLOR)
	var i := 0
	for id: String in Breeds.PERKS.slice(1):
		var p: PerkDef = game.perks[id]
		var info := {"perk": p, "have": 2, "need": p.max_stacks, "partner": null, "partner_have": 0, "partner_need": 0, "awakens": ""}
		var block := Emblems.image(Emblems.leaf_svg(info), 1.0)
		sheet.blend_rect(block, Rect2i(Vector2i.ZERO, block.get_size()), Vector2i(i * 284, 0))
		i += 1
	sheet.save_jpg(root.path_join("breeds_leaves.jpg"), 0.94)


# ------------------------------------------------------------------ staging
## Every follower gone, quietly (no Bloater bursts), and the shares cleared.
func _reset_colony() -> void:
	var sim: ColonySim = game._colony.sim
	for id in sim.rat_ids():
		sim.set_rat_breed(id, Breeds.PLAIN)
		sim.kill_rat(id)
	game._colony.settle()


## `n` Adults round the Lead Rat, each born to the shares.
func _swarm(n: int) -> void:
	var colony: Colony = game._colony
	var at: Vector3 = game._rat.global_position
	for i in n:
		colony.sim.add_rat(false, _open_near(at + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (0.8 + sqrt(float(i)) * 0.42)))
	colony.settle()


## `n` of the town milling round `at` within `spread` m.
func _crowd_at(at: Vector3, n: int, spread: float) -> Array:
	var crowd: Node = game.crowd
	var band: RefCounted = crowd.new_band("market")
	band.home = at
	band.anchor = at
	band.waiting = n
	crowd.bands.append(band)
	var out := []
	for i in n:
		var a := i * 2.39996
		var place := _open_near(at + Vector3(cos(a), 0.0, sin(a)) * spread * sqrt((i + 0.5) / n))
		out.append(crowd.recruit(band, place, Vector2.ZERO))
	return out


## Those of 	own still standing in the street sent home.
func _dismiss(town: Array) -> void:
	for person: Variant in town:
		if is_instance_valid(person) and game.crowd.people.has(person) and not person.infection.is_dead():
			game.crowd.leave(person)


## A mob of `n` raised against the Lead Rat at `at`: it charges him.
func _mob_at(at: Vector3, n: int) -> Array:
	var crowd: Node = game.crowd
	var band: RefCounted = crowd.new_band("mob")
	band.hue_and_cry = true
	band.home = at
	band.anchor = at
	band.waiting = n
	band.heading = (game._rat.global_position - at).normalized()
	crowd.bands.append(band)
	var out := []
	for i in n:
		var place := _open_near(at + Vector3(floorf(i / 4.0) * 1.1, 0.0, (i % 4 - 1.5) * 1.1))
		out.append(crowd.recruit(band, place, Vector2(i % 4 - 1.5, floorf(i / 4.0))))
	return out


## The living townsperson nearest `at` within `reach`, or `at` itself.
func _town_near(at: Vector3, reach: float) -> Vector3:
	var best := at
	var near := reach
	for person: Node3D in get_tree().get_nodes_in_group("townsfolk"):
		var d := person.global_position.distance_to(at)
		if d < near:
			near = d
			best = person.global_position
	return best

## Where the swarm is thickest within `reach` of `at`.
func _thickest(at: Vector3, reach: float) -> Vector3:
	var best := at
	var most := -1
	var positions: PackedVector3Array = game._colony.sim.rat_positions(false)
	for k in mini(positions.size(), 60):
		var p := positions[k * positions.size() / mini(positions.size(), 60)]
		if p.distance_to(at) > reach:
			continue
		var near := 0
		for q in positions:
			if q.distance_squared_to(p) < 2.6:
				near += 1
		if near > most:
			most = near
			best = p
	return best


func _put_lead(at: Vector3) -> void:
	var lead: Node3D = game._rat
	lead.global_position = Vector3(at.x, lead.global_position.y, at.z)
	if lead is CharacterBody3D:
		(lead as CharacterBody3D).velocity = Vector3.ZERO
	_clear_street()


## The most open street round `around`, well away from anyone of the town.
func _clear(around: Vector3, half_x: int, half_z: int) -> Vector3:
	var best := around
	var best_open := -1
	for ring in 20:
		for k in 12:
			var a := TAU * k / 12.0
			var p := around + Vector3(cos(a), 0.0, sin(a)) * ring * 4.0
			var near_person := false
			for person: Node3D in get_tree().get_nodes_in_group("townsfolk"):
				near_person = near_person or (not person.is_in_group("prey") and person.global_position.distance_to(p) < 14.0)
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


## Prey out of the way, so the rats and the town are what is seen.
func _clear_street() -> void:
	for c: Node3D in game.prey.creatures.duplicate():
		game.prey._leave(c)
	game.prey._direct = 120.0


func _steer(to: Vector3) -> void:
	var dir := to.normalized() if to.length_squared() > 0.0001 else Vector3.ZERO
	for pair: Array in [["move_right", dir.x], ["move_left", -dir.x], ["move_down", dir.z], ["move_up", -dir.z]]:
		if float(pair[1]) > 0.05:
			Input.action_press(pair[0], float(pair[1]))
		else:
			Input.action_release(pair[0])


func _open_near(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


func _check(pass_: bool, note: String) -> void:
	_notes.append(("" if pass_ else "FAIL:") + note.replace(" ", "_"))
	_ok = _ok and pass_


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _save(tag: String) -> void:
	_n += 1
	if DisplayServer.get_name() == "headless":
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(root.path_join("breeds_%02d_%s.jpg" % [_n, tag]), 0.85)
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
	sheet.save_jpg(root.path_join("breeds_sheet.jpg"), 0.9)
