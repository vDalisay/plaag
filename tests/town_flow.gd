extends RefCounted
## --town-check in the real Round. Advance Area time, clear the arriving Bands
## between samples and place the fights in the starting street.

var flow: Node
var game: Node
var crowd: Node
var colony: Colony
var lead: Node3D


# Fixed overlapping ranks. Compare the old per-id nearest-slot rule, including
# Pups and scattered Adults counting for blows, and Giants only for weight.
func _test_contact_weights() -> void:
	var sim := ColonySim.new()
	var breeds: Node = game.effects.breeds
	var weights := PackedFloat32Array(breeds.WEIGHT)
	for i in 7:
		sim.add_rat(i == 1, Vector3(i - 2, 0, 0), i % weights.size())
	var scattered := {sim.rat_ids()[3]: 1.0}
	var points := PackedVector3Array([Vector3.ZERO, Vector3.RIGHT])
	var giant := Vector3.LEFT
	var result := sim.weigh_contacts([points], PackedFloat64Array([1.4]), Vector3.ZERO,
		3.2 * 3.2, weights, scattered, PackedVector3Array([giant]), breeds.GIANT_WEIGHT)
	var surge: float = breeds.GIANT_WEIGHT
	var load_on: float = breeds.GIANT_WEIGHT
	var count := 0
	var adults := PackedInt32Array()
	for id in sim.rat_ids():
		var at := sim.rat_position(id)
		var weight := 0.0 if sim.rat_is_pup(id) or scattered.has(id) else weights[sim.rat_breed(id)]
		if at.length_squared() <= 3.2 * 3.2:
			surge += weight
		if at.distance_squared_to(points[TownTargets.nearest_slot(points, at)]) <= 1.4 * 1.4:
			count += 1
			load_on += weight
			if weight > 0.0:
				adults.append(id)
	flow.check(result.surge == surge and result.weights[0] == load_on and result.counts[0] == count
		and result.adults[0] == adults, "Native contacts match the street in rat order")


