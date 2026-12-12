## Short end-to-end check with a disposable save. Use --endless-check.
extends Node

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const PressureLadder := preload("res://scripts/modes/endless/pressure_ladder.gd")
const ArchangelScript := preload("res://scripts/modes/endless/church/archangel.gd")
const SealedFightScript := preload("res://scripts/modes/endless/church/sealed_fight.gd")
const ReliquarySealedScript := preload("res://scripts/modes/endless/church/reliquary_sealed.gd")
const BellSealedScript := preload("res://scripts/modes/endless/church/bell_sealed.gd")
const InquisitorSealedScript := preload("res://scripts/modes/endless/church/inquisitor_sealed.gd")
const CherubSealedScript := preload("res://scripts/modes/endless/church/cherub_sealed.gd")
const ForswornScript := preload("res://scripts/modes/endless/church/forsworn_sealed.gd")
const SignetScript := preload("res://scripts/modes/endless/church/signet.gd")
const FieldChunk := preload("res://scripts/town/field_chunk.gd")
const ChurchShield := preload("res://scripts/modes/endless/church/shield.gd")
const ShrugScript := preload("res://scripts/modes/endless/bosses/shrug.gd")
const Gnaws := preload("res://scripts/modes/endless/gnaws.gd")
const GreatBlowScript := preload("res://scripts/modes/endless/church/great_blow.gd")

var scene: Node
var checks := 0
var failures := 0
var folder := "res://docs/work/modes/endless/"
var capture := false
var _inq_boss: Node3D = null   # check_inquisitor_end's foe, kept by _inquisitor_tend()
var _inq_was_at := Vector3.ZERO  # where the Lead Rat stood before it, given back after
var _cher_was_at := Vector3.ZERO  # the same for check_cherub_end
var _fsw_was_at := Vector3.ZERO   # and for check_forsworn

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func wait_seconds(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout

func capture_frame(id: String) -> void:
	if "--film-check" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join(id + ".jpg"), 0.9)
	elif capture:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(folder + id + ".png")

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await get_tree().process_frame
	event.pressed = false
	Input.parse_input_event(event)

func _ready() -> void:
	add_to_group("endless_flow_check")
	scene = get_parent()
	process_mode = PROCESS_MODE_ALWAYS
	capture = "--captures" in OS.get_cmdline_user_args()
	exercise.call_deferred()

func revisit() -> void:
	scene._rat.god_mode = true
	scene.next_hand = INF  # Keeper kills feed Blight. Observe only the Landmark collection here.
	scene._reserve(Vector3.RIGHT)
	var cell: Vector2i = scene.unvisited.keys()[0]
	var center := Vector3(cell.x, 0, cell.y) * 28.0
	var kind: String = scene.reservations[cell]
	check((center - scene._rat.position).dot(Vector3.RIGHT) > 0, "Forward reservation")
	scene._rat.position = center + Vector3(0, 0, 7)
	await wait_seconds(7)
	check(scene.chunks.has(cell) and scene.chunks[cell].kind == kind, "Reserved chunk loaded")
	var site: RefCounted = scene.rites.sites[0]
	scene._rat.position = site.at + Vector3.BACK * 4
	await wait_seconds(2.4)
	var rerolls: int = scene.rerolls
	var keepers := []
	for p in scene.crowd.people:
		if p.band.kind == "keepers":
			keepers.append(p)
	check(keepers.size() >= 5, "Landmark has keepers")
	check(not scene.fallen.has(cell), "Landmark stands with its keepers")
	for p in keepers:
		p.infection.catch_plague(0.0, 100000.0)
	await wait_seconds(0.6)
	check(scene.fallen.has(cell) and not scene.unvisited.has(cell), "Landmark fell")
	check(scene.rerolls == rerolls and not scene.picker.visible, "Reward awaits collection")
	scene._rat.position = site.prize + Vector3.RIGHT * 3
	await wait_seconds(0.12)
	scene._rat.position = site.prize
	await wait_seconds(0.4)
	check(scene.rerolls == rerolls + 1 and scene.current_offer == "Landmark", "Landmark choice and reroll")
	for i in 6:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.4)
	scene._rat.position = center + Vector3(168, 0, 0)
	await wait_seconds(7)
	check(not scene.chunks.has(cell), "Original chunk retired")
	scene._rat.position = center
	await wait_seconds(7)
	check(scene.chunks.has(cell) and scene.chunks[cell].kind == kind and scene.fallen.has(cell), "Fallen Landmark restored")
	check(scene.rerolls == rerolls + 1, "Revisit paid no reroll")
	for child in scene.chunks[cell].get_children():
		check(not child is Townsperson, "Fallen chunk repopulated")
	print("ENDLESS_REVISIT checks=", checks, " failed=", failures)
	get_tree().quit(int(failures > 0))

## The Lead Rat can stand between shafts inside a warned patch. The next
## identical patch is shifted until its first shaft lands at the very same feet.
func check_arrow_patch() -> void:
	var volleys: Node = scene.crowd.volleys
	var lead: Node3D = scene._rat
	var before: float = lead.health
	var protection: float = lead._invulnerable_left
	lead.health = 100.0
	lead._invulnerable_left = 0.0
	var patch := {"at": lead.position + Vector3.FORWARD * 1.17, "seed": 0}
	volleys._strike(patch, patch.at)
	check(lead.health == 100.0, "Volley gap inside its warning is safe")
	patch.at += lead.position - volleys._foot(patch, 0)
	volleys._strike(patch, patch.at)
	check(lead.health < 100.0, "The drawn shaft wounds the Lead Rat")
	lead.health = before
	lead._invulnerable_left = protection


func check_pressure() -> void:
	var pressure: Node = scene.crowd.pressure
	var ladder: PressureLadder = pressure.ladder
	# Turnover ladder: 3-kind steady window over 15 minutes and 60 s fade-out.
	check(ladder.active_kinds(0.5).is_empty(), "No hostile ladder rungs in the first minute")
	check(",".join(ladder.active_kinds(5.0)) == "ratters,mob,guards", "Three early hostile rungs active at minute 5")
	check(",".join(ladder.active_kinds(7.6)) == "mob,guards,pikemen" and ladder.is_retired("ratters", 7.6), "Ratters retire after 60 s once pikemen arrive")
	check(ladder.spawner_factor("broom", 7.6) == 0.0 and ladder.spawner_factor("club_guard", 7.6) > 0.0, "Spawner broom retires with ratters")
	check(",".join(ladder.active_kinds(10.6)) == "guards,pikemen,firewatch" and ladder.spawner_factor("club", 10.6) == 0.0, "Torch mob and club retire once firewatch arrives")
	check(",".join(ladder.active_kinds(13.6)) == "pikemen,firewatch,men_at_arms" and ladder.is_retired("guards", 13.6), "Watch retires once men-at-arms arrive")
	# Fairness: no Cordon during a boss fight or the first 2 minutes (Doctor is alive here).
	check(not pressure.cordon_allowed(), "Cordon blocked during a boss fight and the first 2 minutes")
	var was_god: bool = scene._rat.god_mode
	scene._rat.god_mode = true
	# Hue and Cry: spawns out of sight and chases the Lead Rat with the LEAD task.
	var hues_before: int = pressure.hue_and_cries
	check(pressure.trigger_hue_and_cry("mob", true, false), "Hue and Cry raised")
	await wait_seconds(0.35)
	var hue_band: RefCounted = null
	for b in scene.crowd.bands:
		if b.hue_and_cry and b.kind == "mob":
			hue_band = b
			break
	var lead_chaser := false
	for p in scene.crowd.people:
		if p.band == hue_band and p.task == Person.LEAD and p.state == Person.CHARGE:
			lead_chaser = true
			break
	check(pressure.hue_and_cries == hues_before + 1 and hue_band != null and (lead_chaser or hue_band.waiting > 0), "Hue and Cry chases the Lead Rat")
	# Cordon: forms a ring, breaks when a gap is bitten through it, rest return to normal minds.
	var cordons_before: int = pressure.cordons
	var broken_before: int = pressure.cordons_broken
	check(pressure.trigger_cordon("guards", true), "Cordon formed")
	var cordon: RefCounted = pressure.active_cordon
	var cordon_band: RefCounted = cordon.band if cordon != null else null
	check(pressure.cordons == cordons_before + 1 and pressure.cordon_active() and cordon != null and cordon.spawned >= 10, "Cordon ring active")
	if cordon != null:
		var start := 0
		for s in cordon.slot_count:
			var ok := true
			for off in 4:
				var idx: int = (s + off) % cordon.slot_count
				var m = cordon.slots[idx]
				if not cordon.valid_slot[idx] or m == null or not is_instance_valid(m) or m.state == Person.AWAY:
					ok = false
					break
			if ok:
				start = s
				break
		var gap_killed := 0
		for off in cordon.slot_count:
			var idx: int = (start + off) % cordon.slot_count
			var member = cordon.slots[idx]
			if member != null and is_instance_valid(member) and member.state != Person.AWAY:
				member.infection.catch_plague(0.0, 100000.0)
				gap_killed += 1
				if gap_killed >= 4:
					break
	await wait_seconds(0.25)
	var survivor_normal := false
	for p in scene.crowd.people:
		if p.band == cordon_band and p.state == Person.CHARGE:
			survivor_normal = true
			break
	check(not pressure.cordon_active() and pressure.cordons_broken == broken_before + 1 and cordon_band != null and cordon_band.host == null and survivor_normal, "Cordon breaks on a bitten gap and survivors return to normal minds")
	scene._rat.god_mode = was_god

## Someone of the Crowd still alive, or null.
func _living_person() -> Node:
	for p in scene.crowd.people:
		if is_instance_valid(p) and p.infection != null and not p.infection.is_dead() and p.state != Person.AWAY:
			return p
	return null


## Presses the Rage key for two frames, as a player would.
func _press_rage() -> void:
	Input.action_press("rage")
	await get_tree().process_frame
	await get_tree().process_frame
	Input.action_release("rage")
	await get_tree().process_frame


## The Archangel, sealed (church/archangel.gd): its ring holds the Lead Rat in and
## stops the town's clock, its four phases come in order, a lull sends pilgrims across
## the ring, and the ring falls when it does.
func check_archangel() -> void:
	var church: Node = scene.church
	var lead: Node = scene._rat
	var was_god: bool = lead.god_mode
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.4)
	church.spawn("archangel")
	var angel: Node3D = church.active.get("archangel")
	check(angel != null, "Archangel: it comes")
	if angel == null:
		lead.god_mode = was_god
		return
	angel.lull_time = 1.5
	var start := Run.now_ms()
	while is_instance_valid(angel) and not angel.sealed and Run.now_ms() - start < 40000:
		if scene.picker.visible and not scene.picker.closing:
			scene.picker.select("")
		await get_tree().physics_frame
	check(is_instance_valid(angel) and angel.sealed and get_tree().has_group("archangel_seal") and scene.director.pace < 0.05, "Archangel: its ring seals the square and stops the town's clock")
	if not is_instance_valid(angel):
		lead.god_mode = was_god
		return
	var out: Vector3 = angel.ring_at + Vector3(angel.ring_r + 8.0, 0, 0)
	lead.global_position = Vector3(out.x, lead.global_position.y, out.z)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var off: Vector3 = lead.global_position - angel.ring_at
	off.y = 0.0
	check(off.length() <= angel.ring_r, "Archangel: the Lead Rat cannot leave the ring")
	# The Colony shields its Lead Rat: packed round him a blow costs rats, not health; bare it costs health.
	var colony: Node = scene._colony
	var sim: ColonySim = colony.sim
	var saved_hp: float = lead.health
	var saved_max_hp: float = lead.max_health
	var saved_invuln: float = lead._invulnerable_left
	var saved_leap: float = lead.leap_left
	var saved_fat: float = float(lead.glutton._fat_left) if lead.glutton != null else 0.0
	var center := Vector3(angel.ring_at.x, 0.0, angel.ring_at.z)
	lead.global_position = Vector3(center.x, lead.global_position.y, center.z)
	lead.max_health = maxf(saved_max_hp, 100.0)
	lead.health = 100.0
	if lead.glutton != null:
		lead.glutton._fat_left = 9.0
	var only_lead := func(p: Vector3) -> bool:
		var dx: float = p.x - center.x
		var dz: float = p.z - center.z
		return dx * dx + dz * dz < 0.0001
	var test_blow: ArchangelScript.Blow = ArchangelScript.Blow.new()
	test_blow.name = "sweep"
	var want_pack: int = ChurchShield.SHIELD_FULL + ChurchShield.SHIELD_COST
	for k in want_pack:
		var a: float = TAU * float(k) / float(want_pack)
		var rid: int = sim.add_rat(false, center)
		if rid >= 0:
			sim.set_rat_position(rid, center + Vector3(cos(a), 0.0, sin(a)) * 1.2)
	for id: int in sim.rat_ids():
		var rp: Vector3 = sim.rat_position(id)
		var dx: float = rp.x - center.x
		var dz: float = rp.z - center.z
		if dx * dx + dz * dz < 0.01:
			sim.set_rat_position(id, center + Vector3(1.2, 0.0, 0.0))
	colony._emit_counts_changed()
	test_blow.before = angel.colony_size()
	var packed_rats_before: int = sim.rat_count()
	var blows_before: int = int(angel.rec["shield_blows"])
	var spent_before: int = int(angel.rec["shield_rats"])
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	lead.leap_left = 0.0
	angel._lead_rest = 0.0
	angel._burn(test_blow, only_lead)
	lead.god_mode = true
	check(is_equal_approx(lead.health, 100.0) and packed_rats_before - sim.rat_count() == ChurchShield.SHIELD_COST and int(angel.rec["shield_blows"]) == blows_before + 1 and int(angel.rec["shield_rats"]) == spent_before + ChurchShield.SHIELD_COST,
		"Archangel: packed Colony shields Lead Rat (hp=%.2f, rats=%d->%d)" % [lead.health, packed_rats_before, sim.rat_count()])
	var clear_r2: float = (ChurchShield.SHIELD_R + 0.5) * (ChurchShield.SHIELD_R + 0.5)
	for id: int in sim.rat_ids():
		var rp: Vector3 = sim.rat_position(id)
		var dx: float = rp.x - center.x
		var dz: float = rp.z - center.z
		if dx * dx + dz * dz <= clear_r2:
			sim.kill_rat(id)
	colony.settle()
	var bare_hp_before: float = lead.health
	var bare_rats_before: int = sim.rat_count()
	var wounds_before: float = float(angel.rec["wounds_through"])
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	lead.leap_left = 0.0
	angel._lead_rest = 0.0
	angel._burn(test_blow, only_lead)
	lead.god_mode = true
	check(lead.health < bare_hp_before and sim.rat_count() == bare_rats_before and float(angel.rec["wounds_through"]) > wounds_before,
		"Archangel: bare Lead Rat takes health wound (hp=%.2f->%.2f, rats=%d->%d)" % [bare_hp_before, lead.health, bare_rats_before, sim.rat_count()])
	lead.max_health = saved_max_hp
	lead.health = saved_hp
	lead._invulnerable_left = saved_invuln
	lead.leap_left = saved_leap
	if lead.glutton != null:
		lead.glutton._fat_left = saved_fat
	angel._lead_rest = 0.0
	var infection: InfectionComponent = angel.heart.infection
	var pilgrims := false
	start = Run.now_ms()
	while is_instance_valid(angel) and angel.state != angel.DIE and Run.now_ms() - start < 90000:
		await get_tree().physics_frame
		if scene.picker.visible and not scene.picker.closing:
			scene.picker.select("")
		if get_tree().paused:
			continue
		if angel.state == angel.LULL:
			var running := 0
			for p in angel.crowd.people:
				if angel.lull_bands.has(p.band):
					running += 1
			pilgrims = pilgrims or (angel.lull_heads > 0 and running > 0)
		elif angel.state == angel.LAST:
			for s in angel.shades:
				if s.dead < 0.0:
					s.infection.apply_direct(100.0)
					break
		elif angel.state != angel.DESCEND and not angel.raid.active:
			infection.apply_direct(4.0)
	check(is_instance_valid(angel) and angel.phases_seen == [1, 2, 3, 4], "Archangel: four phases in order (%s)" % [str(angel.phases_seen) if is_instance_valid(angel) else "gone"])
	check(pilgrims, "Archangel: a lull sends pilgrims across the ring")
	await wait_seconds(3.6)
	check(is_instance_valid(angel) and angel.ring_falls > 2.0 and not get_tree().has_group("archangel_seal") and scene.director.pace > 0.05, "Archangel: its ring falls when it does")
	if is_instance_valid(angel):
		# No victory page in this check: it is cleared away before it would call one.
		angel.done = true
	await wait_seconds(0.4)
	lead.god_mode = was_god


## Rage: a kill fills it, the key does nothing under a third, fires above it and
## enrages the Adults (the sim is handed faster, harder, sooner Bites); it burns to
## nothing, ends, and the Colony's numbers come back. Surge works while it burns.
func check_rage() -> void:
	var rage: Node = scene.rage
	var colony: Node = scene._colony
	var lead: Node = scene._rat
	var was_god: bool = lead.god_mode
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.4)
	var started := [0]
	var ended := [0]
	rage.rage_started.connect(func() -> void: started[0] += 1)
	rage.rage_ended.connect(func() -> void: ended[0] += 1)
	# A kill fills the meter.
	rage.level = 0.0
	rage.pending = 0.0
	var kills_before: int = rage.kills_seen
	var victim := _living_person()
	check(victim != null, "Rage: someone to kill")
	if victim != null:
		victim.infection.catch_plague(0.0, 100000.0)
	await wait_seconds(0.6)
	check(rage.kills_seen > kills_before and rage.level > 0.0, "Rage: a kill fills the meter")
	# Under a third the key does nothing.
	rage.level = rage.min_fire() * 0.5
	rage.pending = 0.0
	await _press_rage()
	check(not rage.active and started[0] == 0, "Rage: the key does nothing under a third")
	# Over a third it fires, and the sim is handed enraged Adults.
	rage.level = 0.5
	rage.pending = 0.0
	await _press_rage()
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(rage.active and started[0] == 1 and rage.fired >= 1, "Rage: the key fires it over a third")
	# What the sim is handed is synced at the start of each sim step, from the numbers of
	# the frame before; sync now so both sides of each ratio are from the same frame.
	colony._sync_params()
	var chunk_ratio: float = colony.synced_chunk / maxf(0.001, colony.bite_chunk)
	var cooldown_ratio: float = colony.synced_cooldown / maxf(0.001, colony.bite_cooldown)
	var speed_ratio: float = colony.synced_speed / maxf(0.001, colony.speed_factor * lead.street_pace())
	check(absf(chunk_ratio - 1.35) < 0.02 and absf(cooldown_ratio - 0.8) < 0.02 and absf(speed_ratio - 1.25) < 0.03,
		"Rage: Adults Bite harder, sooner and run faster (%.2f %.2f %.2f)" % [chunk_ratio, cooldown_ratio, speed_ratio])
	# Surge stays free while it burns.
	Input.action_press("surge")
	await wait_seconds(0.3)
	check(colony.surging and rage.active, "Rage: Surge works while it burns")
	Input.action_release("surge")
	# It does not fill while it burns.
	var burning: float = rage.level
	victim = _living_person()
	if victim != null:
		victim.infection.catch_plague(0.0, 100000.0)
	await wait_seconds(0.3)
	check(rage.level < burning and rage.pending == 0.0, "Rage: no fill while it burns")
	# It burns out, ends, and the numbers come back.
	var waited := 0.0
	while rage.active and waited < 8.0:
		await wait_seconds(0.25)
		waited += 0.25
	await get_tree().physics_frame
	await get_tree().physics_frame
	# (It fills again at once from the street's kills, a little.)
	check(not rage.active and rage.level < 0.01 and ended[0] == 1 and waited < 6.5, "Rage: it burns out and ends (%.2f s)" % waited)
	colony._sync_params()
	check(is_equal_approx(colony.synced_chunk, colony.bite_chunk) and is_equal_approx(colony.synced_cooldown, colony.bite_cooldown)
		and absf(colony.synced_speed / maxf(0.001, colony.speed_factor * lead.street_pace()) - 1.0) < 0.03,
		"Rage: the Colony's numbers come back (chunk %.3f/%.3f, cooldown %.3f/%.3f, speed %.3f/%.3f; quiet %.2f, burst %.2f, gorge %.2f)" % [colony.synced_chunk,
		colony.bite_chunk, colony.synced_cooldown, colony.bite_cooldown, colony.synced_speed, colony.speed_factor * lead.street_pace(), lead.quiet_time,
		lead.burst_left, lead.big_gorge_left])
	lead.god_mode = was_god


## Church clock: stretched hours over the 15-minute Area, Hue-and-Cry-style
## announcement ahead of 15:00, and the Archangel landing on the clock at 900 s
## in town-time (not pulled early by kills).
## Surge goes where the pointer is (docs/adr/0012): the Adults go to the pointed
## spot while the Lead Rat stands, and come back when it is let go.
func check_surge_point() -> void:
	var colony: Node = scene._colony
	var lead: Node = scene._rat
	var was_god: bool = lead.god_mode
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.4)
	for i in 12:
		colony.spawn_adult_at(lead.position + Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)))
	await wait_seconds(0.5)
	var sim: ColonySim = colony.sim
	var spot: Vector3 = lead.position + Vector3(9.0, 0.0, 0.0)
	var mean := func() -> Vector3:
		var sum := Vector3.ZERO
		var n := 0
		for id in sim.rat_ids():
			if not sim.rat_is_pup(id):
				sum += sim.rat_position(id)
				n += 1
		return sum / maxf(1.0, float(n))
	lead.aim_override = spot
	Input.action_press("surge")
	await wait_seconds(1.6)
	var there: Vector3 = mean.call()
	check(colony.surging and is_finite(lead.surge_point.x) and colony.surge_center().distance_to(spot) < 0.5, "Surge point: the pointed spot is the Surge's middle")
	check(Vector2(there.x - spot.x, there.z - spot.z).length() < Vector2(there.x - lead.position.x, there.z - lead.position.z).length(),
		"Surge point: the Adults went to the spot (%.1f m from it, %.1f from the Lead Rat)" % [Vector2(there.x - spot.x, there.z - spot.z).length(), Vector2(there.x - lead.position.x, there.z - lead.position.z).length()])
	# On the Lead Rat itself it is the Surge round it.
	lead.aim_override = lead.position + Vector3(1.0, 0.0, 0.0)
	await wait_seconds(0.2)
	check(not is_finite(lead.surge_point.x), "Surge point: pointing at the Lead Rat surges round it")
	Input.action_release("surge")
	lead.aim_override = Vector3.INF
	await wait_seconds(2.5)
	var back: Vector3 = mean.call()
	check(Vector2(back.x - lead.position.x, back.z - lead.position.z).length() < 4.5, "Surge point: let go, they come back (%.1f m)" % Vector2(back.x - lead.position.x, back.z - lead.position.z).length())
	lead.god_mode = was_god


## The swarm pressed on a wall (the user's report of 2026-12-11: the swarm glitched
## round walls): the Adults Surge at a spot inside the nearest wall and stand against
## it. None may be thrown off it (a jump of a long way in one step), and they may
## jostle there no more than a pile of them does in the open: a wall cell's push threw
## them half a metre back off it and their run took them straight in again.
func check_wall_judder() -> void:
	var colony: Node = scene._colony
	var lead: Node = scene._rat
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.4)
	var nav: NavField = colony.nav
	var from: Vector3 = lead.position
	var spot := Vector3.INF
	for ring in range(4, 60):
		var r := ring * 0.5
		for k in 48:
			var a := TAU * k / 48.0
			var p := from + Vector3(cos(a), 0.0, sin(a)) * r
			if nav.is_blocked_xy(p.x, p.z):
				spot = p
				break
		if is_finite(spot.x):
			break
	check(is_finite(spot.x), "Wall: a wall within 30 m of the Lead Rat")
	if not is_finite(spot.x):
		return
	var away := (spot - from).normalized()
	# Into the wall by a metre, so the target lies past its face.
	spot += away * 1.0
	# The same pile in the open: as far the other way, where the way is clear.
	var open := Vector3.INF
	for k in 48:
		var dir := (-away).rotated(Vector3.UP, (k / 2) * 0.13 * (1.0 if k % 2 == 0 else -1.0))
		var q := from + dir * 6.0
		var clear := nav.bounds.grow(-3.0).has_point(Vector2(q.x, q.z))
		for t in 24:
			var c := from.lerp(from + dir * 10.0, t / 23.0)
			if nav.is_blocked_xy(c.x, c.z):
				clear = false
				break
		if clear:
			open = q
			break
	for i in 40:
		colony.spawn_adult_at(lead.position + Vector3(randf_range(-1.5, 1.5), 0.0, randf_range(-1.5, 1.5)))
	await wait_seconds(0.6)
	var wall: Array = await _pile_at(spot)
	var free: Array = await _pile_at(open) if is_finite(open.x) else [0, 1.0, 0, 0]
	print("WALL_JUDDER at the wall: %d of %d Adults there, %.2f%% of rat-steps turn back, %d jumps over 0.3 m; in the open: %d there, %.2f%%, %d jumps" % [
			wall[2], wall[3], wall[1], wall[0], free[2], free[1], free[0]])
	check(int(wall[2]) >= int(wall[3]) / 3, "Wall: the Adults went to the wall (%d of %d within 4 m)" % [wall[2], wall[3]])
	check(int(wall[0]) == 0, "Wall: no Adult is thrown off it (%d jumps over 0.3 m in a step)" % wall[0])
	check(float(wall[1]) <= float(free[1]) * 1.5 + 0.5, "Wall: they jostle at it no more than in the open (%.2f%% of rat-steps turn back, %.2f%% in the open)" % [wall[1], free[1]])
	# Following: the Lead Rat stands with its back to the wall, then in the open.
	var face := from
	for t in 60:
		var q := from + away * (t * 0.1)
		if nav.is_blocked_xy(q.x, q.z):
			break
		face = q
	var by_wall: Array = await _pool_at(face - away * 0.4)
	var by_open: Array = await _pool_at(open) if is_finite(open.x) else [0, 1.0]
	print("WALL_JUDDER following by the wall: %.2f%% of rat-steps turn back, %d jumps; in the open: %.2f%%, %d jumps" % [by_wall[1], by_wall[0], by_open[1], by_open[0]])
	check(int(by_wall[0]) == 0, "Wall: following by it, no Adult is thrown off it (%d jumps)" % by_wall[0])
	check(float(by_wall[1]) <= float(by_open[1]) * 1.5 + 0.5, "Wall: following by it, they jostle no more than in the open (%.2f%% against %.2f%%)" % [by_wall[1], by_open[1]])


## The Lead Rat stood at `at` with the Colony following round it: after two seconds,
## for three, [jumps over 0.3 m in a step, the share of rat-steps that turn back].
func _pool_at(at: Vector3) -> Array:
	var colony: Node = scene._colony
	var lead: Node3D = scene._rat
	var sim: ColonySim = colony.sim
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.4)
	lead.global_position = Vector3(at.x, lead.global_position.y, at.z)
	await wait_seconds(2.5)
	var last := {}
	var step := {}
	var steps := 0
	var backs := 0
	var jumps := 0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 3000:
		await get_tree().physics_frame
		if get_tree().paused:
			last.clear()
			step.clear()
			if scene.picker.visible:
				scene.picker.select("")
			continue
		for id in sim.rat_ids():
			if sim.rat_is_pup(id):
				continue
			var p: Vector3 = sim.rat_position(id)
			if last.has(id):
				var d: Vector3 = p - last[id]
				d.y = 0.0
				steps += 1
				if d.length() > 0.3:
					jumps += 1
				if step.has(id):
					var e: Vector3 = step[id]
					if d.length() > 0.04 and e.length() > 0.04 and d.dot(e) < -0.3 * d.length() * e.length():
						backs += 1
				step[id] = d
			last[id] = p
	return [jumps, 100.0 * backs / maxf(1.0, float(steps))]


## Surges the Adults at `spot` for two seconds, then for three counts: [jumps over 0.3
## m in one physics step, the share of rat-steps that turn back on the one before
## (percent), how many end within 4 m of it, how many Adults]; then lets them come back.
func _pile_at(spot: Vector3) -> Array:
	var colony: Node = scene._colony
	var lead: Node = scene._rat
	var sim: ColonySim = colony.sim
	# The Adults spawned for it may grow the Colony a level: no picker over the pile.
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.4)
	lead.aim_override = spot
	Input.action_press("surge")
	await wait_seconds(2.0)
	var ids: Array = []
	for id in sim.rat_ids():
		if not sim.rat_is_pup(id):
			ids.append(id)
	var last := {}
	var step := {}
	var steps := 0
	var backs := 0
	var jumps := 0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 3000:
		await get_tree().physics_frame
		if get_tree().paused:
			last.clear()
			step.clear()
			if scene.picker.visible:
				scene.picker.select("")
			continue
		for id in ids:
			if not sim.has_rat(id):
				continue
			var p: Vector3 = sim.rat_position(id)
			if last.has(id):
				var d: Vector3 = p - last[id]
				d.y = 0.0
				steps += 1
				if d.length() > 0.3:
					jumps += 1
				if step.has(id):
					var e: Vector3 = step[id]
					if d.length() > 0.04 and e.length() > 0.04 and d.dot(e) < -0.3 * d.length() * e.length():
						backs += 1
				step[id] = d
			last[id] = p
	var near := 0
	for id in last:
		var p: Vector3 = last[id]
		if Vector2(p.x - spot.x, p.z - spot.z).length() < 4.0:
			near += 1
	Input.action_release("surge")
	lead.aim_override = Vector3.INF
	await wait_seconds(2.5)
	return [jumps, 100.0 * backs / maxf(1.0, float(steps)), near, ids.size()]


func check_clock() -> void:
	var church: Node = scene.church
	var d: RoundDirector = scene.director
	var lead: Node = scene._rat
	var was_god: bool = lead.god_mode
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.2)
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	check(church.HOURS == [450.0, 570.0, 690.0, 900.0], "Church hours stretched for 15-minute Area: %s" % str(church.HOURS))
	var saved_v_from: float = d._v_from
	var saved_t_from: float = d._t_from
	var saved_vigilance: float = d.vigilance
	var saved_step: int = d.step
	var saved_dead: int = d.dead_count
	var saved_next: int = church.next
	var saved_began: float = church.began
	var saved_pilgrimages: int = church.pilgrimages
	var announced_events: Array = []
	var on_announced := func(at: Vector3, warn_s: float) -> void:
		announced_events.append([at, warn_s])
	church.archangel_announced.connect(on_announced)
	var set_town_seconds := func(target_s: float) -> void:
		var target_v: float = target_s / 60.0
		d._t_from = d.elapsed
		d._v_from = target_v
		d.vigilance = target_v
		d.step = floori(target_v)
	church._clear_archangel_announce()
	church.pilgrimages = 0
	church.began = 0.0
	church.next = 3
	# Even with a high Death Toll (old CALLED kill-pull), nothing fires before the warning window.
	var end_kind: String = church.end_boss_kind()
	var end_title: String = church.end_boss_title()
	check(end_kind == "reliquary_end" and end_title == "The Reliquary",
		"Town's 15:00 end boss is the sealed Reliquary (%s / %s)" % [end_kind, end_title])
	d.dead_count = 3000
	var count_before: int = church.archangel_announcements
	set_town_seconds.call(890.0)
	await get_tree().process_frame
	await get_tree().process_frame
	check(not church.archangel_warning and church.archangel_announcements == count_before and not church.active.has(end_kind),
		"Area end boss waits for its 15:00 warning window in town-time")
	# Inside [900 - ARCHANGEL_WARN, 900): announcement fires with toast before landing.
	set_town_seconds.call(900.0 - float(church.ARCHANGEL_WARN) + 1.0)
	await get_tree().process_frame
	await get_tree().process_frame
	var hud: Node = scene.get_node("HUD")
	var has_toast := false
	for item: Variant in hud._toasts:
		if item is Dictionary:
			var label: Label = (item as Dictionary).get("label") as Label
			if label != null and label.text == end_title:
				has_toast = true
				break
	check(church.archangel_warning and church.archangel_announcements == count_before + 1 and announced_events.size() == 1 and has_toast and not church.active.has(end_kind),
		"Area end boss announcement and toast fire before 900 s town-time")
	# Right at 900 s town-time: the town's end boss (sealed Reliquary) lands and the warning clears.
	set_town_seconds.call(900.0)
	await get_tree().process_frame
	await get_tree().process_frame
	check(not church.archangel_warning and church.active.has(end_kind) and not church.active.has("archangel") and church.next == church.HOURS.size(),
		"Town's end boss lands at 900 s in town-time")
	# Clean up the staged end boss and restore clock state for the remaining flow checks.
	if church.archangel_announced.is_connected(on_announced):
		church.archangel_announced.disconnect(on_announced)
	if church.active.has(end_kind):
		var staged: Node = church.active[end_kind]
		church.active.erase(end_kind)
		if is_instance_valid(staged):
			staged.set("done", true)
			staged.queue_free()
	church.page._due.clear()
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	church._clear_archangel_announce()
	church.light.clear()
	if DisplayServer.get_name() != "headless":
		church.seraph.open(Vector3.ZERO)
		church.seraph.finish()
	d._v_from = saved_v_from
	d._t_from = saved_t_from
	d.vigilance = saved_vigilance
	d.step = saved_step
	d.dead_count = saved_dead
	church.next = saved_next
	church.began = saved_began
	church.pilgrimages = saved_pilgrimages
	lead.god_mode = was_god
	await get_tree().process_frame


