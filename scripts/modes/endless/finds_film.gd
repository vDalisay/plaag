## Opt-in film of the Finds (--endless-probe --finds-film), in two parts.
## What they do: each of the eight is laid beside the Lead Rat, filmed before and
## after it is taken, and what it did is checked; the Hourglass is filmed again
## mid-freeze with an Elite and the Crowd held round it. Those pictures, and a
## contact sheet of them, go to PLAAG_TEST_ROOT; a headless run still checks
## everything.
## The drawings (rendered only): each Find lying and lifted beside the Lead Rat at
## the 13 m view, all eight together on bare paper (lying, then lifted), the
## pickup flash one drawing at a time with the street slowed, the frame cost with
## twelve lying, and one Find among the swarm at 13 m; and the HUD's mark of each
## Find at the toast's size and three times it (art_icons). Pictures go to
## PLAAG_TEST_ROOT as art_<tag>.jpg. Every drawing is cut once more and counted,
## headless too.
extends Node

const Finds := preload("res://scripts/modes/endless/finds.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const FindMeshes := preload("res://scripts/modes/endless/find_meshes.gd")
const SHEET_CELL := Vector2i(480, 270)
## The view the drawings are filmed at: the game's own nearest.
const VIEW := 13.0
## The street is slowed this much while the flash is filmed.
const SLOW := 0.1

var game: Node
var _started := false
var _shots: Array[Image] = []
var _notes: PackedStringArray = []
var _ok := true
var _mark := Node3D.new()
var _view := 0.0                # metres the camera is held at; 0 is the game's own
var _was := {}                  # the camera's own settings, put back after
var _hint: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_mark)


func _process(_delta: float) -> void:
	if game == null or game.director == null:
		return
	# Nothing may end the street or stop it with a page before the film is done:
	# the Lead Rat is spared from the first frame (Prey bite before the film starts).
	game._rat.god_mode = true
	game.next_hand = INF
	game.rites.paused = true
	game.church.next = game.church.HOURS.size()
	game._spawner._next_hunt = INF
	if _hint == null:
		_hint = get_tree().root.find_child("SurgeHint", true, false) as Control
	if _hint != null:
		_hint.visible = false
	if _view > 0.0 and not get_tree().paused:
		_hold_view()
	if _started or game.director.elapsed < 1.2:
		return
	_started = true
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
	await _deeds()
	_cut_check()
	if DisplayServer.get_name() != "headless":
		await _drawings()
	_sheet()
	print("FINDS_FILM ok=%s %s summary=%s" % [_ok, " ".join(_notes), JSON.stringify(finds.summary())])
	get_tree().quit(0 if _ok else 1)


# ------------------------------------------------------------------ drawings
## Every drawing cuts, and how many triangles it has and how long they took.
func _cut_check() -> void:
	var least := 1 << 30
	var most := 0
	var started := Time.get_ticks_usec()
	var names := FindMeshes.names()
	for drawing in names:
		var k: RefCounted = FindMeshes.cut(drawing)
		var tris := 0
		for b: RefCounted in [k.get("dark"), k.get("pale"), k.get("marks")]:
			var points: PackedVector3Array = b.get("points")
			tris += points.size() / 3
		least = mini(least, tris)
		most = maxi(most, tris)
	var ms := (Time.get_ticks_usec() - started) / 1000.0
	_check(least > 0 and names.size() == FindMeshes.KINDS.size() * 2 + FindMeshes.FLASH, "drawings %d tris %d-%d cut %.0fms" % [names.size(), least, most, ms])


func _drawings() -> void:
	var cam: Camera3D = game._camera
	_was = {"swarm_view": cam.get("swarm_view"), "max_swarm_zoom": cam.get("max_swarm_zoom"), "distance": cam.get("distance")}
	# The Rat Bell taken last above sends the Colony out: let it come home.
	var colony: Colony = game._colony
	var waited := 0.0
	while colony.bell_left > 0.0 and waited < 10.0:
		await _wait(0.1)
		waited += 0.1
	await _wait(1.0)
	await _each_kind()
	await _gallery()
	await _flash()
	await _cost()
	await _swarm()
	game.finds.clear()
	_let_go()
	await _wait(0.5)