func exercise(host: Node) -> void:
	flow = host
	game = host.scene
	crowd = game.crowd
	colony = game._colony
	lead = game._rat
	lead.god_mode = true
	game.next_hand = INF
	game.church.next = 3
	game._spawner.set_physics_process(false)
	game._spawner.set_process(false)
	crowd._next_band = INF
	crowd._next_feast = INF
	game.vigil.on = false
	game.rites.movement.offered = true
	crowd.pressure._next_cordon = INF
	crowd.pressure._next_hue = INF
	flow.check(crowd.bands.any(func(b): return b.kind == "ratters") and crowd.bands.any(func(b): return b.kind == "mob"), "Opening Bands from the first second")
	_clear()
	_test_contact_weights()
	_test_roles()
	_clear()
	_damage_numbers()
	game.director.start_area_clock(12.0)
	_grant(26)
	await flow.wait_seconds(0.45)
	flow.check(crowd.pressure.coming_tier == 2 and not crowd.pressure.announced.has("guards"), "Neither strength nor Year calls the Watch")
	_clear()
	game.director.area_started_at -= 200.0
	await _arrival(3, "guards")
	game.director.area_started_at -= 60.0
	await _arrival(4, "pikemen")
	game.director.area_started_at -= 180.0
	await _arrival(5, "firewatch")
	for recall in [false, true]:
		_grant(26)
		await _thin(recall)
	# Two Needle Teeth levels leave room for the line, its meals and the Breed check.
	game.grant_perk("milk")
	game.grant_perk("milk")
	_grant(200)
	flow.check(colony.sim.adult_count() == 200, "Full line staged with 200 Adults")
	flow.check(crowd.pressure.coming_tier == 5, "200 Adults cannot call the last Tier")
	game.director.area_started_at -= 240.0
	await _arrival(6, "men_at_arms")
	# Rally the Adults around the Lead Rat before advancing on the line.
	lead.aim_override = lead.position
	Input.action_press("surge")
	await flow.wait_seconds(0.6)
	var line := _band("men_at_arms", 3.0, 15)
	var broken: int = crowd.broken_ranks
	Input.action_press("move_right")
	for i in 150:
		await flow.get_tree().physics_frame
		lead.aim_override = lead.position
		if crowd.broken_ranks > broken:
			break
	Input.action_release("move_right")
	flow.check(line.breakable and crowd.broken_ranks > broken, "Full Surge broke the men-at-arms")
	print("TOWN_BREAK weight=", crowd.colony_weight, " local=", crowd.surge_weight,
		" line=", line.break_line, " broken=", crowd.broken_ranks - broken, " losses=", line.swing_losses + line.strike_losses)
	await flow.wait_seconds(0.16)
	await flow.capture_frame("town_broken")
	_clear()
	var births := colony.births
	var feeding: float = crowd._clock
	# Pursue the fleeing people, not the street corner they left.
	var ratters := _band("ratters", 0.6, 10)
	var mob := _band("mob", -0.6, 10)
	# Rendered in real time a fleeing Band can outrun the Lead Rat for six
	# seconds (18 December: mob=0 after a 13 s chase), so allow twelve.
	for food in [ratters, mob]:
		for i in 720:
			if food.dead > 0:
				break
			# Chase the nearest member of this Band. The first recruit in
			# storage order may already be clear across the street.
			var nearest := INF
			for p in crowd.people:
				if p.band == food:
					var d := lead.position.distance_squared_to(p.position)
					if d < nearest:
						nearest = d
						lead.aim_override = p.position
			await flow.get_tree().physics_frame
	Input.action_release("surge")
	await flow.wait_seconds(3.0)
	print("TOWN_FEED seconds=", crowd._clock - feeding, " ratters=", ratters.dead, " mob=", mob.dead,
		" swings=", ratters.swing_losses, "/", mob.swing_losses, " strikes=", ratters.strike_losses,
		"/", mob.strike_losses, " births=", colony.births - births)
	flow.check(ratters.dead > 0 and mob.dead > 0 and colony.births > births, "The Colony still Feeds on low Tiers")
	var breeds: Node = game.effects.breeds
	var prior: float = breeds.colony_weight()
	for b in [breeds.RUNNER, breeds.BEARER, breeds.BLOATER, breeds.BRUTE]:
		colony.sim.add_rat(false, lead.position, b)
	colony.sim.add_rat(true, lead.position, breeds.BRUTE)
	game.effects.arms.giants.feed(1)
	flow.check(breeds.colony_weight() == prior + 17.0, "Four Breed Adults and a Giant count, a Brute Pup does not")
	var giants: Node = game.effects.arms.giants
	giants.feed(80)
	var two: float = breeds.colony_weight()
	giants.knot()
	flow.check(giants.beasts.is_empty() and breeds.colony_weight() == two, "The Rat King keeps the weight of the Giants he knots")
	giants.king = false