## Decision 12 (Nest conveniences): proves every new upgrade's effect at rank 1
## and confirms rank 0 changes nothing. Restores scene state before returning.
func check_conveniences() -> void:
	const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
	const Lean := preload("res://scripts/modes/endless/lean.gd")
	var lead: Node3D = scene._rat
	var picker: Control = scene.picker
	var rage: Node = scene.rage
	var was_god: bool = lead.god_mode
	var was_forced: Dictionary = Nest.forced.duplicate()
	var was_lean: String = Nest.forced_lean
	var was_locked: String = scene.locked_perk
	var was_offer: String = scene.current_offer
	var was_picks: int = scene.hand_picks
	var was_next_hand: float = scene.next_hand
	var was_start_adults: int = scene._colony.start_adults
	var was_touch: bool = lead.feed_on_touch
	var was_rage_level: float = rage.level
	var was_rage_active: bool = rage.active
	var was_rage_fired: int = rage.fired
	var was_rage_pending: float = rage.pending
	var was_grace: float = scene.finds.grace
	var had_choice: bool = scene.effects.totals.has("choice")
	var saved_choice: Variant = scene.effects.totals.get("choice", 0.0)
	lead.god_mode = true
	while picker.visible or get_tree().paused:
		if picker.visible:
			picker.select("")
		await wait_seconds(0.2)
	Nest.forced = {}
	Nest.forced_lean = ""
	# Rank-0 baseline: none of the 11 conveniences changes anything when unbought.
	var conv_ids: Array[String] = [
		"wide_hand", "lock", "lean", "start_rats", "first_hand",
		"rage_start", "rage_fill", "rage_burn", "running_feed", "fetch", "rage_auto",
	]
	var all_zero := Nest.chosen_lean() == ""
	for id in conv_ids:
		all_zero = all_zero and Nest.rank(id) == 0 and is_equal_approx(Nest.boost(id), 0.0)
	check(all_zero, "Nest conveniences: rank 0 leaves every boost at zero")
	# Wide Hand: rank 0 deals 3 ordinary Perks, rank 1 deals 4.
	scene.effects.totals.erase("choice")
	scene.hand_picks = 1
	scene.current_offer = "Blight 10"
	var h0: Array = scene.deal()
	Nest.forced = {"wide_hand": 1}
	var h1: Array = scene.deal()
	if had_choice:
		scene.effects.totals["choice"] = saved_choice
	check(h0.size() == 3 and h1.size() == 4, "Nest Wide Hand: rank 0 deals 3, rank 1 deals 4 (%d -> %d)" % [h0.size(), h1.size()])
	# Lock: hidden at rank 0; at rank 1 holds a Blight Perk into the next hand, hidden on Landmark hands.
	Nest.forced = {}
	scene.locked_perk = ""
	scene.current_offer = "Blight 10"
	scene._offer()
	var lock_hidden_r0: bool = not picker.can_lock and not picker.lock_btn.visible
	picker.select("")
	await wait_seconds(0.4)
	Nest.forced = {"lock": 1}
	scene.current_offer = "Blight 10"
	scene._offer()
	var lock_shown_r1: bool = picker.can_lock and picker.lock_btn.visible and picker.offers.size() >= 2
	var held_id := ""
	var held_kept := false
	var held_dealt := false
	if lock_shown_r1:
		held_id = picker.offers[0].id
		var other_id: String = picker.offers[1].id
		picker._ask_lock()
		picker.select(held_id)
		var stayed_open: bool = picker.visible and scene.locked_perk == held_id and picker.locked_id == held_id
		picker.select(other_id)
		await wait_seconds(0.4)
		held_kept = stayed_open and scene.locked_perk == held_id
		scene.current_offer = "Blight 11"
		var next_cards: Array = scene.deal()
		held_dealt = next_cards.any(func(p): return p.id == held_id)
	else:
		picker.select("")
		await wait_seconds(0.4)
	scene.current_offer = "Landmark"
	scene._offer()
	var lock_hidden_rare: bool = not picker.can_lock and not picker.lock_btn.visible
	picker.select("")
	await wait_seconds(0.4)
	scene.locked_perk = ""
	check(lock_hidden_r0 and lock_shown_r1 and held_kept and held_dealt and lock_hidden_rare,
		"Nest Lock: hidden at rank 0 and rare hands, holds chosen Perk into the next Blight hand")
	# Starting Lean: rank 0 rolls untouched; rank 1 pulls the chosen Archetype into liked[0] with higher weight.
	Nest.forced = {}
	Nest.forced_lean = ""
	var lean0 := Lean.new()
	lean0.roll(scene.perks, 43)
	var lean0_b := Lean.new()
	lean0_b.roll(scene.perks, 43)
	var pick_fam: String = lean0.spared if lean0.spared != "" else lean0.families[-1]
	Nest.forced = {"lean": 1}
	Nest.forced_lean = pick_fam
	var lean1 := Lean.new()
	lean1.roll(scene.perks, 43)
	check(lean0.liked == lean0_b.liked and Nest.chosen_lean() == pick_fam and lean1.liked.size() >= 1
		and lean1.liked[0] == pick_fam and lean1.spared != pick_fam and lean1.of(pick_fam) > lean0.of(pick_fam),
		"Nest Starting Lean: rank 0 deterministic, rank 1 favours %s (%.2f -> %.2f)" % [pick_fam, lean0.of(pick_fam), lean1.of(pick_fam)])
	# Rage upgrades: Starting Rage, Quick Rage, Long Rage, Auto-Rage.
	Nest.forced = {}
	Nest.forced_lean = ""
	var base_start: float = rage.start_fill()
	var base_fill: float = rage.fill_mult()
	var base_burn: float = rage.burn_mult()
	var base_auto: bool = rage.auto_fire_enabled()
	Nest.forced = {"rage_start": 1, "rage_fill": 1, "rage_burn": 1}
	check(is_equal_approx(base_start, float(rage.tuning.get("start_fill"))) and is_equal_approx(rage.start_fill(), base_start + 0.25),
		"Nest Starting Rage: rank 0 %.2f, rank 1 %.2f" % [base_start, rage.start_fill()])
	check(is_equal_approx(base_fill, float(rage.tuning.get("fill_mult"))) and is_equal_approx(rage.fill_mult(), base_fill * 1.15),
		"Nest Quick Rage: rank 0 %.2f, rank 1 %.2f" % [base_fill, rage.fill_mult()])
	check(is_equal_approx(base_burn, float(rage.tuning.get("burn_mult"))) and is_equal_approx(rage.burn_mult(), base_burn * 0.88),
		"Nest Long Rage: rank 0 %.2f, rank 1 %.2f" % [base_burn, rage.burn_mult()])
	if rage.active:
		rage._end()
	Nest.forced = {}
	rage.level = 1.0
	rage.pending = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	var no_auto_r0: bool = not base_auto and not rage.active
	Nest.forced = {"rage_auto": 1}
	rage.level = 1.0
	rage.pending = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	var fired_auto_r1: bool = rage.auto_fire_enabled() and rage.active
	if rage.active:
		rage._end()
	check(no_auto_r0 and fired_auto_r1, "Nest Auto-Rage: silent at rank 0, fires itself when full at rank 1")
	# Head start (Starting Brood, Early Hand) and Running Feed.
	Nest.forced = {}
	scene._colony.start_adults = 0
	scene.next_hand = scene.FIRST_HAND
	lead.feed_on_touch = false
	scene.effects.apply_nest_start()
	var start_r0_ok: bool = scene._colony.start_adults == 0 and is_equal_approx(scene.next_hand, scene.FIRST_HAND) and not lead.feed_on_touch
	Nest.forced = {"start_rats": 1, "first_hand": 1, "running_feed": 1}
	scene.effects.apply_nest_start()
	var start_r1_ok: bool = scene._colony.start_adults == 2 and is_equal_approx(scene.next_hand, scene.FIRST_HAND - 10.0) and lead.feed_on_touch
	check(start_r0_ok and start_r1_ok,
		"Nest Head start & Running Feed: rank 0 neutral, rank 1 adds 2 Adults, -10 s first hand, and Running Feed")
	# Gather: Bones and Finds stay put 5 m away at rank 0, fly to the Lead Rat at rank 1.
	Nest.forced = {}
	scene.finds.grace = 0.0
	lead.velocity = Vector3.ZERO
	var spot := lead.global_position + Vector3(5.0, 0.0, 0.0)
	for i in 8:
		var a := TAU * float(i) / 8.0
		var cand := lead.global_position + Vector3(cos(a) * 5.0, 0.0, sin(a) * 5.0)
		if scene._colony.nav == null or not scene._colony.nav.is_blocked_xy(cand.x, cand.z):
			spot = cand
			break
	var test_find = scene.finds.drop("rind", spot, "check", true)
	var test_bone := Scrap.new()
	test_bone.kind = &"bone"
	test_bone.pickup_radius = 1.6
	test_bone.position = spot
	scene.add_child(test_bone)
	await wait_seconds(0.4)
	var idle_r0: bool = test_find != null and scene.finds.all().has(test_find) and not test_find.pulling \
		and is_instance_valid(test_bone) and not test_bone._drifting and not test_bone._taken
	Nest.forced = {"fetch": 1}
	var fetch_wait := 0.0
	while fetch_wait < 1.8 and ((test_find != null and scene.finds.all().has(test_find)) or (is_instance_valid(test_bone) and not test_bone._taken)):
		await wait_seconds(0.1)
		fetch_wait += 0.1
	var fetched_r1: bool = (test_find == null or not scene.finds.all().has(test_find)) and (not is_instance_valid(test_bone) or test_bone._taken)
	if is_instance_valid(test_bone):
		test_bone.queue_free()
	if test_find != null and scene.finds.all().has(test_find):
		scene.finds.all().erase(test_find)
	check(idle_r0 and fetched_r1, "Nest Gather: Bones and Finds stay put at rank 0, fly to the Lead Rat at rank 1")
	# Restore live scene state cleanly for the checks that follow.
	Nest.forced = was_forced
	Nest.forced_lean = was_lean
	scene.locked_perk = was_locked
	scene.current_offer = was_offer
	scene.hand_picks = was_picks
	scene.next_hand = was_next_hand
	scene._colony.start_adults = was_start_adults
	lead.feed_on_touch = was_touch
	if rage.active and not was_rage_active:
		rage._end()
	rage.level = was_rage_level
	rage.pending = was_rage_pending
	rage.fired = was_rage_fired
	scene.finds.grace = was_grace
	lead.god_mode = was_god
	await get_tree().process_frame


