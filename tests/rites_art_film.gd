extends RefCounted
## Films of the quest sites and of the Lead Rat's moves in a live street
## (--site-film; --film-of=brood,altar,scurry...; --film-view=34,70; --calm).
## Every state is set by hand, so this shows drawings and proves no behaviour.

var test: Node
var game: Node
var lead: CharacterBody3D
var rites: Node
var root := ""
var only := PackedStringArray()
var views := PackedFloat32Array([34.0, 70.0, 15.0])
var tag := ""

func exercise(host: Node) -> void:
	test = host
	game = host.scene
	lead = game._rat
	rites = game.rites
	root = OS.get_environment("PLAAG_TEST_ROOT")
	game.next_hand = INF
	rites.movement.offered = true
	game._spawner.set_physics_process(false)
	game._spawner.set_process(false)
	lead.god_mode = true
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--film-of="):
			only = arg.trim_prefix("--film-of=").split(",")
		if arg.begins_with("--film-view="):
			views = PackedFloat32Array()
			for v in arg.trim_prefix("--film-view=").split(","):
				views.append(float(v))
		if arg == "--calm":
			Settings.reduce_motion = true
			tag = "calm_"
	for i in 60:
		game._colony.spawn_adult_at(lead.position + Vector3(2, 0, 0).rotated(Vector3.UP, i * 2.4))
	var slow := []
	var began := Time.get_ticks_usec()
	for i in 400:
		var last := Time.get_ticks_usec()
		await test.get_tree().process_frame
		var ms := (Time.get_ticks_usec() - last) / 1000.0
		if ms > 20.0:
			slow.append([i, snappedf(ms, 0.1)])
		if i > 160 and (rites.get("art") == null or not rites.art._left):
			break
	print("SITE_FILM ready_ms=", (Time.get_ticks_usec() - began) / 1000, " slow_frames=", slow)
	if wanted("trophy"):
		await trophies()
	for key in ["scurry", "burrow", "rooftop", "swing", "swap", "leap"]:
		if wanted(key):
			await travel(key)
	for family in ["Brood", "Carrion", "Contagion", "Frenzy", "Glutton"]:
		if wanted(family.to_lower()):
			await place("landmark", family)
	for kind in ["altar", "bonfire", "gallows"]:
		if wanted(kind):
			await place(kind, "Contagion" if kind == "altar" else "")
	print("SITE_FILM done")

func wanted(what: String) -> bool:
	return only.is_empty() or what in only

func frames(n: int) -> void:
	for i in n:
		await test.get_tree().physics_frame

## The page as it stands, cut round a place.
func shot(id: String, about: Vector3, wide: float, tall: float) -> void:
	var cam: Camera3D = game.get_viewport().get_camera_3d()
	test.get_tree().paused = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var page: Image = test.get_viewport().get_texture().get_image()
	test.get_tree().paused = false
	var px := page.get_height() / cam.size
	var box := Vector2(wide, tall) * px
	if wide > 0.0:
		var mid := cam.unproject_position(about) * Vector2(page.get_size()) / game.get_viewport().get_visible_rect().size
		var cut := Rect2i(Rect2(mid - Vector2(box.x * 0.5, box.y * 0.62), box)).intersection(Rect2i(Vector2i.ZERO, page.get_size()))
		page = page.get_region(cut)
	page.save_jpg(root.path_join(tag + id + ".jpg"), 0.9)

func look(view: float) -> void:
	var cam: Camera3D = game.get_viewport().get_camera_3d()
	cam.least_view = view
	cam.snap()

func draws(n: int) -> void:
	for i in n:
		rites._clock += 1.0 / 12.0
		rites._draw(1.0 / 12.0)
		rites.marks.queue_redraw()
		await test.get_tree().process_frame

func place(kind: String, family: String) -> void:
	rites.set_physics_process(true)
	var s: RefCounted = rites.reserve(kind, Vector3.RIGHT)
	if s == null:
		print("SITE_FILM no room for ", kind)
		return
	if family != "":
		s.family = family
		if s.sign_.has_meta(&"shape"):
			s.sign_.remove_meta(&"shape")
		s.sign_.texture = rites.Sign.print_of(kind, family, rites.Sign.emblem_of(family))
		s.sign_.material_override.set_shader_parameter("board", s.sign_.texture)
	lead.position = s.at + Vector3(0, 0, 14)
	for i in 480:
		if game.chunks.has(s.cell):
			break
		await frames(1)
	await frames(20)
	var name := family.to_lower() if kind == "landmark" else kind
	lead.position = s.at + Vector3(3.5, 0, 6.5)
	lead.velocity = Vector3.ZERO
	await frames(40)
	rites.set_physics_process(false)
	for view in views:
		look(view)
		for state in ["untouched", "quest", "late", "failed", "pays", "reward", "gone", "ruin"]:
			if state == "pays" and kind != "altar":
				continue
			await stage(s, state, view)
	look(34.0)
	rites._remove(s)
	rites.set_physics_process(true)