func _test_roles() -> void:
	var residents: Array = flow.get_tree().get_nodes_in_group("townsfolk").filter(func(n): return n is Townsperson)
	flow.check(not residents.is_empty() and residents.all(func(n): return not n.may_fight and not n._weapon.enabled and n._contact == null), "Residents have neither weapon nor contact")
	var hp: float = lead.health
	var at := lead.position + Vector3.RIGHT
	var follower := colony.sim.add_rat(false, at)
	at = colony.sim.rat_position(follower)
	var follower_hp := colony.sim.rat_hp(follower)
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	if not residents.is_empty():
		var resident: Townsperson = residents.front()
		resident._weapon._begin(at)
		resident._weapon._strike()
		flow.check(not resident._weapon.is_winding_up() and colony.sim.rat_hp(follower) == follower_hp and lead.health == hp, "Resident cannot wind up or land a weapon")
	for kind in ["mob", "ratters"]:
		_band(kind, 0.2, 1)
		var p = crowd.people.back()
		crowd.minds.arm(p)
		crowd.begin_strike(p)
		crowd.touch(p)
		flow.check(not p.hostile() and not crowd.begin_swing(p, lead.position) and crowd._strikes.is_empty() and lead.health == hp, kind + " cannot strike either target")
		# A stale wind-up must also be harmless after a walker changes role.
		p.state = p.SWING
		p.wait = 0.0
		p.aim = at
		crowd._resolve(p)
		flow.check(colony.sim.rat_hp(follower) == follower_hp, kind + " cannot land a follower blow")
	var patrol = crowd.place_band("guards", lead.position, 1)
	patrol.patrol = true
	var guard = crowd.recruit(patrol, lead.position + Vector3.RIGHT, Vector2.ZERO)
	crowd.touch(guard)
	flow.check(lead.health < hp and lead.last_hit.id == "patrol", "Lone guard can jab")
	crowd.begin_swing(guard, at)
	guard.wait = 0.0
	crowd._resolve(guard)
	flow.check(colony.sim.rat_hp(follower) == follower_hp - 1.0, "Lone guard wounds the follower once")
	lead.health = hp
	lead.god_mode = true
	# Step only the Lead Rat's beats. No follower or street clock advances.
	var swipe: BiteComponent = lead._bite
	var beats := 0
	while not guard.infection.is_dead() and beats < 6:
		swipe.step_swipe(swipe.cooldown, Vector3.RIGHT)
		beats += 1
	print("TOWN_WATCH swipes=", beats, " chunk=", swipe.chunk, " adult=", colony.bite_chunk)
	flow.check(beats == 5 and guard.infection.is_dead() and is_equal_approx(colony.bite_chunk, 5.0),
		"Opening Watch guard falls to five solo Swipes, Adult Bite stays at five")


## One walker is reused before the next rendered frame.
func _damage_numbers() -> void:
	var overlay: WorldOverlay = game.get_node("HUD/WorldOverlay")
	var band = crowd.place_band("ratters", lead.position, 2)
	var first = crowd.recruit(band, lead.position + Vector3.RIGHT * 6.0, Vector2.ZERO)
	var at: Vector3 = first.global_position + Vector3.UP * WorldOverlay.NUMBER_HEIGHT
	var meter: InfectionComponent = first.infection
	meter.bite(1.0, 0.0)
	BiteComponent.lead_biting = true
	meter.bite(2.0, 0.0)
	BiteComponent.lead_biting = false
	meter.catch_plague(0.0, 3.0)
	var total := meter.value
	crowd.leave(first)
	var next = crowd.recruit(band, lead.position + Vector3.LEFT * 6.0, Vector2.ZERO)
	var there: Vector3 = next.global_position + Vector3.UP * WorldOverlay.NUMBER_HEIGHT
	preload("res://scripts/modes/endless/grabs.gd").seize(next)
	next.infection.apply_direct(100.0)
	if not Settings.damage_numbers:
		flow.check(overlay._count == 0, "Damage numbers are off")
		return
	var hits := 0
	var swipes := 0
	var sum := 0.0
	var separate := false
	for i in overlay._count:
		var hit := overlay._numbers[(overlay._first + i) % WorldOverlay.NUMBER_MAX]
		if hit.world == at:
			hits += 1
			swipes += int(hit.swipe)
			sum += hit.amount
		if hit.world == there:
			separate = not hit.swipe and hit.amount == 100.0
	flow.check(first == next and hits == 3 and swipes == 1 and is_equal_approx(sum, total) and separate,
		"Each hit prints at once, only the Swipe is bold and reuse keeps both positions")