## The Reliquary, sealed (church/reliquary_sealed.gd, Decisions 14 & 15):
## seals its square, holds the Lead Rat in, uses a 2-layer boss bar, shields the
## Lead Rat with packed followers, ends Ward I exhausted when its four bearers
## are bitten, sends pilgrims in its lull, narrows its five arms per candle
## snuffed in Ward II, and falls with the last candle.
func check_reliquary_end() -> void:
	var church: Node = scene.church
	var lead: Node = scene._rat
	var was_god: bool = lead.god_mode
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.2)
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	church.spawn("reliquary_end")
	var boss: Node3D = church.active.get("reliquary_end")
	check(boss != null, "Reliquary end: it comes")
	if boss == null:
		lead.god_mode = was_god
		return
	boss.lull_time = 1.5
	var start := Run.now_ms()
	while is_instance_valid(boss) and not boss.sealed and Run.now_ms() - start < 40000:
		if scene.picker.visible and not scene.picker.closing:
			scene.picker.select("")
		if church.page.modal:
			church.page._dismiss()
		await get_tree().physics_frame
	var layers: int = int(HudMarks.layer_state(0.0, boss.raid.meter.ward_at)["total"]) if is_instance_valid(boss) else 0
	check(is_instance_valid(boss) and boss.sealed and get_tree().has_group("archangel_seal") and scene.director.pace < 0.05 and layers == 2,
		"Reliquary end: its ring seals the square, stops the clock and shows 2 bar layers (layers=%d)" % layers)
	if not is_instance_valid(boss):
		lead.god_mode = was_god
		return
	# The seal holds the Lead Rat in.
	var out: Vector3 = boss.ring_at + Vector3(boss.ring_r + 8.0, 0.0, 0.0)
	lead.global_position = Vector3(out.x, lead.global_position.y, out.z)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var off: Vector3 = lead.global_position - boss.ring_at
	off.y = 0.0
	check(off.length() <= boss.ring_r, "Reliquary end: the seal holds the Lead Rat in")
	# The Colony shields its Lead Rat when packed in, and bare takes a wound.
	var colony: Node = scene._colony
	var sim: ColonySim = colony.sim
	var saved_hp: float = lead.health
	var saved_max_hp: float = lead.max_health
	var saved_invuln: float = lead._invulnerable_left
	var saved_leap: float = lead.leap_left
	var saved_fat: float = float(lead.glutton._fat_left) if lead.glutton != null else 0.0
	var center := Vector3(boss.ring_at.x, 0.0, boss.ring_at.z)
	lead.global_position = Vector3(center.x, lead.global_position.y, center.z)
	lead.max_health = maxf(saved_max_hp, 100.0)
	lead.health = 100.0
	if lead.glutton != null:
		lead.glutton._fat_left = 9.0
	var only_lead := func(p: Vector3) -> bool:
		var dx: float = p.x - center.x
		var dz: float = p.z - center.z
		return dx * dx + dz * dz < 0.0001
	var test_blow: SealedFightScript.Blow = SealedFightScript.Blow.new()
	test_blow.name = "arms3"
	var want_pack: int = ChurchShield.SHIELD_FULL + ChurchShield.SHIELD_COST
	for k in want_pack:
		var a: float = TAU * float(k) / float(want_pack)
		var rid: int = sim.add_rat(false, center)
		if rid >= 0:
			sim.set_rat_position(rid, center + Vector3(cos(a), 0.0, sin(a)) * 1.2)
	for id: int in sim.rat_ids():
		var rp: Vector3 = sim.rat_position(id)
		var dx: float = rp.x - center.x
		var dz: float = rp.z - center.z
		if dx * dx + dz * dz < 0.01:
			sim.set_rat_position(id, center + Vector3(1.2, 0.0, 0.0))
	colony._emit_counts_changed()
	test_blow.before = boss.colony_size()
	var packed_rats_before: int = sim.rat_count()
	var blows_before: int = int(boss.rec["shield_blows"])
	var spent_before: int = int(boss.rec["shield_rats"])
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	lead.leap_left = 0.0
	boss._lead_rest = 0.0
	boss._burn(test_blow, only_lead)
	lead.god_mode = true
	check(is_equal_approx(lead.health, 100.0) and packed_rats_before - sim.rat_count() == ChurchShield.SHIELD_COST
		and int(boss.rec["shield_blows"]) == blows_before + 1 and int(boss.rec["shield_rats"]) == spent_before + ChurchShield.SHIELD_COST,
		"Reliquary end: packed Colony shields Lead Rat (hp=%.2f, rats=%d->%d)" % [lead.health, packed_rats_before, sim.rat_count()])
	var clear_r2: float = (ChurchShield.SHIELD_R + 0.5) * (ChurchShield.SHIELD_R + 0.5)
	for id: int in sim.rat_ids():
		var rp: Vector3 = sim.rat_position(id)
		var dx: float = rp.x - center.x
		var dz: float = rp.z - center.z
		if dx * dx + dz * dz <= clear_r2:
			sim.kill_rat(id)
	colony.settle()
	var bare_hp_before: float = lead.health
	var bare_rats_before: int = sim.rat_count()
	var wounds_before: float = float(boss.rec["wounds_through"])
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	lead.leap_left = 0.0
	boss._lead_rest = 0.0
	boss._burn(test_blow, only_lead)
	lead.god_mode = true
	check(lead.health < bare_hp_before and sim.rat_count() == bare_rats_before and float(boss.rec["wounds_through"]) > wounds_before,
		"Reliquary end: bare Lead Rat takes wound (hp=%.2f->%.2f, rats=%d->%d)" % [bare_hp_before, lead.health, bare_rats_before, sim.rat_count()])
	lead.max_health = saved_max_hp
	lead.health = saved_hp
	lead._invulnerable_left = saved_invuln
	lead.leap_left = saved_leap
	if lead.glutton != null:
		lead.glutton._fat_left = saved_fat
	boss._lead_rest = 0.0
	# Ward I: biting the four bearers ends Ward I and it stands exhausted.
	var bearers_list: Array = boss.living("bearer")
	for bearer in bearers_list:
		bearer.infection.apply_direct(100.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(is_instance_valid(boss) and boss.bearers_bitten == 4 and boss.state == boss.WARD1_EXHAUSTED
		and boss.raid_open() and boss.heart.is_in_group("townsfolk"),
		"Reliquary end: biting the four bearers ends Ward I and it stands exhausted (bitten=%d, state=%d)" % [boss.bearers_bitten, boss.state])
	# Finish Ward I's exhausted bar into the lull, and verify pilgrims flee across the ring.
	var infection: InfectionComponent = boss.heart.infection
	var pilgrims := false
	start = Run.now_ms()
	while is_instance_valid(boss) and boss.ward == 1 and not boss.over and Run.now_ms() - start < 30000:
		await get_tree().physics_frame
		if scene.picker.visible and not scene.picker.closing:
			scene.picker.select("")
		if get_tree().paused:
			continue
		if boss.state == boss.LULL:
			var running := 0
			for p in boss.crowd.people:
				if boss.lull_bands.has(p.band):
					running += 1
			pilgrims = pilgrims or (boss.lull_heads > 0 and running > 0)
		elif boss.state == boss.WARD1_EXHAUSTED and not boss.raid.active:
			infection.apply_direct(5.0)
	check(pilgrims, "Reliquary end: the lull brings its pilgrims across the ring")
	# Ward II: snuffing a candle narrows the five arms; the last candle ends Ward II and it falls.
	var lit_candles: Array = boss.living("ring_candle") if is_instance_valid(boss) else []
	var wide_before: float = float(boss.arm_half) if is_instance_valid(boss) else 0.0
	if not lit_candles.is_empty():
		lit_candles[0].infection.apply_direct(100.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(is_instance_valid(boss) and boss.ward == 2 and boss.candles_snuffed == 1 and boss.arm_half < wide_before,
		"Reliquary end: snuffing a candle narrows the arms (%.3f -> %.3f)" % [wide_before, boss.arm_half if is_instance_valid(boss) else 0.0])
	if is_instance_valid(boss):
		for candle in boss.living("ring_candle"):
			candle.infection.apply_direct(100.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(is_instance_valid(boss) and boss.over and boss.state == boss.DIE and boss.candles_snuffed == boss.CANDLE_COUNT
		and float(boss.rec["fell"]) >= 0.0 and boss.ring_falls >= 0.0 and not get_tree().has_group("archangel_seal") and scene.director.pace > 0.05,
		"Reliquary end: the last candle ends Ward II and it falls (snuffed=%d, over=%s)" % [boss.candles_snuffed if is_instance_valid(boss) else -1, str(boss.over) if is_instance_valid(boss) else "gone"])
	if is_instance_valid(boss):
		boss.done = true
	church.page._due.clear()
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	await wait_seconds(0.4)
	lead.god_mode = was_god


## The Bell of Saint Roch, sealed (church/bell_sealed.gd, Decisions 14 & 15):
## seals its square with chained penitents, holds the Lead Rat in, uses a 2-layer
## boss bar, shields the Lead Rat when packed in, runs tolls out to the seal and
## stops there, ends Ward I exhausted when its team is bitten, sends penitents in
## its lull, rings both ways in Ward II, and ends the fight when the last seal
## penitent is bitten down at the cart.
func check_bell_end() -> void:
	var church: Node = scene.church
	var lead: Node = scene._rat
	var was_god: bool = lead.god_mode
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.2)
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	church.spawn("bell_end")
	var boss: Node3D = church.active.get("bell_end")
	check(boss != null, "Bell end: it comes")
	if boss == null:
		lead.god_mode = was_god
		return
	boss.lull_time = 1.5
	var start := Run.now_ms()
	while is_instance_valid(boss) and not boss.sealed and Run.now_ms() - start < 40000:
		if scene.picker.visible and not scene.picker.closing:
			scene.picker.select("")
		if church.page.modal:
			church.page._dismiss()
		await get_tree().physics_frame
	var layers: int = int(HudMarks.layer_state(0.0, boss.raid.meter.ward_at)["total"]) if is_instance_valid(boss) else 0
	check(is_instance_valid(boss) and boss.sealed and get_tree().has_group("archangel_seal") and scene.director.pace < 0.05 and layers == 2,
		"Bell end: its ring seals the square, stops the clock and shows 2 bar layers (layers=%d)" % layers)
	if not is_instance_valid(boss):
		lead.god_mode = was_god
		return
	# The seal holds the Lead Rat in.
	var out: Vector3 = boss.ring_at + Vector3(boss.ring_r + 8.0, 0.0, 0.0)
	lead.global_position = Vector3(out.x, lead.global_position.y, out.z)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var off: Vector3 = lead.global_position - boss.ring_at
	off.y = 0.0
	check(off.length() <= boss.ring_r, "Bell end: the seal holds the Lead Rat in")
	# The Colony shields its Lead Rat when packed in, and bare takes a wound.
	var colony: Node = scene._colony
	var sim: ColonySim = colony.sim
	var saved_hp: float = lead.health
	var saved_max_hp: float = lead.max_health
	var saved_invuln: float = lead._invulnerable_left
	var saved_leap: float = lead.leap_left
	var saved_fat: float = float(lead.glutton._fat_left) if lead.glutton != null else 0.0
	var center := Vector3(boss.ring_at.x, 0.0, boss.ring_at.z)
	lead.global_position = Vector3(center.x, lead.global_position.y, center.z)
	lead.max_health = maxf(saved_max_hp, 100.0)
	lead.health = 100.0
	if lead.glutton != null:
		lead.glutton._fat_left = 9.0
	var only_lead := func(p: Vector3) -> bool:
		var dx: float = p.x - center.x
		var dz: float = p.z - center.z
		return dx * dx + dz * dz < 0.0001
	var test_blow: SealedFightScript.Blow = SealedFightScript.Blow.new()
	test_blow.name = "toll_out"
	var want_pack: int = ChurchShield.SHIELD_FULL + ChurchShield.SHIELD_COST
	for k in want_pack:
		var a: float = TAU * float(k) / float(want_pack)
		var rid: int = sim.add_rat(false, center)
		if rid >= 0:
			sim.set_rat_position(rid, center + Vector3(cos(a), 0.0, sin(a)) * 1.2)
	for id: int in sim.rat_ids():
		var rp: Vector3 = sim.rat_position(id)
		var dx: float = rp.x - center.x
		var dz: float = rp.z - center.z
		if dx * dx + dz * dz < 0.01:
			sim.set_rat_position(id, center + Vector3(1.2, 0.0, 0.0))
	colony._emit_counts_changed()
	test_blow.before = boss.colony_size()
	var packed_rats_before: int = sim.rat_count()
	var blows_before: int = int(boss.rec["shield_blows"])
	var spent_before: int = int(boss.rec["shield_rats"])
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	lead.leap_left = 0.0
	boss._lead_rest = 0.0
	boss._burn(test_blow, only_lead)
	lead.god_mode = true
	check(is_equal_approx(lead.health, 100.0) and packed_rats_before - sim.rat_count() == ChurchShield.SHIELD_COST
		and int(boss.rec["shield_blows"]) == blows_before + 1 and int(boss.rec["shield_rats"]) == spent_before + ChurchShield.SHIELD_COST,
		"Bell end: packed Colony shields Lead Rat (hp=%.2f, rats=%d->%d)" % [lead.health, packed_rats_before, sim.rat_count()])
	var clear_r2: float = (ChurchShield.SHIELD_R + 0.5) * (ChurchShield.SHIELD_R + 0.5)
	for id: int in sim.rat_ids():
		var rp: Vector3 = sim.rat_position(id)
		var dx: float = rp.x - center.x
		var dz: float = rp.z - center.z
		if dx * dx + dz * dz <= clear_r2:
			sim.kill_rat(id)
	colony.settle()
	var bare_hp_before: float = lead.health
	var bare_rats_before: int = sim.rat_count()
	var wounds_before: float = float(boss.rec["wounds_through"])
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	lead.leap_left = 0.0
	boss._lead_rest = 0.0
	boss._burn(test_blow, only_lead)
	lead.god_mode = true
	check(lead.health < bare_hp_before and sim.rat_count() == bare_rats_before and float(boss.rec["wounds_through"]) > wounds_before,
		"Bell end: bare Lead Rat takes wound (hp=%.2f->%.2f, rats=%d->%d)" % [bare_hp_before, lead.health, bare_rats_before, sim.rat_count()])
	lead.max_health = saved_max_hp
	lead.health = saved_hp
	lead._invulnerable_left = saved_invuln
	lead.leap_left = saved_leap
	if lead.glutton != null:
		lead.glutton._fat_left = saved_fat
	boss._lead_rest = 0.0
	# Ward I: tolls run out to the seal and stop there (never past the seal).
	var stand_off: Vector2 = colony.nav.resolve_xy(Vector2(boss.ring_at.x + boss.ring_r - 3.0, boss.ring_at.z))
	lead.global_position = Vector3(stand_off.x, lead.global_position.y, stand_off.y)
	var toll_blow: SealedFightScript.Blow = null
	var peak_r := 0.0
	var hit_inside := false
	var outside_safe := true
	start = Run.now_ms()
	while is_instance_valid(boss) and Run.now_ms() - start < 20000:
		if scene.picker.visible and not scene.picker.closing:
			scene.picker.select("")
		if get_tree().paused:
			await get_tree().physics_frame
			continue
		if toll_blow == null:
			for b: SealedFightScript.Blow in boss.blows:
				if b.kind == "ring_out":
					toll_blow = b
					break
		if toll_blow != null:
			if toll_blow.live():
				peak_r = maxf(peak_r, toll_blow.r)
				if not hit_inside and toll_blow.r > 3.0 and toll_blow.r < boss.ring_r - 2.0:
					for k in 8:
						var a: float = TAU * float(k) / 8.0
						if boss._hits(toll_blow, toll_blow.at + Vector3(cos(a), 0.0, sin(a)) * toll_blow.r, 0.0):
							hit_inside = true
							break
				for k in 8:
					var a: float = TAU * float(k) / 8.0
					if boss._hits(toll_blow, boss.ring_at + Vector3(cos(a), 0.0, sin(a)) * (boss.ring_r + 2.0), 0.0):
						outside_safe = false
			if toll_blow.done:
				break
		await get_tree().physics_frame
	check(is_instance_valid(boss) and toll_blow != null and toll_blow.done and hit_inside and outside_safe
		and toll_blow.r_to <= boss.ring_r + 0.05 and peak_r >= boss.ring_r - 0.5 and peak_r <= boss.ring_r + 0.05,
		"Bell end: tolls run out to the seal and stop there (peak=%.2f, ring_r=%.2f, done=%s)" % [peak_r, boss.ring_r if is_instance_valid(boss) else 0.0, str(toll_blow.done) if toll_blow != null else "none"])
	# Ward I: biting the team ends Ward I and it stands exhausted.
	var crew_kills := 0
	while is_instance_valid(boss) and boss.ward == 1 and boss.state != boss.WARD1_EXHAUSTED and crew_kills < 20:
		var pullers: Array = boss.living("pull")
		if not pullers.is_empty():
			pullers[0].infection.apply_direct(100.0)
		elif boss.ringer != null and is_instance_valid(boss.ringer) and boss.ringer.dead < 0.0:
			boss.ringer.infection.apply_direct(100.0)
		await get_tree().physics_frame
		crew_kills += 1
	await get_tree().physics_frame
	check(is_instance_valid(boss) and boss.team_bitten == boss.WARD1_CREW and boss.state == boss.WARD1_EXHAUSTED
		and boss.raid_open() and boss.heart.is_in_group("townsfolk"),
		"Bell end: biting the team ends Ward I and it stands exhausted (bitten=%d, state=%d)" % [boss.team_bitten if is_instance_valid(boss) else -1, boss.state if is_instance_valid(boss) else -1])
	# Finish Ward I's exhausted bar into the lull, and verify penitents flee across the ring.
	var infection: InfectionComponent = boss.heart.infection
	var penitents := false
	start = Run.now_ms()
	while is_instance_valid(boss) and boss.ward == 1 and not boss.over and Run.now_ms() - start < 30000:
		await get_tree().physics_frame
		if scene.picker.visible and not scene.picker.closing:
			scene.picker.select("")
		if get_tree().paused:
			continue
		if boss.state == boss.LULL:
			var running := 0
			for p in boss.crowd.people:
				if boss.lull_bands.has(p.band):
					running += 1
			penitents = penitents or (boss.lull_heads > 0 and running > 0)
		elif boss.state == boss.WARD1_EXHAUSTED and not boss.raid.active:
			infection.apply_direct(5.0)
	check(penitents, "Bell end: the lull brings its penitents across the ring")
	# Ward II: the bell cracks and rings run both ways (outward and inward from the seal).
	var w2_stand: Vector2 = colony.nav.resolve_xy(Vector2(boss.ring_at.x + boss.ring_r - 3.0, boss.ring_at.z))
	lead.global_position = Vector3(w2_stand.x, lead.global_position.y, w2_stand.y)
	start = Run.now_ms()
	while is_instance_valid(boss) and boss.ward == 2 and not boss.over and not (boss.ward2_saw_out and boss.ward2_saw_in) and Run.now_ms() - start < 30000:
		if scene.picker.visible and not scene.picker.closing:
			scene.picker.select("")
		await get_tree().physics_frame
	check(is_instance_valid(boss) and boss.ward == 2 and boss.cracked and boss.ward2_saw_out and boss.ward2_saw_in,
		"Bell end: in Ward II rings run both ways (out=%s, in=%s)" % [str(boss.ward2_saw_out) if is_instance_valid(boss) else "gone", str(boss.ward2_saw_in) if is_instance_valid(boss) else "gone"])
	# Ward II: biting each seal penitent down ends the fight with the last one.
	var pen_kills := 0
	while is_instance_valid(boss) and not boss.over and pen_kills < 30:
		if boss.active_penitent != null and is_instance_valid(boss.active_penitent) and boss.active_penitent.dead < 0.0:
			boss.active_penitent.infection.apply_direct(100.0)
		await get_tree().physics_frame
		pen_kills += 1
	await get_tree().physics_frame
	check(is_instance_valid(boss) and boss.over and boss.state == boss.DIE and boss.penitents_bitten == boss.WARD2_PENITENTS
		and float(boss.rec["fell"]) >= 0.0 and boss.ring_falls >= 0.0 and not get_tree().has_group("archangel_seal") and scene.director.pace > 0.05,
		"Bell end: biting the last penitent ends the fight (bitten=%d, over=%s)" % [boss.penitents_bitten if is_instance_valid(boss) else -1, str(boss.over) if is_instance_valid(boss) else "gone"])
	if is_instance_valid(boss):
		boss.done = true
	church.page._due.clear()
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	await wait_seconds(0.4)
	lead.god_mode = was_god


## The Inquisitor, sealed (church/inquisitor_sealed.gd), the Plague Pits' end boss:
## his stakes seal the square and stop the clock under a 3-layer bar; the Colony
## shields its Lead Rat from his fire and his light; Ward I's crosses reach the
## seal and stop there; his chain drags the Lead Rat to his pyre, and biting a link
## or outrunning it breaks it, two breaks leaving him exhausted; the condemned flee
## across the ring in the lull; Ward II's fire runs along the trenches, his own when
## the square has none, and he throws two chains at once; Ward III's ring steps in
## and its lattice shows its gaps first and spares them; at the last kneel he burns
## on his own pyre and the Area is won.
func check_inquisitor_end() -> void:
	var church: Node = scene.church
	var lead: Node = scene._rat
	var colony: Node = scene._colony
	var sim: ColonySim = colony.sim
	var was_god: bool = lead.god_mode
	var was_run_name: String = church.run_name
	var was_beaten: String = church.end_boss_beaten
	_inq_was_at = lead.global_position
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.2)
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	church.spawn("inquisitor_end")
	var boss: Node3D = church.active.get("inquisitor_end")
	check(boss != null, "Inquisitor end: he comes")
	if boss == null:
		lead.god_mode = was_god
		return
	_inq_boss = boss
	boss.lull_time = 1.5
	var start := Run.now_ms()
	while is_instance_valid(boss) and not boss.sealed and Run.now_ms() - start < 40000:
		_inquisitor_tend()
		await get_tree().physics_frame
	var layers: int = int(HudMarks.layer_state(0.0, boss.raid.meter.ward_at)["total"]) if is_instance_valid(boss) else 0
	check(is_instance_valid(boss) and boss.sealed and get_tree().has_group("archangel_seal") and get_tree().has_group("inquisitor_end")
		and scene.director.pace < 0.05 and layers == 3 and boss.ring_kit.size() == InquisitorSealedScript.STAKES,
		"Inquisitor end: his stakes seal the square, stop the clock and show 3 bar layers (layers=%d)" % layers)
	if not is_instance_valid(boss) or not boss.sealed:
		lead.god_mode = was_god
		return
	# The seal holds the Lead Rat in.
	var out: Vector3 = boss.ring_at + Vector3(boss.ring_r + 8.0, 0.0, 0.0)
	lead.global_position = Vector3(out.x, lead.global_position.y, out.z)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(boss._ring_dist(lead.global_position) <= boss.ring_r, "Inquisitor end: the seal holds the Lead Rat in")
	# The Colony shields its Lead Rat from his fire when packed in; bare, his light wounds it.
	var saved_hp: float = lead.health
	var saved_max_hp: float = lead.max_health
	var saved_invuln: float = lead._invulnerable_left
	var saved_leap: float = lead.leap_left
	var saved_fat: float = float(lead.glutton._fat_left) if lead.glutton != null else 0.0
	var center := Vector3(boss.ring_at.x, 0.0, boss.ring_at.z)
	lead.global_position = Vector3(center.x, lead.global_position.y, center.z)
	lead.max_health = maxf(saved_max_hp, 100.0)
	lead.health = 100.0
	if lead.glutton != null:
		lead.glutton._fat_left = 9.0
	var only_lead := func(p: Vector3) -> bool:
		var dx: float = p.x - center.x
		var dz: float = p.z - center.z
		return dx * dx + dz * dz < 0.0001
	var fire_blow: SealedFightScript.Blow = SealedFightScript.Blow.new()
	fire_blow.name = "trench"
	fire_blow.kind = "trench"
	var want_pack: int = ChurchShield.SHIELD_FULL + ChurchShield.SHIELD_COST
	for k in want_pack:
		var a: float = TAU * float(k) / float(want_pack)
		var rid: int = sim.add_rat(false, center)
		if rid >= 0:
			sim.set_rat_position(rid, center + Vector3(cos(a), 0.0, sin(a)) * 1.2)
	for id: int in sim.rat_ids():
		var rp: Vector3 = sim.rat_position(id)
		var dx: float = rp.x - center.x
		var dz: float = rp.z - center.z
		if dx * dx + dz * dz < 0.01:
			sim.set_rat_position(id, center + Vector3(1.2, 0.0, 0.0))
	colony._emit_counts_changed()
	var packed_rats_before: int = sim.rat_count()
	var blows_before: int = int(boss.rec["shield_blows"])
	var spent_before: int = int(boss.rec["shield_rats"])
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	lead.leap_left = 0.0
	boss._lead_rest = 0.0
	boss._burn(fire_blow, only_lead)
	lead.god_mode = true
	check(is_equal_approx(lead.health, 100.0) and packed_rats_before - sim.rat_count() == ChurchShield.SHIELD_COST
		and int(boss.rec["shield_blows"]) == blows_before + 1 and int(boss.rec["shield_rats"]) == spent_before + ChurchShield.SHIELD_COST,
		"Inquisitor end: a packed Colony shields its Lead Rat from his fire (hp=%.2f, rats=%d->%d)" % [lead.health, packed_rats_before, sim.rat_count()])
	var clear_r2: float = (ChurchShield.SHIELD_R + 0.5) * (ChurchShield.SHIELD_R + 0.5)
	for id: int in sim.rat_ids():
		var rp: Vector3 = sim.rat_position(id)
		var dx: float = rp.x - center.x
		var dz: float = rp.z - center.z
		if dx * dx + dz * dz <= clear_r2:
			sim.kill_rat(id)
	colony.settle()
	var light_blow: SealedFightScript.Blow = SealedFightScript.Blow.new()
	light_blow.name = "cross"
	light_blow.kind = "cross"
	light_blow.before = boss.colony_size()
	var bare_hp_before: float = lead.health
	var bare_rats_before: int = sim.rat_count()
	var wounds_before: float = float(boss.rec["wounds_through"])
	lead.god_mode = false
	lead._invulnerable_left = 0.0
	lead.leap_left = 0.0
	boss._lead_rest = 0.0
	boss._burn(light_blow, only_lead)
	lead.god_mode = true
	check(lead.health < bare_hp_before and sim.rat_count() == bare_rats_before and float(boss.rec["wounds_through"]) > wounds_before,
		"Inquisitor end: bare, the Lead Rat takes his light's wound (hp=%.2f->%.2f)" % [bare_hp_before, lead.health])
	lead.max_health = saved_max_hp
	lead.health = saved_hp
	lead._invulnerable_left = saved_invuln
	lead.leap_left = saved_leap
	if lead.glutton != null:
		lead.glutton._fat_left = saved_fat
	boss._lead_rest = 0.0
	# Ward I: his crosses' arms run out to the seal and stop there.
	_inquisitor_put_lead(boss.ring_at + _inquisitor_away(boss) * (boss.ring_r * 0.5))
	var cross: SealedFightScript.Blow = null
	start = Run.now_ms()
	while is_instance_valid(boss) and cross == null and Run.now_ms() - start < 15000:
		_inquisitor_tend()
		for b: SealedFightScript.Blow in boss.blows:
			if b.kind == "cross":
				cross = b
				break
		await get_tree().physics_frame
	var arms_reach := cross != null and cross.lanes.size() == 4
	var arms_burn := cross != null
	var past_seal := false
	if cross != null:
		for lane: Array in cross.lanes:
			var from: Vector3 = lane[0]
			var u: Vector3 = lane[1]
			var reach: float = lane[2]
			arms_reach = arms_reach and absf(boss._ring_dist(from + u * reach) - boss.ring_r) < 0.35
			arms_burn = arms_burn and boss._hits(cross, from + u * maxf(0.0, reach - 0.6), 0.0)
			past_seal = past_seal or boss._hits(cross, from + u * (reach + 2.0), 0.0)
	check(arms_reach and arms_burn and not past_seal, "Inquisitor end: his crosses' arms reach the seal and stop there")
	# Ward I: his chain catches the Lead Rat and drags it to his pyre. Each chain test
	# begins from a quiet field (he hushes), so moving the Lead Rat breaks no chain.
	await _inquisitor_quiet(boss)
	_inquisitor_put_lead(boss.ring_at + _inquisitor_away(boss) * (boss.ring_r * 0.75))
	var chain: InquisitorSealedScript.Chain = await _inquisitor_hooked(boss, true, 15.0)
	var d0: float = boss._ring_dist(lead.global_position) if is_instance_valid(boss) else 0.0
	# Counted as it catches: a short haul can reach the pyre and end within two grips.
	var links_at_catch: int = chain.links.size() if chain != null else 0
	# Two grips' hauls (hand over hand, with a pause to take a new grip between):
	# the nearest the Lead Rat comes to his pyre while the chain holds.
	var d1: float = d0
	var held_for := 0.0
	while held_for < InquisitorSealedScript.GRIP * 2.0 and chain != null and not chain.over and chain.broke == "" and is_instance_valid(boss):
		await _inquisitor_wait(0.05)
		held_for += 0.05
		d1 = minf(d1, boss._ring_dist(lead.global_position))
	check(chain != null and links_at_catch == InquisitorSealedScript.LINKS and d1 < d0 - 0.8,
		"Inquisitor end: his chain catches the Lead Rat and drags it to his pyre (%.1f->%.1f m, broke=%s, state=%d)" % [
			d0, d1, chain.broke if chain != null else "-", int(boss.state) if is_instance_valid(boss) else -1])
	# Ward I: biting through a link breaks the chain, and he kneels.
	if chain == null or chain.over or chain.broke != "":
		await _inquisitor_quiet(boss)
		_inquisitor_put_lead(boss.ring_at + _inquisitor_away(boss) * (boss.ring_r * 0.75))
		chain = await _inquisitor_hooked(boss, true, 15.0)
	var broken_before: int = boss.chains_broken
	var bitten_before: int = int(boss.rec["chains_bitten"])
	var bar_before: float = boss.heart.infection.value
	if chain != null and not chain.over and not chain.links.is_empty():
		chain.links[0].infection.apply_direct(100.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(is_instance_valid(boss) and boss.chains_broken == broken_before + 1 and int(boss.rec["chains_bitten"]) == bitten_before + 1
		and boss.state == boss.KNEEL and boss.heart.infection.value > bar_before and chain != null and chain.over,
		"Inquisitor end: biting through a link breaks his chain and he kneels (broken=%d, state=%d)" % [boss.chains_broken, boss.state])
	# Ward I: outrunning the chain breaks it too, and the last break of Ward I leaves him exhausted.
	if is_instance_valid(boss) and boss.ward == 1 and boss.progress < InquisitorSealedScript.WARD1_CHAINS - 1:
		await _inquisitor_bite_until(boss, func() -> bool: return not is_instance_valid(boss) or boss.progress >= InquisitorSealedScript.WARD1_CHAINS - 1, 30.0)
	await _inquisitor_quiet(boss)
	_inquisitor_put_lead(boss.ring_at + _inquisitor_away(boss) * (boss.ring_r * 0.6))
	var outrun_before: int = int(boss.rec["chains_outrun"])
	chain = await _inquisitor_hooked(boss, true, 15.0)
	if chain != null:
		while is_instance_valid(boss) and not chain.over and chain.hooked < InquisitorSealedScript.HELD_AT_LEAST + 0.15:
			await get_tree().physics_frame
		# Run for the free spot inside the seal farthest from his hand.
		var hand: Vector3 = boss._hand()
		var far_spot: Vector3 = lead.global_position
		for k in 24:
			var a: float = TAU * float(k) / 24.0
			var p: Vector3 = boss.ring_at + Vector3(cos(a), 0.0, sin(a)) * (boss.ring_r - 2.0)
			if not colony.nav.is_blocked_xy(p.x, p.z) and Vector2(p.x - hand.x, p.z - hand.z).length() > Vector2(far_spot.x - hand.x, far_spot.z - hand.z).length():
				far_spot = p
		_inquisitor_put_lead(far_spot)
		for k in 4:
			await get_tree().physics_frame
	check(is_instance_valid(boss) and int(boss.rec["chains_outrun"]) == outrun_before + 1 and boss.progress == InquisitorSealedScript.WARD1_CHAINS
		and boss.state == boss.EXHAUSTED and boss.raid_open() and boss.heart.is_in_group("townsfolk"),
		"Inquisitor end: outrunning his chain breaks it, and Ward I's task leaves him exhausted (outrun=%d, progress=%d, state=%d, chain=%s)" % [
			int(boss.rec["chains_outrun"]), boss.progress, boss.state,
			"none" if chain == null else "hooked=%.2f over=%s broke=%s length=%.1f" % [chain.hooked, str(chain.over), chain.broke, chain.length]])
	# The exhausted bar fills into the lull, where the condemned flee across the ring.
	var condemned: bool = await _inquisitor_fill(boss, 1)
	check(condemned and is_instance_valid(boss) and boss.ward == 2 and boss.state == boss.FIGHT,
		"Inquisitor end: Ward I empties, and in its lull the condemned flee across the ring")
	if not is_instance_valid(boss) or boss.ward != 2:
		await _inquisitor_done(boss, was_god, was_run_name, was_beaten)
		return
	# Ward II: the fire runs along the trenches; his own when the square has none.
	check(boss.trenches.size() >= 2 and boss.fallback_used != boss.trenches_given and (scene.has_method("pits_trenches") or boss.fallback_used),
		"Inquisitor end: Ward II lays its trenches (%d, %s)" % [boss.trenches.size(), "the Pits'" if boss.trenches_given else "his own"])
	boss.lay_trenches([{"a": boss.ring_at + Vector3(boss.ring_r + 40.0, 0.0, 0.0), "b": boss.ring_at + Vector3(boss.ring_r + 60.0, 0.0, 5.0), "width": 1.4}])
	var own_inside: bool = boss.trenches.size() >= 2
	for t: Array in boss.trenches:
		var a: Vector3 = t[0]
		var e: Vector3 = t[1]
		own_inside = own_inside and boss._ring_dist(a) <= boss.ring_r and boss._ring_dist(e) <= boss.ring_r and a.distance_to(e) >= InquisitorSealedScript.TRENCH_LEAST
	check(boss.fallback_used and not boss.trenches_given and own_inside and boss._trench_marks.size() == boss.trenches.size(),
		"Inquisitor end: with no trenches across the seal he lays his own, marked in the enemy ink (%d)" % boss.trenches.size())
	var row_z: float = boss.ring_at.z - 4.0
	var col_x: float = boss.ring_at.x + 5.0
	boss.lay_trenches([
		{"a": Vector3(boss.ring_at.x - 40.0, 0.0, row_z), "b": Vector3(boss.ring_at.x + 40.0, 0.0, row_z), "width": 1.4},
		{"a": Vector3(col_x, 0.0, boss.ring_at.z - 40.0), "b": Vector3(col_x, 0.0, boss.ring_at.z + 40.0), "width": 1.4},
		{"a": boss.ring_at + Vector3(boss.ring_r + 30.0, 0.0, 0.0), "b": boss.ring_at + Vector3(boss.ring_r + 50.0, 0.0, 0.0), "width": 1.4},
	])
	var on_lines: bool = boss.trenches.size() == 2 and boss.trenches_given and not boss.fallback_used
	for t: Array in boss.trenches:
		var a: Vector3 = t[0]
		var e: Vector3 = t[1]
		var on_row := absf(a.z - row_z) < 0.05 and absf(e.z - row_z) < 0.05
		var on_col := absf(a.x - col_x) < 0.05 and absf(e.x - col_x) < 0.05
		on_lines = on_lines and (on_row or on_col) and boss._ring_dist(a) <= boss.ring_r and boss._ring_dist(e) <= boss.ring_r
	check(on_lines, "Inquisitor end: he takes the square's own trenches where they cross the seal (%d)" % boss.trenches.size())
	var run: SealedFightScript.Blow = boss._cast_trench(boss.trenches[0], 0.4)
	var run_lane: Array = run.lanes[0]
	var run_from: Vector3 = run_lane[0]
	var run_u: Vector3 = run_lane[1]
	var run_span: float = run_lane[2]
	var near_p: Vector3 = run_from + run_u * 1.0
	var far_p: Vector3 = run_from + run_u * (run_span - 1.0)
	var near_first := false
	var far_early := false
	var far_late := false
	# A rat held in the fire's path takes whole wounds by dwell.
	var dweller: int = sim.add_rat(false, near_p)
	colony._emit_counts_changed()
	var fire_wounds_before: int = int(boss.rec["fire_wounds"])
	start = Run.now_ms()
	while is_instance_valid(boss) and not run.done and Run.now_ms() - start < 12000:
		_inquisitor_tend()
		if not get_tree().paused:
			if dweller >= 0 and sim.has_rat(dweller):
				sim.set_rat_position(dweller, near_p)
			if run.live():
				var into: float = run.t - run.warn
				var hits_near: bool = boss._hits(run, near_p, 0.0)
				var hits_far: bool = boss._hits(run, far_p, 0.0)
				var front_at_far: float = (run_span - 1.0) / maxf(run.speed, 0.1)
				near_first = near_first or (hits_near and not hits_far and into < front_at_far)
				far_early = far_early or (hits_far and into < front_at_far - 0.1)
				far_late = far_late or hits_far
		await get_tree().physics_frame
	var fire_wounds: int = int(boss.rec["fire_wounds"]) - fire_wounds_before
	check(near_first and far_late and not far_early and fire_wounds >= 1,
		"Inquisitor end: the fire runs along the trench and wounds by dwell (near=%s, far=%s, early=%s, wounds=%d)" % [str(near_first), str(far_late), str(far_early), fire_wounds])
	if is_instance_valid(boss):
		boss.lay_trenches()
	# Ward II: two chains at once, one at the Lead Rat, one into a knot of the Colony.
	await _inquisitor_quiet(boss)
	var side: Vector3 = _inquisitor_away(boss)
	var across := Vector3(-side.z, 0.0, side.x)
	var knot_at: Vector3 = boss.ring_at + (side * 0.2 + across).normalized() * (boss.ring_r * 0.55)
	var kp: Vector2 = colony.nav.resolve_xy(Vector2(knot_at.x, knot_at.z))
	knot_at = Vector3(kp.x, 0.0, kp.y)
	_inquisitor_put_lead(boss.ring_at + side * (boss.ring_r * 0.5))
	var stock: Array[int] = []
	for k in 24:
		var rid: int = sim.add_rat(false, knot_at)
		if rid >= 0:
			stock.append(rid)
	colony._emit_counts_changed()
	boss.saw_two = false
	boss._thrown_open = false
	boss._chain_t = 0.0
	var knot: InquisitorSealedScript.Chain = null
	var knot_from := INF
	start = Run.now_ms()
	while is_instance_valid(boss) and not boss.over and Run.now_ms() - start < 12000:
		_inquisitor_tend()
		if not get_tree().paused:
			for c: InquisitorSealedScript.Chain in boss.chains:
				if not c.on_lead and not c.over:
					knot = c
			if knot == null or knot.hooked < 0.0:
				var aim: Vector3 = knot.aim if knot != null else knot_at
				for k in stock.size():
					if sim.has_rat(stock[k]):
						var a: float = TAU * float(k) / float(stock.size())
						sim.set_rat_position(stock[k], aim + Vector3(cos(a), 0.0, sin(a)) * 0.9)
			elif knot_from == INF:
				knot_from = boss._ring_dist(knot.end)
			if knot != null and knot.hooked >= 0.9:
				break
		await get_tree().physics_frame
	var knot_to: float = boss._ring_dist(knot.end) if knot != null and is_instance_valid(boss) else INF
	check(is_instance_valid(boss) and boss.saw_two and knot != null and not knot.over and not knot.lured.is_empty() and knot_to < knot_from - 0.5,
		"Inquisitor end: in Ward II he throws two chains at once and drags a knot of the Colony to his pyre (%.1f->%.1f m)" % [knot_from, knot_to])
	# Ward II: its chains broken (WARD2_BREAKS) leave him exhausted.
	var ward2_done: bool = await _inquisitor_bite_until(boss, func() -> bool: return not is_instance_valid(boss) or boss.state == boss.EXHAUSTED or boss.ward != 2, 60.0)
	check(ward2_done and is_instance_valid(boss) and boss.ward == 2 and boss.state == boss.EXHAUSTED and boss.progress == InquisitorSealedScript.WARD2_BREAKS and boss.raid_open(),
		"Inquisitor end: breaking his chains leaves him exhausted in Ward II (progress=%d of %d)" % [boss.progress if is_instance_valid(boss) else -1, InquisitorSealedScript.WARD2_BREAKS])
	condemned = await _inquisitor_fill(boss, 2)
	check(condemned and is_instance_valid(boss) and boss.ward == 3 and boss.state == boss.FIGHT,
		"Inquisitor end: Ward II empties through its lull into Ward III")
	if not is_instance_valid(boss) or boss.ward != 3:
		await _inquisitor_done(boss, was_god, was_run_name, was_beaten)
		return
	# Ward III: the stakes of the seal light and the ring steps inward.
	var r_before: float = boss.ring_r
	boss._step_t = minf(boss._step_t, 0.0)
	var band: SealedFightScript.Blow = null
	var band_burns := false
	var band_spares_middle := true
	start = Run.now_ms()
	while is_instance_valid(boss) and not boss.over and (boss.ring_steps < 1 or boss._ring_to >= 0.0) and Run.now_ms() - start < 15000:
		_inquisitor_tend()
		if not get_tree().paused:
			if band == null:
				for b: SealedFightScript.Blow in boss.blows:
					if b.kind == "ring_band":
						band = b
			elif band.live() and not band.done:
				band_burns = band_burns or boss._hits(band, boss.ring_at + Vector3(band.r_from - 0.5, 0.0, 0.0), 0.0)
				band_spares_middle = band_spares_middle and not boss._hits(band, boss.ring_at + Vector3(0.0, 0.0, band.r_to - 2.0), 0.0)
		await get_tree().physics_frame
	var stride: float = boss.ring_start * (1.0 - InquisitorSealedScript.RING_STEP_TO) / float(InquisitorSealedScript.RING_STEPS)
	check(band != null and band_burns and band_spares_middle and boss.ring_steps >= 1 and absf(boss.ring_r - (r_before - stride)) < 0.05
		and boss._ring_dist(lead.global_position) <= boss.ring_r,
		"Inquisitor end: in Ward III the stakes light and the ring steps inward (%.1f->%.1f m)" % [r_before, boss.ring_r])
	# Ward III: crosses fall in a lattice, its gaps shown first, and the gaps are spared.
	var lat: SealedFightScript.Blow = null
	var gaps_first := false
	var crosses_after := false
	var gaps_spared := true
	var nodes_burn := false
	start = Run.now_ms()
	while is_instance_valid(boss) and not boss.over and Run.now_ms() - start < 15000:
		_inquisitor_tend()
		if not get_tree().paused:
			if lat == null:
				if boss.state == boss.FIGHT and not boss._has_blow("ring_band"):
					boss._lattice_t = minf(boss._lattice_t, 0.0)
				for b: SealedFightScript.Blow in boss.blows:
					if b.kind == "lattice":
						lat = b
						gaps_first = b.patches.is_empty() and not b.gaps.is_empty() and boss._gap_rings.has(b.get_instance_id())
						break
			elif lat.done:
				break
			else:
				crosses_after = crosses_after or (not lat.patches.is_empty() and not lat.live())
				if lat.live():
					for g: Variant in lat.gaps:
						gaps_spared = gaps_spared and not boss._hits(lat, g as Vector3, 0.0)
					for node: Variant in lat.lanes:
						nodes_burn = nodes_burn or boss._hits(lat, node as Vector3, 0.0)
		await get_tree().physics_frame
	var gaps_inside: bool = lat != null and lat.gaps.size() >= 2
	if lat != null:
		for g: Variant in lat.gaps:
			gaps_inside = gaps_inside and boss._ring_dist(g as Vector3) < boss.ring_r
	check(lat != null and gaps_first and crosses_after and gaps_spared and nodes_burn and gaps_inside,
		"Inquisitor end: his lattice shows its gaps first and spares them (gaps=%d)" % (lat.gaps.size() if lat != null else 0))
	# Ward III: the last kneel; he burns on his own pyre, and the Area is won.
	var fell: bool = await _inquisitor_bite_until(boss, func() -> bool: return not is_instance_valid(boss) or boss.over, 60.0)
	check(fell and is_instance_valid(boss) and boss.over and boss.state == boss.DIE and boss.progress == InquisitorSealedScript.WARD3_BREAKS
		and float(boss.rec["fell"]) >= 0.0 and boss.ring_falls >= 0.0 and not get_tree().has_group("archangel_seal") and scene.director.pace > 0.05,
		"Inquisitor end: the last chain broken, he kneels for the last time (broken=%d)" % (boss.chains_broken if is_instance_valid(boss) else -1))
	var on_pyre := false
	start = Run.now_ms()
	while not church.page.won and Run.now_ms() - start < 15000:
		_inquisitor_tend()
		if is_instance_valid(boss) and boss._burnt:
			on_pyre = on_pyre or boss._ring_dist(boss.position) < 0.3
		await get_tree().physics_frame
	check(on_pyre and church.page.won and church.end_boss_beaten == "inquisitor_end",
		"Inquisitor end: he burns on his own pyre and the Area is won (won=%s)" % str(church.page.won))
	await _inquisitor_done(boss, was_god, was_run_name, was_beaten)


func _inquisitor_tend() -> void:
	if scene.picker.visible and not scene.picker.closing:
		scene.picker.select("")
	if scene.church.page.modal and not scene.church.page.won:
		scene.church.page._dismiss()
	if not is_instance_valid(_inq_boss):
		return
	var boss: Node3D = _inq_boss
	if boss.over or not boss.sealed or get_tree().paused:
		return
	# The check bites his links itself, so the Colony is kept off them.
	var held := false
	for c: InquisitorSealedScript.Chain in boss.chains:
		held = held or (c.on_lead and c.hooked >= 0.0 and not c.over)
		for s: Node3D in c.links:
			if is_instance_valid(s):
				if s.is_in_group("townsfolk"):
					s.remove_from_group("townsfolk")
				if s.is_in_group("raid_quarry"):
					s.remove_from_group("raid_quarry")
	# Hauled onto his pyre and let go, the Lead Rat walks off it again.
	if not held and boss._ring_dist(scene._rat.global_position) < InquisitorSealedScript.PYRE_R + 1.0:
		_inquisitor_put_lead(boss.ring_at + _inquisitor_away(boss) * (boss.ring_r * 0.6))


## Waits for him to stand fighting (not kneeling), then hushes his blows and chains,
## so a test can place the Lead Rat without breaking a chain that holds it.
func _inquisitor_quiet(boss: Variant) -> void:
	var start := Run.now_ms()
	while is_instance_valid(boss) and not boss.over and boss.state != boss.FIGHT and Run.now_ms() - start < 10000:
		_inquisitor_tend()
		await get_tree().physics_frame
	if is_instance_valid(boss) and not boss.over:
		boss.hush()
		# And holds his next crosses off a while: a cross's shove on the Lead Rat
		# while the chain flies would carry it on past the hook.
		boss._cross_t = maxf(float(boss._cross_t), 8.0)


## Waits `seconds` of unpaused play, tending the picker and pages.
func _inquisitor_wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		_inquisitor_tend()
		await get_tree().physics_frame
		if not get_tree().paused:
			left -= get_physics_process_delta_time()


func _inquisitor_away(boss: Variant) -> Vector3:
	if not is_instance_valid(boss):
		return Vector3.RIGHT
	var off: Vector3 = boss.ring_at - boss.position
	off.y = 0.0
	return off.normalized() if off.length() > 0.5 else Vector3.RIGHT


func _inquisitor_put_lead(at: Vector3) -> void:
	var free: Vector2 = scene._colony.nav.resolve_xy(Vector2(at.x, at.z))
	scene._rat.global_position = Vector3(free.x, scene._rat.global_position.y, free.y)
	scene._rat.velocity = Vector3.ZERO


## Hurries the Inquisitor's next throw and waits for a chain (at the Lead Rat or
## into the Colony) to catch; returns it, or null.
func _inquisitor_hooked(boss: Variant, on_lead: bool, seconds: float) -> InquisitorSealedScript.Chain:
	var start := Run.now_ms()
	while is_instance_valid(boss) and not boss.over and Run.now_ms() - start < seconds * 1000.0:
		_inquisitor_tend()
		if not get_tree().paused:
			if boss.state == boss.FIGHT and boss.chains.is_empty() and not boss._thrown_open:
				boss._chain_t = minf(boss._chain_t, 0.0)
			for c: InquisitorSealedScript.Chain in boss.chains:
				if c.on_lead == on_lead and c.hooked >= 0.0 and not c.over and c.broke == "" and c.burning < 0.0:
					return c
		await get_tree().physics_frame
	return null


## Bites through the first link of each chain the Inquisitor has hooked, hurrying
## his throws, until `done_when` holds; returns whether it did.
func _inquisitor_bite_until(boss: Variant, done_when: Callable, seconds: float) -> bool:
	var start := Run.now_ms()
	while is_instance_valid(boss) and not done_when.call() and Run.now_ms() - start < seconds * 1000.0:
		_inquisitor_tend()
		if not get_tree().paused:
			_inquisitor_bite_one(boss)
		await get_tree().physics_frame
	return done_when.call()


## Hurries his next throw, and bites through a link of one chain he has hooked.
func _inquisitor_bite_one(boss: Variant) -> void:
	if boss.state == boss.FIGHT and boss.chains.is_empty() and not boss._thrown_open:
		boss._chain_t = minf(boss._chain_t, 0.0)
	for c: InquisitorSealedScript.Chain in boss.chains:
		if c.hooked >= 0.1 and c.broke == "" and not c.over and c.burning < 0.0:
			for s: Node3D in c.links:
				if is_instance_valid(s) and not s.infection.is_dead():
					s.infection.apply_direct(100.0)
					break
			return


## Bites the exhausted Inquisitor's bar up to its Ward and waits out the lull;
## returns whether the condemned ran across the ring in it.
func _inquisitor_fill(boss: Variant, from_ward: int) -> bool:
	if not is_instance_valid(boss):
		return false
	var infection: InfectionComponent = boss.heart.infection
	var condemned := false
	var start := Run.now_ms()
	while is_instance_valid(boss) and boss.ward == from_ward and not boss.over and Run.now_ms() - start < 30000:
		await get_tree().physics_frame
		_inquisitor_tend()
		if get_tree().paused:
			continue
		if boss.state == boss.LULL:
			var running := 0
			for p in boss.crowd.people:
				if boss.lull_bands.has(p.band):
					running += 1
			condemned = condemned or (boss.lull_heads > 0 and running > 0)
		elif boss.state == boss.EXHAUSTED and not boss.raid.active:
			infection.apply_direct(5.0)
		elif boss.state == boss.FIGHT or boss.state == boss.KNEEL:
			# Not exhausted yet (an earlier step fell short): break his chains first.
			_inquisitor_bite_one(boss)
	return condemned


func _inquisitor_done(boss: Variant, was_god: bool, was_run_name: String, was_beaten: String) -> void:
	var church: Node = scene.church
	_inq_boss = null
	if is_instance_valid(boss) and not boss.over:
		# A failed run of the check: lift his seal so the checks after it run in the open.
		boss.hush()
		boss._drop_ring()
		church.active.erase("inquisitor_end")
		boss.queue_free()
	elif is_instance_valid(boss):
		boss.done = true
	if church.page.won:
		church.page.won = false
		church.page.choices.hide()
	church.page._due.clear()
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	church.end_boss_beaten = was_beaten
	church.run_name = was_run_name
	# The checks after this one find the Lead Rat where it stood before the fight.
	_inquisitor_put_lead(_inq_was_at)
	await wait_seconds(0.4)
	scene._rat.god_mode = was_god


## The Cherub, sealed (church/cherub_sealed.gd), the Countryside's end boss: its
## ring of flame seals the square under a 3-layer bar, and its faces cannot be
## bitten until one is set down after its pattern; Ward I's furrows lie along a
## field where one lies in the seal and straight across it where none does, and
## burn behind the plough out to the ring, sparing their gaps; putting out the Ox
## ends Ward I, and in its lull the pilgrims flee across the ring; in Ward II the
## Lion turns to its roar, whose cone drives the swarm back, the Ward goes on until
## the Eagle is out too, and the Eagle stoops where its shadow showed; in Ward III
## the sword turns every way and spares its band, and the Man's mark follows the
## Lead Rat and strikes late; a face put out never turns again; at the last face
## the Cherub falls and the Area is won.
func check_cherub_end() -> void:
	var church: Node = scene.church
	var lead: Node = scene._rat
	var colony: Node = scene._colony
	var sim: ColonySim = colony.sim
	var was_god: bool = lead.god_mode
	var was_run_name: String = church.run_name
	var was_beaten: String = church.end_boss_beaten
	_cher_was_at = lead.global_position
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.2)
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	church.spawn("cherub_end")
	var boss: Node3D = church.active.get("cherub_end")
	check(boss != null, "Cherub end: it comes")
	if boss == null:
		lead.god_mode = was_god
		return
	boss.lull_time = 1.5
	var start := Run.now_ms()
	while is_instance_valid(boss) and not boss.sealed and Run.now_ms() - start < 40000:
		_cherub_tend()
		await get_tree().physics_frame
	# The ring forms: tongues of its fire stood on the seal's line.
	var layers: int = int(HudMarks.layer_state(0.0, boss.raid.meter.ward_at)["total"]) if is_instance_valid(boss) else 0
	var on_line := 0
	var flames := 0
	if is_instance_valid(boss):
		flames = boss.ring_kit.size()
		for k: Array in boss.ring_kit:
			if absf(boss._ring_dist(k[0] as Vector3) - (boss.ring_r + CherubSealedScript.RING_OUT)) < 0.05:
				on_line += 1
	check(is_instance_valid(boss) and boss.sealed and get_tree().has_group("archangel_seal") and get_tree().has_group("cherub_end")
		and scene.director.pace < 0.05 and layers == 3 and flames >= CherubSealedScript.RING_FLAMES / 2 and on_line == flames,
		"Cherub end: its ring of flame forms round the square, stops the clock and shows 3 bar layers (flames=%d of %d on the line, layers=%d)" % [
			on_line, CherubSealedScript.RING_FLAMES, layers])
	if not is_instance_valid(boss) or not boss.sealed:
		await _cherub_done(boss, was_god, was_run_name, was_beaten)
		return
	var shut := true
	for kind: String in boss.faces:
		var s: Node3D = boss.faces[kind]
		shut = shut and not s.is_in_group("townsfolk") and not s.is_in_group("raid_quarry")
	check(shut and boss.faces.size() == 4, "Cherub end: none of its four faces can be bitten until one is set down")
	# Ward I: the furrows lie along a field in the seal, the ploughland first...
	var away: Vector3 = _cherub_away(boss)
	var fc: Vector3 = boss.ring_at + away * (boss.ring_r * 0.2)
	var field := Rect2(Vector2(fc.x - 10.0, fc.z - 7.0), Vector2(20.0, 14.0))
	var far_field := Rect2(Vector2(boss.ring_at.x + boss.ring_r + 20.0, boss.ring_at.z), Vector2(30.0, 20.0))
	var lines: Array = boss.lay_furrows([{"rect": far_field, "kind": "ploughed"}, {"rect": field, "kind": "stubble"}])
	var along: bool = boss.field_given and lines.size() == CherubSealedScript.FURROWS
	for line: Array in lines:
		var a: Vector3 = line[0]
		var e: Vector3 = line[1]
		along = along and absf(a.z - e.z) < 0.01 and a.z > field.position.y and a.z < field.end.y
		along = along and absf(boss._ring_dist(a) - (boss.ring_r - 0.3)) < 0.05 and absf(boss._ring_dist(e) - (boss.ring_r - 0.3)) < 0.05
	check(along, "Cherub end: where a field lies in the seal the Ox's furrows run along it, out to the ring (%d furrows)" % lines.size())
	# ...and straight across the seal where none does.
	var round_fields: Array = scene.fields() if scene.has_method("fields") else []
	if round_fields.is_empty():
		lines = boss.lay_furrows([])
		var across: bool = not boss.field_given and lines.size() == CherubSealedScript.FURROWS
		for line: Array in lines:
			var a: Vector3 = line[0]
			var e: Vector3 = line[1]
			across = across and a.distance_to(e) > boss.ring_r
			across = across and absf(boss._ring_dist(a) - (boss.ring_r - 0.3)) < 0.05 and absf(boss._ring_dist(e) - (boss.ring_r - 0.3)) < 0.05
		check(across, "Cherub end: where no field lies in the seal its furrows run straight across it (%d furrows)" % lines.size())
	# The plough: its furrow burns behind it, out to the ring, and spares its gaps.
	var furrow: SealedFightScript.Blow = null
	start = Run.now_ms()
	while is_instance_valid(boss) and furrow == null and Run.now_ms() - start < 15000:
		_cherub_tend()
		if not get_tree().paused:
			_cherub_hurry(boss)
			if boss._mid_furrow != null and not boss._mid_furrow.done:
				furrow = boss._mid_furrow
		await get_tree().physics_frame
	var gap_n := 0
	var gap_spared := true
	var lit := false
	var reaches := false
	if furrow != null:
		var lane: Array = furrow.lanes[0]
		var from: Vector3 = lane[0]
		var u: Vector3 = lane[1]
		var span: float = lane[2]
		gap_n = furrow.gaps.size()
		reaches = absf(boss._ring_dist(from) - (boss.ring_r - 0.3)) < 0.1 and absf(boss._ring_dist(from + u * span) - (boss.ring_r - 0.3)) < 0.1
		start = Run.now_ms()
		while is_instance_valid(boss) and not furrow.done and Run.now_ms() - start < 15000:
			_cherub_tend()
			if not get_tree().paused and furrow.live():
				for g: Variant in furrow.gaps:
					var gv: Vector2 = g
					gap_spared = gap_spared and not boss._hits(furrow, from + u * ((gv.x + gv.y) * 0.5), 0.0)
				var behind: float = boss._furrow_head(furrow, furrow.t - furrow.warn) - 0.5
				if behind > furrow.r_from and behind < span and not boss._in_gap(furrow, behind):
					lit = lit or boss._hits(furrow, from + u * behind, 0.0)
			await get_tree().physics_frame
	check(furrow != null and gap_n >= 1 and gap_spared and lit and reaches,
		"Cherub end: the Ox's furrow burns behind the plough, out to the ring, and spares its gaps (gaps=%d, lit=%s, spared=%s, reaches=%s)" % [
			gap_n, str(lit), str(gap_spared), str(reaches)])
	# Ward I's task: the Ox, set down after its plough, has its eyes bitten out.
	var ox: Dictionary = await _cherub_put_out(boss, "ox", 30.0)
	check(bool(ox["open"]) and bool(ox["out"]) and is_instance_valid(boss) and boss.ward == 1 and boss.state == boss.EXHAUSTED and boss.raid_open(),
		"Cherub end: the Ox, set down after its plough, is bitten out, and that ends Ward I: the Cherub is exhausted (open=%s, out=%s, state=%d)" % [
			str(ox["open"]), str(ox["out"]), boss.state if is_instance_valid(boss) else -1])
	if not is_instance_valid(boss) or boss.state != boss.EXHAUSTED:
		await _cherub_done(boss, was_god, was_run_name, was_beaten)
		return
	var ox_yaw: float = boss.face_yaw("ox")
	var ran: bool = await _cherub_fill(boss, 1)
	check(ran and is_instance_valid(boss) and boss.ward == 2 and boss.state == boss.FIGHT,
		"Cherub end: Ward I empties, and in its lull the pilgrims flee across the ring")
	if not is_instance_valid(boss) or boss.ward != 2:
		await _cherub_done(boss, was_god, was_run_name, was_beaten)
		return
	# Ward II: the Lion turns to its roar, and the roar's cone drives the swarm back.
	_inquisitor_put_lead(boss.ring_at + away * (boss.ring_r * 0.45))
	var roar: SealedFightScript.Blow = await _cherub_blow(boss, "roar", 15.0)
	var turned := INF
	var driven := 0
	var driven_off := 0
	var stood := 0
	var cone_n := 0
	if roar != null:
		start = Run.now_ms()
		while is_instance_valid(boss) and not roar.live() and not roar.done and Run.now_ms() - start < 10000:
			_cherub_tend()
			await get_tree().physics_frame
		turned = absf(angle_difference(boss.face_yaw("lion"), boss._yaw_of_angle(roar.angle)))
		var way: Vector3 = Vector3(cos(roar.angle), 0.0, sin(roar.angle))
		var put: Array[int] = []
		var was: Array[Vector3] = []
		for k in 6:
			var p: Vector3 = roar.at + way.rotated(Vector3.UP, (float(k) - 2.5) * 0.08) * 4.5
			var rid: int = sim.add_rat(false, p)
			if rid >= 0:
				sim.set_rat_position(rid, p)
				put.append(rid)
				was.append(p)
		# One beside the cone, which it leaves be.
		var beside: Vector3 = roar.at + way.rotated(Vector3.UP, PI * 0.5) * 4.5
		var aside: int = sim.add_rat(false, beside)
		if aside >= 0:
			sim.set_rat_position(aside, beside)
		colony._emit_counts_changed()
		if roar.live():
			boss._push_roar(roar, 0.2)
		for k in put.size():
			if not sim.has_rat(put[k]):
				continue
			if boss._hits(roar, was[k], 0.0):
				cone_n += 1
				var moved: float = sim.rat_position(put[k]).distance_to(roar.at) - was[k].distance_to(roar.at)
				if moved > 1.0:
					driven += 1
				if boss._ring_dist(sim.rat_position(put[k])) > boss.ring_r - CherubSealedScript.RING_BAND:
					driven_off += 1
		if aside >= 0 and sim.has_rat(aside) and sim.rat_position(aside).distance_to(beside) < 0.01:
			stood = 1
	check(roar != null and turned < 0.5 and cone_n >= 4 and driven == cone_n and driven_off == 0 and stood == 1,
		"Cherub end: the Lion turns to its roar, and the roar's cone drives the swarm back to the seal's edge (turned off by %.2f rad, driven %d of %d)" % [
			turned, driven, cone_n])
	var lion: Dictionary = await _cherub_put_out(boss, "lion", 30.0)
	check(bool(lion["open"]) and bool(lion["out"]) and is_instance_valid(boss) and boss.ward == 2 and boss.state != boss.EXHAUSTED and boss.state != boss.LULL,
		"Cherub end: the Lion set down and put out, Ward II goes on until the Eagle is too (state=%d)" % (boss.state if is_instance_valid(boss) else -1))
	var lion_yaw: float = boss.face_yaw("lion") if is_instance_valid(boss) else 0.0
	# Ward II: the Eagle rises; its shadow follows the Lead Rat, locks, and it stoops there.
	var stoop: SealedFightScript.Blow = await _cherub_blow(boss, "stoop", 15.0)
	var followed := false
	var closed := 0.0
	var lock_at := Vector3.INF
	var landed := INF
	# The shadow must still be hunting, with a second of its hunt left, when the Lead
	# Rat is moved: one found near its lock has nothing left to follow; wait for the next.
	start = Run.now_ms()
	while is_instance_valid(boss) and not boss.over and Run.now_ms() - start < 30000:
		var lock_t: float = (CherubSealedScript.LOCK_TIME + CherubSealedScript.STOOP_TIME) / float(boss.haste())
		if stoop != null and not stoop.done and not stoop.reversed and stoop.until() > lock_t + 1.0:
			break
		_cherub_tend()
		if not get_tree().paused:
			_cherub_hurry(boss)
			stoop = null
			for b: SealedFightScript.Blow in boss.blows:
				if b.kind == "stoop" and not b.done and not b.reversed and b.until() > lock_t + 1.0:
					stoop = b
		await get_tree().physics_frame
	if stoop != null and is_instance_valid(boss) and not stoop.done and not stoop.reversed:
		# Off to one side of it; where that ground is walled and he is set down near the
		# shadow, the other side.
		var side: Vector3 = Vector3(-away.z, 0.0, away.x)
		for s: float in [1.0, -1.0]:
			side = Vector3(-away.z, 0.0, away.x) * s
			_inquisitor_put_lead(stoop.at + side * 7.0)
			if stoop.at.distance_to(boss._flat(lead.global_position)) > 4.5:
				break
		# How far the shadow closes on him over the whole of its hunt, frame by frame.
		var was: float = stoop.at.distance_to(boss._flat(lead.global_position))
		start = Run.now_ms()
		while is_instance_valid(boss) and not stoop.reversed and not stoop.done and Run.now_ms() - start < 10000:
			_cherub_tend()
			await get_tree().physics_frame
			var now_d: float = stoop.at.distance_to(boss._flat(lead.global_position))
			closed += maxf(0.0, was - now_d)
			was = now_d
		followed = closed > 1.0
		lock_at = stoop.at
		_inquisitor_put_lead(lock_at - side * 7.0)
		start = Run.now_ms()
		while is_instance_valid(boss) and not stoop.live() and not stoop.done and Run.now_ms() - start < 10000:
			_cherub_tend()
			await get_tree().physics_frame
		if is_instance_valid(boss):
			landed = boss._flat(boss.position).distance_to(lock_at)
	check(stoop != null and followed and stoop.at.distance_to(lock_at) < 0.01 and landed < 0.3 and float(boss.rec["stoop_miss"]) < 0.3,
		"Cherub end: the Eagle's shadow follows the Lead Rat, locks, and it stoops where its shadow showed (followed=%s, closed %.1f m, landed %.2f m off)" % [
			str(followed), closed, landed])
	var eagle: Dictionary = await _cherub_put_out(boss, "eagle", 30.0)
	check(bool(eagle["open"]) and bool(eagle["out"]) and is_instance_valid(boss) and boss.ward == 2 and boss.state == boss.EXHAUSTED and boss.raid_open(),
		"Cherub end: the Eagle put out too ends Ward II: the Cherub is exhausted (state=%d)" % (boss.state if is_instance_valid(boss) else -1))
	if not is_instance_valid(boss) or boss.state != boss.EXHAUSTED:
		await _cherub_done(boss, was_god, was_run_name, was_beaten)
		return
	var eagle_yaw: float = boss.face_yaw("eagle")
	ran = await _cherub_fill(boss, 2)
	check(ran and is_instance_valid(boss) and boss.ward == 3 and boss.state == boss.FIGHT,
		"Cherub end: Ward II empties through its lull into Ward III")
	if not is_instance_valid(boss) or boss.ward != 3:
		await _cherub_done(boss, was_god, was_run_name, was_beaten)
		return
	# Ward III: the sword turns every way out to the ring and spares the band it leaves.
	var sweep: SealedFightScript.Blow = await _cherub_blow(boss, "sweep", 15.0)
	var gap_hit := false
	var cut: Array[bool] = []
	cut.resize(16)
	cut.fill(false)
	var edge_cut := 0
	if sweep != null:
		start = Run.now_ms()
		while is_instance_valid(boss) and not sweep.done and Run.now_ms() - start < 10000:
			_cherub_tend()
			if not get_tree().paused and sweep.live():
				for k in 16:
					var dir := Vector3(cos(TAU * float(k) / 16.0), 0.0, sin(TAU * float(k) / 16.0))
					gap_hit = gap_hit or boss._hits(sweep, sweep.at + dir * ((sweep.r_from + sweep.r_to) * 0.5), 0.0)
					if boss._hits(sweep, sweep.at + dir * (sweep.r_from - 0.8), 0.0):
						cut[k] = true
					var edge: Vector3 = boss.ring_at + dir * (boss.ring_r - 1.0)
					var er: float = boss._flat(edge - sweep.at).length()
					if (er < sweep.r_from or er > sweep.r_to) and boss._hits(sweep, edge, 0.0):
						edge_cut += 1
			await get_tree().physics_frame
	check(sweep != null and not gap_hit and not cut.has(false) and edge_cut > 0,
		"Cherub end: the sword turns every way, out to the ring, and spares the band it leaves (band %.1f-%.1f m, all ways cut=%s, edge=%d)" % [
			sweep.r_from if sweep != null else 0.0, sweep.r_to if sweep != null else 0.0, str(not cut.has(false)), edge_cut])
	# Ward III: the Man's mark follows the Lead Rat, locks, and strikes late where it was.
	var mark: SealedFightScript.Blow = await _cherub_blow(boss, "mark", 20.0)
	var chased := false
	var mark_lock := Vector3.INF
	var late := 0.0
	var man_turned := INF
	var left_behind := 0.0
	if mark != null:
		var side: Vector3 = Vector3(-away.z, 0.0, away.x)
		_inquisitor_put_lead(mark.at + side * 6.0)
		var d0: float = mark.at.distance_to(boss._flat(lead.global_position))
		await _cherub_wait(0.4)
		chased = mark.at.distance_to(boss._flat(lead.global_position)) < d0 - 1.0
		start = Run.now_ms()
		while is_instance_valid(boss) and not mark.reversed and not mark.done and Run.now_ms() - start < 10000:
			_cherub_tend()
			await get_tree().physics_frame
		mark_lock = mark.at
		man_turned = absf(angle_difference(boss.face_yaw("man"), boss._yaw_of_angle(boss._lead_angle_to(mark_lock))))
		_inquisitor_put_lead(mark_lock - side * 6.0)
		while is_instance_valid(boss) and not mark.live() and not mark.done and Run.now_ms() - start < 10000:
			_cherub_tend()
			await get_tree().physics_frame
			if not get_tree().paused:
				late += get_physics_process_delta_time()
		left_behind = boss._flat(lead.global_position).distance_to(mark_lock)
	check(mark != null and chased and mark.at.distance_to(mark_lock) < 0.01 and late >= CherubSealedScript.MARK_LOCK / boss.haste() * 0.8
		and left_behind > CherubSealedScript.MARK_R and man_turned < 0.5,
		"Cherub end: the Man looks to his mark, which follows the Lead Rat, locks, and strikes late where it was (chased=%s, %.2f s late, %.1f m behind)" % [
			str(chased), late, left_behind])
	# The last face put out, the Cherub falls, and the Area is won.
	var man: Dictionary = await _cherub_put_out(boss, "man", 30.0)
	var fell: bool = is_instance_valid(boss) and boss.over and boss.state == boss.DIE
	check(bool(man["open"]) and bool(man["out"]) and fell and float(boss.rec["fell"]) >= 0.0 and boss.ring_falls >= 0.0
		and not get_tree().has_group("archangel_seal") and scene.director.pace > 0.05,
		"Cherub end: the Man, its last face, put out, the Cherub falls and its ring goes out (fell=%s)" % str(fell))
	var out_still := 0.0
	if is_instance_valid(boss):
		out_still = maxf(absf(angle_difference(ox_yaw, boss.face_yaw("ox"))), maxf(absf(angle_difference(lion_yaw, boss.face_yaw("lion"))), absf(angle_difference(eagle_yaw, boss.face_yaw("eagle")))))
	check(is_instance_valid(boss) and out_still < 0.001 and float(boss.rec["out_turned"]) < 0.001,
		"Cherub end: a face put out hangs dark and never turns again (turned %.4f rad)" % (float(boss.rec["out_turned"]) if is_instance_valid(boss) else -1.0))
	start = Run.now_ms()
	while not church.page.won and Run.now_ms() - start < 15000:
		_cherub_tend()
		await get_tree().physics_frame
	check(church.page.won and church.end_boss_beaten == "cherub_end",
		"Cherub end: it lies fallen and the Area is won (won=%s)" % str(church.page.won))
	await _cherub_done(boss, was_god, was_run_name, was_beaten)


func _cherub_tend() -> void:
	if scene.picker.visible and not scene.picker.closing:
		scene.picker.select("")
	if scene.church.page.modal and not scene.church.page.won:
		scene.church.page._dismiss()


## Hurries the Cherub's next pattern while it stands between them.
func _cherub_hurry(boss: Variant) -> void:
	if is_instance_valid(boss) and not boss.over and boss.state == boss.FIGHT and boss.act == "":
		boss._pattern_t = minf(float(boss._pattern_t), 0.0)


func _cherub_away(boss: Variant) -> Vector3:
	if not is_instance_valid(boss):
		return Vector3.RIGHT
	var off: Vector3 = boss.ring_at - boss.position
	off.y = 0.0
	return off.normalized() if off.length() > 0.5 else Vector3.RIGHT


## Waits `seconds` of unpaused play, tending the picker and pages.
func _cherub_wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		_cherub_tend()
		await get_tree().physics_frame
		if not get_tree().paused:
			left -= get_physics_process_delta_time()


## Hurries the Cherub's patterns and waits for a blow of `kind`; returns it, or null.
func _cherub_blow(boss: Variant, kind: String, seconds: float) -> SealedFightScript.Blow:
	var start := Run.now_ms()
	while is_instance_valid(boss) and not boss.over and Run.now_ms() - start < seconds * 1000.0:
		_cherub_tend()
		if not get_tree().paused:
			_cherub_hurry(boss)
			for b: SealedFightScript.Blow in boss.blows:
				if b.kind == kind and not b.done:
					return b
		await get_tree().physics_frame
	return null


## Waits for the face to be set down after its pattern, then bites out its eyes:
## {"open": it could be bitten set down, "out": it was put out}.
func _cherub_put_out(boss: Variant, kind: String, seconds: float) -> Dictionary:
	var open := false
	var start := Run.now_ms()
	while is_instance_valid(boss) and not boss.over and not boss.put_out.has(kind) and Run.now_ms() - start < seconds * 1000.0:
		_cherub_tend()
		if not get_tree().paused:
			_cherub_hurry(boss)
			if boss.state == boss.LOWERED and boss.lowered == kind:
				var face: Node3D = boss.faces[kind]
				open = face.is_in_group("townsfolk") and face.is_in_group("raid_quarry")
				face.infection.apply_direct(100.0)
		await get_tree().physics_frame
	for k in 3:
		await get_tree().physics_frame
	return {"open": open, "out": is_instance_valid(boss) and boss.put_out.has(kind)}


## Bites the exhausted Cherub's bar up to its Ward and waits out the lull;
## returns whether the pilgrims ran across the ring in it.
func _cherub_fill(boss: Variant, from_ward: int) -> bool:
	if not is_instance_valid(boss):
		return false
	var infection: InfectionComponent = boss.heart.infection
	var ran := false
	var start := Run.now_ms()
	while is_instance_valid(boss) and boss.ward == from_ward and not boss.over and Run.now_ms() - start < 30000:
		await get_tree().physics_frame
		_cherub_tend()
		if get_tree().paused:
			continue
		if boss.state == boss.LULL:
			var running := 0
			for p in boss.crowd.people:
				if boss.lull_bands.has(p.band):
					running += 1
			ran = ran or (boss.lull_heads > 0 and running > 0)
		elif boss.state == boss.EXHAUSTED and not boss.raid.active:
			infection.apply_direct(5.0)
	return ran


func _cherub_done(boss: Variant, was_god: bool, was_run_name: String, was_beaten: String) -> void:
	var church: Node = scene.church
	if is_instance_valid(boss) and not boss.over:
		# A failed run of the check: lift its seal so the checks after it run in the open.
		boss.hush()
		boss._drop_ring()
		church.active.erase("cherub_end")
		boss.queue_free()
	elif is_instance_valid(boss):
		boss.done = true
	if church.page.won:
		church.page.won = false
		church.page.choices.hide()
	church.page._due.clear()
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	church.end_boss_beaten = was_beaten
	church.run_name = was_run_name
	# The checks after this one find the Lead Rat where it stood before the fight.
	_inquisitor_put_lead(_cher_was_at)
	await wait_seconds(0.4)
	scene._rat.god_mode = was_god


## The Forsworn (docs/work/modes/endless/church/FORSWORN.md), on the Countryside's
## streets (check_areas.gd, --areas-check --area=countryside, before the field
## streets): the Hanged King's tree stands on its lea and is only a tree without the
## King's signet; the signet drops on its own die where a named Elite fell, is taken
## and rides in the run's snapshot; with it the Lead Rat under the tree calls him and
## his hooks seal the lea round the tree on open ground; each Ward's task ends it and
## his patterns burn where they were marked; blinded he falls, gives the Champion's
## Sword (never offered at random) and the Countryside goes on.
func check_forsworn() -> void:
	var church: Node = scene.church
	var lead: Node3D = scene._rat
	var tree: Node3D = scene.get("hanged") as Node3D
	var top: Vector2i = scene.hanged_top
	var again: Vector2i = FieldChunk.hanged_of(int(scene.world_seed))
	var middle: Vector3 = tree.middle if tree != null else Vector3.ZERO
	var from_start := Vector2(middle.x, middle.z).length()
	check(tree != null and top == again and from_start >= FieldChunk.HANGED_NEAR and from_start <= FieldChunk.HANGED_FAR,
		"Forsworn: the Hanged King's tree stands on its lea, chosen the same for the same seed, %.0f m from the start (top=%s)" % [from_start, str(top)])
	if tree == null:
		return
	_fsw_was_at = lead.global_position
	var was_god: bool = lead.god_mode
	var was_beaten: String = church.end_boss_beaten
	lead.god_mode = true
	await _fsw_put(middle + Vector3(-8.0, 0.0, 0.0))
	var nav: NavField = scene._colony.nav
	var lea := 0
	for c: Vector2i in [top, top + Vector2i.RIGHT, top + Vector2i.DOWN, top + Vector2i.ONE]:
		lea += int(str(scene.street_kind_at(c)) == FieldChunk.HANGED)
	var hedge_near := INF
	for h: Dictionary in scene.hedges():
		var a: Vector3 = h["a"]
		var b: Vector3 = h["b"]
		var q := Geometry2D.get_closest_point_to_segment(Vector2(middle.x, middle.z), Vector2(a.x, a.z), Vector2(b.x, b.z))
		hedge_near = minf(hedge_near, q.distance_to(Vector2(middle.x, middle.z)))
	var trunk_solid: bool = nav.is_blocked_xy(middle.x, middle.z)
	var beside_open: bool = not nav.is_blocked_xy(middle.x - 2.0, middle.z)
	check(lea == 4 and trunk_solid and beside_open and hedge_near > ForswornScript.RING_R + 1.0,
		"Forsworn: the tree's lea is four open streets round its solid trunk, no hedge inside his ring (lea=%d, trunk solid=%s, open beside=%s, nearest hedge %.1f m, nav %s)" % [
			lea, str(trunk_solid), str(beside_open), hedge_near, str(nav.bounds)])

	# Without the King's signet the tree is only a tree.
	var sig: Node = scene.signet
	sig.carried = false
	await _fsw_put(middle + Vector3(-2.0, 0.0, 0.0))
	await _cherub_wait(1.0)
	check(not church.active.has("forsworn") and int(tree.calls) == 0,
		"Forsworn: without the King's signet the Lead Rat under the tree calls nothing (calls=%d)" % int(tree.calls))

	# The signet: its own die, a drop where a named Elite fell, one at a time, taken over.
	var dice_was: int = scene.dice.state
	var draft_was: int = scene.draft_dice.state
	var rolls_was: int = sig.rolls
	sig.chance = 0.0
	sig.on_elite_death(middle + Vector3(-12.0, 0.0, 0.0))
	var none: bool = sig.lying.is_empty()
	sig.chance = 1.0
	var spot := _fsw_open(middle + Vector3(-13.0, 0.0, 5.0))
	sig.on_elite_death(spot)
	var one: bool = sig.lying.size() == 1 and (sig.lying[0] as Node3D).global_position.distance_to(spot) < 0.01
	sig.on_elite_death(spot + Vector3(2.0, 0.0, 0.0))
	var only_one: bool = sig.lying.size() == 1
	sig.chance = SignetScript.CHANCE
	check(none and one and only_one and int(sig.rolls) == rolls_was + 3 and scene.dice.state == dice_was and scene.draft_dice.state == draft_was,
		"Forsworn: a named Elite's death rolls the signet's own die, and it drops where the Elite fell, one at a time, no other die moved (rolls=%d)" % (int(sig.rolls) - rolls_was))
	await _fsw_put(spot)
	await _cherub_wait(0.4)
	var snap: Dictionary = scene.snapshot_run()
	check(bool(sig.carried) and sig.lying.is_empty() and bool(snap.get("signet", false)) and not bool(snap.get("forsworn_beaten", true)),
		"Forsworn: the Lead Rat takes the signet up, and the run's snapshot carries it through Walk on (carried=%s, in snapshot=%s)" % [
			str(sig.carried), str(snap.get("signet"))])

	# With it, under the tree, he is called, and his hooks seal the lea round the tree.
	await _fsw_put(middle + Vector3(-2.0, 0.0, 0.0))
	var start := Run.now_ms()
	while not church.active.has("forsworn") and Run.now_ms() - start < 4000:
		_cherub_tend()
		await get_tree().physics_frame
	var boss: Node3D = church.active.get("forsworn")
	check(boss != null and not bool(sig.carried) and int(tree.calls) == 1,
		"Forsworn: with the signet the Lead Rat under the tree calls him, and the signet is spent (calls=%d)" % int(tree.calls))
	if boss == null:
		await _fsw_done(boss, was_god, was_beaten)
		return
	boss.lull_time = 1.5
	start = Run.now_ms()
	while is_instance_valid(boss) and not boss.sealed and Run.now_ms() - start < 25000:
		_cherub_tend()
		await get_tree().physics_frame
	if not is_instance_valid(boss) or not boss.sealed:
		check(false, "Forsworn: his hooks seal the lea (sealed=false)")
		await _fsw_done(boss, was_god, was_beaten)
		return
	var layers: int = int(HudMarks.layer_state(0.0, boss.raid.meter.ward_at)["total"])
	var on_line := 0
	for k: Array in boss.ring_kit:
		if absf(boss._ring_dist(k[0] as Vector3) - (boss.ring_r + ForswornScript.RING_OUT)) < 0.05:
			on_line += 1
	check(boss.ring_at.distance_to(middle) < 0.1 and is_equal_approx(boss.ring_r, ForswornScript.RING_R) and on_line == ForswornScript.RING_HOOKS
		and int(boss.rec["hooks_blocked"]) == 0 and int(boss.rec["hook_hedges"]) == 0 and get_tree().has_group("archangel_seal")
		and get_tree().has_group("forsworn") and scene.director.pace < 0.05 and layers == 3,
		"Forsworn: his hooks seal the lea round the tree on open ground, stop the clock and show 3 bar layers (hooks=%d on the line, in a hedge=%d, r=%.1f, layers=%d)" % [
			on_line, int(boss.rec["hook_hedges"]), boss.ring_r, layers])
	# The Church's hours wait while he is fought.
	var next_was: int = church.next
	var began_was: float = church.began
	church.next = 0
	church.began = -100000.0
	await _cherub_wait(0.5)
	var held: bool = church.active.size() == 1 and church.next == 0
	church.next = next_was
	church.began = began_was
	check(held, "Forsworn: the Church's hours wait while he is fought (active=%s)" % str(church.active.keys()))
	var shut: bool = not boss.heart.is_in_group("raid_quarry")
	for s: Node3D in boss._tasks():
		shut = shut and not s.is_in_group("townsfolk") and not s.is_in_group("raid_quarry")
	check(shut, "Forsworn: neither he, his seals, his ropes nor his eye can be bitten until each is laid down")

	# Ward I: the drag runs through where the Lead Rat stands, out to his hooks, and
	# burns behind his point, not before it.
	var drag: SealedFightScript.Blow = await _fsw_blow(boss, "drag", 15.0)
	var through := false
	var reaches := false
	var lit := false
	var dark_ahead := true
	if drag != null:
		var lane: Array = drag.lanes[0]
		var from: Vector3 = lane[0]
		var u: Vector3 = lane[1]
		var span: float = lane[2]
		var q: Vector3 = boss._flat(lead.global_position) - from
		through = q.dot(u) > 0.0 and absf(q.x * u.z - q.z * u.x) < 1.0
		reaches = absf(boss._ring_dist(from + u * span) - (boss.ring_r - 1.2)) < 0.2
		start = Run.now_ms()
		while is_instance_valid(boss) and boss._drag == drag and not drag.done and Run.now_ms() - start < 15000:
			_cherub_tend()
			if not get_tree().paused and drag.live():
				var head: float = drag.speed * (drag.t - drag.warn)
				if head > 2.0 and head < span - 3.0:
					lit = lit or boss._hits(drag, from + u * (head - 1.0), 0.0)
					dark_ahead = dark_ahead and not boss._hits(drag, from + u * (head + 2.0), 0.0)
			await get_tree().physics_frame
	check(drag != null and through and reaches and lit and dark_ahead,
		"Forsworn: Ward I's drag runs through where the Lead Rat stands, out to his hooks, and burns behind his point (through=%s, reaches=%s, lit=%s, dark ahead=%s)" % [
			str(through), str(reaches), str(lit), str(dark_ahead)])
	# The cut comes down the lane marked at the Lead Rat, and the lane burns after.
	var cut: SealedFightScript.Blow = await _fsw_blow(boss, "cut", 15.0)
	var aimed := false
	var cut_on := false
	var cut_off := true
	var burned := false
	if cut != null:
		aimed = absf(angle_difference(cut.angle, boss._lead_angle(cut.at))) < 0.1
		var u := Vector3(cos(cut.angle), 0.0, sin(cut.angle))
		var n := Vector3(-u.z, 0.0, u.x)
		start = Run.now_ms()
		while is_instance_valid(boss) and not cut.done and Run.now_ms() - start < 10000:
			_cherub_tend()
			if not get_tree().paused and cut.live():
				cut_on = cut_on or boss._hits(cut, cut.at + u * 6.0, 0.0)
				cut_off = cut_off and not boss._hits(cut, cut.at + u * 6.0 + n * (ForswornScript.CUT_HALF + 0.8), 0.0)
			await get_tree().physics_frame
		for _f in 8:
			await get_tree().physics_frame
		var standing: Array = boss.blows if is_instance_valid(boss) else []
		for b: SealedFightScript.Blow in standing:
			if b.kind == "cut_fire" and b.at.distance_to(cut.at) < 0.01:
				burned = boss._hits(b, cut.at + u * 6.0, 0.0)
	check(cut != null and aimed and cut_on and cut_off and burned,
		"Forsworn: Ward I's cut comes down the lane marked at the Lead Rat, spares beside it, and the lane burns after (aimed=%s, on=%s, beside spared=%s, burns=%s)" % [
			str(aimed), str(cut_on), str(cut_off), str(burned)])
	# The plant: a cross whose fire runs out along its four arms to the hooks, the
	# quarters between them spared.
	var cross: SealedFightScript.Blow = await _fsw_blow(boss, "cross", 15.0)
	var arms_out := 0
	var arm_lit := false
	var quarter_dark := true
	if cross != null:
		for lane: Array in cross.lanes:
			if absf(boss._ring_dist((lane[0] as Vector3) + (lane[1] as Vector3) * float(lane[2])) - (boss.ring_r - 0.3)) < 0.2:
				arms_out += 1
		var arm := Vector3(cos(cross.angle), 0.0, sin(cross.angle))
		var mid := Vector3(cos(cross.angle + PI * 0.25), 0.0, sin(cross.angle + PI * 0.25))
		start = Run.now_ms()
		while is_instance_valid(boss) and not cross.done and Run.now_ms() - start < 10000:
			_cherub_tend()
			if not get_tree().paused and cross.live() and cross.t - cross.warn > 0.5:
				arm_lit = arm_lit or boss._hits(cross, cross.at + arm * 4.0, 0.0)
				quarter_dark = quarter_dark and not boss._hits(cross, cross.at + mid * 6.0, 0.0)
			await get_tree().physics_frame
	check(cross != null and arms_out == 4 and arm_lit and quarter_dark,
		"Forsworn: Ward I's plant burns out along four arms to his hooks and spares the quarters between (arms=%d, lit=%s, quarter spared=%s)" % [
			arms_out, str(arm_lit), str(quarter_dark)])
	# He kneels at the sword: the first seal lies on the street to be bitten out.
	var seal1: Dictionary = await _fsw_task(boss, "seal", 20.0)
	check(bool(seal1["open"]) and bool(seal1["out"]) and boss.seals_out == 1 and absf(boss.heart.infection.value - ForswornScript.SEAL_SHARE) < 0.6
		and boss.state == boss.FIGHT and boss.ward == 1,
		"Forsworn: after the plant he kneels, an oath seal lies on the street, and bitten out it gives its share of the bar (seals=%d, bar=%.1f)" % [
			boss.seals_out, boss.heart.infection.value])
	# Each round grows: the cut comes twice and the saltire follows the cross once it
	# has burned out; from the third round the drag drags twice.
	var cut_twice := false
	var saltire: SealedFightScript.Blow = null
	var cross2: SealedFightScript.Blow = null
	start = Run.now_ms()
	while is_instance_valid(boss) and saltire == null and boss.state == boss.FIGHT and Run.now_ms() - start < 30000:
		_cherub_tend()
		if not get_tree().paused:
			_fsw_hurry(boss)
			for b: SealedFightScript.Blow in boss.blows:
				cut_twice = cut_twice or (b.kind == "cut" and b.count == 1)
				if b.kind == "cross":
					if b.name == "saltire":
						saltire = b
					else:
						cross2 = b
		await get_tree().physics_frame
	var after_out: bool = saltire != null and cross2 != null and saltire.warn > cross2.warn + cross2.burn + 0.1
	check(cut_twice and after_out, "Forsworn: the second round of Ward I grows: the cut comes twice, and the saltire lights after the cross has burned out (cut twice=%s, saltire after=%s)" % [
		str(cut_twice), str(after_out)])
	var seal2: Dictionary = await _fsw_task(boss, "seal", 30.0)
	var drag3: SealedFightScript.Blow = await _fsw_blow(boss, "drag", 20.0)
	var drags_twice: bool = drag3 != null and is_instance_valid(boss) and boss._drags_left == 2
	var seal3: Dictionary = await _fsw_task(boss, "seal", 60.0)
	check(drags_twice, "Forsworn: in the third round of Ward I the drag drags twice")
	check(bool(seal2["out"]) and bool(seal3["out"]) and is_instance_valid(boss) and boss.seals_out == 3 and boss.state == boss.EXHAUSTED and boss.raid_open(),
		"Forsworn: the third oath seal bitten out ends Ward I: he is exhausted (seals=%d, state=%d)" % [boss.seals_out, boss.state])
	if not is_instance_valid(boss) or boss.state != boss.EXHAUSTED:
		await _fsw_done(boss, was_god, was_beaten)
		return
	var ran: bool = await _cherub_fill(boss, 1)
	check(ran and is_instance_valid(boss) and boss.ward == 2 and boss.state == boss.FIGHT,
		"Forsworn: Ward I empties, and in its lull the pilgrims flee across the ring")
	if not is_instance_valid(boss) or boss.ward != 2:
		await _fsw_done(boss, was_god, was_beaten)
		return

	# Ward II: hoisted under the bough, three ropes to three stakes, bitable at once.
	start = Run.now_ms()
	while is_instance_valid(boss) and boss.act == "hoist" and Run.now_ms() - start < 6000:
		_cherub_tend()
		await get_tree().physics_frame
	var hung: bool = boss._flat(boss.position).distance_to(boss._hang_at()) < 0.6 and absf(boss.lift - ForswornScript.HANG_LIFT) < 0.4
	var stakes_ok: bool = boss.stakes.size() == 3
	var ropes_open := true
	var stake_rows: Array[String] = []
	# The Colony's nav is baked again as streets come and go: read the one standing now.
	nav = scene._colony.nav
	for k in boss.stakes.size():
		var p: Vector3 = boss.stakes[k]
		var r: float = boss._ring_dist(p)
		stake_rows.append("%.1f%s" % [r, " blocked" if nav.is_blocked_xy(p.x, p.z) else ""])
		stakes_ok = stakes_ok and r > ForswornScript.STAKE_NEAR - 1.0 and r < ForswornScript.STAKE_FAR + 1.0 and not nav.is_blocked_xy(p.x, p.z)
		var rope: Node3D = boss.ropes[k]
		ropes_open = ropes_open and rope.is_in_group("townsfolk") and rope.is_in_group("raid_quarry")
	check(hung and stakes_ok and ropes_open and not boss.heart.is_in_group("raid_quarry"),
		"Forsworn: Ward II hoists him under the great bough, and his three ropes run to three stakes where they can be bitten (hung=%s, stakes %s, open=%s)" % [
			str(hung), ", ".join(PackedStringArray(stake_rows)), str(ropes_open)])
	# The nooses: on the Lead Rat and on the stake most bitten.
	(boss.ropes[1] as Node3D).infection.apply_direct(40.0)
	var nooses: Array = await _fsw_blows(boss, "noose", 15.0)
	var on_lead := false
	var on_stake := false
	for b: SealedFightScript.Blow in nooses:
		on_lead = on_lead or b.at.distance_to(boss._flat(lead.global_position)) < 1.6
		on_stake = on_stake or b.at.distance_to(boss._flat(boss.stakes[1])) < 1.6
	check(nooses.size() >= 3 and on_lead and on_stake,
		"Forsworn: the tree lets down its nooses on the Lead Rat and on the stake most bitten (%d nooses, on lead=%s, on stake=%s)" % [
			nooses.size(), str(on_lead), str(on_stake)])
	# The crows: six lanes from the ring's edge in to him; between two lanes is spared.
	var crows: SealedFightScript.Blow = await _fsw_blow(boss, "crows", 15.0)
	var crow_lanes: int = crows.lanes.size() if crows != null else 0
	var crow_on := false
	var crow_off := true
	if crows != null:
		var at: Vector3 = crows.at
		var u := Vector3(cos(crows.angle), 0.0, sin(crows.angle))
		var between := Vector3(cos(crows.angle + PI / float(crow_lanes)), 0.0, sin(crows.angle + PI / float(crow_lanes)))
		start = Run.now_ms()
		while is_instance_valid(boss) and not crows.done and Run.now_ms() - start < 8000:
			_cherub_tend()
			if not get_tree().paused and crows.live():
				crow_on = crow_on or boss._hits(crows, at + u * 7.0, 0.0)
				crow_off = crow_off and not boss._hits(crows, at + between * 7.0, 0.0)
			await get_tree().physics_frame
	check(crows != null and crow_lanes == ForswornScript.CROW_LANES and crow_on and crow_off,
		"Forsworn: the crows dive down six lanes to him and spare between them (lanes=%d, on=%s, between spared=%s)" % [
			crow_lanes, str(crow_on), str(crow_off)])
	# A rope bitten through lets him down and gives its share; the crows come more.
	var bar_was: float = boss.heart.infection.value
	(boss.ropes[0] as Node3D).infection.apply_direct(100.0)
	await _cherub_wait(0.2)
	var cut_through: bool = boss.ropes_cut.has(0) and absf(boss.heart.infection.value - bar_was - ForswornScript.ROPE_SHARE) < 0.6
	var volleys: Array = await _fsw_blows(boss, "crows", 15.0)
	var more: bool = volleys.size() == 2 and (volleys[0] as SealedFightScript.Blow).lanes.size() == ForswornScript.CROW_LANES + 1
	check(cut_through and more and boss.lift < ForswornScript.HANG_LIFT - 0.3,
		"Forsworn: a rope bitten through lets him down and gives its share, and the crows come in two volleys, a lane more (cut=%s, volleys=%d, lift=%.1f)" % [
			str(cut_through), volleys.size(), boss.lift])
	(boss.ropes[1] as Node3D).infection.apply_direct(100.0)
	(boss.ropes[2] as Node3D).infection.apply_direct(100.0)
	start = Run.now_ms()
	while is_instance_valid(boss) and boss.state != boss.EXHAUSTED and Run.now_ms() - start < 5000:
		_cherub_tend()
		await get_tree().physics_frame
	check(is_instance_valid(boss) and boss.ropes_cut.size() == 3 and boss.state == boss.EXHAUSTED and boss.lift < 0.05 and boss.raid_open(),
		"Forsworn: the last rope through drops him out of the tree, exhausted (ropes=%d, state=%d)" % [boss.ropes_cut.size(), boss.state])
	if not is_instance_valid(boss) or boss.state != boss.EXHAUSTED:
		await _fsw_done(boss, was_god, was_beaten)
		return
	ran = await _cherub_fill(boss, 2)
	check(ran and is_instance_valid(boss) and boss.ward == 3, "Forsworn: Ward II empties through its lull into Ward III")
	if not is_instance_valid(boss) or boss.ward != 3:
		await _fsw_done(boss, was_god, was_beaten)
		return

	# Ward III: the eye's gaze burns down the lane through the Lead Rat and turns.
	var gaze: SealedFightScript.Blow = await _fsw_blow(boss, "gaze", 15.0)
	var looked := false
	var beam := false
	var turned := 0.0
	if gaze != null:
		looked = absf(angle_difference(gaze.angle, boss._lead_angle(gaze.at))) < 0.1
		start = Run.now_ms()
		while is_instance_valid(boss) and not gaze.done and Run.now_ms() - start < 8000:
			_cherub_tend()
			if not get_tree().paused and gaze.live():
				var into: float = gaze.t - gaze.warn
				var a: float = boss._gaze_angle(gaze, into)
				beam = beam or boss._hits(gaze, gaze.at + Vector3(cos(a), 0.0, sin(a)) * 8.0, 0.0)
				turned = maxf(turned, absf(angle_difference(gaze.angle, a)))
			await get_tree().physics_frame
	check(gaze != null and looked and beam and absf(turned - ForswornScript.GAZE_TURN) < 0.08 and not boss.eye.is_in_group("raid_quarry"),
		"Forsworn: Ward III's gaze burns down the lane through the Lead Rat and turns as its prints showed (looked=%s, burns=%s, turned %.2f rad)" % [
			str(looked), str(beam), turned])
	# The reach: three limbs one after another, each hauled back along its lane.
	var reach: Array = await _fsw_blows(boss, "reach", 15.0)
	var apart := reach.size() == 3
	if apart:
		var warns: Array[float] = []
		for b: SealedFightScript.Blow in reach:
			warns.append(b.warn)
		warns.sort()
		apart = absf(warns[1] - warns[0] - ForswornScript.REACH_APART / float(boss.haste())) < 0.02 and absf(warns[2] - warns[1] - ForswornScript.REACH_APART / float(boss.haste())) < 0.02
	start = Run.now_ms()
	while is_instance_valid(boss) and boss.state == boss.FIGHT and Run.now_ms() - start < 10000:
		_cherub_tend()
		await get_tree().physics_frame
	check(apart and int(boss.rec["hauls"]) == 3,
		"Forsworn: what is inside reaches down three lanes one after another, and each limb is hauled back (reaches=%d, hauls=%d)" % [reach.size(), int(boss.rec["hauls"])])
	# He bows and the eye comes down; blinded, he falls, and his hooks come out.
	var eye: Dictionary = await _fsw_task(boss, "eye", 20.0)
	var fell: bool = is_instance_valid(boss) and boss.over and boss.state == boss.DIE
	check(bool(eye["open"]) and bool(eye["out"]) and fell and float(boss.rec["fell"]) >= 0.0 and boss.ring_falls >= 0.0
		and not get_tree().has_group("archangel_seal") and scene.director.pace > 0.05,
		"Forsworn: he bows, the eye comes down and is bitten out, and blinded he falls and his hooks come out of the street (fell=%s)" % str(fell))
	await _cherub_wait(0.6)
	var stacks: int = int(scene.stacks.get("champions_sword", 0))
	check(stacks == 1 and bool(sig.beaten) and not bool(church.page.won) and church.end_boss_beaten == was_beaten and not scene.director.has_ended()
		and not church.active.has("forsworn"),
		"Forsworn: his fall gives the Champion's Sword, wins nothing, and the Countryside goes on (sword=%d, won page=%s)" % [stacks, str(church.page.won)])

	# The Champion's Sword: never offered at random; Surge drags its cut, which bites;
	# a second kill gives Bones.
	var offered := false
	for row: Array in scene.shuffled(func(_p: PerkDef) -> bool: return true):
		offered = offered or (row[1] as PerkDef).id == "champions_sword"
	check(not offered, "Forsworn: the Champion's Sword is never offered at random")
	await _fsw_put(middle + Vector3(-12.0, 0.0, 0.0))
	var fx: Node = scene.effects
	fx.sword_cooldown = 0.0
	var cuts_was: int = fx.sword_cuts.size()
	Input.action_press("surge")
	await _cherub_wait(0.1)
	Input.action_release("surge")
	var dragged: bool = fx.sword_cuts.size() == cuts_was + 1 and float(fx.sword_cooldown) > 1.0
	const Encounter := preload("res://scripts/modes/endless/church/encounter.gd")
	var victim := Encounter.Soul.new("victim", 0.0)
	var bites: InfectionComponent = victim.infection
	victim.top_level = true
	scene.add_child(victim)
	var cut_d: Dictionary = fx.drag_sword()
	var a_at: Vector3 = cut_d["from"]
	var b_at: Vector3 = cut_d["to"]
	victim.global_position = a_at.lerp(b_at, 0.6)
	await _cherub_wait(0.7)
	var bitten: float = bites.value
	victim.queue_free()
	var long: float = a_at.distance_to(b_at)
	var bones_was: int = int(scene.director.bones)
	scene.grant_trophy("champions_sword", true)
	check(dragged and bitten > 50.0 and long <= fx.SWORD_REACH + 0.01 and int(scene.stacks.get("champions_sword", 0)) == 1 and int(scene.director.bones) == bones_was + 3,
		"Forsworn: with the Champion's Sword, Surge drags a cut that bites whoever it passes, and a second kill gives Bones (dragged=%s, bitten %.0f, %.1f m)" % [
			str(dragged), bitten, long])
	print("FORSWORN_CHECK tree=(%.1f, %.1f) top=%s hedge=%.1f hooks=%d lead_hits=%d fell=%.1f" % [
		middle.x, middle.z, str(top), hedge_near, boss.ring_kit.size() if is_instance_valid(boss) else -1,
		int(boss.rec["lead_hits"]) if is_instance_valid(boss) else -1, float(boss.rec["fell"]) if is_instance_valid(boss) else -1.0])
	await _fsw_done(boss, was_god, was_beaten)


## Puts the Lead Rat, and its Colony with it, at `at`, and waits for the streets.
func _fsw_put(at: Vector3) -> void:
	const CheckAreas := preload("res://scripts/modes/endless/check_areas.gd")
	# Put down as it is first: the field standing now may not reach `at` yet, and
	# resolving through it would hold the Colony at its edge.
	_fsw_place(at, false)
	for _f in 20:
		_cherub_tend()
		await get_tree().physics_frame
	# The streets about it stand and the Colony's field is baked again over them (a
	# street just finished leaves the round `dirty` until its field is asked for).
	# Half a second quiet: the camera has come round and nothing more is coming.
	var start := Run.now_ms()
	while Run.now_ms() - start < 20000:
		await CheckAreas._settle_streets(self, scene)
		for _f in 30:
			_cherub_tend()
			await get_tree().physics_frame
		var field: NavField = scene._colony.nav
		var quiet: bool = (scene.pending.is_empty() and scene.active == null and not bool(scene.dirty) and not bool(scene.needs_field)
				and not (scene.worker as Thread).is_started())
		if quiet and field != null and field.bounds.grow(-2.0).has_point(Vector2(at.x, at.z)):
			break
	_fsw_place(at, true)
	for _f in 6:
		_cherub_tend()
		await get_tree().physics_frame


## The Lead Rat at `at` and its Colony packed round it, out of walls if `resolve`.
func _fsw_place(at: Vector3, resolve: bool) -> void:
	var nav: NavField = scene._colony.nav
	var lead: Node3D = scene._rat
	var here := Vector3(at.x, lead.global_position.y, at.z)
	if resolve:
		var free: Vector2 = nav.resolve_xy(Vector2(at.x, at.z))
		here = Vector3(free.x, here.y, free.y)
	lead.global_position = here
	lead.velocity = Vector3.ZERO
	scene._camera.call("snap")
	var sim: ColonySim = scene._colony.sim
	var ids: Variant = sim.rat_ids()
	for id: int in ids:
		var p: Vector3 = here + Vector3.RIGHT.rotated(Vector3.UP, id * 2.4) * sqrt(id % maxi(1, ids.size())) * 0.17
		if resolve:
			var free: Vector2 = nav.resolve_xy(Vector2(p.x, p.z))
			p = Vector3(free.x, 0.0, free.y)
		sim.set_rat_position(id, Vector3(p.x, 0.0, p.z))
	sim.relayout()


func _fsw_open(at: Vector3) -> Vector3:
	var free: Vector2 = scene._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(free.x, 0.0, free.y)


## Hurries his next pattern while he stands between them (never in Ward II, where
## they come on their own beat).
func _fsw_hurry(boss: Variant) -> void:
	if is_instance_valid(boss) and not boss.over and boss.state == boss.FIGHT and boss.act == "" and boss.ward != 2:
		boss._pattern_t = minf(float(boss._pattern_t), 0.0)


func _fsw_blow(boss: Variant, kind: String, seconds: float) -> SealedFightScript.Blow:
	var all: Array = await _fsw_blows(boss, kind, seconds)
	return all[0] if not all.is_empty() else null


## Waits for blows of `kind` and returns all of them standing in that frame.
func _fsw_blows(boss: Variant, kind: String, seconds: float) -> Array:
	var start := Run.now_ms()
	while is_instance_valid(boss) and not boss.over and Run.now_ms() - start < seconds * 1000.0:
		_cherub_tend()
		if not get_tree().paused:
			_fsw_hurry(boss)
			var found: Array = []
			for b: SealedFightScript.Blow in boss.blows:
				if b.kind == kind and not b.done and b.t < 0.2:
					found.append(b)
			if not found.is_empty():
				return found
		await get_tree().physics_frame
	return []


## Waits for the seal or the eye to be laid on the street, then bites it out:
## {"open": it could be bitten laid down, "out": it was bitten out}.
func _fsw_task(boss: Variant, what: String, seconds: float) -> Dictionary:
	var open := false
	var out := false
	var start := Run.now_ms()
	var seals_was: int = boss.seals_out if is_instance_valid(boss) else 0
	while is_instance_valid(boss) and not boss.over and Run.now_ms() - start < seconds * 1000.0:
		_cherub_tend()
		if not get_tree().paused:
			_fsw_hurry(boss)
			var t: Node3D = boss.task
			if boss.state == boss.LOWERED and t != null and (t == boss.eye) == (what == "eye"):
				open = t.is_in_group("townsfolk") and t.is_in_group("raid_quarry")
				t.infection.apply_direct(100.0)
			out = boss.eye_out if what == "eye" else boss.seals_out > seals_was
			if out:
				break
		await get_tree().physics_frame
	for _f in 3:
		await get_tree().physics_frame
	return {"open": open, "out": out}


func _fsw_done(boss: Variant, was_god: bool, was_beaten: String) -> void:
	var church: Node = scene.church
	if is_instance_valid(boss) and not boss.over:
		# A failed run of the check: lift his seal so the checks after it run in the open.
		boss.hush()
		boss._drop_ring()
		church.active.erase("forsworn")
		boss.queue_free()
	elif is_instance_valid(boss):
		boss.done = true
	church.page._due.clear()
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	church.end_boss_beaten = was_beaten
	scene.signet.carried = false
	# The field streets' checks after this one find the Lead Rat where it began.
	await _fsw_put(_fsw_was_at)
	scene._rat.god_mode = was_god

## Fights lane checks: boss-fight Elite/Journeyman gate, boss stun-end shrug,
## Pounce gorge toggle, and Colony count abbreviation.
func check_fights() -> void:
	var colony: Colony = scene._colony
	var sim: ColonySim = colony.sim
	var lead: Node3D = scene._rat
	var vigil: Node = scene.vigil
	var was_god: bool = lead.god_mode
	var was_at: Vector3 = lead.position
	var was_rites_paused: bool = scene.rites.paused
	var was_vigil: float = scene.director.vigilance
	var was_bank: float = vigil.bank
	var was_chest: float = vigil.chest
	var was_target: String = vigil.target
	var was_last_elite: float = vigil._last_elite
	var was_last_jm: float = vigil._last_journeyman
	var was_next_hunt: float = scene._spawner._next_hunt
	var was_leaps: bool = Settings.leaps_break_gorge
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.15)
	# Clear any lingering boss from earlier checks so the gate starts clean.
	for enc: Node in scene.church.active.values():
		if is_instance_valid(enc):
			enc.set("done", true)
			enc.queue_free()
	scene.church.active.clear()
	for existing: Node in get_tree().get_nodes_in_group("exterminator"):
		if is_instance_valid(existing):
			existing.remove_from_group("exterminator")
			existing.queue_free()
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(not scene.boss_fight_on(), "Fights: boss_fight_on is false with no boss active")

	# A. No Elites or Journeymen while a boss fight is on.
	var boss: Node3D = scene.call_hunter("catcher")
	await get_tree().physics_frame
	check(boss != null and scene.boss_fight_on(), "Fights: living real Exterminator turns boss_fight_on on")
	scene.rites.paused = false
	scene.director.vigilance = 10.0
	vigil.bank = vigil.BANK_MOST
	vigil.chest = vigil.CHEST_MOST
	vigil.target = "journeyman"
	vigil._last_elite = -INF
	vigil._last_journeyman = -INF
	scene._spawner._next_hunt = scene._spawner._elapsed + 120.0
	var spawn_at: Vector3 = lead.position + Vector3(8.0, 0.0, 0.0)
	check(vigil._due(10.0) == "" and not vigil._may("elite", 10.0) and not vigil._may("journeyman", 10.0)
		and scene.rites.roster.bring(spawn_at, false) == null and not scene.rites.roster.promote()
		and vigil.bring_journeyman(spawn_at, true, "catcher") == null,
		"Fights: no Elite bought and no Journeyman sent while a boss fight is on")

	# B. Boss stun ending warns, then throws rats out of the radius and sears at most its ceiling.
	var boss_xy: Vector2 = colony.nav.resolve_xy(Vector2(lead.position.x, lead.position.z))
	var boss_at := Vector3(boss_xy.x, 0.0, boss_xy.y)
	var shrug_r: float = ShrugScript.radius_for(boss)
	boss.global_position = boss_at
	var safe_xy: Vector2 = colony.nav.resolve_xy(Vector2(boss_at.x + shrug_r + 3.5, boss_at.z))
	lead.global_position = Vector3(safe_xy.x, lead.global_position.y, safe_xy.y)
	var test_ids: Array[int] = []
	for k in 60:
		var a := TAU * float(k) / 60.0
		var ring_d := 0.5 + 0.45 * float(k % 3)
		var pxy: Vector2 = colony.nav.resolve_xy(Vector2(boss_at.x + cos(a) * ring_d, boss_at.z + sin(a) * ring_d))
		var rid: int = sim.add_rat(false, Vector3(pxy.x, 0.0, pxy.y))
		if rid >= 0:
			test_ids.append(rid)
	colony.settle()
	var total_before: int = colony.adult_count + colony.pup_count
	var ceiling: int = ShrugScript.max_seared(total_before)
	var inside_before := 0
	for id: int in test_ids:
		if sim.has_rat(id):
			var rp := sim.rat_position(id)
			if Vector2(rp.x - boss_at.x, rp.z - boss_at.z).length() <= shrug_r:
				inside_before += 1
	boss.infection._set_value(0.0)
	boss.has_arrived = true
	boss.action = "exhausted"
	boss.raid.active = false
	boss.raid.engaged = true
	boss.raid.exhausted = 0.08
	var strikes_before: int = boss.raid.shrug.strikes
	# The Ward ticks on the boss's own beat: wait for the warning rather than a fixed time.
	var warned := false
	var looked := 0.0
	while is_instance_valid(boss) and looked < 1.2 and not warned:
		await get_tree().physics_frame
		looked += get_physics_process_delta_time()
		warned = boss.raid.shrug.active or boss.raid.shrug.strikes > strikes_before
	check(warned, "Fights: stun ending begins the shrug warning (exhausted %.2f, waited %.2f s)" % [boss.raid.exhausted, looked])
	var waited_ms := 0
	var t0 := Run.now_ms()
	while is_instance_valid(boss) and boss.raid.shrug.strikes == strikes_before and waited_ms < 2000:
		await get_tree().physics_frame
		waited_ms = Run.now_ms() - t0
	var seared: int = boss.raid.shrug.last_seared
	var thrown: int = boss.raid.shrug.last_thrown
	ceiling = boss.raid.shrug.last_ceiling
	var whole: int = sim.rat_count() + seared
	await wait_seconds(0.45)
	var inside_after := 0
	var outside_after := 0
	for id: int in test_ids:
		if sim.has_rat(id):
			var rp := sim.rat_position(id)
			if Vector2(rp.x - boss_at.x, rp.z - boss_at.z).length() <= shrug_r:
				inside_after += 1
			else:
				outside_after += 1
	check(boss.raid.shrug.strikes == strikes_before + 1 and thrown > 0 and seared <= ceiling
		and ceiling <= ShrugScript.max_seared(whole + 40)
		and inside_after < inside_before,
		"Fights: stun-end shrug throws rats out and respects ceiling (strikes=%d, thrown=%d, seared=%d/%d of %d, inside=%d->%d, outside=%d)" % [
			boss.raid.shrug.strikes, thrown, seared, ceiling, whole, inside_before, inside_after, outside_after])
	for id: int in test_ids:
		if sim.has_rat(id):
			sim.kill_rat(id)
	colony.settle()

	# A (continued). Once the boss fight ends, Elites and Journeymen can spawn again.
	boss.raid.cancel_shrug()
	boss.is_beaten = true
	boss.remove_from_group("exterminator")
	boss.queue_free()
	await get_tree().physics_frame
	await get_tree().physics_frame
	var elite_after: RefCounted = scene.rites.roster.bring(spawn_at, false)
	var jm_after: Node3D = vigil.bring_journeyman(spawn_at + Vector3(2.0, 0.0, 0.0), true, "catcher")
	check(not scene.boss_fight_on() and elite_after != null and jm_after != null,
		"Fights: Elites and Journeymen spawn again once the boss fight ends (fight=%s, church=%s, hunters=%d, elite=%s, journeyman=%s)" % [
			scene.boss_fight_on(), scene.church.active.keys(), get_tree().get_node_count_in_group("exterminator"), elite_after != null, jm_after != null])
	if elite_after != null:
		if elite_after.person != null and is_instance_valid(elite_after.person):
			scene.crowd.leave(elite_after.person)
		# Taken off the way the game does it, so the Trophy lets go of its Band and Sign.
		scene.rites._unwear(elite_after)
	if jm_after != null and is_instance_valid(jm_after):
		jm_after.remove_from_group("exterminator")
		jm_after.queue_free()
	await get_tree().physics_frame

	# C. Glutton Pounce skips while gorging with setting off, and fires with setting on.
	if scene.effects.amount("pounce") <= 0.0:
		scene._chosen("pounce")
	var called := []
	var target_at := lead.position + Vector3(4.0, 0.0, 0.0)
	_market(target_at, called)
	scene.effects.arms.tests = 0
	scene.effects.arms.place(called)
	var glutton: RefCounted = lead.glutton
	lead.wish = Vector3.ZERO
	lead.is_feeding = true
	lead._gorged_left = 0.7
	Settings.leaps_break_gorge = false
	glutton.move = ""
	glutton.drawing = -1
	glutton._next = 0
	glutton._choose()
	var move_when_off: String = glutton.move
	Settings.leaps_break_gorge = true
	glutton.move = ""
	glutton.drawing = -1
	glutton._next = 0
	scene.effects.arms.tests = 0
	scene.effects.arms.place(called)
	glutton._choose()
	var move_when_on: String = glutton.move
	check(move_when_off != "pounce" and move_when_on == "pounce",
		"Fights: Pounce skips while gorging with setting off and fires with it on (off=%s, on=%s)" % [move_when_off, move_when_on])
	glutton.move = ""
	glutton.drawing = -1
	lead.is_feeding = false
	lead._gorged_left = 0.0
	for p: Variant in called:
		if is_instance_valid(p) and scene.crowd.people.has(p) and not p.infection.is_dead():
			scene.crowd.leave(p)

	# D. Abbreviated Colony count strings.
	var count_cases := [
		[999, "999"],
		[1000, "1K"],
		[1049, "1K"],
		[1100, "1.1K"],
		[9999, "9.9K"],
		[10000, "10K"],
		[1200000, "1.2M"],
	]
	var counts_ok := true
	var bad_cases: Array[String] = []
	for pair: Array in count_cases:
		var got := Woodcut.abbreviate_count(int(pair[0]))
		if got != String(pair[1]):
			counts_ok = false
			bad_cases.append("%d->%s!=%s" % [int(pair[0]), got, String(pair[1])])
	check(counts_ok, "Fights: abbreviated count strings match (%s)" % ", ".join(bad_cases))

	# Restore live scene state cleanly for the checks that follow.
	Settings.leaps_break_gorge = was_leaps
	scene._spawner._next_hunt = was_next_hunt
	vigil._last_elite = was_last_elite
	vigil._last_journeyman = was_last_jm
	vigil.target = was_target
	vigil.chest = was_chest
	vigil.bank = was_bank
	scene.director.vigilance = was_vigil
	scene.rites.paused = was_rites_paused
	lead.position = was_at
	lead.god_mode = was_god
	await wait_seconds(0.2)


