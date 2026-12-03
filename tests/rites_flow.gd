extends RefCounted
## Scripted controls on the live Round. Shorten downtime between attempts and
## sample loaded town cells. Every traversal runs the production physics steps.
var test: Node
var game: Node
var lead: CharacterBody3D
var move: RefCounted
var dice := RandomNumberGenerator.new()

func exercise(host: Node) -> void:
	test = host
	game = host.scene
	lead = game._rat
	move = game.rites.movement
	dice.seed = 413
	game.next_hand = INF
	game._spawner.set_physics_process(false)
	game._spawner.set_process(false)
	game.get_viewport().get_camera_3d().least_view = 70.0
	game.director.elapsed = 89.8
	await frames(24)
	test.check(game.picker.visible and game.current_offer == "Movement" and game.picker.offers.size() == 3, "Three movement leaves at 90 s")
	if not game.picker.visible:
		return
	await test.capture_frame("movement_offer")
	var choice: String = game.picker.offers[0].id
	game.picker.select(choice)
	await test.wait_seconds(1.0)
	test.check(move.held == choice and game.perks.has("practice_" + choice), "Movement pick registers matching practice")
	game._chosen("practice_" + choice)
	for other: String in move.MOVES:
		if other != choice:
			test.check(not game.perks.has("practice_" + other), "No off-move practice in dealer")
	for i in 12:
		game._colony.spawn_adult_at(lead.position)
	await frames(15)
	await movement_tour()

func frames(n: int) -> void:
	for i in n:
		await test.get_tree().physics_frame

func movement_tour() -> void:
	var sim: ColonySim = game._colony.sim
	var film := "--film-check" in OS.get_cmdline_user_args()
	var required := 2 if film else 200
	for key: String in move.MOVES:
		move.held = key
		var used := 0
		var stuck := 0
		var wounded := 0
		var traveled := 0.0
		var cells := {}
		for attempt in required * 10:
			if used == required:
				break
			if attempt % 4 == 0:
				await frames(2)
			var chunk: Node = game.chunks.values()[dice.randi_range(0, game.chunks.size() - 1)]
			var origin: Vector3 = chunk.origin + Vector3(dice.randf_range(-11,11), 0, dice.randf_range(-11,11))
			var aim := Vector3.RIGHT.rotated(Vector3.UP, dice.randf() * TAU)
			if not move.clear_at(origin):
				continue
			lead.position = origin
			if key in ["swap", "leap"]:
				for id in sim.rat_ids():
					var at: Vector3 = move.landing(origin + aim.rotated(Vector3.UP, dice.randf_range(-1,1)) * dice.randf_range(3,10), origin)
					sim.set_rat_position(id, at)
			move.cooldown = 0.0
			lead.god_mode = false
			lead._invulnerable_left = 0.0
			var hp: float = lead.health
			if not move.activate(aim):
				continue
			used += 1
			cells[chunk.coordinate] = true
			var ticks := 0
			while move.left > 0.0 and ticks < 220:
				if key in ["burrow", "rooftop"]:
					lead.hit(1.0)
					lead.knockback(origin - aim, 2.0)
					wounded += int(lead.health != hp or lead._knock_left > 0.0)
				if film and used == 1 and ticks in [0, 8]:
					await test.capture_frame(key + "_" + str(ticks))
				move.step(1.0 / 30.0)
				ticks += 1
			traveled += origin.distance_to(lead.position)
			var can_step := false
			for i in 8:
				if not lead.test_move(lead.transform, Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 8.0) * 0.35):
					can_step = true
					break
			stuck += int(not move.clear_at(lead.position) or not can_step)
			lead.god_mode = true
		print("MOVE ", key, " uses=", used, " cells=", cells.size(), " stuck=", stuck, " hurt_or_shoved=", wounded, " metres=", snappedf(traveled, 0.1))
		test.check(used == required and stuck == 0 and wounded == 0 and traveled > required, "Town traversal " + key)

