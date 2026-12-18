extends RefCounted
## Opt-in transactions through the playable Endless scene (--endless-check --glutton-check).
const Crowd := preload("res://scripts/modes/endless/crowd.gd")


static func exercise(flow: Node) -> void:
	var game: Node = flow.scene
	var rat: CharacterBody3D = game._rat
	var colony: Colony = game._colony
	var sim := colony.sim
	game.next_hand = INF
	game.quiet_until = INF
	game._chosen("cannibal")
	_swipe(flow, rat)
	var g: RefCounted = rat.glutton
	while sim.rat_count() < 10:
		colony.spawn_pup(rat.position)
	# A slow first draw can spend an idle timer in just a few physics ticks.
	var fed := flow.get_tree().create_timer(3.4, false, true) as SceneTreeTimer
	while g.eaten == 0 and fed.time_left > 0.0:
		await flow.get_tree().physics_frame
	flow.check(g.eaten > 0 and rat.bulk > 1.0, "One Cannibal stack can grow from ten followers")
	print("GLUTTON early eaten=", g.eaten, " bulk=", rat.bulk, " followers=", sim.rat_count())

	# A town blow can still take every follower. Feed on a real Crowd corpse to recover.
	for id in sim.rat_ids():
		sim.kill_rat(id)
	flow.check(sim.rat_count() == 0, "Zero followers reached")
	var meal := Crowd.Corpse.new()
	game.add_child(meal)
	meal.position = rat.position
	meal.meals_left = 1
	meal.add_to_group("corpses")
	game._chosen("table")
	var before: float = rat.swallowed
	var recovery := flow.get_tree().create_timer(colony.feed_time + 1.2, false, true) as SceneTreeTimer
	while (not meal.eaten or sim.rat_count() == 0 or rat.swallowed <= before) and recovery.time_left > 0.0:
		await flow.get_tree().physics_frame
	flow.check(meal.eaten and sim.rat_count() > 0 and rat.swallowed > before, "Lone Lead Rat Feeds, births and gains Royal Table weight")
	print("GLUTTON empty recovery followers=", sim.rat_count(), " meal=", meal.eaten)

	game._chosen("blubber")
	var health: float = rat.health
	rat.hit()
	flow.check(rat.health == health and g._fat_left > 0.0, "Lard absorbs a real blow")
	await flow.wait_seconds(1.5)
	game._chosen("cannibal")
	game._chosen("cannibal")
	game._chosen("belly")
	game._chosen("upgrade_cannibal")  # Bottomless Gullet is its own Ring 3 Perk.
	rat.set_bulk(5.8)
	g._swallow_left = 0.0
	var band := Crowd.Band.new()
	band.kind = "market"
	band.roles = ["baker"]
	var person: Node3D = game.crowd.recruit(band, g.mouth(), Vector2.ZERO)
	var toll: int = game.director.dead_count
	await flow.wait_seconds(1.7)
	flow.check(g.people > 0 and not person.held and game.director.dead_count > toll, "Bottomless Gullet swallows a living person and pays a death")
	print("GLUTTON people=", g.people, " toll delta=", game.director.dead_count - toll)

	# Walk a street from its junction. Press into three actual house doors and steer back out.
	rat.god_mode = true
	g._swallow_left = 60.0
	g._feed_left = 60.0
	rat.set_bulk(5.8)
	rat.position = Vector3.ZERO
	var was := rat.position
	await _walk(flow, Vector3.RIGHT, 1.4)
	var lane := was.distance_to(rat.position)
	flow.check(lane > 3.0, "Full-size Lead Rat can walk the lane")
	var doors := flow.get_tree().get_nodes_in_group("houses") as Array
	doors.sort_custom(func(a: House, b: House) -> bool: return a.door_position.length_squared() < b.door_position.length_squared())
	var escaped := []
	for h: House in doors.slice(0, 3):
		rat.position = h.door_position + h.door_normal * 0.85
		rat.velocity = Vector3.ZERO
		await _walk(flow, -h.door_normal, 0.6)
		was = rat.position
		await _walk(flow, h.door_normal, 0.85)
		escaped.append(snappedf((rat.position - was).dot(h.door_normal), 0.01))
	flow.check(rat.bulk == 5.8 and escaped.size() == 3 and escaped.min() > 1.0, "Full-size Lead Rat can steer away from each door")
	print("GLUTTON full bulk=", rat.bulk, " lane=", lane, " door exits=", escaped)


## Sample consecutive beats before the Band can move or any Adults join.
static func _swipe(flow: Node, rat: LeadRat) -> void:
	var game: Node = flow.scene
	var teeth := rat._bite
	var band := Crowd.Band.new()
	band.kind = "market"
	band.roles = ["baker"]
	var before: int = game.rage._lead_bites
	teeth._cooldown_left = 0.0
	var missed := teeth.step_swipe(0.0, Vector3.BACK)
	var early := teeth.step_swipe(0.6, Vector3.RIGHT)
	flow.check(missed and not early and game.rage._lead_bites == before
		and is_equal_approx(rat.eye_charge(), 0.5), "An empty Swipe spends the beat without Rage and the eyes refill")
	var people := []
	var hits := []
	for spot: Vector2 in [Vector2(-3.9, 0.7), Vector2(1, -0.51), Vector2(3.51, 0), Vector2(3.49, 0.49), Vector2(1, -0.49), Vector2(2, 0)]:
		var offset := Vector3(spot.x, 0, spot.y)
		var p: Node3D = game.crowd.recruit(band, rat.position + offset, Vector2.ZERO)
		p.infection.bitten.connect(func(_amount: float): hits.append(BiteComponent.lead_biting), CONNECT_ONE_SHOT)
		people.append(p)
	teeth.step_swipe(0.6, Vector3.FORWARD)
	flow.check(hits == [true, true, true] and not BiteComponent.lead_biting and game.rage._lead_bites == before + 1
		and people.slice(0, 3).all(func(p): return p.infection.value == 0.0), "Running north keeps the 3.5 by 1 m Swipe on the right")
	rat.set_bulk(3.0)
	teeth.step_swipe(teeth.cooldown, Vector3.RIGHT)
	teeth.step_swipe(0.14, Vector3.LEFT)
	flow.check(people[0].infection.value == 0.0 and people[1].infection.value > 0.0 and people[2].infection.value > 0.0,
		"Bulk lengthens and widens the first lash before the return")
	teeth.step_swipe(0.01, Vector3.LEFT)
	flow.check(people.all(func(p): return p.infection.value > 0.0) and game.rage._lead_bites == before + 2, "The return lands opposite at 0.15 s despite a turn, with one Rage gain")
	rat.set_bulk(1.0)
	for p in people:
		game.crowd.leave(p)


static func _walk(flow: Node, dir: Vector3, seconds: float) -> void:
	for pair in [["move_right", dir.x], ["move_left", -dir.x], ["move_down", dir.z], ["move_up", -dir.z]]:
		if pair[1] > 0.05:
			Input.action_press(pair[0], pair[1])
	await flow.wait_seconds(seconds)
	for action in ["move_right", "move_left", "move_up", "move_down"]:
		Input.action_release(action)