## Lesser gnaws (gnaws.gd, Decision 11): a stunned boss keeps the full pile, a
## Journeyman or an Elite gets the shorter one, a cat or a townsperson the least,
## and many small meals at once stay under the cap.
func check_gnaws() -> void:
	var colony: Colony = scene._colony
	var sim: ColonySim = colony.sim
	var lead: Node3D = scene._rat
	var g: Node = colony.gnaws()
	var was_god: bool = lead.god_mode
	var was_at: Vector3 = lead.position
	var was_paused: bool = scene.rites.paused
	lead.god_mode = true
	scene.rites.paused = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.15)
	var xy: Vector2 = colony.nav.resolve_xy(Vector2(lead.position.x + 7.0, lead.position.z))
	var at := Vector3(xy.x, 0.0, xy.y)
	lead.global_position = Vector3(at.x - 2.5, lead.global_position.y, at.z)
	var ids: Array[int] = []
	for k in 48:
		var a := k * 2.39996
		var r := 0.6 + 0.04 * k
		var p_xy: Vector2 = colony.nav.resolve_xy(Vector2(at.x + cos(a) * r, at.z + sin(a) * r))
		var id: int = sim.add_rat(false, Vector3(p_xy.x, 0.0, p_xy.y))
		if id >= 0:
			ids.append(id)
	colony.settle()
	# Who stands round a body is read from the sim's last step: let it step with
	# these rats before anything falls (with no piles to wait out, nothing else does).
	await get_tree().physics_frame
	await get_tree().physics_frame
	var called := []
	# The fights before may have left their own small piles at the most the street keeps.
	_clear_street(at)
	await _gnaws_settle(g)

	# The least: a townsperson, then a cat once it lies still.
	var folk := _market(at, called)
	_gather(folk, at, true)
	_clear_street(at, folk)
	await get_tree().physics_frame
	var before: int = g.started[Gnaws.LEAST]
	var dropped: int = g.dropped
	# Where they fall: once down, a townsperson goes back to the pool.
	var fell_at: Vector3 = folk[0].position
	folk[0].infection._set_value(100.0)
	await wait_seconds(0.25)
	var pile: Dictionary = _gnaw_near(g, fell_at, Gnaws.LEAST)
	check(int(g.started[Gnaws.LEAST]) > before and int(pile.get("step", -1)) == Gnaws.LEAST and (pile.rats as Array).size() >= 5 and (pile.rats as Array).size() <= 8
		and float(Gnaws.STEPS[Gnaws.LEAST].hold) <= 0.6,
		"Gnaws: a townsperson gets the least pile, a handful of rats and a quick tug (%d rats; %d piled, %d dropped: %s)" % [(pile.get("rats", []) as Array).size(), int(g.started[Gnaws.LEAST]) - before, g.dropped - dropped, g.why_dropped])
	var prey: Node = scene.prey
	prey._flocks += 1
	await _gnaws_settle(g)
	_clear_street(at, folk)
	# The street keeps so many least piles at once: while the cat falls nobody else may
	# die of the plague and take the last of them first (anywhere in the street).
	var warded := {}
	for p: Variant in scene.crowd.people:
		if is_instance_valid(p) and not p.infection.is_dead():
			warded[p] = p.infection.ward_left
			p.infection.ward_left = INF
	var cat: Node3D = prey._put("cat", at + Vector3(0.0, 0.0, 1.0), 0.0)
	pile = {}
	dropped = g.dropped
	var carcass: Dictionary = {}
	if cat != null:
		cat.state = prey.AWAY
		cat.velocity = Vector3.ZERO
		cat.infection.bite(1000.0, 0.0)
		for f: Dictionary in prey._carcasses:
			if f.kind == "cat" and f.t == 0.0:
				carcass = f
		# Tossed, it bounces once and lies still: then the rats come.
		var waited := 0.0
		while waited < 2.0 and pile.is_empty():
			_unpick()
			await get_tree().physics_frame
			waited += get_physics_process_delta_time()
			if not carcass.is_empty() and carcass.vel == Vector3.ZERO:
				pile = _gnaw_near(g, carcass.pos, Gnaws.LEAST)
	check(int(pile.get("step", -1)) == Gnaws.LEAST and (pile.rats as Array).size() <= 8,
		"Gnaws: a cat that lies still gets the least pile (%d rats; carcass %s, %d dropped: %s)" % [(pile.get("rats", []) as Array).size(), not carcass.is_empty(), g.dropped - dropped, g.why_dropped])
	for p: Variant in warded:
		if is_instance_valid(p):
			p.infection.ward_left = warded[p]

	# The lesser: an Elite and a Journeyman.
	pile = {}
	_clear_street(at, folk)
	var trophy: RefCounted = scene.rites.roster.bring(at + Vector3(0.0, 0.0, -1.0), false)
	if trophy != null and trophy.person != null:
		var elite: Variant = trophy.person
		elite.infection.ward_left = INF
		await get_tree().physics_frame
		var elite_at: Vector3 = elite.position
		elite.infection._set_value(100.0)
		await wait_seconds(0.2)
		pile = _gnaw_near(g, elite_at, Gnaws.LESSER)
		scene.rites._unwear(trophy)
	check(int(pile.get("step", -1)) == Gnaws.LESSER and (pile.rats as Array).size() >= 10 and float(Gnaws.STEPS[Gnaws.LESSER].hold) < Gnaws.BOSS_HOLD
		and float(Gnaws.STEPS[Gnaws.LESSER].shake) < Gnaws.BOSS_SHAKE,
		"Gnaws: an Elite gets the shorter pile (%d rats)" % (pile.get("rats", []) as Array).size())
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.15)
	pile = {}
	var jm: Node3D = scene.vigil.bring_journeyman(at + Vector3(1.0, 0.0, 0.0), true, "catcher")
	if jm != null:
		await get_tree().physics_frame
		var jm_at := jm.global_position
		var inf := jm.get_node("Infection") as InfectionComponent
		inf.gain_cap = 0.0
		inf.bite(100000, 1000)
		await wait_seconds(0.3)
		pile = _gnaw_near(g, jm_at, Gnaws.LESSER)
		if is_instance_valid(jm):
			jm.remove_from_group("exterminator")
			jm.queue_free()
	check(int(pile.get("step", -1)) == Gnaws.LESSER and (pile.rats as Array).size() >= 10,
		"Gnaws: a Journeyman gets the shorter pile (%d rats)" % (pile.get("rats", []) as Array).size())

	# Reduced motion: the pile still comes, and lands without a shake.
	await _gnaws_settle(g)
	var was_calm: bool = Settings.reduce_motion
	Settings.reduce_motion = true
	var calm_jolts: int = g.jolts
	var calm_rats: int = g.gnaw(at, Gnaws.LESSER, 0.5)
	await wait_seconds(0.3)
	check(calm_rats >= 10 and g.jolts == calm_jolts and not _gnaw_near(g, at, Gnaws.LESSER).is_empty(),
		"Gnaws: in Reduced motion the pile still shows and lands without a shake (%d rats, %d jolts)" % [calm_rats, g.jolts - calm_jolts])
	Settings.reduce_motion = was_calm

	# Many small meals at once: a few piles, one jolt.
	_clear_street(at)
	await _gnaws_settle(g)
	var many := _market(at + Vector3(-2.0, 0.0, 0.0), called) + _market(at + Vector3(2.0, 0.0, 0.0), called)
	_gather(many, at, true)
	await get_tree().physics_frame
	var jolts: int = g.jolts
	var started: int = g.started[Gnaws.LEAST]
	var dead := 0
	for p: Variant in many:
		if is_instance_valid(p) and not p.infection.is_dead():
			p.infection._set_value(100.0)
			dead += 1
	var most := 0
	var rats := 0
	for i in 40:
		_unpick()
		await get_tree().physics_frame
		most = maxi(most, g.count(Gnaws.LEAST))
		rats = maxi(rats, g.drawn())
	check(dead >= 10 and int(g.started[Gnaws.LEAST]) - started >= 2 and most <= int(Gnaws.STEPS[Gnaws.LEAST].most) and rats <= Gnaws.CAP and g.jolts - jolts <= 1,
		"Gnaws: %d dying at once stay under the cap (%d piles, %d at once, %d rats, %d jolts)" % [dead, int(g.started[Gnaws.LEAST]) - started, most, rats, g.jolts - jolts])

	# The big one: a stunned boss with the Surge on him, the street about him cleared
	# (the Elite's band, the market's stragglers) so whatever piles there is his.
	_clear_street(at)
	await _gnaws_settle(g)
	var boss: Node3D = scene.call_hunter("catcher")
	var on_him := 0
	var lesser := 0
	if boss != null:
		await get_tree().physics_frame
		boss.global_position = at
		lead.global_position = Vector3(at.x - 2.6, lead.global_position.y, at.z)
		boss.infection._set_value(0.0)
		boss.has_arrived = true
		boss.raid.engaged = true
		boss.raid._break_ward()
		colony.bell_left = 2.0
		var waited := 0.0
		while waited < 1.6 and is_instance_valid(boss):
			_unpick()
			await get_tree().physics_frame
			waited += get_physics_process_delta_time()
			boss.infection._set_value(0.0)
			on_him = maxi(on_him, int(colony.query_crowd(at, 1.9).count))
			if not _gnaw_near(g, at, Gnaws.LESSER).is_empty():
				lesser += 1
		colony.bell_left = 0.0
		if is_instance_valid(boss):
			boss.raid.cancel_shrug()
			boss.is_beaten = true
			boss.remove_from_group("exterminator")
			boss.queue_free()
	check(on_him > int(Gnaws.STEPS[Gnaws.LESSER].rats) and lesser == 0,
		"Gnaws: a stunned boss still gets the full pile (%d rats on him, a lesser pile draws %d; %d frames with a lesser pile on him)" % [on_him, int(Gnaws.STEPS[Gnaws.LESSER].rats), lesser])

	for id: int in ids:
		if sim.has_rat(id):
			sim.kill_rat(id)
	colony.settle()
	for p: Variant in called:
		if is_instance_valid(p) and scene.crowd.people.has(p) and not p.infection.is_dead():
			scene.crowd.leave(p)
	await get_tree().physics_frame
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.15)
	scene.rites.paused = was_paused
	lead.position = was_at
	lead.god_mode = was_god
	await wait_seconds(0.2)