func stage(s: RefCounted, state: String, view: float) -> void:
	s.state = "stands"
	s.sent = state != "untouched"
	s.progress = 0.0
	s.shown = 0
	s.landed = 0
	s.left = 0.0
	rites.ruins.erase(s.cell)
	if state == "reward" and s.kind == "landmark":
		rites.ruins[s.cell] = [s.family, s.at, s.kind]
	s.prize = s.at + Vector3(0, 0, 4.5)
	match state:
		"quest":
			s.progress = 0.4
			s.shown = 9
			s.landed = 5
		"late":
			s.progress = 0.8
			s.shown = 19
			s.landed = 12
		"failed":
			s.state = "failed"
			s.sent = false
			s.failure = "Left"
			s.landed = 5
		"pays":
			s.state = "pays"
			s.price = 12
			s.progress = 0.5
			offer(s)
		"reward":
			s.state = "reward"
			s.progress = 1.0
			s.shown = 19
			s.landed = 14
			s.left = -1.0
		"gone", "ruin":
			s.state = "gone"
			s.landed = 14
			s.shown = 19
			s.left = 18.0 if state == "gone" else -1.0
			rites.ruins[s.cell] = [s.family, s.at, s.kind]
	if state == "gone" and s.kind != "bonfire":
		return
	var name: String = s.family.to_lower() if s.kind == "landmark" else s.kind
	if state == "ruin":
		# The site is struck off the list, as it is in play.
		rites.sites.erase(s)
		s.sign_.hide()
	for k in 3:
		if state == "pays":
			rites._given.clear()
			offer(s)
		await draws(1)
	var wide := 30.0 if view > 50.0 else 24.0
	await shot("%s_%d_%s" % [name, int(view), state], s.at, wide, wide * 0.72)
	if state == "quest" and view == 34.0:
		for k in 3:
			await draws(2)
			await shot("%s_%d_quest_b%d" % [name, int(view), k], s.at, wide, wide * 0.72)
		await shot("%s_page" % name, s.at, 0.0, 0.0)
	if state == "ruin":
		rites.sites.append(s)
	rites._given.clear()

func offer(s: RefCounted) -> void:
	rites._given.clear()
	var ids: Array = Array(game._colony.sim.rat_ids())
	for k in mini(12, ids.size()):
		var side := 1.0 if k % 2 else -1.0
		var lip: Vector3 = s.at + Vector3(side * (3.4 + 0.18 * (k % 3)), 0, 0.65)
		var from := lip + Vector3(side * 6.0, 0, 2.0)
		var t := 0.75 - 0.28 * (k / 2) + 0.3
		rites._given.append({"id": ids[k], "lip": lip, "from": from, "walk": 1.0, "time": maxf(0.02, t + 0.45) if k > 1 else 1.0 + 0.33})
		game._colony.sim.set_rat_position(ids[k], from.lerp(lip, clampf(rites._given[-1].time, 0.0, 1.0)))

func run_of_street(far: float) -> Array:
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	for attempt in 900:
		var chunk: Node = game.chunks.values()[dice.randi_range(0, game.chunks.size() - 1)]
		var at: Vector3 = chunk.origin + Vector3(dice.randf_range(-11, 11), 0, dice.randf_range(-11, 11))
		var way := Vector3.RIGHT if attempt % 2 else Vector3(0.8, 0, 0.6)
		var ok := true
		for k in 7:
			ok = ok and rites.movement.clear_at(at + way * far * k / 6.0)
		if ok:
			return [at, way]
	return [lead.position, Vector3.RIGHT]

func travel(key: String) -> void:
	var m: RefCounted = rites.movement
	for view in views:
		if view < 20.0:
			continue
		look(view)
		var run := run_of_street(6.0 if key in ["burrow", "rooftop"] else 10.0)
		lead.position = run[0]
		lead.velocity = Vector3.ZERO
		var sim: ColonySim = game._colony.sim
		var i := 0
		for id in sim.rat_ids():
			sim.set_rat_position(id, run[0] - (run[1] as Vector3) * (1.0 + (0.22 if key != "swap" else 0.03) * i) + Vector3(0, 0, 1.6 * sin(i * 2.4)))
			i += 1
		look(view)
		await frames(30)
		m.held = key
		m.left = 0.0
		m.cooldown = 0.0
		if key == "swap":
			var ids: Array = Array(sim.rat_ids())
			sim.set_rat_position(ids[0], run[0] + (run[1] as Vector3) * 9.0)
		await shot("%s_%d_00ready" % [key, int(view)], run[0] + run[1] * 4.0, 24, 13)
		if not m.activate(run[1]):
			print("SITE_FILM refused ", key)
			continue
		var each := 6 if key == "rooftop" else 3 if key == "burrow" else 1
		for k in (40 if key == "rooftop" else 27 if key == "burrow" else 15):
			await frames(5)
			if k % each == 0 or key == "burrow" and (k < 4 or k > 13 and k < 20):
				await shot("%s_%d_%02d" % [key, int(view), k + 1], run[0] + run[1] * 4.0 if not key in ["burrow", "rooftop"] else lead.position, 24, 13)
	m.held = ""
	m.left = 0.0

func trophies() -> void:
	look(34.0)
	game._spawner.set_physics_process(true)
	game._spawner.set_process(true)
	for i in 900:
		if game.crowd.people.size() > 6:
			break
		await frames(1)
	game._spawner.set_physics_process(false)
	game._spawner.set_process(false)
	var perks: Array = game.shuffled(func(p: PerkDef) -> bool: return p.archetype in rites.WEARERS and not p.cursed)
	var k := 0
	for p in game.crowd.people:
		if k < 4 and k < perks.size() and p.band.host == null and not p.held:
			p.position = lead.position + Vector3(-9 + 6 * k, 0, -4)
			rites.wear(p, perks[k][1])
			k += 1
	await frames(30)
	for view in [15.0, 34.0, 70.0]:
		look(view)
		await frames(12)
		await shot("trophy_%d" % int(view), lead.position + Vector3(0, 0, -3), 26, 15)
	print("SITE_FILM trophies ", k)