func _arrival(tier: int, kind: String) -> void:
	await flow.wait_seconds(0.45)
	var pressure: Node = crowd.pressure
	print("TOWN_STEP minute=%.2f weight=%.1f clock=%d coming=%d active=%s" % [game.director.town_minutes(),
		crowd.colony_weight, pressure.clock_tier, pressure.coming_tier, pressure.chosen_hostiles()])
	flow.check(pressure.coming_tier == tier and tier == pressure.clock_tier and pressure.selection_factor(kind) > 0.0
		and crowd.bands.any(func(b): return b.hue_and_cry and b.kind == kind and b.tier == tier), "Hue and Cry of " + kind)
	_clear()


func _grant(adults: int) -> void:
	for i in adults - colony.sim.adult_count():
		colony.spawn_adult_at(lead.position)


func _clear() -> void:
	for b in crowd.bands:
		b.waiting = 0
	for p in crowd.people.duplicate():
		crowd.leave(p)


func _band(kind: String, x: float, count: int) -> RefCounted:
	var at := lead.position + Vector3.RIGHT * x
	var band: RefCounted = crowd.place_band(kind, at, count, Vector3.LEFT * signf(x))
	band.roused = true
	for i in count:
		var slot := Vector2(i % 5 - 2, i / 5)
		crowd.recruit(band, at + Vector3(slot.y * signf(x), 0, slot.x), slot)
	return band


func _thin(recall: bool) -> void:
	var line := _band("men_at_arms", 6.0, 15)
	var start: float = crowd._clock
	var before: int = crowd.rout_losses
	var losses := colony.losses
	lead.aim_override = line.home
	Input.action_press("surge")
	var warned := recall
	var frames := 0
	while crowd.scattered.is_empty() and crowd._clock - start < 6.0 and frames < 480:
		frames += 1
		if game.picker.visible:
			game.picker.select("")
		await flow.get_tree().physics_frame
		if line.middle != Vector3.ZERO:
			lead.aim_override = line.middle
		# The rout's warning, half filled.
		if not warned and is_finite(line.rout_at) and line.rout_at - crowd._clock < 0.75:
			warned = true
			await flow.capture_frame("town_rout_warning")
	var ids: Array = crowd.scattered.keys()
	var middle: Vector3 = line.middle
	var distance := func(from: Vector3) -> float:
		var sum := 0.0
		var living := 0
		for id in ids:
			if colony.sim.has_rat(id):
				sum += colony.sim.rat_position(id).distance_to(from)
				living += 1
		return sum / maxi(1, living)
	var initial: float = distance.call(middle)
	var elapsed: float = crowd._clock - start
	print("TOWN_ROUT recall=", recall, " weight=", crowd.colony_weight, " on=", line.weight_on,
		" scattered=", ids.size(), " after_s=", elapsed, " swing_losses=", line.swing_losses)
	flow.check(not ids.is_empty() and not line.breakable, "Thin Surge routed")
	await flow.wait_seconds(0.55)
	var away: float = distance.call(middle)
	var far: float = distance.call(lead.position)
	print("TOWN_SCATTER distance=%.2f to %.2f" % [initial, away])
	flow.check(away > initial, "Scattered Adults ran from the Band")
	if not recall:
		await flow.capture_frame("town_rout")
		await flow.wait_seconds(0.9)
		await flow.capture_frame("town_rout_late")
		await flow.wait_seconds(0.75)
	else:
		Input.action_release("surge")
		await flow.wait_seconds(1.65)
	var alive := ids.filter(func(id): return colony.sim.has_rat(id)).size()
	var lost: int = crowd.rout_losses - before
	var back: float = distance.call(lead.position)
	print("TOWN_RECALL alive=", alive, " lost=", lost, " swings=", line.swing_losses, " strikes=", line.strike_losses,
		" all_losses=", colony.losses - losses, " seconds=", crowd._clock - start, " lead_m=%.2f to %.2f" % [far, back])
	flow.check((lost == 0 and alive > 0 and back < far) if recall else (lost > 0 and alive == 0), "Rout follows release of Surge")
	Input.action_release("surge")
	_clear()
	await flow.wait_seconds(0.45)