## The street's piles run out (at most three seconds), no Perk pick holding them.
func _gnaws_settle(g: Node) -> void:
	var settling := 0.0
	while settling < 3.0 and (g.count(Gnaws.LEAST) + g.count(Gnaws.LESSER) > 0 or get_tree().paused):
		_unpick()
		await get_tree().physics_frame
		settling += get_physics_process_delta_time()


## A Perk pick that came up mid-check is waved away: a paused street holds its piles.
func _unpick() -> void:
	if scene.picker.visible:
		scene.picker.select("")


## The newest gnaw pile within a metre and a half of `at` (of `step`, -1 any), or {}.
func _gnaw_near(g: Node, at: Vector3, step := -1) -> Dictionary:
	for i in range(g.piles.size() - 1, -1, -1):
		var p: Dictionary = g.piles[i]
		if (step < 0 or int(p.step) == step) and Vector2((p.at as Vector3).x - at.x, (p.at as Vector3).z - at.z).length() <= 1.5:
			return p
	return {}


## Passers-by within twelve metres of `at` sent home, but `keep`: the swarm here
## would eat them, and their piles are not the check's.
func _clear_street(at: Vector3, keep: Array = []) -> void:
	for p: Variant in scene.crowd.people.duplicate():
		if is_instance_valid(p) and not keep.has(p) and p.position.distance_to(at) < 12.0 and not p.infection.is_dead():
			scene.crowd.leave(p)