## Each Find twice beside the Lead Rat: held lying on the left, held lifted on the right.
func _each_kind() -> void:
	var lead: LeadRat = game._rat
	var finds: Node3D = game.finds
	for n in Finds.KINDS.size():
		var kind: String = Finds.KINDS[n]
		finds.clear()
		var at := lead.global_position
		_aim(at, VIEW)
		_lay(kind, _open_near(at + Vector3(-2.6, 0.0, 0.5)), 0)
		_lay(kind, _open_near(at + Vector3(2.6, 0.0, -0.2)), 1)
		await _wait(0.5)
		await _shot("art_%d_%s" % [n, kind])


## All eight on bare paper away from the street: lying, then lifted.
func _gallery() -> void:
	var finds: Node3D = game.finds
	var cam: Camera3D = game._camera
	# Far past the streets built, so that nothing of the town is in the picture.
	var at: Vector3 = game._rat.global_position + Vector3(-220.0, 0.0, 160.0)
	_houses(false)
	var layers := _hud(false)
	for held in 2:
		finds.clear()
		for n in Finds.KINDS.size():
			var spot := at + Vector3((n % 4 - 1.5) * 3.4, 0.0, (n / 4 - 0.5) * 3.4)
			var f: RefCounted = _lay(Finds.KINDS[n], spot, held)
			f.pos = spot
		cam.process_mode = Node.PROCESS_MODE_DISABLED
		cam.size = VIEW
		cam.global_position = at + cam.global_basis.z * 70.0
		await _wait(0.5)
		_check(finds.count() == Finds.KINDS.size(), "gallery %s %d" % [["lying", "lifted"][held], finds.count()])
		await _shot("art_gallery_%s" % ["lying", "lifted"][held])
	# The HUD's mark for each, at the toast's own size and three times it.
	var strip := CanvasLayer.new()
	var rows := VBoxContainer.new()
	rows.position = Vector2(48.0, 48.0)
	rows.add_theme_constant_override("separation", 24)
	strip.add_child(rows)
	for px: float in [22.0, 66.0]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", int(px * 0.8))
		for kind: String in Finds.KINDS:
			row.add_child(IconRect.make("find_" + kind, px))
		rows.add_child(row)
	add_child(strip)
	await _wait(0.3)
	await _shot("art_icons")
	strip.queue_free()
	cam.process_mode = Node.PROCESS_MODE_INHERIT
	_hud(true, layers)
	_houses(true)
	finds.clear()


## The flash, one drawing at a time: the street slowed so that each of the four
## drawings (12 a second) stands for most of a second.
func _flash() -> void:
	var lead: LeadRat = game._rat
	var finds: Node3D = game.finds
	finds.clear()
	var at := _open_near(lead.global_position + Vector3(3.0, 0.0, 0.0))
	var f: RefCounted = _lay("tithe_purse", at, -1)
	_aim(f.pos, VIEW)
	await _wait(0.5)
	await _shot("art_flash_0_lying")
	var before := int(finds.taken["tithe_purse"])
	Engine.time_scale = SLOW
	lead.global_position = Vector3(f.pos.x - 0.95, lead.global_position.y, f.pos.z + 0.25)
	var waited := 0
	while int(finds.taken["tithe_purse"]) == before and waited < 240:
		await get_tree().process_frame
		waited += 1
	_check(int(finds.taken["tithe_purse"]) > before, "flash find taken")
	# The middle of each drawing, in the street's own time.
	await _wait(0.5 / 12.0 / SLOW)
	for i in 4:
		await _shot("art_flash_%d" % (i + 1))
		await _wait(1.0 / 12.0 / SLOW - 0.06)
	Engine.time_scale = 1.0
	await _wait(0.4)


## The frame with the street bare, then with twelve Finds lying about the Lead Rat.
func _cost() -> void:
	var lead: LeadRat = game._rat
	var finds: Node3D = game.finds
	finds.clear()
	_aim(lead.global_position, VIEW)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait(0.6)
	var bare := await _measure()
	for i in Finds.CAP:
		var a := TAU * i / Finds.CAP + 0.3
		var r := 2.6 + 1.9 * float(i % 3) / 2.0
		_lay(Finds.KINDS[i % Finds.KINDS.size()], _open_near(lead.global_position + Vector3(cos(a) * r * 1.5, 0.0, sin(a) * r)), -1)
	await _wait(0.6)
	_check(finds.count() == Finds.CAP, "twelve lie %d" % finds.count())
	await _shot("art_twelve")
	var full := await _measure()
	var size := DisplayServer.window_get_size()
	_notes.append("cost_%dx%d:bare_ms=%.2f,twelve_ms=%.2f,bare_gpu=%.3f,twelve_gpu=%.3f,bare_prims=%d,twelve_prims=%d" % [
		int(size.x), int(size.y), bare[0], full[0], bare[1], full[1], int(bare[2]), int(full[2])])
	finds.clear()