## Arsenal & Hands lane checks (Decisions 8 & 9): one pick per hand with Grasp 0,
## two picks with Grasp 1, back-to-back banked hands, Wide Hand rank 2 showing
## five cards, and the base-set Arsenal lock / unlock rules.
func check_arsenal() -> void:
	const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
	const Arsenal := preload("res://scripts/modes/endless/arsenal.gd")
	const Abominations := preload("res://scripts/modes/endless/abominations.gd")
	var lead: Node3D = scene._rat
	var picker: Control = scene.picker
	var was_god: bool = lead.god_mode
	var was_forced: Dictionary = Nest.forced.duplicate()
	var was_all_open: bool = Arsenal.all_open
	var was_banked: int = scene.banked
	var was_hands: int = scene.hands
	var was_next_hand: float = scene.next_hand
	var was_choice_after: float = scene.choice_after
	var was_picks: int = scene.hand_picks
	var was_chain: bool = scene._banked_chain
	var was_offer: String = scene.current_offer
	var was_requests: Array[String] = scene.requests.duplicate()
	var was_abom: String = scene.abomination
	var was_level: int = scene.level
	var was_blight: float = scene.blight
	var had_choice: bool = scene.effects.totals.has("choice")
	var saved_choice: Variant = scene.effects.totals.get("choice", 0.0)
	var was_prog: Dictionary = Run.mode_progress.duplicate()
	var was_bones: int = Run.bones

	lead.god_mode = true
	scene.level = maxi(scene.level, 50)
	scene.blight = 0.0
	scene.requests.clear()
	while picker.visible or get_tree().paused:
		if picker.visible and not picker.closing:
			picker.select("")
		await wait_seconds(0.15)
	scene.effects.totals.erase("choice")

	# 1. Grasp 0 grants 1 pick per hand, and two banked hands open back to back.
	Nest.forced = {}
	Arsenal.all_open = true
	check(scene.picks_per_hand() == 1, "Arsenal: Grasp 0 grants 1 pick per hand (%d)" % scene.picks_per_hand())
	scene.banked = 2
	scene._banked_chain = false
	scene.choice_after = 0.0
	scene.next_hand = scene.director.elapsed - 0.1
	var t0 := Run.now_ms()
	while not picker.visible and Run.now_ms() - t0 < 8000:
		await get_tree().process_frame
	var h1_ok: bool = picker.visible and picker.picks == 1 and scene.hand_picks == 1 and picker.offers.size() == 3 and scene.banked == 1 and scene._banked_chain
	if picker.visible and not picker.offers.is_empty():
		var first_id: String = (picker.offers[0] as PerkDef).id
		picker.select(first_id)
	t0 = Run.now_ms()
	while picker.visible and Run.now_ms() - t0 < 1500:
		await get_tree().process_frame
	# The second banked hand opens automatically after the short beat.
	t0 = Run.now_ms()
	while not picker.visible and Run.now_ms() - t0 < 8000:
		await get_tree().process_frame
	var h2_ok: bool = picker.visible and picker.picks == 1 and scene.hand_picks == 1 and picker.offers.size() == 3 and scene.banked == 0 and not scene._banked_chain
	check(h1_ok and h2_ok, "Arsenal: two banked hands open back to back as 1-of-3 with Grasp 0 (h1=%s h2=%s)" % [h1_ok, h2_ok])
	if picker.visible and not picker.offers.is_empty():
		var second_id: String = (picker.offers[0] as PerkDef).id
		picker.select(second_id)
	t0 = Run.now_ms()
	while picker.visible and Run.now_ms() - t0 < 1500:
		await get_tree().process_frame
	await wait_seconds(0.45)
	check(not picker.visible and scene.next_hand > scene.director.elapsed + 10.0,
		"Arsenal: after banked hands drain, the next hand waits HAND_GAP")

	# 2. Grasp 1 grants 2 picks from one hand.
	Nest.forced = {"grasp": 1}
	check(scene.picks_per_hand() == 2, "Arsenal: Grasp 1 grants 2 picks per hand (%d)" % scene.picks_per_hand())
	scene.banked = 2
	scene._banked_chain = false
	scene.choice_after = 0.0
	scene.next_hand = scene.director.elapsed - 0.1
	t0 = Run.now_ms()
	while not picker.visible and Run.now_ms() - t0 < 8000:
		await get_tree().process_frame
	var g1_ok: bool = picker.visible and picker.picks == 2 and scene.hand_picks == 2 and scene.banked == 0
	check(g1_ok, "Arsenal: Grasp 1 opens a 2-pick hand from 2 banked levels")
	if picker.visible and picker.offers.size() >= 2:
		var pick_a: String = (picker.offers[0] as PerkDef).id
		picker.select(pick_a)
		if picker.visible and not picker.offers.is_empty():
			var pick_b: String = (picker.offers[0] as PerkDef).id
			picker.select(pick_b)
	elif picker.visible:
		picker.select("")
	t0 = Run.now_ms()
	while picker.visible and Run.now_ms() - t0 < 1500:
		await get_tree().process_frame

	# 3. Wide Hand rank 2 shows five cards and never exceeds the five-card cap.
	scene.next_hand = INF
	scene._banked_chain = false
	Nest.forced = {"wide_hand": 2}
	scene.hand_picks = 1
	scene.current_offer = "Blight 10"
	var h_wide2: Array = scene.deal()
	scene.effects.totals["choice"] = 1.0
	var h_wide2_cap: Array = scene.deal()
	scene.effects.totals.erase("choice")
	check(h_wide2.size() == 5 and h_wide2_cap.size() == 5,
		"Arsenal: Wide Hand rank 2 deals five cards and respects the five-card cap (%d, %d)" % [h_wide2.size(), h_wide2_cap.size()])

	# 4. Base-set Arsenal rules: locked Abominations never wake (Evolutions still work),
	#    locked moves, Breed Perks and locked rare Perks are never offered, and buying opens them.
	Nest.forced = {}
	Arsenal.all_open = false
	Run.mode_progress = {}
	var base_rows: Array = Abominations.rows(scene.perks)
	var base_forms := {}
	for key: String in base_rows:
		base_forms[Abominations.form_of(key)] = true
	var forms_ok := true
	for f: String in Arsenal.BASE_ABOMINATIONS:
		forms_ok = forms_ok and base_forms.has(f)
	for f: String in Arsenal.LOCKED_ABOMINATIONS:
		forms_ok = forms_ok and not base_forms.has(f)
	check(forms_ok, "Arsenal: base set leaves only the six starting Abominations in rows()")

	# Live Awakening test: Great Crow (crow_call + crow_peck) is locked, so its pair
	# wakes both Evolutions on their own without waking the Abomination.
	scene.abomination = ""
	for weapon_id: String in ["crow_call", "crow_peck"]:
		var wp: PerkDef = scene.perks[weapon_id]
		while int(scene.stacks.get(weapon_id, 0)) < wp.max_stacks:
			scene.grant_perk(weapon_id)
		if not scene.stacks.has(wp.partner):
			scene.grant_perk(wp.partner)
	check(scene.evolved.has("crow_call") and scene.evolved.has("crow_peck") and scene.abomination == "",
		"Arsenal: locked Abomination does not wake from its pair while both Evolutions work on their own")

	var march_def: PerkDef = scene.perks["march"]
	var runner_def: PerkDef = scene.perks["runner"]
	var danse_held := {
		"march": march_def.max_stacks, march_def.partner: 1,
		"runner": runner_def.max_stacks, runner_def.partner: 1,
	}
	var danse_prog: Dictionary = Abominations.progress("march", scene.perks, scene.recipes, danse_held)
	var danse_paths: Array = danse_prog.get("abominations", [])
	var danse_excluded: bool = not Abominations.wakes(scene.perks, danse_held) and danse_paths.all(func(p: Dictionary) -> bool: return String(p.id) != "danse")
	check(danse_excluded, "Arsenal: The Black Mother is absent from wakes() and progress() until bought")

	# Movement hand under base set offers only Scurry, Tail Swing and Pack Leap.
	scene.rites.movement.offer()
	var move_ids: Array[String] = []
	for card: PerkDef in picker.offers:
		move_ids.append(card.id)
	var moves_ok: bool = move_ids.size() == 3
	for mid: String in move_ids:
		moves_ok = moves_ok and Arsenal.BASE_MOVES.has(mid) and not Arsenal.LOCKED_MOVES.has(mid)
	check(moves_ok, "Arsenal: base-set Movement hand offers only Scurry, Tail Swing and Pack Leap (%s)" % [move_ids])
	scene.rites.asking = "movement"
	picker.select("")
	t0 = Run.now_ms()
	while picker.visible and Run.now_ms() - t0 < 1500:
		await get_tree().process_frame

	# Dealer pool under base set excludes all locked Breed Perks and locked rare Perks.
	var saved_stacks: Dictionary = scene.stacks.duplicate()
	var saved_burnt: Dictionary = scene.burnt.duplicate()
	var saved_elapsed: float = scene.director.elapsed
	scene.stacks = {"lash": 1}
	scene.burnt = {}
	scene.director.elapsed = 240.0
	var base_pool: Array = scene.shuffled(func(_p: PerkDef) -> bool: return true)
	var pool_ids := {}
	for entry: Array in base_pool:
		pool_ids[(entry[1] as PerkDef).id] = true
	var locked_hidden := true
	for pid: String in Arsenal.LOCKED_BREEDS + Arsenal.LOCKED_RARES:
		locked_hidden = locked_hidden and not pool_ids.has(pid)
	check(locked_hidden, "Arsenal: no locked Breed Perk or locked rare Perk is offered under the base set")

	# Buying unlocks through Nest.buy() opens them immediately.
	Run.bones = 10000
	var bought_bloaters: bool = Nest.buy("magnet") and Nest.buy("unlock_bloaters")
	var bought_danse: bool = Nest.buy("unlock_danse")
	var bought_burrow: bool = Nest.buy("max_health") and Nest.buy("unlock_burrow")
	var unlocked_pool: Array = scene.shuffled(func(_p: PerkDef) -> bool: return true)
	var has_bloaters: bool = unlocked_pool.any(func(entry: Array) -> bool: return (entry[1] as PerkDef).id == "bloaters")
	var danse_now_wakes: bool = Arsenal.open("danse") and Abominations.wakes(scene.perks, danse_held)
	var burrow_now_open: bool = Arsenal.open("burrow")
	check(bought_bloaters and has_bloaters and bought_danse and danse_now_wakes and bought_burrow and burrow_now_open,
		"Arsenal: buying unlocks opens Bloaters, The Black Mother and Burrow")

	# Restore live scene and disposable save cleanly.
	scene.stacks = saved_stacks
	scene.burnt = saved_burnt
	scene.director.elapsed = saved_elapsed
	scene.abomination = was_abom
	scene.level = was_level
	scene.blight = was_blight
	Run.mode_progress = was_prog
	Run.bones = was_bones
	Run.save_run()
	Nest.forced = was_forced
	Arsenal.all_open = was_all_open
	scene.banked = was_banked
	scene.hands = was_hands
	scene.next_hand = was_next_hand
	scene.choice_after = was_choice_after
	scene.hand_picks = was_picks
	scene._banked_chain = was_chain
	scene.current_offer = was_offer
	scene.requests = was_requests
	if had_choice:
		scene.effects.totals["choice"] = saved_choice
	else:
		scene.effects.totals.erase("choice")
	lead.god_mode = was_god
	await wait_seconds(0.2)


## Screen-wide charged blows for the three street Church foes (church/great_blow.gd,
## Decision 10): each charges before striking, reaches at least the view's
## half-diagonal, spares rats in its dodge, sears rats on its shape up to the
## 12% cap and no further, and never casts while open (or within 6 s of a shrug).
func check_great_blows() -> void:
	var church: Node = scene.church
	var colony: Colony = scene._colony
	var sim: ColonySim = colony.sim
	var lead: Node3D = scene._rat
	var was_god: bool = lead.god_mode
	var was_at: Vector3 = lead.position
	var was_next_hand: float = scene.next_hand
	var was_rites_paused: bool = scene.rites.paused
	lead.god_mode = true
	scene.next_hand = INF
	scene.rites.paused = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.15)
	for enc: Node in church.active.values():
		if is_instance_valid(enc):
			enc.call("hush")
			enc.set("done", true)
			enc.queue_free()
	church.active.clear()
	for enc: Node in church.going:
		if is_instance_valid(enc):
			enc.call("hush")
			enc.set("done", true)
			enc.queue_free()
	church.going.clear()
	church.page._due.clear()
	if church.page.visible or church.page.modal:
		church.page._dismiss()
	await get_tree().physics_frame
	await get_tree().physics_frame

	var find_walkable := func(origin_pt: Vector3, dirs: Array[Vector3], r_min: float, r_max: float) -> Vector3:
		for d: Vector3 in dirs:
			var unit: Vector3 = Vector3(d.x, 0.0, d.z).normalized()
			for step_i in 10:
				var r: float = lerpf(r_min, r_max, float(step_i) / 9.0)
				var cand: Vector3 = origin_pt + unit * r
				if colony.nav == null or not colony.nav.is_blocked_xy(cand.x, cand.z):
					return cand
		return origin_pt + dirs[0].normalized() * r_min

	var kinds: Array[String] = ["reliquary", "inquisitor", "bell"]
	for kind: String in kinds:
		if scene.picker.visible and not scene.picker.closing:
			scene.picker.select("")
		church.spawn(kind)
		church.page._due.clear()
		if church.page.visible or church.page.modal:
			church.page._dismiss()
		var foe: Node3D = church.active.get(kind) as Node3D
		check(foe != null and foe.get("great") != null, "Great blow (%s): spawned with GreatBlow" % kind)
		if foe == null or foe.get("great") == null:
			continue
		var gb: GreatBlowScript = foe.get("great") as GreatBlowScript
		# Move Lead Rat beside the foe inside its cleared Square so the view frames them cleanly.
		var near_xy: Vector2 = colony.nav.resolve_xy(Vector2(foe.position.x - 6.0, foe.position.z))
		lead.global_position = Vector3(near_xy.x, lead.global_position.y, near_xy.y)
		lead.velocity = Vector3.ZERO
		if scene._camera != null and scene._camera.has_method("snap"):
			scene._camera.call("snap")
		await get_tree().physics_frame
		await get_tree().physics_frame

		# 1. Never cast while open to bites (or exhausted), and never within 6 s after a shrug.
		var casts_before_open: int = gb.casts
		gb.cool = 0.0
		gb.shrug_cool = 0.0
		if kind == "reliquary":
			foe.raid.exhausted = 2.0
		elif kind == "inquisitor":
			foe.state = foe.OPEN
			foe.left = 2.0
		else:
			foe.state = foe.HANGING
			foe.left = 2.0
		var blocked_while_open: bool = gb.blocked() and not gb.ready() and not gb.begin_charge(foe.position)
		for _f in 6:
			await get_tree().physics_frame
		check(blocked_while_open and gb.casts == casts_before_open and not gb.active(),
			"Great blow (%s): never cast while open (blocked=%s, casts=%d->%d, active=%s)" % [kind, blocked_while_open, casts_before_open, gb.casts, gb.active()])
		if kind == "reliquary":
			foe.raid.exhausted = 0.0
			foe.state = foe.WALK
			foe.left = 10.0
		elif kind == "inquisitor":
			foe.state = foe.STALK
			foe.left = 10.0
		else:
			foe.state = foe.ROLL
			foe.left = 10.0
		gb.cool = 0.0
		gb.shrug_cool = GreatBlowScript.SHRUG_GRACE
		var blocked_after_shrug: bool = gb.blocked() and not gb.ready()
		check(blocked_after_shrug, "Great blow (%s): blocked within 6 s after a shrug" % kind)

		# 2. Allow cast: verify it charges before it strikes, and reach >= view half-diagonal.
		gb.shrug_cool = 0.0
		gb.cool = 0.0
		var t0: int = Run.now_ms()
		# A big Colony bites it up to its Ward in a moment; the Ward would hold the blow, so keep it unbitten here.
		var meter: InfectionComponent = foe.raid.meter as InfectionComponent
		while is_instance_valid(foe) and not gb.charging() and Run.now_ms() - t0 < 5000:
			if meter:
				meter._set_value(0.0)
			await get_tree().physics_frame
		var saw_charge: bool = is_instance_valid(foe) and gb.charging() and gb.strikes == 0
		var charged_reach: float = gb.reach if is_instance_valid(foe) else 0.0
		var half_diag: float = GreatBlowScript.view_half_diagonal(scene)
		# The charge must move on; a hand or a page that pauses the town is closed while it does.
		t0 = Run.now_ms()
		var paused_seen := false
		while is_instance_valid(foe) and gb.charging() and gb.charge_progress() <= 0.0 and Run.now_ms() - t0 < 1500:
			if meter:
				meter._set_value(0.0)
			if get_tree().paused:
				paused_seen = true
				if scene.picker.visible and not scene.picker.closing:
					scene.picker.select("")
				if church.page.visible or church.page.modal:
					church.page._dismiss()
			await get_tree().physics_frame
		saw_charge = saw_charge and is_instance_valid(foe) and gb.charging() and gb.strikes == 0 and gb.charge_progress() > 0.0
		check(saw_charge, "Great blow (%s): charges before it strikes (phase=%d, strikes=%d, prog=%.3f, ward %s, exhausted %.2f, paused %s/%s, ended %s, ours %s, held %s, scale %.2f)" % [kind, gb.phase, gb.strikes, gb.charge_progress(), foe.raid.active, foe.raid.exhausted, paused_seen, get_tree().paused, scene.director.has_ended(), church.active.get(kind) == foe, church._held(kind, foe), Engine.time_scale])
		check(charged_reach >= half_diag, "Great blow (%s): reach %.1f m >= view half-diagonal %.1f m" % [kind, charged_reach, half_diag])

		# 3. Wait until just before strike, then place dodge rats and shape rats.
		t0 = Run.now_ms()
		while is_instance_valid(foe) and gb.charging() and gb.charge_left() > 0.12 and Run.now_ms() - t0 < 6000:
			if meter:
				meter._set_value(0.0)
			await get_tree().physics_frame
		var shape_pt := Vector3.ZERO
		var dodge_pt := Vector3.ZERO
		var strike_wait_s := 0.45
		if kind == "reliquary":
			var arm_a: float = float(foe.get("_great_angle"))
			var spin_dir: float = float(foe.get("_great_spin"))
			var arm_dirs: Array[Vector3] = []
			var safe_dirs: Array[Vector3] = []
			for k in 3:
				var aa: float = arm_a + TAU * float(k) / 3.0
				arm_dirs.append(Vector3(cos(aa), 0.0, sin(aa)))
				var sa: float = aa + PI / 3.0 + spin_dir * 0.35
				safe_dirs.append(Vector3(cos(sa), 0.0, sin(sa)))
			shape_pt = find_walkable.call(foe.position, arm_dirs, 9.5, 16.0)
			dodge_pt = find_walkable.call(foe.position, safe_dirs, 10.5, 16.5)
		elif kind == "inquisitor":
			var c_at: Vector3 = foe.get("_great_at") as Vector3
			var c_dir: Vector3 = foe.get("_great_dir") as Vector3
			var c_side := Vector3(-c_dir.z, 0.0, c_dir.x)
			var arm_dirs: Array[Vector3] = [c_dir, -c_dir, c_side, -c_side]
			var safe_dirs: Array[Vector3] = [c_dir + c_side, c_dir - c_side, -c_dir + c_side, -c_dir - c_side]
			shape_pt = find_walkable.call(c_at, arm_dirs, 9.0, 16.0)
			dodge_pt = find_walkable.call(c_at, safe_dirs, 10.5, 16.5)
		else:
			var b_at: Vector3 = foe.get("_great_at") as Vector3
			var g_arr: Array = foe.get("_great_gaps") as Array
			var gap_a: float = (g_arr[0] as Vector4).x
			var hit_a: float = gap_a + PI
			var hit_dirs: Array[Vector3] = [
				Vector3(cos(hit_a), 0.0, sin(hit_a)),
				Vector3(cos(hit_a + 0.5), 0.0, sin(hit_a + 0.5)),
				Vector3(cos(hit_a - 0.5), 0.0, sin(hit_a - 0.5)),
			]
			var safe_dirs: Array[Vector3] = [Vector3(cos(gap_a), 0.0, sin(gap_a))]
			shape_pt = find_walkable.call(b_at, hit_dirs, 9.0, 14.0)
			dodge_pt = find_walkable.call(b_at, safe_dirs, 9.0, 14.0)
			var far_r: float = maxf(b_at.distance_to(shape_pt), b_at.distance_to(dodge_pt))
			strike_wait_s = (far_r + 3.0) / float(foe.GREAT_SPEED) + 0.15

		# Keep nearby Crowd townsfolk clear of the test spots so only the blow acts on test rats.
		for p in scene.crowd.people:
			if is_instance_valid(p):
				if p.position.distance_squared_to(dodge_pt) < 64.0 or p.position.distance_squared_to(shape_pt) < 64.0:
					p.position += Vector3(24.0, 0.0, 0.0)

		# Move Lead Rat and all pre-existing followers into the dodge so only shape_ids stand on the shape.
		lead.global_position = Vector3(dodge_pt.x, lead.global_position.y, dodge_pt.z)
		lead.velocity = Vector3.ZERO
		# Sewer Kings grown earlier in the run would stand in that pile too. A King shoves
		# each smaller rat in its body a good part of the way out of it every frame, and
		# with all the Colony's Kings held on the one spot the shoves add up to metres: the
		# dodge's rats are thrown out of it, into the blow. So the Kings go before the blow.
		for existing_id: int in sim.rat_ids():
			if int(sim.rat_info(existing_id).get("grown", 0)) > 0:
				sim.kill_rat(existing_id)
		var other_ids: PackedInt32Array = sim.rat_ids()
		for existing_id: int in other_ids:
			sim.set_rat_position(existing_id, dodge_pt)
		var existing_n: int = colony.adult_count + colony.pup_count
		var want_dodge: int = 20
		var want_shape: int = maxi(36, ceili(float(existing_n + want_dodge) * 0.20) + 12)
		var dodge_ids: Array[int] = []
		var shape_ids: Array[int] = []
		for _i in want_dodge:
			var rid: int = sim.add_rat(false, dodge_pt, 0)
			if rid >= 0:
				dodge_ids.append(rid)
		for _i in want_shape:
			var rid: int = sim.add_rat(false, shape_pt, 0)
			if rid >= 0:
				shape_ids.append(rid)
		colony.settle()
		colony._emit_counts_changed()
		var expected_before: int = foe.colony_size()
		var expected_cap: int = GreatBlowScript.max_seared(expected_before)
		check(shape_ids.size() > expected_cap and expected_cap > 0,
			"Great blow (%s): test setup has %d shape rats > cap %d (colony=%d)" % [kind, shape_ids.size(), expected_cap, expected_before])

		var struck_elapsed := 0.0
		t0 = Run.now_ms()
		while is_instance_valid(foe) and Run.now_ms() - t0 < 5000:
			for existing_id: int in other_ids:
				if sim.has_rat(existing_id):
					sim.set_rat_position(existing_id, dodge_pt)
			for id: int in dodge_ids:
				if sim.has_rat(id):
					sim.set_rat_position(id, dodge_pt)
			for id: int in shape_ids:
				if sim.has_rat(id):
					sim.set_rat_position(id, shape_pt)
			if meter and is_instance_valid(foe):
				meter._set_value(0.0)
			# Only the blow may act on the test rats: the Crowd is kept clear above, and
			# the escort's pikes and censers hold their swings (each one kills a rat at his hem).
			if is_instance_valid(foe):
				for s: Node3D in foe.get("souls"):
					if is_instance_valid(s):
						s.set("t", 0.0)
			await get_tree().physics_frame
			if gb.strikes > 0:
				struck_elapsed += get_physics_process_delta_time()
				if struck_elapsed >= strike_wait_s:
					break
		var dodge_alive := 0
		for id: int in dodge_ids:
			if sim.has_rat(id):
				dodge_alive += 1
		var shape_alive := 0
		for id: int in shape_ids:
			if sim.has_rat(id):
				shape_alive += 1
		var shape_killed: int = shape_ids.size() - shape_alive
		var cap_used: int = gb.last_cap
		var seared_used: int = gb.last_seared
		check(gb.strikes == 1 and dodge_alive == dodge_ids.size(),
			"Great blow (%s): rats in dodge survive (%d/%d alive, strikes=%d)" % [kind, dodge_alive, dodge_ids.size(), gb.strikes])
		check(seared_used > 0 and seared_used == cap_used and cap_used == GreatBlowScript.max_seared(gb.before)
			and shape_killed > 0 and shape_killed <= cap_used and shape_alive > 0,
			"Great blow (%s): rats on shape seared up to cap and no further (seared=%d, killed=%d, cap=%d of %d, survived=%d)" % [kind, seared_used, shape_killed, cap_used, gb.before, shape_alive])

		for id: int in dodge_ids:
			if sim.has_rat(id):
				sim.kill_rat(id)
		for id: int in shape_ids:
			if sim.has_rat(id):
				sim.kill_rat(id)
		colony.settle()
		colony._emit_counts_changed()
		if is_instance_valid(foe):
			foe.call("hush")
			church.active.erase(kind)
			foe.queue_free()
		church.light.clear()
		church.page._due.clear()
		if church.page.visible or church.page.modal:
			church.page._dismiss()
		await get_tree().physics_frame
		await get_tree().physics_frame

	scene.rites.paused = was_rites_paused
	scene.next_hand = was_next_hand
	lead.position = was_at
	lead.god_mode = was_god
	await get_tree().physics_frame


## The Breeds (breeds.gd, docs/adr/0009): a Breed's Perk shifts births its way,
## the sim rolls births to the shares, a Sewer Brute takes several blows, and each
## Breed does its one thing in the street.
func check_breeds() -> void:
	const Breeds := preload("res://scripts/modes/endless/breeds.gd")
	var breeds: Node = scene.effects.breeds
	var colony: Colony = scene._colony
	var sim: ColonySim = colony.sim
	var lead: Node3D = scene._rat
	var was_god: bool = lead.god_mode
	var was_at: Vector3 = lead.position
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.2)
	# The shares: 15% a stack, seven at most, past a whole in proportion.
	var one := Breeds.shares(PackedInt32Array([0, 1, 0, 0, 0]))
	var full := Breeds.shares(PackedInt32Array([0, 0, 0, 0, 9]))
	var two := Breeds.shares(PackedInt32Array([0, 7, 0, 0, 7]))
	check(is_equal_approx(one[0], 0.85) and is_equal_approx(one[1], 0.15) and is_equal_approx(full[4], 1.0) and full[0] == 0.0
		and is_equal_approx(two[1], 0.5) and is_equal_approx(two[4], 0.5), "Breeds: 15%% of births a stack, shared past a whole (%s %s %s)" % [one, full, two])
	# The sim rolls every birth to them.
	var lab := ColonySim.new()
	lab.configure(Breeds.stats())
	lab.configure({"breed_shares": Breeds.shares(PackedInt32Array([0, 2, 0, 0, 4]))})
	for i in 2000:
		lab.add_rat(true, Vector3(i % 50, 0, floori(i / 50.0)) * 0.4)
	var rolled: PackedInt32Array = lab.breed_counts()
	check(absf(rolled[0] / 2000.0 - 0.1) < 0.03 and absf(rolled[1] / 2000.0 - 0.3) < 0.04 and absf(rolled[4] / 2000.0 - 0.6) < 0.04
		and rolled[2] == 0 and rolled[3] == 0, "Breeds: the sim rolls births to the shares (%s)" % [rolled])
	# No Breed is born before its Perk; one stack each brings all four in.
	var counts: PackedInt32Array = breeds.counts()
	var unearned := false
	for b in range(1, Breeds.COUNT):
		unearned = unearned or (counts[b] > 0 and int(scene.stacks.get(Breeds.PERKS[b], 0)) == 0)
	check(not unearned, "Breeds: none is born before its Perk (%s)" % [counts])
	for b in range(1, Breeds.COUNT):
		if not scene.stacks.has(Breeds.PERKS[b]):
			scene._chosen(Breeds.PERKS[b])
	var held: PackedInt32Array = breeds.stacks
	check(held[1] >= 1 and held[2] >= 1 and held[3] >= 1 and held[4] >= 1, "Breeds: their Perks are held (%s)" % [held])
	var born: Array[int] = []
	for i in 120:
		var id: int = colony.spawn_adult(lead.position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))
		if id >= 0:
			born.append(id)
	var after: PackedInt32Array = breeds.counts()
	var each := true
	for b in range(1, Breeds.COUNT):
		each = each and after[b] - counts[b] >= 4
	check(born.size() >= 100 and each and after[0] - counts[0] < born.size() * 0.75, "Breeds: births follow their Perks (%s to %s)" % [counts, after])
	for id in born:
		if sim.has_rat(id):
			sim.set_rat_breed(id, Breeds.PLAIN)
			sim.kill_rat(id)
	colony.settle()
	# A Sewer Brute takes three times the blows a plain Adult does.
	var spot := lead.position + Vector3(2, 0, 0)
	var brute := sim.add_rat(false, spot, Breeds.BRUTE)
	var plain := sim.add_rat(false, spot, Breeds.PLAIN)
	var plain_blows := 0
	while sim.has_rat(plain) and plain_blows < 20:
		sim.damage_rat(plain, 1.0)
		plain_blows += 1
	var brute_blows := 0
	while sim.has_rat(brute) and brute_blows < 40:
		sim.damage_rat(brute, 1.0)
		brute_blows += 1
	check(brute_blows == 3 * plain_blows, "Breeds: a Sewer Brute takes %d blows to a plain Adult's %d" % [brute_blows, plain_blows])
	# Each does its thing beside someone in the street.
	var victim := _living_person() as Person
	check(victim != null, "Breeds: someone in the street")
	if victim == null:
		lead.god_mode = was_god
		return
	lead.position = victim.position + Vector3(4, 0, 0)
	await wait_seconds(0.4)
	# The street can empty while the Colony feeds: then a few come to market.
	var called := []
	victim = _breeds_victim(lead.position, called)
	check(victim != null, "Breeds: someone by the Lead Rat")
	if victim == null:
		lead.position = was_at
		lead.god_mode = was_god
		return
	var shot: float = victim.infection.value
	var bursts: int = breeds.bursts
	var hits: int = breeds.burst_hits
	var bloater := sim.add_rat(false, victim.position + Vector3(0.6, 0, 0), Breeds.BLOATER)
	sim.kill_rat(bloater)
	await wait_seconds(0.5)
	check(breeds.bursts == bursts + 1 and breeds.burst_hits == hits + 1 and (victim.infection.value > shot or victim.infection.is_dead()),
		"Breeds: a Bloater bursts when it dies, and Infects whoever stands by (%d bursts, %.1f to %.1f)" % [breeds.bursts - bursts, shot, victim.infection.value])
	victim = _breeds_victim(lead.position, called)
	if victim != null:
		var clouds: int = breeds.clouds
		var cloud_hits: int = breeds.cloud_hits
		shot = victim.infection.value
		colony.breed_bit.emit(Breeds.BEARER, victim.get_instance_id(), victim.position, Vector3.FORWARD)
		await wait_seconds(1.2)
		check(breeds.clouds == clouds + 1 and breeds.cloud_hits >= cloud_hits + 1 and (victim.infection.value > shot or victim.infection.is_dead()),
			"Breeds: a Plague-bearer's Bite leaves a cloud of Infection (%d ticks reached)" % (breeds.cloud_hits - cloud_hits))
	victim = _breeds_victim(lead.position, called)
	if victim != null:
		var knocks: int = breeds.knocks
		await get_tree().physics_frame
		colony.breed_bit.emit(Breeds.BRUTE, victim.get_instance_id(), victim.position, Vector3.FORWARD)
		check(breeds.knocks > knocks and victim.state == Person.REEL, "Breeds: a Sewer Brute's Bite knocks people down")
	await wait_seconds(1.6)
	victim = _breeds_victim(lead.position, called)
	if victim != null and victim.state != Person.REEL:
		var drags: int = breeds.drags
		var was: Vector3 = victim.position
		# Bitten from the Lead Rat's side, where the street is open: dragged that way.
		var way := Vector3(lead.position.x - was.x, 0.0, lead.position.z - was.z)
		way = way.normalized() if way.length_squared() > 0.01 else Vector3.BACK
		colony.breed_bit.emit(Breeds.RUNNER, victim.get_instance_id(), victim.position, -way)
		# Thrown toward the Runner at once (what the crowd does with them after,
		# among the Brutes' knocks and the press of the market, is the crowd's).
		var pull := victim.velocity.dot(way)
		check(breeds.drags == drags + 1 and victim.state == Person.REEL and pull > 1.0,
			"Breeds: a Runner's Bite drags its victim down toward it (%d drags, state %d, %.2f m/s)" % [breeds.drags - drags, victim.state, pull])
		await wait_seconds(0.25)
	# Runners dart ahead at people near the Lead Rat, and their real Bites land.
	victim = _breeds_victim(lead.position, called)
	if victim != null:
		lead.position = victim.position + Vector3(5, 0, 0)
	var darts: int = sim.darts()
	var runners: Array[int] = []
	for i in 16:
		runners.append(sim.add_rat(false, lead.position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)), Breeds.RUNNER))
	var waited := 0.0
	while sim.darts() == darts and waited < 4.0:
		await wait_seconds(0.25)
		waited += 0.25
	check(sim.darts() > darts, "Breeds: Runners dart at people near the Lead Rat (%d darts)" % (sim.darts() - darts))
	for id in runners:
		if sim.has_rat(id):
			sim.kill_rat(id)
	colony.settle()
	for p: Variant in called:
		if is_instance_valid(p) and scene.crowd.people.has(p) and not p.infection.is_dead():
			scene.crowd.leave(p)
	lead.position = was_at
	lead.god_mode = was_god
	await wait_seconds(0.3)


## The Breeds' Evolutions (breeds.gd, Decision 11): each is offered when its pair
## is held (a leaf that wakes it says so, and Miasma still wakes Second Breath),
## wakes through the hand, and does its one thing.
func check_evolutions() -> void:
	const Breeds := preload("res://scripts/modes/endless/breeds.gd")
	var breeds: Node = scene.effects.breeds
	var colony: Colony = scene._colony
	var sim: ColonySim = colony.sim
	var lead: Node3D = scene._rat
	var was_god: bool = lead.god_mode
	var was_at: Vector3 = lead.position
	lead.god_mode = true
	while scene.picker.visible or get_tree().paused:
		if scene.picker.visible:
			scene.picker.select("")
		await wait_seconds(0.2)
	# Offered: a leaf whose next stack wakes it says so, from either half. Miasma is
	# half of two recipes, and wakes the one whose other half is held.
	var wakes := func(id: String, held: Dictionary) -> String:
		scene.picker.present([scene.perks[id]], held, "Blight", 0, 0, scene.recipes, scene.perks)
		var said: String = scene.picker.buttons[0].accessibility_name if not scene.picker.buttons.is_empty() else ""
		scene.picker.select("")
		return said
	var titles := {}
	for name: String in Breeds.EVOLUTIONS:
		var entry: Array = Breeds.EVOLUTIONS[name]
		var base: PerkDef = scene.perks[Breeds.PERKS[int(entry[0])]]
		titles[name] = base.evolution
		var from_base: String = wakes.call(base.id, {base.id: base.max_stacks - 1, entry[1]: 1})
		var from_partner: String = wakes.call(entry[1], {base.id: base.max_stacks})
		check(base.partner == entry[1] and base.evolved_hook == entry[2] and ("Awakens " + base.evolution) in from_base and ("Awakens " + base.evolution) in from_partner,
			"Evolutions: %s is offered from either half (%s | %s)" % [base.evolution, from_base.right(60), from_partner.right(60)])
	await wait_seconds(0.3)
	check(("Awakens " + scene.perks.miasma.evolution) in wakes.call("miasma", {"miasma": 1, "wisp": 1})
		and PerkDef.recipes_in(scene.recipes, "miasma").size() == 2, "Evolutions: Miasma still wakes Second Breath, and is half of Black Fog too")
	await wait_seconds(0.3)
	# They wake through the hand, as any Evolution does.
	var seen := []
	var heard := func(kind: String, title: String, _text: String) -> void: seen.append([kind, title])
	scene.awakened.connect(heard)
	for name: String in Breeds.EVOLUTIONS:
		var entry: Array = Breeds.EVOLUTIONS[name]
		var base: String = Breeds.PERKS[int(entry[0])]
		while int(scene.stacks.get(base, 0)) < Breeds.MOST:
			scene._chosen(base)
		if not scene.stacks.has(entry[1]):
			scene._chosen(entry[1])
	scene.awakened.disconnect(heard)
	var woke := true
	for name: String in Breeds.EVOLUTIONS:
		woke = woke and breeds.awake.has(Breeds.EVOLUTIONS[name][2]) and seen.has(["Evolution", titles[name]])
	check(woke, "Evolutions: all four wake when their pairs are held (%s; %s)" % [breeds.awake.keys(), seen])
	var called := []
	var market := lead.position + Vector3(0, 0, 3)
	var victim := _breeds_victim(market, called)
	check(victim != null, "Evolutions: someone in the street")
	if victim == null:
		lead.god_mode = was_god
		return
	lead.position = victim.position + Vector3(3, 0, 0)
	await wait_seconds(0.3)
	# Street checks that found someone to try (each needs a person standing).
	var ran := 0
	# The Swollen Dead: a Bloater's burst throws whom it kills, and the body bursts again where it lands.
	victim = _breeds_victim(lead.position, called)
	if victim != null:
		await get_tree().physics_frame
		if not is_instance_valid(victim) or victim.infection.is_dead():
			victim = _breeds_victim(lead.position, called)
	if victim != null:
		var links: int = breeds.links
		var thrown: int = breeds.thrown
		# In the weapons' reach at once (one just come to market is not yet).
		scene.effects.arms.place([victim])
		# A Bloater's burst beside them, first in the queue (the street's own may be long).
		# It fires at once, before any Bite of the swarm's can take the victim first.
		victim.infection._set_value(99.5)
		breeds._bursts.push_front({"pos": victim.position + Vector3(0.5, 0, 0), "due": 0.0, "gen": 0})
		breeds._tick_bursts()
		await wait_seconds(1.5)
		ran += 1
		check(breeds.thrown > thrown and breeds.links > links and breeds.longest <= Breeds.SWELL_LINKS,
			"Evolutions: the Swollen Dead are thrown and burst where they land (%d thrown, %d bursts, longest %d)" % [breeds.thrown - thrown, breeds.links - links, breeds.longest])
	# Black Fog: the Bearers' Bites join into one fog, and whoever stands in it sickens.
	victim = _breeds_victim(lead.position, called)
	if victim != null:
		# A band come to market round the bitten, in the weapons' reach at once.
		var folk := _market(victim.position, called)
		await get_tree().physics_frame
		if is_instance_valid(victim) and not victim.infection.is_dead():
			folk.append(victim)
		else:
			victim = folk[0]
		_gather(folk, victim.position, false)
		var ticks: int = breeds.fog_ticks
		var clouds: int = breeds.clouds
		var shot: float = victim.infection.value if not victim.infection.is_dead() else 0.0
		var patches: int = breeds.fog().size()
		for i in 4:
			colony.breed_bit.emit(Breeds.BEARER, victim.get_instance_id(), victim.position + Vector3(0.3 * i, 0, 0), Vector3.FORWARD)
		var grown: bool = breeds.fog().size() <= patches + 1 and breeds.fog().any(func(p: Dictionary) -> bool: return float(p.r) > Breeds.FOG_FIRST)
		var people: int = breeds.fog_people
		# Held standing (the swarm's own Bites would take them), so the fog finds them.
		await _hold(folk, 1.3, minf(shot, 40.0))
		ran += 1
		check(grown and breeds.clouds == clouds and breeds.fog_ticks > ticks and breeds.fog_people > people,
			"Evolutions: Black Fog joins the Bites into one fog that sickens (%d patches, %d ticks, %d sickened)" % [breeds.fog().size(), breeds.fog_ticks - ticks, breeds.fog_people - people])
	# Sewer Kings: a Brute Feeds on a body and grows with it (a lab sim), and a grown
	# King's Bite knocks down a whole band round its victim.
	var lab := ColonySim.new()
	lab.configure(Breeds.stats())
	lab.configure({"king_feeds": true, "king_size": Breeds.KING_SIZE, "king_health": Breeds.KING_HEALTH, "king_most": Breeds.KING_MOST})
	var body := Vector3(4, 0, 4)
	var king := lab.add_rat(false, body + Vector3(0.6, 0, 0), Breeds.BRUTE)
	var small: Dictionary = lab.rat_info(king)
	for frame in 600:
		lab.set_lead(body + Vector3(1.5, 0, 0), Vector3.ZERO, 6.0, 1.0)
		lab.set_corpses(PackedInt64Array([7]), PackedVector3Array([body]), PackedInt32Array([6]), PackedInt32Array([6]))
		lab.step(1.0 / 60.0)
		if lab.king_meals() >= 2:
			break
	var big: Dictionary = lab.rat_info(king) if lab.has_rat(king) else {}
	check(int(big.get("grown", 0)) >= 1 and float(big.get("size", 0.0)) > float(small.get("size", 0.0)) and float(big.get("hp", 0.0)) > float(small.get("hp", 0.0)),
		"Evolutions: a Sewer Brute Feeds and grows into a King (%s -> %s)" % [small, big])
	victim = _breeds_victim(lead.position, called)
	var band: Array = []
	if victim != null:
		# A band come to market, stood close round the bitten (those called walk in
		# from their doors) and warded, as the street round them is thick by now.
		band = _market(victim.position, called)
		await get_tree().physics_frame
		if not is_instance_valid(victim) or victim.infection.is_dead():
			victim = _living_person_near(lead.position, 12.0)
	if victim != null:
		band.append(victim)
		_gather(band, victim.position, true)
		var flung: int = scene.crowd.flung
		breeds._knock_left = Breeds.KNOCK_RATE
		colony.bit_grown = Breeds.KING_MOST
		colony.breed_bit.emit(Breeds.BRUTE, victim.get_instance_id(), victim.position, Vector3.FORWARD)
		colony.bit_grown = 0
		ran += 1
		check(int(scene.crowd.flung) - flung >= 3, "Evolutions: a grown King's Bite knocks a whole band flat (%d down)" % (int(scene.crowd.flung) - flung))
	for p: Variant in band:
		if is_instance_valid(p):
			p.infection.ward_left = 0.0
	await wait_seconds(1.6)
	# Black Lightning: after enough kills the Runners leap along a zigzag of people and Bite each.
	victim = _breeds_victim(lead.position, called)
	if victim != null:
		var near := _market(lead.position + Vector3(0, 0, 6), called)
		# Stood a hop off, whole and warded (the swarm round them is thick by now: a
		# frame's Bites and bursts can take one from nothing), so a bolt finds them
		# standing; a warded person still takes a Bite, and Infection none.
		for p: Variant in near:
			if is_instance_valid(p) and not p.infection.is_dead():
				p.infection._set_value(0.0)
		_gather(near, lead.position + Vector3(0, 0, 5), true)
		await wait_seconds(0.4)
		# A fire thrown at the Lead Rat earlier (it stands in the street, unhurt) burns
		# every Follower on it each frame: its Runners would be the fire's before they leapt.
		_put_out_fires()
		var runners: Array[int] = []
		for i in 14:
			runners.append(sim.add_rat(false, lead.position + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)), Breeds.RUNNER))
		var bolts: int = breeds.bolts
		var bites: int = breeds.bolt_bites
		var leaps: int = sim.leaps()
		# Those just come are in the weapons' reach at once.
		scene.effects.arms.place(near)
		var reachable: int = scene.effects.arms.around(lead.position, Breeds.BOLT_HOP.y).size()
		breeds._kills = 99
		breeds._bolt_after = 0.0
		# Watched through the bolt and its Bites. Any
		# Runner may be sent (the nearest to each hop, and a later hop is far from the
		# Lead Rat), not only those just made: so every Runner in the Colony is watched,
		# taken now, as one in the air is no longer among the nearest.
		var watch := Array(sim.nearest_of_breed(Breeds.RUNNER, lead.position, 100000.0, 1 << 20))
		watch.append_array(runners)
		var leaping := false
		var until := Run.now_ms() + 1200
		while Run.now_ms() < until:
			_put_out_fires()
			await get_tree().physics_frame
			for id: int in watch:
				leaping = leaping or (sim.has_rat(id) and bool(sim.rat_info(id).get("leaping", false)))
		ran += 1
		check(breeds.bolts > bolts and sim.leaps() > leaps and leaping and breeds.bolt_bites > bites,
			"Evolutions: Black Lightning leaps the Runners from person to person, Biting (%d bolts, %d leaps, %s leaping, %d Bites; %d near, %d Runners; kills %d, after %.2f, path %d, speed %.1f)" % [breeds.bolts - bolts,
			sim.leaps() - leaps, leaping, breeds.bolt_bites - bites, reachable, sim.breed_counts(true)[Breeds.RUNNER], breeds._kills, breeds._bolt_after - breeds._clock,
			breeds._bolt_path(lead.position, Vector3.FORWARD, 10, 20.0).size(), Vector3(lead.velocity.x, 0, lead.velocity.z).length()])
		for id in runners:
			if sim.has_rat(id):
				sim.kill_rat(id)
		for p: Variant in near:
			if is_instance_valid(p):
				p.infection.ward_left = 0.0
	check(ran == 4, "Evolutions: all four were tried in the street (%d of 4)" % ran)
	colony.settle()
	for p: Variant in called:
		if is_instance_valid(p) and scene.crowd.people.has(p) and not p.infection.is_dead():
			scene.crowd.leave(p)
	lead.position = was_at
	lead.god_mode = was_god
	await wait_seconds(0.3)


## Those of `people` still standing, stood in a ring round `at` (0.9 to 2.2 m out) and put
## in the weapons' reach at once; `ward` keeps Infection off them until it is lifted.
func _gather(people: Array, at: Vector3, ward: bool) -> void:
	for i in people.size():
		var p: Variant = people[i]
		if not is_instance_valid(p) or p.infection.is_dead():
			continue
		if p.position.distance_to(at) > 0.5:
			p.position = at + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * (0.9 + 0.22 * i)
		if ward:
			p.infection.ward_left = INF
	scene.effects.arms.place(people)


## The street's burning patches put out (as the game does when one burns down).
func _put_out_fires() -> void:
	for patch: Node in get_tree().get_nodes_in_group("fire_patches"):
		if patch.has_method(&"retire"):
			patch.call(&"retire")


## Those of `people` still standing held at `value` Infection for `seconds`, so the
## swarm's own Bites cannot take them before an Evolution's reach them. Late in a run
## the Bites landing on one person in a single frame can come to more than 100 (a
## grown King's alone can), so holding the meter between frames is not enough: the
## Bites' chunks count for nothing while held. Whatever else reaches them (a fog's
## plague, a Ward, a Cleanse) lands as it would.
func _hold(people: Array, seconds: float, value: float) -> void:
	var chunks := {}
	for p: Variant in people:
		if is_instance_valid(p):
			chunks[p] = p.infection.chunk_multiplier
			p.infection.chunk_multiplier = 0.0
	var until := Run.now_ms() + int(seconds * 1000.0)
	while Run.now_ms() < until:
		await get_tree().physics_frame
		for p: Variant in people:
			if is_instance_valid(p) and not p.infection.is_dead():
				p.infection._set_value(value)
	for p: Variant in chunks:
		if is_instance_valid(p):
			p.infection.chunk_multiplier = chunks[p]


## Six people come to market round `at` (kept in `called` to be sent home).
func _market(at: Vector3, called: Array) -> Array:
	var crowd: Node = scene.crowd
	var band: RefCounted = crowd.new_band("market")
	band.home = at
	band.anchor = at
	band.waiting = 6
	crowd.bands.append(band)
	var out := []
	for i in 6:
		var a := i * 2.39996
		var p: Variant = crowd.recruit(band, at + Vector3(cos(a), 0.0, sin(a)) * (1.2 + 0.35 * i), Vector2.ZERO)
		called.append(p)
		out.append(p)
	return out


## Someone standing within 12 m of `at` for the Breeds' checks. When nobody is,
## six come to market round `at`, and are kept in `called` to be sent home.
func _breeds_victim(at: Vector3, called: Array) -> Person:
	var p := _living_person_near(at, 12.0)
	if p != null:
		return p
	var crowd: Node = scene.crowd
	var band: RefCounted = crowd.new_band("market")
	band.home = at
	band.anchor = at
	band.waiting = 6
	crowd.bands.append(band)
	for i in 6:
		var a := i * 2.39996
		called.append(crowd.recruit(band, at + Vector3(cos(a), 0.0, sin(a)) * (2.5 + 0.4 * i), Vector2.ZERO))
	return _living_person_near(at, 12.0)


## Someone of the Crowd still alive within `reach` of `at`, standing, or null.
func _living_person_near(at: Vector3, reach: float) -> Person:
	for p in scene.crowd.people:
		if is_instance_valid(p) and p.infection != null and not p.infection.is_dead() and p.state not in [Person.AWAY, Person.STEP, Person.REEL] \
				and not p.held and p.perch.y <= 0.0 and p.position.distance_to(at) <= reach:
			return p
	return null


## Walks the Lead Rat over where a house stands: how far he got.
func walk_over(house: House, span: float) -> float:
	var middle: Vector3 = house.get_meta("middle")
	var z: float = middle.z + span * 0.5 + 1.2
	scene._rat.position = Vector3(middle.x, 0, z)
	Input.action_press("move_up")
	await wait_seconds(2.2)
	Input.action_release("move_up")
	return z - scene._rat.position.z

## Gnawed Foundations: without it our blows batter; what lies can be walked over.
func foundations() -> void:
	scene._rat.god_mode = true
	scene.next_hand = INF
	scene.quiet_until = INF
	await wait_seconds(2)
	var titan: Node = scene.effects.arms.titan
	var house: House
	var lot := {}
	for chunk: Node in scene.chunks.values():
		for l: Dictionary in chunk._houses:
			var root: Node3D = l.root
			var turned := absf(root.global_transform.basis.orthonormalized().x.x)
			if l.get("house") and turned > 0.95 and (house == null or root.global_position.distance_to(scene._rat.position) < house.get_meta("middle").distance_to(scene._rat.position)):
				l.house.set_meta("middle", root.global_position)
				house = l.house
				lot = l
	var middle: Vector3 = house.get_meta("middle")
	var cell: Vector2i = house.get_parent().coordinate
	var slot: int = house.get_parent()._houses.find(lot)
	scene._rat.position = middle + Vector3.BACK * (float(lot.size.y) * 0.5 + 2.0)
	await wait_seconds(0.6)
	var nav: NavField = scene._colony.nav
	var crossing: float = lot.size.y + 1.5
	check(nav.is_blocked_xy(middle.x, middle.z), "A standing house is in the way")
	await capture_frame("house_1_standing")
	scene.effects.arms.calamities.crush(house)
	check(titan.battered == 1 and not house.fallen and house.living_occupants().size() == house.occupants.size(), "Battered without the Perk")
	check(await walk_over(house, lot.size.y) < crossing, "A battered house stops the Lead Rat")
	await capture_frame("house_2_battered")
	var band := preload("res://scripts/modes/endless/crowd.gd").Band.new()
	band.kind = "market"
	band.roles = ["baker"]
	band.waiting = 1
	var guest = scene.crowd.recruit(band, house.door_position, Vector2.ZERO)
	var doors = scene.crowd.minds.doors
	guest.door = house
	doors.approach(guest, 1.0)
	doors.tick(0.5)
	check(doors.inside.has(guest), "A member of the Crowd took shelter before the stone")
	scene.crowd.siege._land({"shot": "boulder", "to": middle, "yaw": 0.0, "zone": null})
	await wait_seconds(0.45)
	await capture_frame("house_3_stone")
	await wait_seconds(1.5)
	nav = scene._colony.nav
	check(house.fallen and not house.is_in_group("houses"), "Felled")
	check(not doors.inside.has(guest) and band.dead == 1, "The boulder reached the sheltered Crowd")
	check(not nav.is_blocked_xy(middle.x, middle.z), "The swarm's field is open")
	await capture_frame("house_4_open")
	check(scene.crowd.minds.paths.steps_at(middle) >= 0 or not scene.crowd.minds.paths.has_method("steps_at"), "The Crowd finds its way over it")
	check(await walk_over(house, lot.size.y) > crossing, "The Lead Rat walks over it")
	if scene._colony.sim.rat_count() == 0:
		scene._colony.spawn_adult_at(middle)
	var id: int = scene._colony.sim.rat_ids()[0]
	scene._colony.sim.set_rat_position(id, middle)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(scene._colony.sim.rat_position(id).distance_to(middle) < 1.0, "A rat stands where it stood")
	scene._chosen("foundations")
	check(titan.fells(), "Gnawed Foundations")
	for other: House in get_tree().get_nodes_in_group("houses"):
		if other.is_dead_house() or other.residents.is_empty():
			continue
		check(not titan.break_house(other, true), "Gnawed Foundations spares a house with a living resident")
		for person in other.residents.duplicate():
			if is_instance_valid(person):
				person.get_node("Infection").bite(10000.0, 0.0)
		await wait_seconds(1.5)
		check(other.fallen, "Gnawed Foundations opens the dead resident's house")
		break
	scene._rat.position = middle + Vector3.RIGHT * 180
	await wait_seconds(5)
	check(not scene.chunks.has(cell), "Street holding the fallen house retired")
	scene._rat.position = middle
	await wait_seconds(6)
	var restored: House = scene.chunks[cell]._houses[slot].house
	check(restored.fallen and restored.residents.is_empty() and not scene._colony.nav.is_blocked_xy(middle.x, middle.z), "Fallen ground stays open on revisiting the street")
	await capture_frame("house_5_revisited")
	print("ENDLESS_FOUNDATIONS checks=", checks, " failed=", failures)
	get_tree().quit(int(failures > 0))