## One Find in the live street at 13 m with the swarm milling round it.
func _swarm() -> void:
	var lead: LeadRat = game._rat
	var colony: Colony = game._colony
	var finds: Node3D = game.finds
	finds.clear()
	for i in 40:
		colony.spawn_adult_at(_open_near(lead.global_position + Vector3(cos(i * 0.47), 0.0, sin(i * 0.47)) * (1.4 + 0.07 * i)))
	_aim(lead.global_position, VIEW)
	await _wait(2.0)
	_lay("plague_cart", _open_near(lead.global_position + Vector3(2.3, 0.0, 0.9)), -1)
	_aim(lead.global_position + Vector3(1.0, 0.0, 0.4), VIEW)
	await _wait(0.7)
	await _shot("art_street13")


func _lay(kind: String, at: Vector3, held: int) -> RefCounted:
	var f: RefCounted = game.finds.drop(kind, at, "film", true)
	f.held = held
	# Tied to no street, so that a street unloading at the edge cannot take it.
	f.cell = Finds.NOWHERE
	return f


# ------------------------------------------------------------------ deeds
func _deeds() -> void:
	var lead: LeadRat = game._rat
	var colony: Colony = game._colony
	var finds: Node3D = game.finds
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
				trophy = game.rites.wear(null, perk, "Manticore", _open_near(lead.global_position + Vector3(-4.5, 0.0, 1.5)))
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


# ------------------------------------------------------------------ camera
## The view held at `view` metres over `at`, for as long as the drawings are filmed.
func _aim(at: Vector3, view: float) -> void:
	var cam: Camera3D = game._camera
	_mark.global_position = Vector3(at.x, 0.0, at.z)
	cam.set("_target", _mark)
	_view = view
	_hold_view()
	cam.call("snap")


func _hold_view() -> void:
	var cam: Camera3D = game._camera
	cam.set("swarm_view", false)
	cam.set("max_swarm_zoom", 0.0)
	cam.set("distance", _view / (2.0 * tan(deg_to_rad(float(cam.get("fov_deg"))) * 0.5)))
	cam.set("_cur_distance", cam.get("distance"))


func _let_go() -> void:
	var cam: Camera3D = game._camera
	_view = 0.0
	for key: String in _was:
		cam.set(key, _was[key])
	cam.set("_target", game._rat)
	cam.call("snap")


## The streets go, all of them, so that the gallery stands on bare paper.
func _houses(shown: bool) -> void:
	for chunk: Node in game.chunks.values():
		(chunk as Node3D).visible = shown


func _hud(shown: bool, layers: Array[CanvasLayer] = []) -> Array[CanvasLayer]:
	if shown:
		for layer in layers:
			layer.visible = true
		return layers
	var hidden: Array[CanvasLayer] = []
	for node in game.find_children("*", "CanvasLayer", true, false):
		var layer := node as CanvasLayer
		if layer.layer >= 0 and layer.visible:
			hidden.append(layer)
			layer.visible = false
	return hidden


## Wall-clock frame, the GPU's render time and the primitives, medians over 3 s.
func _measure() -> Array[float]:
	var view := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view, true)
	await get_tree().process_frame
	var wall := PackedFloat32Array()
	var gpu := PackedFloat32Array()
	var prims := PackedFloat32Array()
	var last := Time.get_ticks_usec()
	var until := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		wall.append((now - last) / 1000.0)
		last = now
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(view))
		prims.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	return [_median(wall), _median(gpu), _median(prims)]


func _median(values: PackedFloat32Array) -> float:
	if values.is_empty():
		return 0.0
	var sorted := values.duplicate()
	sorted.sort()
	return sorted[sorted.size() / 2]


# ------------------------------------------------------------------ helpers
func _check(pass_: bool, note: String) -> void:
	_notes.append(("" if pass_ else "FAIL:") + note.replace(" ", "_"))
	_ok = _ok and pass_


func _open_near(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


## A full picture of the drawings, kept out of the contact sheet.
func _shot(tag: String) -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if DisplayServer.get_name() == "headless" or root.is_empty():
		return
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(root.path_join(tag + ".jpg"), 0.9)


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