func exercise() -> void:
	reparent(get_tree().root)
	scene.rites.paused = true
	await wait_seconds(1)
	if "--rites-check" in OS.get_cmdline_user_args():
		await preload("res://tests/rites_flow.gd").new().exercise(self)
		print("RITES_FLOW checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--site-film" in OS.get_cmdline_user_args():
		await preload("res://tests/rites_art_film.gd").new().exercise(self)
		get_tree().quit()
		return
	if Array(OS.get_cmdline_user_args()).any(func(a: String) -> bool: return a.begins_with("--first-night-check")):
		await preload("res://scripts/modes/endless/first_night/check_night.gd").exercise(self, scene)
		print("FIRST_NIGHT_CHECK checks=", checks, " failed=", failures)
		# The night's end goes down to the Nest or the Shire: this node may be off the tree.
		(Engine.get_main_loop() as SceneTree).quit(int(failures > 0))
		return
	if "--wall-check" in OS.get_cmdline_user_args():
		await check_wall_judder()
		print("WALL_JUDDER checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--surge-check" in OS.get_cmdline_user_args():
		await check_surge_point()
		print("SURGE_POINT checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--foundations-check" in OS.get_cmdline_user_args():
		await foundations()
		return
	if "--church-check" in OS.get_cmdline_user_args():
		await preload("res://scripts/modes/endless/church/check.gd").exercise(self)
		return
	if "--areas-check" in OS.get_cmdline_user_args():
		await preload("res://scripts/modes/endless/check_areas.gd").exercise(self, scene)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Run.save_path))
		print("ENDLESS_AREAS checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--harbour-folk-check" in OS.get_cmdline_user_args():
		await preload("res://scripts/modes/endless/check_harbour_folk.gd").exercise(self, scene)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Run.save_path))
		print("ENDLESS_HARBOUR_FOLK checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--pits-folk-check" in OS.get_cmdline_user_args():
		await preload("res://scripts/modes/endless/check_pits_folk.gd").exercise(self, scene)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Run.save_path))
		print("ENDLESS_PITS_FOLK checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--field-folk-check" in OS.get_cmdline_user_args():
		await preload("res://scripts/modes/endless/check_field_folk.gd").exercise(self, scene)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Run.save_path))
		print("ENDLESS_FIELD_FOLK checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--pits-hunt-check" in OS.get_cmdline_user_args():
		await preload("res://scripts/modes/endless/check_pits_hunt.gd").exercise(self, scene)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Run.save_path))
		print("ENDLESS_PITS_HUNT checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--harbour-hunt-check" in OS.get_cmdline_user_args():
		await preload("res://scripts/modes/endless/check_harbour_hunt.gd").exercise(self, scene)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Run.save_path))
		print("ENDLESS_HARBOUR_HUNT checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--field-hunt-check" in OS.get_cmdline_user_args():
		await preload("res://scripts/modes/endless/check_field_hunt.gd").exercise(self, scene)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Run.save_path))
		print("ENDLESS_FIELD_HUNT checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--glutton-check" in OS.get_cmdline_user_args():
		await preload("res://tests/glutton_flow.gd").exercise(self)
		print("ENDLESS_GLUTTON checks=", checks, " failed=", failures)
		get_tree().quit(int(failures > 0))
		return
	if "--landmark-check" in OS.get_cmdline_user_args():
		await revisit()
		return
	var d: RoundDirector = scene.director
	var picker: Control = scene.picker
	scene.next_hand = INF  # only the hands asked for below
	check(scene._colony.sim.rat_count() == 0, "Unbought Colony starts alone")
	# The woodcut page is the whole look: nothing a player presses or sets takes it away.
	check(scene.page_fault() == "", "Woodcut page prints from the start: " + scene.page_fault())
	await key(KEY_TAB)
	await wait_seconds(0.1)
	check(scene.page_fault() == "", "Tab leaves the woodcut page printing: " + scene.page_fault())
	Settings.set_palette(Settings.palette_ink, Settings.palette_bone, Settings.palette_red, Settings.palette_enemy)
	await wait_seconds(0.1)
	check(scene.page_fault() == "", "A palette set leaves the woodcut page printing: " + scene.page_fault())
	d.add_scrap(10, 2, Vector3.ZERO)
	await wait_seconds(0.2)
	check(scene.blight == 0 and scene.level == 0, "Scraps advanced Blight")
	scene.requests.append("Blight 1")
	await wait_seconds(0.4)
	check(get_tree().paused and picker.offers.size() == 3, "First choice")
	var paths := {}
	for perk in picker.offers:
		paths[perk.archetype] = true
	check(paths.size() == 3, "Opening hand has three different archetypes")
	await key(KEY_R)
	await wait_seconds(0.1)
	check(scene.rerolls == 1, "Keyboard reroll")
	await capture_frame("picker_normal")
	# Keep Gnaw and Surge Reach out of the random picks so the Drumbeat weight check below is deterministic.
	var first_i := 0
	while first_i < picker.offers.size() and picker.offers[first_i].id in ["gnaw", "reach"]:
		first_i += 1
	var picked: String = picker.offers[first_i].id
	var keys: Array[Key] = [KEY_1, KEY_2, KEY_3]
	await key(keys[first_i])
	await wait_seconds(0.4)
	check(scene.stacks.has(picked) and not get_tree().paused, "Keyboard choice")
	scene.director.elapsed += scene.CHOICE_GAP
	scene.requests.append("Blight 2")
	await wait_seconds(0.4)
	var right := InputEventJoypadButton.new()
	right.button_index = JOY_BUTTON_DPAD_RIGHT
	right.pressed = true
	get_viewport().push_input(right, true)
	check(picker.buttons[1].has_focus(), "Gamepad card navigation")
	var second_i := 1
	while picker.offers[second_i].id in ["gnaw", "reach"]:
		get_viewport().push_input(right, true)
		second_i = (second_i + 1) % picker.offers.size()
	var next_id: String = picker.offers[second_i].id
	var prior := int(scene.stacks.get(next_id, 0))
	var accept := InputEventJoypadButton.new()
	accept.button_index = JOY_BUTTON_A
	for pressed in [true, false]:
		accept.pressed = pressed
		get_viewport().push_input(accept, true)
	await wait_seconds(0.4)
	check(int(scene.stacks.get(next_id, 0)) == prior + 1, "Gamepad focused card")
	var boss: Node = scene._spawner.spawn_exterminator()
	var trophy = scene.rites.trophies.back()
	var held := int(scene.stacks.get(trophy.perk, 0))
	check(scene.district_def.exterminator_scene != scene.hunters.SCENES[boss.kind], "Alternating hunt")
	await wait_seconds(0.3)
	var boss_worn_hidden: bool = trophy.state == "worn" and not bool(scene.rites.trophy_shown(trophy)) and (trophy.sign_ == null or not trophy.sign_.visible)
	check(boss_worn_hidden, "Worn boss Trophy is hidden while the boss lives")
	var boss_fell_at: Vector3 = (boss as Node3D).global_position
	boss.get_node("Infection").gain_cap = 0.0
	boss.get_node("Infection").bite(100000, 1000)
	await wait_seconds(2.0)
	check(scene.beaten == 1 and d.bounty == 10 and not d.has_ended(), "Rare Exterminator drop")
	check(not picker.visible, "Boss death leaves the street open")
	var boss_drop_dist: float = Vector2(trophy.at.x - boss_fell_at.x, trophy.at.z - boss_fell_at.z).length()
	check(trophy.state == "lies" and bool(scene.rites.trophy_shown(trophy)) and boss_drop_dist <= 2.0,
		"Boss Trophy lies near where the boss fell (state=%s, dist=%.2f)" % [String(trophy.state), boss_drop_dist])
	var drop_hud: Node = scene.get_node("HUD")
	var drop_card: Control = drop_hud.get("_drop_card") as Control
	if drop_card != null:
		drop_card.call("clear")
	var boss_toasts_before: int = (drop_hud.get("_toasts") as Array).size()
	scene._rat.position = trophy.at
	await wait_seconds(0.25)
	var boss_card_shown: bool = drop_card != null and bool(drop_card.call("is_showing")) and String(drop_card.call("current_kind")) == "perk"
	var boss_toasts_after: int = (drop_hud.get("_toasts") as Array).size()
	check(int(scene.stacks.get(trophy.perk, 0)) == held + 1 and not picker.visible and boss_card_shown and boss_toasts_after == boss_toasts_before,
		"Walk into the worn Trophy for its Perk and drop card")
	scene.current_offer = "Landmark"
	scene._offer()
	check(picker.visible and picker.offers.all(func(p): return p.rare), "Landmark rare pool")
	await capture_frame("picker_rare")
	var bones := d.bones
	# Read as the Skip lands: the street goes on and pays Bones of its own.
	var paid := [-1]
	picker.chosen.connect(func(_id: String) -> void: paid[0] = d.bones, CONNECT_ONE_SHOT)
	var skip: Button = picker.actions.get_child(-1)
	var click := InputEventMouseButton.new()
	click.position = skip.get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	for pressed in [true, false]:
		click.pressed = pressed
		get_viewport().push_input(click, true)
	await wait_seconds(0.4)
	check(paid[0] == bones + 2, "Mouse Skip reward")
	# Install the missing stacks through the same transaction used by the picker.
	while int(scene.stacks.get("wave", 0)) < scene.perks.wave.max_stacks:
		scene._chosen("wave")
	check(scene.offer_weight(scene.perks.gnaw) > scene.offer_weight(scene.perks.reach), "Drumbeat partner favoured")
	check(not scene.effects.amount("drum"), "Capped Surge Shockwave still needs Gnaw")
	scene._chosen("gnaw")
	check(scene.effects.amount("drum") == 1, "Drumbeat awakened once")
	# A pouncing build may still be airborne when the stationary wound checks start.
	scene._rat.leap_left = 0.0
	check_arrow_patch()
	# Previous street and Exterminator hits can leave protection active in this live scene.
	scene._rat._invulnerable_left = 0.0
	scene._rat.health = scene._rat.max_health
	var hp: float = scene._rat.health
	var bite: float = scene._colony.bite_chunk
	scene._chosen("hollow")
	scene._rat.hit(1)
	check(is_equal_approx(scene._rat.health, hp - 1.5) and is_equal_approx(scene._colony.bite_chunk, bite + 35), "Hollow Fangs: health %.2f -> %.2f, Bite %.2f -> %.2f" % [hp, scene._rat.health, bite, scene._colony.bite_chunk])
	var seen := []
	scene.awakened.connect(func(kind, title, _text): seen.append([kind, title]))
	for id in ["lash", "runner", "march"]:
		for stack in range(int(scene.stacks.get(id, 0)), scene.perks[id].max_stacks):
			scene._chosen(id)
		if not scene.stacks.has(scene.perks[id].partner):
			scene._chosen(scene.perks[id].partner)
	check(scene.abomination == "rat_wheel" and seen.count(["Abomination", "The Rat Wheel"]) == 1, "First cross-archetype pair claims the Round once")
	var arms: Node = scene.effects.arms
	for i in arms.QUEUE_CAP + 8:
		arms.enqueue("repeat", Vector3.ZERO, 1, arms.DEPTH, 0)
	check(arms.jobs.size() == arms.QUEUE_CAP, "Proc queue admits bounded work")
	for i in 8:
		arms._drain()
	arms.enqueue("jump", Vector3.ZERO, 1, arms.DEPTH + 1)
	check(arms.jobs.is_empty(), "Queue drains and descendants past final depth cannot enter")
	# Two ordinary residents at a door. A real Bite can bounce back and forth;
	# without the generation bound these two would keep queuing each other.
	var living := get_tree().get_nodes_in_group("townsfolk").filter(func(n): return n is Townsperson and n.get_node("Infection").value < 50.0 and not n.get_node("Infection").is_dead())
	check(living.size() >= 2, "Two living residents for the Bite relay")
	if living.size() >= 2:
		var old_position: Vector3 = living[1].global_position
		living[1].global_position = living[0].global_position + Vector3.RIGHT
		arms.place(living.slice(0, 2))
		scene._chosen("chain")
		arms.hits = 0
		arms.tests = 0
		arms.intake = 0
		arms._hit(living[0], 0.5, "test", 0)
		for i in arms.DEPTH + 2:
			arms._drain()
		check(arms.peak_depth == arms.DEPTH and arms.jobs.is_empty(), "Two real Bites relay to depth four and stop (depth %d, jobs %d)" % [arms.peak_depth, arms.jobs.size()])
		living[1].global_position = old_position
	var speed: float = scene._rat.max_speed
	scene._chosen("heavy")
	check(is_equal_approx(scene._rat.max_speed, speed - 1.2) and scene.effects.amount("brood") >= 3, "Cradle of Lead slows the Lead Rat and adds births")
	var maturity: float = scene._colony.pup_maturity
	scene._chosen("rot")
	check(is_equal_approx(scene._colony.pup_maturity, maturity + 8) and scene.effects.amount("death_pups") >= 2, "Rotten Milk delays maturity and births Pups on deaths")
	scene._chosen("choice")
	scene.current_offer = "Blight"
	scene._offer()
	check(picker.offers.size() == 4 and picker.offers.all(func(p): return not p.rare), "Fourth ordinary choice")
	check(picker.offers.all(func(p): return p.id != "choice"), "Capped Perk excluded")
	picker.select("")
	await wait_seconds(0.4)
	var grasp_forced: Dictionary = scene.Nest.forced.duplicate()
	scene.Nest.forced["grasp"] = 2
	scene.hand_picks = scene.picks_per_hand()
	scene.current_offer = "Blight 9"
	scene._offer()
	check(picker.offers.size() == 5 and picker.picks == 3, "A Grasp-2 banked hand grants three of five")
	var before := {}
	var took: Array[String] = []
	for perk in picker.offers:
		before[perk.id] = int(scene.stacks.get(perk.id, 0))
	for i in 3:
		took.append(picker.offers[0].id)
		picker.select(took[-1])
	await wait_seconds(0.4)
	check(not picker.visible and took.all(func(id): return int(scene.stacks[id]) == before[id] + 1), "Three Perks taken from one hand")
	scene.Nest.forced = grasp_forced
	scene.hand_picks = 1
	var doctor: Node = scene.call_hunter("doctor")
	doctor.infection._set_value(20)
	doctor.begin_bleeding()
	if doctor.patient:
		doctor.patient.infection.catch_plague(0.3,1.0)
	doctor.advance(scene._rat)
	check(doctor.interrupted == 1 and doctor.infection.value == 20.0,"An infected patient spoils the bleeding")
	doctor.begin_bleeding()
	var patient: Node = doctor.patient
	doctor.advance(scene._rat)
	check(patient != null and patient.infection.is_dead() and doctor.infection.value == 13.0,"Bleeding a living patient heals the Doctor")
	doctor.begin_flask(scene._rat.position + Vector3.RIGHT * 8)
	doctor._finish_flask()
	check(not get_tree().get_nodes_in_group("fire_patches").is_empty(), "Doctor flask")
	await check_breeds()
	await check_pressure()
	await check_rage()
	await check_clock()
	await check_archangel()
	await check_conveniences()
	await check_reliquary_end()
	await check_evolutions()
	await check_bell_end()
	await check_inquisitor_end()
	await check_cherub_end()
	await check_fights()
	await check_gnaws()
	await check_great_blows()
	await check_arsenal()
	# Last of the staged checks: it grants an Elite's Perk and takes a Find, which
	# would change what the checks after it measure. Every Perk is granted next anyway.
	await check_drop_cards()
	for id in scene.perks:
		if id != "fleas" and not scene.stacks.has(id):
			if id == "itch" or id == "foul":
				continue
			scene._chosen(id)
	if not scene.stacks.has("fleas"):
		scene._chosen("fleas")
	scene._chosen("itch")
	scene._chosen("foul")
	await wait_seconds(2.2)
	check(scene.page_fault() == "", "Woodcut page holds with every Perk taken: " + scene.page_fault())
	# All Perks includes Lard. Land successive blows through its protection.
	# Up to twelve: whatever the Perks hold back (Lard, a move that hides him) runs out.
	var blows := 0
	var rat: Node = scene._rat
	var held_by := ""
	# Bests this run will beat (time, the Colony) and two it will not (the Death Toll, Bones).
	var unbeaten := 999999999
	Run.bests = {"time": 1, "toll": unbeaten, "colony": 1, "bones": unbeaten}
	rat.god_mode = false
	while not rat.is_dead and blows < 12:
		# A hand that every Perk taken has opened holds the street still: close it first.
		if scene.picker.visible:
			scene.picker.select("")
		held_by = "god " if rat.god_mode else ""
		held_by += "paused " if get_tree().paused else ""
		held_by += "hidden " if rat.is_hidden else ""
		held_by += "untouchable " if rat.movement and rat.movement.untouchable() else ""
		held_by += "leaping " if rat.leap_left > 0.0 else ""
		held_by += "invulnerable " if rat._invulnerable_left > 0.0 else ""
		rat.hit(10000)
		blows += 1
		if scene._rat.is_dead:
			break
		await wait_seconds(scene._rat.invulnerable_time + 0.3)
	var panel: ResultsPanel
	for child in scene.get_node("HUD").get_children():
		if child is ResultsPanel:
			panel = child
	# The Lead Rat's death runs over the street (death_plate.gd: the crown, the
	# stone, the scurry; after the Maw King's 1.25 s collapse when he is worn), with
	# or without a window. The Results open under the scurry once it covers the
	# street and count once it has run off them. Nothing else moves meanwhile.
	var plates: Node = scene.plates
	var waited := 0.0
	var stirred := ""
	# A key in the death's first second does nothing.
	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.physical_keycode = KEY_ENTER
	key.pressed = true
	var up := key.duplicate()
	up.pressed = false
	for _frame in 120:
		if plates.dying():
			break
		await get_tree().process_frame
	get_viewport().push_input(key)
	get_viewport().push_input(up)
	var early: bool = plates.dying()
	while panel and not panel.visible and waited < 7.0:
		stirred += _stir(scene)
		await wait_seconds(0.1)
		waited += 0.1
	var opened: Array[String] = plates.death_stages().duplicate()
	check(panel and panel.visible and d.has_ended(), "Results (dead %s after %d blows, last held by [%s], health %.1f, panel %s, shown %s, ended %s, waited %.1f s)" % [
		scene._rat.is_dead, blows, held_by, float(scene._rat.health), panel != null, panel != null and panel.visible, d.has_ended(), waited])
	check(early and opened == ["blow", "torn", "crown_landed", "stone_out", "scurry", "gnawed", "fight", "stone_taken", "covered"] and plates.dying() and panel._held and panel.is_tallying(),
		"Death: the blow tears him, the crown falls, the stone pops out, the pack tears into him and fights for the stone, one takes it and the horde covers the street before the Results open beneath, and they wait; a key in the first second did nothing (%s, early %s, dying %s, held %s)" % [
		opened, early, plates.dying(), panel._held])
	# A key after the first second skips the rest of the death to the Results, and
	# reaches nothing on them: not even Continue's skip of the tally.
	get_viewport().push_input(key)
	get_viewport().push_input(up)
	var gone := 0.0
	while plates.dying() and gone < 1.0:
		stirred += _stir(scene)
		await wait_seconds(0.1)
		gone += 0.1
	var stages: Array[String] = plates.death_stages()
	check(stages.has("skipped") and stages.back() == "clear" and not plates.dying() and gone <= 0.25 and stirred == "",
		"Skip: a key skips the death to the Results with the world held: no hand, Church page or Awakening (%s, %.1f s, stirred [%s])" % [stages, gone, stirred])
	await wait_seconds(0.1)
	check(not panel._held and panel.is_tallying() and not panel._continued, "Results count once the death is skipped, and the key that skipped it reached nothing on them (held %s, tallying %s)" % [panel._held, panel.is_tallying()])
	# Four values, each the run's own; the beaten bests kept and marked, the others left.
	var st: Dictionary = d.result.stats
	var want := {"time": int(floor(float(st.elapsed))), "toll": int(st.dead), "colony": int(st.peak_colony), "bones": int(d.result.bones)}
	check(panel.values == want and int(st.peak_colony) > 1, "Results show the four values: time, Death Toll, Colony at its height, Bones (%s, want %s)" % [panel.values, want])
	var beat := panel.beaten.duplicate()
	beat.sort()
	check(beat == ["colony", "time"] and Run.bests.time == want.time and Run.bests.colony == want.colony and Run.bests.toll == unbeaten and Run.bests.bones == unbeaten,
		"New bests kept and marked, the others left (beaten %s, bests %s)" % [panel.beaten, Run.bests])
	var kept_bests: Dictionary = Run.bests.duplicate()
	var lower: Array = Run.record_bests({"time": want.time - 1, "toll": 0, "colony": want.colony, "bones": 0})
	check(lower.is_empty() and Run.bests == kept_bests, "A lower score leaves the bests alone (%s)" % [lower])
	Run.bests = {}
	var first: Array = Run.record_bests(want)
	check(first.is_empty() and Run.bests == want, "A first run keeps its numbers as bests without marking them (%s, %s)" % [first, Run.bests])
	Run.bests = kept_bests.duplicate()
	Run.save_run()
	Run.load_run()
	check(Run.bests == kept_bests, "Bests survive a save reload (%s)" % [Run.bests])
	await wait_seconds(panel.tally_time() * 0.5)
	await capture_frame("results_counting")
	panel.skip()
	await wait_seconds(0.3)
	await capture_frame("results")
	panel._on_continue_pressed()
	await wait_seconds(1.6)
	# The Results' way home is the Shire (docs/adr/0011); its Nest is bitten from there.
	var home := get_tree().current_scene
	check(home != null and home.scene_file_path.contains("shire"), "Continue to the Shire (%s)" % (home.scene_file_path if home else "none"))
	Run.open_nest()
	var nest: Node = null
	for i in 40:
		await wait_seconds(0.25)
		nest = get_tree().current_scene
		if nest != null and nest.scene_file_path == "res://scenes/nest.tscn":
			break
	check(nest != null and nest.scene_file_path == "res://scenes/nest.tscn", "Down from the Shire to the Nest")
	await capture_frame("nest")
	# An old save's Nest becomes boosts once: the same ids kept, the rest paid back.
	var kept: Dictionary = Run.mode_progress.duplicate()
	var wallet := Run.bones
	Run.mode_progress = {"health": 2, "speed": 3, "growth": 1, "weapons": 3}
	nest.Nest.migrate()
	var refund := 450 + 30 + 400 + 1600 + 5000
	check(Run.mode_progress.get("max_health") == 2 and Run.mode_progress.get("move_speed") == 2 and not Run.mode_progress.has("growth") and not Run.mode_progress.has("weapons") and Run.bones == wallet + refund, "Old Nest turned into boosts")
	nest.Nest.migrate()
	check(Run.bones == wallet + refund, "Old Nest paid back once")
	Run.mode_progress = kept
	var price: int = nest.Nest.cost("max_health")
	Run.bones = maxi(wallet, price)
	var balance := Run.bones
	nest.buy("max_health")
	check(Run.bones == balance - price and Run.mode_progress.get("max_health") == 1, "Buy rank")
	Run.load_run()
	check(Run.bones == balance - price and Run.mode_progress.get("max_health") == 1, "Reload rank")
	nest.choose("play")
	await wait_seconds(1.6)
	var shire_up := get_tree().current_scene
	check(shire_up != null and shire_up.scene_file_path.contains("shire"), "The Nest's Play goes up to the Shire (%s)" % (shire_up.scene_file_path if shire_up else "none"))
	# A Run begins from the Shire's Town door.
	Run.start_round()
	var next: Node = null
	for i in 80:
		await wait_seconds(0.25)
		next = get_tree().current_scene
		if next != null and next.scene_file_path.ends_with("endless/round.tscn") and next.get("_rat") != null:
			break
	check(next.scene_file_path.ends_with("endless/round.tscn") and next._rat.max_health == next.START_HEALTH + 1.0 and next.stacks.is_empty(), "Play with permanent rank and fresh Perks")
	# Revival: the blow that would end the Run is shaken off once, at half the wounds.
	next._rat.revivals = 1
	next._rat._invulnerable_left = 0.0
	next._rat.leap_left = 0.0
	next._rat.hit(10000)
	check(not next._rat.is_dead and next._rat.health == maxf(1.0, ceilf(next._rat.max_health * 0.5)) and next._rat.revivals == 0, "Revival raises the Lead Rat once")
	# Banish: the leaf chosen while Banish is held burns, and the hand is dealt again.
	next.banishes = 1
	next.current_offer = "Blight"
	next._offer()
	var burnt_id: String = next.picker.offers[0].id
	next.picker._ask_banish()
	next.picker.select(burnt_id)
	check(next.burnt.has(burnt_id) and next.banishes == 0 and next.picker.visible and next.picker.offers.all(func(p): return p.id != burnt_id) and not next.picker.banish.visible, "Banish burns an offered Perk and deals again")
	next.picker.select("")
	await wait_seconds(0.4)
	next.burnt.erase(burnt_id)
	# Seed 6 woke both weapons out of one early hand. Leave precisely the
	# two individually legal final stacks, one of them the reserved lean leaf.
	next.director.elapsed = 140.0
	next.current_offer = "Blight 9"
	next.hands = 9
	next.hand_picks = 3
	next.lean.liked.assign([next.perks.deep.archetype])
	for id in ["deep", "mortar"]:
		next.stacks[id] = next.perks[id].max_stacks - 1
		next.stacks[next.perks[id].partner] = 1
	for id in next.perks:
		if id not in ["deep", "mortar"]:
			next.burnt[id] = true
	check(next.deal().size() == 1, "The lean leaf counts towards the early Abomination floor")
	next.director.elapsed = next.earliest
	check(next.deal().size() == 2, "Both invested weapons open at the floor")
	await preload("res://scripts/modes/endless/check_areas.gd").exercise(self, next)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Run.save_path))
	print("ENDLESS_FLOW checks=", checks, " failed=", failures)
	get_tree().quit(int(failures > 0))


## The toasts a pickup used to raise (its Perk's title, "3 Bones", a Find's "find_"
## kind), counted with repeats. The street may raise others in the same moment.
func _pickup_toasts(hud: Node, perk_title: String) -> int:
	var n := 0
	for t: Variant in hud.get("_toasts") as Array:
		var k: String = str((t as Dictionary).get("kind", ""))
		if k == perk_title or k == "3 Bones" or k.begins_with("find_"):
			n += int((t as Dictionary).get("count", 1))
	return n


## Picking up an Elite Trophy and a street Find each queue a drop card and raise no toast.
func check_drop_cards() -> void:
	var hud: Node = scene.get_node("HUD")
	var card: Control = hud.get("_drop_card") as Control
	var lead: Node3D = scene._rat
	var was_god: bool = lead.god_mode
	var was_grace: float = scene.finds.grace
	lead.god_mode = true
	scene.finds.grace = 0.0
	if card != null:
		card.call("clear")

	# 1. Elite Trophy pickup: queues a Perk drop card and raises no toast.
	var spot_xy: Vector2 = scene._colony.nav.resolve_xy(Vector2(lead.position.x + 4.0, lead.position.z))
	var elite_at := Vector3(spot_xy.x, 0.0, spot_xy.y)
	var elite_perk: PerkDef = scene.perks.get("rend") as PerkDef
	var elite_trophy: RefCounted = scene.rites.wear(null, elite_perk, "Butcher", elite_at) if elite_perk != null else null
	check(elite_trophy != null, "Drops: Elite Trophy staged")
	if elite_trophy != null:
		elite_trophy.named = true  # skip arrival toast; measure pickup notices only
		var elite_held: int = int(scene.stacks.get(elite_trophy.perk, 0))
		var elite_hidden: bool = elite_trophy.state == "worn" and not bool(scene.rites.trophy_shown(elite_trophy)) and (elite_trophy.sign_ == null or not elite_trophy.sign_.visible)
		check(elite_hidden, "Drops: worn Elite Trophy is hidden while the Elite lives")
		elite_trophy.person.infection._set_value(100.0)
		var waited := 0.0
		while elite_trophy.state != "lies" and waited < 2.0:
			await get_tree().physics_frame
			waited += get_physics_process_delta_time()
		check(elite_trophy.state == "lies", "Drops: Elite Trophy drops to lies state (%s)" % String(elite_trophy.state))
		# Clear the Elite's own Find so walking onto the Trophy picks up only the Trophy.
		scene.finds.clear()
		# The Elite's Find may already have been taken as he fell (the Lead Rat stands
		# close); its card would sit in front of the Trophy's. Start the measure clean.
		if card != null:
			card.call("clear")
		var toasts_pre_elite: int = _pickup_toasts(hud, elite_perk.title)
		var cards_pre_elite: int = (1 if card != null and bool(card.call("is_showing")) else 0) + (int(card.call("queued_count")) if card != null else 0)
		lead.position = elite_trophy.at
		await wait_seconds(0.25)
		var cards_post_elite: int = (1 if card != null and bool(card.call("is_showing")) else 0) + (int(card.call("queued_count")) if card != null else 0)
		var toasts_post_elite: int = _pickup_toasts(hud, elite_perk.title)
		var elite_kind: String = String(card.call("current_kind")) if card != null else ""
		check(int(scene.stacks.get(elite_trophy.perk, 0)) == elite_held + 1
			and cards_post_elite >= cards_pre_elite + 1 and elite_kind == "perk"
			and toasts_post_elite == toasts_pre_elite,
			"Drops: Elite Trophy pickup queues a Perk drop card and raises no toast (cards %d->%d kind=%s toasts %d->%d)" % [
				cards_pre_elite, cards_post_elite, elite_kind, toasts_pre_elite, toasts_post_elite])

	# 2. Street Find pickup: queues a Find drop card and raises no toast.
	var find_xy: Vector2 = scene._colony.nav.resolve_xy(Vector2(lead.position.x + 5.0, lead.position.z))
	var find_at := Vector3(find_xy.x, 0.0, find_xy.y)
	var street_find: RefCounted = scene.finds.drop("black_candle", find_at, "street", true)
	var toasts_pre_find: int = _pickup_toasts(hud, "")
	var cards_pre_find: int = (1 if card != null and bool(card.call("is_showing")) else 0) + (int(card.call("queued_count")) if card != null else 0)
	if street_find != null:
		lead.position = street_find.pos
	await wait_seconds(0.25)
	var cards_post_find: int = (1 if card != null and bool(card.call("is_showing")) else 0) + (int(card.call("queued_count")) if card != null else 0)
	var toasts_post_find: int = _pickup_toasts(hud, "")
	var queue_arr: Array = card.get("_queue") as Array if card != null else []
	var find_in_queue := false
	for it: Variant in queue_arr:
		if it is Dictionary and String((it as Dictionary).get("kind", "")) == "find":
			find_in_queue = true
			break
	var has_find_card: bool = (card != null and String(card.call("current_kind")) == "find") or find_in_queue
	check(street_find != null and not scene.finds.all().has(street_find)
		and cards_post_find >= cards_pre_find + 1 and has_find_card
		and toasts_post_find == toasts_pre_find,
		"Drops: street Find pickup queues a Find drop card and raises no toast (cards %d->%d has_find=%s toasts %d->%d)" % [
			cards_pre_find, cards_post_find, has_find_card, toasts_pre_find, toasts_post_find])

	if card != null:
		card.call("clear")
	scene.finds.candle_left = 0.0
	scene.finds.grace = was_grace
	lead.god_mode = was_god


## What, if anything, moves while the Lead Rat's death runs: the street itself, a
## hand (the picker), the Church's page, an Awakening, an arrival or the ESC menu.
func _stir(scene: Node) -> String:
	var out := ""
	if not get_tree().paused:
		out += "street "
	if scene.picker.visible:
		out += "hand "
	if scene.church.page.visible:
		out += "church "
	if scene.awakening.playing():
		out += "awakening "
	if scene.announce.playing():
		out += "arrival "
	if scene.get_node("HUD")._pause.is_open():
		out += "pause "
	return out
