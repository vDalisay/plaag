extends RefCounted

const Gatewarden := preload("res://scripts/modes/endless/first_night/gatewarden.gd")

var f: Node
var g: Node
var lead: Node3D
var cam: Camera3D
var home: Vector3
var film := false

func frames(n: int) -> void:
	for i in n:
		await g.get_tree().physics_frame

func shot(id: String) -> void:
	if film:
		await f.capture_frame(id)
		print("STILL ", id, " view=", cam._swarm_height(), " size=", cam.size)

## --boss-street --film-check --feast-film: every frame of the boss's fall and his
## feast, as feast_0000.jpg on, to be run together (ffmpeg -i feast_%04d.jpg).
var reel := -1

func roll(n: int) -> void:
	for i in n:
		await frames(1)
		if reel >= 0:
			await f.capture_frame("feast_%04d" % reel)
			reel += 1

func clear_rats() -> void:
	for id in g._colony.sim.rat_ids():
		g._colony.sim.kill_rat(id)
	g._colony.settle()

func reset() -> void:
	lead.position = home
	lead.velocity = Vector3.ZERO
	lead.god_mode = false
	lead.health = lead.max_health
	lead.restore_wounds({})
	lead._invulnerable_left = 0.0
	lead._knock_left = 0.0
	lead.wound_cause = ""

func observe(what: String, ok: bool) -> void:
	print("BLOW ", what, " cause=", lead.wound_cause, " health=", lead.health, " stun=", lead.stun_left, " bleed=", lead.bleed_ticks, " kick=", lead._knock_vel.length()*0.125 if lead._knock_left > 0.0 else 0.0)
	f.check(ok, what)

func hunter(id: String) -> Node3D:
	var b: Node3D = g.call_hunter(id)
	b.position = home - Vector3.RIGHT * 3.0
	b.set_physics_process(false)
	b.has_arrived = true
	return b


func town_tells() -> void:
	# Seconds to first contact on the actual mark, including the note's capture.
	var tells := {
		"catcher": {"rage": 1.05, "drop": 1.30, "snare": 1.20},
		"doctor": {"flask": 1.35, "vapour": 2.00, "gape": 1.40, "lance": 1.25},
		"piper": {"note": 0.99, "reel": 1.40, "leap": 1.50},
	}
	var barrages := {"catcher": [1, 1.48], "doctor": [4, 1.18], "piper": [3, 1.35]}
	var flask_size := 0.0
	for kind: String in tells:
		var b := hunter(kind)
		b.position = home - Vector3.RIGHT * 4.1
		for move_name: String in tells[kind]:
			b.enter("walk", 0.1)
			var started: bool = b.playground_move(move_name)
			var seconds: float = tells[kind][move_name]
			f.check(started and b.zone != null and b.zone.danger_time_left + 0.00001 >= seconds, kind + " tell " + move_name)
			if move_name == "note":
				clear_rats()
				var sim: ColonySim = g._colony.sim
				var straight: Vector3 = b.position + b.heading * 3.25
				var off := sim.add_rat(false, straight)
				var on := sim.add_rat(false, straight + b.heading.cross(Vector3.UP) * 2.0)
				b._physics_process(0.99)
				f.check(b.dancers.is_empty(), "No capture before the count-in")
				b._physics_process(0.12)
				b._physics_process(0.12)
				f.check(b.dancers.has(on) and not b.dancers.has(off) and not b.zone.danger_contains(b.position - b.heading * 0.1), "S takes the crest, spares the chord and cuts off at the start")
				b.release()
				clear_rats()
			if move_name == "flask" and b.figure:
				flask_size = flask_release(b, "aloft1", "throw")
			if started and move_name in ["drop", "snare", "gape", "lance", "reel", "leap"]:
				# At 4.1 m all six marks cover the Lead Rat. Step to contact,
				# then through the exposed recovery on the hunter's clock.
				var corner := -1
				var spared := -1
				var sim: ColonySim = g._colony.sim
				if kind == "piper":
					var edge: float = b.zone.danger_radius - 0.1
					var at: Vector3 = b.zone.danger_center
					corner = sim.add_rat(false, at + Vector3(edge, 0, edge))
					spared = sim.add_rat(false, at if move_name == "reel" else at + Vector3.RIGHT * (edge + 0.2))
				var before: float = lead.health
				b._physics_process(b.duration)
				if kind == "piper":
					f.check(not sim.has_rat(corner) and sim.has_rat(spared), move_name + " takes the corner only")
					clear_rats()
				f.check(lead.health < before and b.weak and b.action == move_name + "_rest", move_name + " contact")
				var rest: float = b.duration
				b._physics_process(rest)
				f.check(b.action == "walk" and rest + b.duration >= 2.3, move_name + " recovery")
				reset()
		if kind == "catcher":
			b._lost_dog()
			f.check(b.zone.danger_time_left >= 1.30, "Lost dog tell")
		b.enter("walk", 0.1)
		var expected: Array = barrages[kind]
		if b.playground_move("barrage"):
			f.check(b.barrage.waves.size() == expected[0], kind + " waves")
			for wave in b.barrage.waves:
				f.check(wave.warn >= expected[1], kind + " barrage tell")
		else:
			f.check(false, kind + " barrage")
		if kind == "piper":
			b.raid.playground_ward()
			f.check(b.raid.cast != null and b.raid.cast.left >= 2.50, "Silent lanes tell")
			b.raid.finish_ward()
		b.queue_free()
		await frames(3)
	if flask_size > 0.0:
		var lad: Node3D = g.vigil.bring_journeyman(home - Vector3.RIGHT * 5.0, true, "doctor")
		lad.begin_flask(home)
		f.check(is_equal_approx(flask_release(lad, "aloft", "cast"), 0.8 * flask_size), "Journeyman flask size")
		lad.queue_free()
		await frames(3)


func flask_release(b: Node3D, held: String, thrown: String) -> float:
	var fig: Node3D = b.figure
	b._physics_process(0.50)
	var hand: Vector3 = fig.block.to_global(fig.Foundry.KINDS[fig.drawn].POSES[held].right)
	var ready: bool = not b.bottle.visible and fig.block.mesh == fig.Foundry.now(fig.drawn, held)
	b._physics_process(0.014)
	f.check(ready and b.bottle.visible and fig.block.mesh == fig.Foundry.now(fig.drawn, thrown)
		and b.bottle.global_position.distance_to(hand) < 0.1, fig.drawn + " flask leaves raised hand")
	return b.bottle.block.global_basis.get_scale().x


func harbour_tells() -> void:
	# Walk turns on the square. Check the locked boundaries, then straddle
	# the end of the warning on the hunter's own clock.
	var sim: ColonySim = g._colony.sim
	# Distance, warning, exposed rest.
	const TURNS := {
		"quarantine_master": {"gavel": [3, 1.45, 1.3], "cordon": [5, 1.5, 1.4]},
		"net_caster": {"bolas": [4, 1.3, 1.2], "trawl": [7, 1.3, 1.4]},
	}
	for kind: String in TURNS:
		var b := hunter(kind)
		var master := kind == "quarantine_master"
		for move: String in TURNS[kind]:
			reset()
			var turn: Array = TURNS[kind][move]
			b.position = home - Vector3.RIGHT * turn[0]
			b.enter("walk", 0.1)
			b.beat_count = 3 if master else 1
			b.advance(lead)
			var z: DangerZone = b.zone
			var warn: float = turn[1]
			f.check(b.action == move and z != null and z.danger_time_left >= warn, move + " tell")
			if not z:
				continue
			var safe: Vector3 = b.position
			if move in ["cordon", "trawl"]:
				var half := 0.45 if master else 1.1
				var start := 1.2 if master else 0.0
				var length := 9.0 if master else 8.0
				safe = home + Vector3.BACK * (half + 0.01)
				var middle: Vector3 = b.position + Vector3.RIGHT * (start + length / 2)
				f.check(z.danger_center.is_equal_approx(middle) and z.danger_radius == length / 2
					and z.lane_half_width == half and not z.danger_contains(safe), move + " strip")
			else:
				safe += Vector3.RIGHT * (3.41 if master else 3.39)
				f.check(z.danger_radius == (3.4 if master else 5.0) and not z.danger_contains(safe), move + " ring")
			var caught := sim.add_rat(false, home)
			var spared := sim.add_rat(true, safe)
			b._physics_process(warn - 0.01)
			f.check(lead.health == lead.max_health and sim.has_rat(caught) and z.is_active(), move + " waits")
			b._physics_process(b.remaining)
			var pulled := sim.has_rat(caught) and sim.rat_position(caught).distance_to(b.position) < 0.5
			var followers := pulled if move == "trawl" else not sim.has_rat(caught)
			f.check(followers and sim.has_rat(spared) and sim.rat_position(spared).is_equal_approx(safe)
				and lead.position == home and is_equal_approx(lead.max_health - lead.health, 1.0), move + " contact")
			f.check(not z.is_active() and b.weak and b.action == move + "_rest" and b.duration == turn[2], move + " recovery")
			clear_rats()
		b.playground_move("barrage")
		var waves: Array = b.barrage.waves
		f.check(waves.size() == (1 if master else 2) and waves[0].warn >= (1.6 if master else 1.3)
			and (master or (waves[1].warn >= 1.3 and waves[1].delay == 0.55)), kind + " barrage tells")
		b.queue_free()
		await frames(3)
	reset()


func pits_tells() -> void:
	# Ordinary choices on the Square. Distance, warning, open rest, radius
	# (half length for the Jet), distance to the centre of the first mark.
	const TURNS := {
		"fumigator": {"jet": [7, 1.65, 1.4, 4.5, 5.5], "censer": [3, 1.65, 1.3, 4.6, 0]},
		"gravedigger_captain": {"tamp": [3, 1.35, 1.3, 2.8, 2.6], "spadeful": [7, 1.4, 1.3, 1.8, 7]},
	}
	var sim: ColonySim = g._colony.sim
	for kind: String in TURNS:
		var b := hunter(kind)
		for move: String in TURNS[kind]:
			reset()
			var turn: Array = TURNS[kind][move]
			var warn: float = turn[1]
			b.position = home - Vector3.RIGHT * turn[0]
			b.enter("walk", 0.1)
			b.beat_count = 2 if move == "spadeful" else 0
			b.advance(lead)
			var marks: Array = [b.zone] if b.zone else b.landings.duplicate()
			f.check(b.action == move and b.duration >= warn and marks.size() == (3 if move == "spadeful" else 1), move + " tell")
			if marks.is_empty():
				continue
			# Each strike on its own drawing (step 4 cut them all): the earth
			# as it leaves the blade, the rest as
			# the mark bites.
			var release := warn * 0.45 if move == "spadeful" else warn
			var key: String = {"spadeful": "heave_hit"}.get(move, move + "_hit")
			var seen := struck_at(kind, move, warn, release)
			f.check(seen == key and b.Drawings.POSES.has(key), move + " strike drawing " + seen)
			var safe: Vector3 = b.position - Vector3.RIGHT
			if move == "jet":
				safe = home + Vector3.BACK * 0.81
				f.check(marks[0].lane_half_width == 0.8, "Jet width")
			if move == "censer":
				safe = b.position + Vector3.RIGHT * 2.19
				f.check(marks[0].inner == 2.2 and marks[0].patch.size.is_equal_approx(Vector2(3.4, 1.2)), "Censer band")
			var caught := PackedInt32Array()
			for i in marks.size():
				var z: DangerZone = marks[i]
				var dir := Vector3.RIGHT.rotated(Vector3.UP, (i - 1) * 0.54) if move == "spadeful" else Vector3.RIGHT
				var centre: Vector3 = b.flat(b.position) + dir * turn[4]
				f.check(z.danger_center.is_equal_approx(centre) and z.danger_radius == turn[3]
					and z.danger_time_left >= warn and not z.danger_contains(safe), move + " mark " + str(i))
				caught.append(sim.add_rat(false, centre if marks.size() > 1 else home))
			var spared := sim.add_rat(true, safe)
			b._physics_process(warn - 0.01)
			f.check(lead.health == lead.max_health and sim.has_rat(caught[0]) and marks[0].is_active(), move + " waits")
			b._physics_process(b.remaining)
			if move == "censer":
				f.check(marks[0].patch.mode == b.Light.ASH, "Censer leaves the marked edges")
			f.check(is_equal_approx(lead.max_health - lead.health, 1.0) and b.weak and b.action == move + "_rest"
				and b.duration == turn[2], move + " contact and recovery")
			for i in marks.size():
				f.check(marks[i].is_active() == (move == "spadeful") and not sim.has_rat(caught[i]) and sim.has_rat(spared), move + " followers " + str(i))
			if move == "spadeful":
				b._step_fire(5.99, lead)
				f.check(b.fires.size() == 3 and b._burns(home) and not b._burns(safe), "Quicklime burns inside its three marks")
				b._step_fire(0.01, lead)
				f.check(b.fires.is_empty(), "Quicklime clears after six seconds")
			clear_rats()
		pits_old_tells(b)
		b.queue_free()
		await frames(3)
	reset()


func pits_old_tells(b: Node3D) -> void:
	if b.kind == "fumigator":
		b.playground_move("fumigate")
		f.check(b.zone.danger_time_left >= 1.65, "Fumigate tell")
		b.playground_move("pots")
		f.check(b.pending_marks.size() == 2 and b.pending_marks[0].zone.danger_time_left >= 1.15, "Pot tell")
		if b.figure:
			b._physics_process(0.0)
			pots_leave(b, 0.69, 2)
		b.raid.begin(2)
		f.check(b.pending_marks.size() == 4 and b._ward_mark_left >= 0.95, "Ward pots tell")
		if b.figure:
			pots_leave(b, 0.6, 4)
		b.raid.finish_ward()
		return
	b.playground_move("barrage")
	var waves: Array = b.barrage.waves
	if b.kind == "gravedigger_captain":
		f.check(waves.size() == 6 and waves[0].warn >= 1.2 and waves[5].delay >= 1.2, "Spade line tells")
		b.playground_move("dig")
		f.check(b.pending_dig.dur >= 1.05, "Dig tell")
		b.advance(lead)
		b.enter("walk", 4.0)
		b._physics_process(10.65)
		f.check(b.action == "cave" and b.duration >= 1.35 and b.trenches[0].cave_zone.danger_time_left >= 1.35, "Cave-in order")
		b._physics_process(b.duration)
		f.check(b.action == "walk" and b.cave_ins == 1, "Order ends with the cave-in")
		b.ward_begin(2)
		b.ward_tick(0.2)
		f.check(b.pending_dig.dur >= 1.05 * 0.85, "Ward dig tell")
		b.during(0.9, lead)
		b.ward_tick(0.9)
		f.check(b.trenches[-1].cave_warn_dur >= 1.35 * 0.85, "Ward II cave-in tell")
		var grave: Dictionary = b.trenches[-1]
		b._step_trenches(7.99, lead)
		f.check(grave.blocking, "Ward grave stays open")
		b._step_trenches(0.01, lead)
		f.check(not grave.blocking, "Ward grave fills at eight seconds")


func pots_leave(b: Node3D, at: float, count: int) -> void:
	b._physics_process(at - 0.01)
	var held: bool = b.flights.is_empty()
	b._physics_process(0.01)
	var fig: Node3D = b.figure
	var hand: Vector3 = fig.block.to_global(b.Drawings.POSES["throw"].right)
	f.check(held and b.flights.size() == count and fig.block.mesh == fig.Foundry.now(fig.drawn, "throw")
		and b.flights[-1].global_position.distance_to(hand) < 0.01 and is_equal_approx(b.flights[0].scale.x, 1.8), "Pots leave the glove")


## Ordinary choices, with a rat in each mark and a spare just outside
## (or just inside the safe centre).
func country_tells() -> void:
	# Lead distance, tell, open rest, radius, safe centre, base wound.
	const TURNS := {
		"mother_of_cats": {"tom": [7, 1.5, 1.3, 1.9, 0, 1.0], "claw": [3, 1.35, 1.2, 4.5, 0.6, 1.0]},
	}
	var sim: ColonySim = g._colony.sim
	for kind: String in TURNS:
		var b := hunter(kind)
		b._skirt_turn = 2
		for move: String in TURNS[kind]:
			reset()
			var turn: Array = TURNS[kind][move]
			var warn: float = turn[1]
			var hole: float = turn[4]
			b.position = home - Vector3.RIGHT * turn[0]
			b.enter("walk", 0.1)
			b.advance(lead)
			f.check(b.action == move and b.duration >= warn, move + " tell")
			if b.action != move:
				continue
			var marks: Array = [b.zone]
			var safe: Vector3 = b.position + Vector3.RIGHT * (hole - 0.05)
			var caught := PackedInt32Array()
			f.check(marks.size() == 1, move + " marks")
			for i in marks.size():
				var z: DangerZone = marks[i]
				var centre: Vector3 = b.flat(b.position) if hole else b.flat(home)
				f.check(z.danger_center.is_equal_approx(centre) and is_equal_approx(z.danger_radius, turn[3])
					and z.danger_time_left >= warn + 0.2 * i and not z.danger_contains(safe)
					and (hole == 0 or z.inner == hole), move + " mark " + str(i))
				if move == "claw":
					f.check(z.arc_dir.is_equal_approx(Vector3.RIGHT) and z.arc_half == 0.9 and not z.danger_contains(b.position - Vector3.RIGHT), "Claw facing")
				caught.append(sim.add_rat(false, centre if marks.size() > 1 else home))
			var spared := sim.add_rat(true, safe)
			b._physics_process(0.0)
			if b.figure and move == "tom":
				var release := warn * 0.55
				b._physics_process(release - 0.01)
				var held: bool = b.flights.is_empty()
				b._physics_process(0.01)
				f.check(held and b.flights.size() == 1 and is_equal_approx(b.flights[0].scale.x, 1.6), move + " release")
			b._physics_process(b.remaining - 0.01)
			f.check(lead.health == lead.max_health and sim.has_rat(caught[0]) and marks[0].is_active(), move + " waits")
			b._physics_process(b.remaining)
			f.check(is_equal_approx(lead.max_health - lead.health, turn[5]) and b.weak and b.action == move + "_rest"
				and b.duration == turn[2], move + " contact and recovery")
			for i in marks.size():
				f.check(not marks[i].is_active() and not sim.has_rat(caught[i]) and sim.has_rat(spared), move + " followers " + str(i))
			if b.figure and move == "tom":
				b._physics_process(0.99)
				var ran: bool = b.flights.size() == 1
				b._physics_process(0.02)
				f.check(ran and b.flights.is_empty(), "Tom returns to her shoulder")
			clear_rats()
		b._clear_cats(false)
		b.playground_move("barrage")
		var waves: Array = b.barrage.waves
		f.check(waves.size() == 2 and waves[0].warn >= 1.25 and waves[1].warn >= 1.25 and waves[1].delay >= 0.95, "Rakes tell")
		b.playground_move("pour")
		f.check(b.pending_pour.dur >= 1.05, "Pour tell")
		b._physics_process(b.duration)
		f.check(b.cats.size() == 10 and absf(b.flat_dist(b.position, b.cats[0].position) - 2.4) < 0.01, "Cats leave the hem")
		b.ward_begin(2)
		f.check(b.pending_pour.dur >= 1.0, "Ward pour tell")
		b.queue_free()
		await frames(3)
	reset()


func moving_blows() -> void:
	var sim: ColonySim = g._colony.sim
	for turn in [
		["field_burner", "gallop", 1.5, 0.9, "gal0"],
		["field_burner", "bale", 1.6, 2.1, "bale_back"],
		["field_burner", "barrage", 1.5, 1.5, "charge0"],
		["rat_knotter", "throw", 1.5, 0.95, "throw1"],
		["rat_knotter", "swing", 1.43, 5.6, "swing_hit"],
		["rat_knotter", "slam", 1.63, 2.5, "slam_hit"],
		["rat_knotter", "barrage", 1.35, 7.1, "spinning0"],
		["bone_burner", "barrage", 1.5, 0.8, "sky0"],
	]:
		reset()
		var b := hunter(turn[0])
		var move: String = turn[1]
		var what: String = turn[0] + " " + move
		b.position = home - Vector3.RIGHT * (4.0 if move in ["slam", "swing"] else 6.0)
		b.enter("walk", 0.1)
		var safe: Vector3 = home + Vector3.BACK * turn[3]
		var victim := sim.add_rat(false, home)
		var spared := sim.add_rat(false, safe)
		f.check(b.playground_move(move) and b.duration >= turn[2], what + " warning")
		var z: DangerZone = b.landings[0] if b.kind == "bone_burner" else b.zone
		f.check(z.danger_contains(home) and not z.danger_contains(safe), what + " mark")
		b._physics_process(b.remaining - 0.01)
		f.check(sim.has_rat(victim) and lead.health == lead.max_health, what + " waits")
		var tell: String = b.pose_action()
		var warned: float = b.duration
		b._physics_process(b.remaining)
		# A held drawing keeps its clock when the moving front takes over.
		var since := (warned if tell == b.pose_action() else 0.0) + 1.0 / 24.0
		var key: String = b.Drawings.drawing(b.pose_action(), b.pose_phase(), since, 0.0, 1.0)[0]
		f.check(key == turn[4] and b.Drawings.POSES.has(key), what + " starts on " + key)
		if b.kind == "rat_knotter" and move == "barrage":
			b._physics_process(1.0)
			f.check(sim.has_rat(victim) and lead.health == lead.max_health, "First turn falls short of six metres")
		if move not in ["swing", "slam"]:
			b._physics_process(b.remaining)
		f.check(not sim.has_rat(victim) and sim.has_rat(spared) and lead.health < lead.max_health, what + " contact")
		if move == "throw":
			reset()
			victim = sim.add_rat(false, home)
			f.check(b.zone.arc_dir.dot(Vector3.RIGHT) < -0.99 and b.duration >= 1.5 and b.pose_action() == "drag", "Drag warns in reverse")
			b._physics_process(b.remaining)
			f.check(sim.has_rat(victim), "Drag waits")
			b._physics_process(b.remaining)
			f.check(not sim.has_rat(victim) and sim.has_rat(spared) and lead.health < lead.max_health, "Drag hits again")
		if move == "gallop":
			b._step_fire(7.99, lead)
			f.check(b._burns(home) and not b._burns(safe), "Gallop leaves its own lane on fire")
			b._step_fire(0.01, lead)
			f.check(b.fires.is_empty(), "Gallop clears in eight seconds")
		clear_rats()
		b.queue_free()
		await frames(2)
	reset()


func run(flow: Node) -> void:
	f = flow
	g = f.scene
	lead = g._rat
	cam = g.get_viewport().get_camera_3d()
	film = "--film-check" in OS.get_cmdline_user_args()
	g.rites.movement.offered = true
	g.vigil.on = false
	g.next_hand = INF
	g._spawner.set_physics_process(false)
	g.church.next = 4
	if "--boss-street" in OS.get_cmdline_user_args():
		await street()
		return
	home = g.squares.take(g)
	lead.position = home
	lead.god_mode = true
	cam.snap()
	await frames(24)
	clear_rats()
	cam.least_view = 13
	cam.snap()
	await frames(12)
	print("REVIEW at ", home)
	if "--throw-check" in OS.get_cmdline_user_args():
		await lasting_throws()
		return
	if "--boss-close" in OS.get_cmdline_user_args():
		await defend()
		return
	# Exercise the presenter with the normal page allowed for the film.
	if film:
		f.remove_from_group("endless_flow_check")
		Settings.boss_announcements = true
	for i in 2:
		var b := hunter("piper")
		g.plates._boss_head = ""
		b.presented.emit()
		await frames(3)
		print("PIPER ", i, " seen=", g.announce.seen, " page=", g.announce.playing(), " card=", g.plates._boss_head)
		f.check(g.announce.seen.has("piper") and (i == 0 or g.plates._boss_head == "piper") and (not film or (g.announce.playing() if i == 0 else not g.announce.playing() and g.plates._boss_t >= 0.0)), "Piper page once")
		if g.announce.playing():
			await f.wait_seconds(0.65)
			await shot("intro_page")
			g.announce.leave()
			for k in 150:
				if not g.announce.playing(): break
				await frames(1)
		if i == 1:
			await frames(36)
			await shot("intro_card")
		b.queue_free()
		await frames(3)
	if film:
		f.add_to_group("endless_flow_check")
	await frames(130)
	var b := hunter("executioner")
	reset()
	b.enter("walk", 0.0)
	b.advance(lead)
	b.advance(lead)
	observe("axe arc", lead.bleed_ticks == 6)
	var after: float = lead.health
	var hit: float = lead.max_health - after
	lead.hit(1.0, home, "net")
	f.check(lead.health == after and lead.stun_left == 0, "No effects on invulnerable hit")
	await frames(46)
	await shot("bleeding")
	if film:
		for i in 12:
			await frames(3)
			await shot("bleed_%02d" % i)
	await frames(148)
	print("BLEED loss=", after - lead.health, " hit=", hit)
	f.check(is_equal_approx(after - lead.health, hit * 0.4) and lead._invulnerable_left == 0, "Bleed payment")
	reset()
	b.enter("walk", 0.0)
	b.turns_to_barrage = 0
	if b._try_barrage(lead):
		var rush = b.barrage
		# One attack (the user's ask of 2026-12-15): the slash's wide fan is
		# marked with the lane, and lands where and as the run stops.
		var ran: float = rush.length - 0.6
		if film:
			# Filmed through the hunt's own step, so his clock, and with it his
			# drawing, moves with the barrage. Sample times only go forward.
			b._physics_process(0.0)
			for k in 8:
				b._physics_process(ran / 8.0)
		else:
			rush.step(b, lead, ran)
		var stop: Vector3 = rush.lane.finish if rush.lane else b.position
		f.check(rush.lane != null and rush.waves[0].zones[0].arc_half > 1.4, "Dash and its slash are marked as one")
		if film:
			# Mid-dash, coming on at speed: what he leaves in the street behind him.
			var mid: float = rush.lane.DRAW + rush.lane.RUN * 0.8
			for k in 4:
				b._physics_process((mid - ran) / 4.0)
			ran = mid
			cam.least_view = 22
			cam.snap()
			await frames(2)
			await shot("executioner_dash")
			# Coming round as he stops, just before the slash lands.
			lead.position = stop + b.heading * 3.0 + Vector3.BACK * 1.7
			b._physics_process(rush.length - 0.08 - ran)
			ran = rush.length - 0.08
			cam.snap()
			await frames(3)
			await shot("executioner_slash")
			cam.least_view = 13
		rush.step(b, lead, rush.length - ran)
		f.check(rush.lane == null and b.position.distance_to(stop) < 0.01 and rush.waves.is_empty(), "Slash lands as the run stops")
		if film:
			# The axe's cleave across the arc, and the cobbles it throws.
			cam.least_view = 22
			for i in 3:
				await frames(2)
				await shot("executioner_cleave_%d" % i)
			cam.least_view = 13
	observe("dash", lead._knock_left > 0 and lead._knock_vel.length() >= 32)
	b.clear_zone()
	b.queue_free()
	await frames(3)
	reset()
	b = hunter("catcher")
	b.enter("taunt", 0.0)
	b.advance(lead)
	b.advance(lead)
	observe("rage", lead._knock_left > 0)
	b.queue_free()
	await frames(3)
	reset()
	b = hunter("mother_of_cats")
	var cat: Node3D = b.spawn_feral_cat(0.0)
	clear_rats()
	cat.begin_pounce(home + Vector3.RIGHT * 0.2)
	cat._land_pounce()
	observe("pounce", lead._knock_left > 0)
	# Keep the Adults in contact until their first Bites, beyond Swipe reach.
	# A Lead Rat hit used to finish this kill and hide missed swarm Bites.
	cat.set_physics_process(false)
	cat.global_position = home + Vector3.RIGHT * 5.0
	var sim: ColonySim = g._colony.sim
	for i in 14:
		sim.add_rat(false, cat.global_position, 0)
	for tick in 90:
		for id in sim.rat_ids():
			sim.set_rat_position(id, cat.global_position)
		await frames(1)
		if cat.is_dead():
			break
	f.check(cat.is_dead() and b.cats_killed == 1, "The swarm kills a feral cat without a Swipe")
	clear_rats()
	b.queue_free()
	await frames(3)
	reset()
	b = hunter("gravedigger_captain")
	var trench: Dictionary = b.open_trench(home + Vector3.BACK, Vector3.RIGHT, 6.0)
	b._begin_cave_in_warn(trench)
	b._execute_cave_in(trench, lead)
	observe("cave", lead.stun_left == 0.6)
	b.queue_free()
	await frames(3)
	reset()
	b = hunter("quarantine_master")
	var spec: Dictionary = b.build_pen_spec(home - Vector3.BACK * 2.0, Vector3.RIGHT, Vector3.BACK, 3.0, 4.0, false)
	b.begin_pen_mark(home, home + Vector3.RIGHT*8, false, spec)
	f.check(b.duration >= 1.35 and b.pending_pens[0].zone.danger_time_left >= 1.35, "Pen tell")
	b._finish_pending_pens()
	observe("pen", lead.stun_left == 0.6)
	b.queue_free()
	await frames(3)
	reset()
	b = hunter("net_caster")
	b.begin_cast_net(home)
	f.check(b.duration >= 1.15 and b.pending_casts[0].zone.danger_time_left >= 1.15, "Net tell")
	b._land_pending_casts()
	observe("net", lead.stun_left == 0.8)
	f.check(harbour_blows(), "Harbour blows on their drawings")
	f.check(pits_blows(), "Pits blows on their drawings")
	f.check(country_blows(), "Countryside blows on their drawings")
	f.check(gate_blows(), "Gatewarden blows on their drawings")
	f.check(church_blows(), "Church blows on their drawings")
	f.check(preload("res://tests/church_cuts.gd").new().run(g.church.cast), "Church drawings within their budget")
	f.check(sealed_blows(), "Church sealed blows on their drawings")
	f.check(sealed_tells(), "Church sealed tells no shorter")
	f.check(sealed_cuts(), "Church sealed drawings under 6000 triangles")
	g.rites.movement.choose("burrow")
	Input.action_press("move_right")
	Input.action_press("surge")
	Input.action_press(g.rites.movement.ACTION)
	await frames(25)
	f.check(not lead.surging and lead.velocity.is_zero_approx() and g.rites.movement.left <= 0, "Controls held")
	Input.action_release("move_right")
	Input.action_release("surge")
	Input.action_release(g.rites.movement.ACTION)
	await shot("stunned")
	if film:
		await frames(30)
		lead.stun_left = 0.0
		lead.stun_rest = 0.0
		lead.stun(0.8)
		for i in 17:
			await shot("daze_%02d" % i)
			await frames(2)
	await frames(30)
	lead.stun(0.8)
	f.check(lead.stun_rest > 2.7 and lead.stun_left == 0, "Stun immunity")
	b.queue_free()
	await frames(4)
	if not film:
		reset()
		lead.hit(1.0, home, "butcher_charge")
		lead._bleed(1.5)
		lead._invulnerable_left = 0.0
		lead.hit(0.5, home, "executioner_arc")
		lead.stun(0.6)
		var snap: Dictionary = g.snapshot_run()
		lead.restore_wounds({})
		lead.restore_wounds(snap.wounds)
		f.check(lead.bleed_owner.get("id") == "Butcher" and lead.bleed_ticks == 6 and lead.stun_left == 0.6 and is_equal_approx(lead.bleed_damage*6,0.2), "Refresh and save")
		for move in ["burrow", "rooftop"]:
			reset()
			lead.hit(1.0, home, "executioner_arc")
			lead._invulnerable_left = 0
			g.rites.movement.held = move
			g.rites.movement.left = 0.8
			var before: float = lead.health
			lead.hit(1.0, home, "net")
			lead.hit(1.0, home, "axe")
			lead._bleed(0.5)
			f.check(lead.health == before and lead.stun_left == 0 and lead._knock_left == 0, move)
			g.rites.movement.left = 0.0
		g.rites.movement.held = "burrow"
		print("DODGE refresh, snapshot, burrow, rooftop failures=", f.failures)
	for kind in ["Butcher", "Knight"]:
		reset()
		# Stand beyond chop range to exercise the Butcher's bleeding charge.
		var t: RefCounted = g.rites.wear(null, g.perks["reach"], kind, home - Vector3.RIGHT * 3.5)
		t.fight._warn(lead.position - t.person.position)
		t.fight._strike()
		observe(kind, lead.stun_left == 0.5 if kind == "Knight" else lead.bleed_ticks == 6)
		lead.god_mode = true
		lead.position = home + Vector3.BACK * 5
		t.person.infection._set_value(100.0)
		await frames(40)
		if kind == "Knight":
			await gnaw(t, kind)
		else:
			g.rites._unwear(t)
	reset()
	b = hunter("piper")
	var piper: RefCounted = g.rites.trophies.back()
	piper.perk = "gnaw"
	b._on_died()
	await frames(44)
	await gnaw(piper, "Piper")
	await frames(125)
	if not film:
		reset()
		await lasting_throws()
		await town_tells()
		await harbour_tells()
		await pits_tells()
		# These encounters are built directly, bypassing Schedule.spawn's
		# on-demand cast preparation. The review uses every Church cast.
		g.church._print()
		church_tells()
		holy_marks()
		await country_tells()
		await moving_blows()
		# The review has finished with the street fights. Their spent marks
		# still occupy the Light pool until it processes the fade.
		var light: Node = g.church.light
		light.clear()
		# Use the fade's own clock, including hit-stop.
		var fade := g.get_tree().create_timer(3.0, false) as SceneTreeTimer
		while not light.patches.is_empty() and fade.time_left > 0.0:
			await g.get_tree().process_frame
		# A Follower born during the fade would shield the first strike.
		clear_rats()
		sealed_turns()
		await gate_tells()
		f.check(wrath_blows(), "Wrath blows on their drawings")
		await frames(2) # Let the departed gods leave the Exterminator group.
	if not film:
		await swarm_crossing()
	await defend()
	await inquisitor()
	if not film:
		elite_tells()
		rooted_young()


func rooted_young() -> void:
	var arms: Node = g.effects.arms
	var people: Array = f._market(home, [])
	var thick := home + Vector3.RIGHT * 5.0
	for i in people.size():
		people[i].position = thick + Vector3.BACK * (0.25 * i) if i < 4 else home - Vector3.RIGHT * 4.0
	g.grant_perk("march")
	arms.place(people)
	arms.clock += arms.BEAT
	arms.tests = 0
	arms.hits = 0
	arms._procession(true)
	f.check(arms.roots.size() == 1 and arms.roots[0].distance_to(thick) < 1.0, "Young rises in the larger cluster")
	var planted: Array = arms.roots.duplicate()
	lead.position += Vector3.LEFT * 6.0
	arms.clock += 2.0
	arms._procession(true)
	f.check(arms.roots == planted, "Young stays put when the Lead Rat leaves")
	lead.position = home
	g.grant_perk("upgrade_march")
	arms.clock += 2.1
	arms._procession(true)
	f.check(arms.roots.size() == 3 and arms.roots.has(home - Vector3.RIGHT * 4.0), "Next planting reaches the other cluster too")


## The real street and the real feeds, with a staged arrival and a shorter
## wait between mouthfuls. --boss-street [--film-check [--feast-film]]; the feast film
## eats at a pace a viewer can follow (builds/anim/pass/feast_fb4.mp4).
func street() -> void:
	clear_rats()
	lead.god_mode = true
	g.quiet_until = INF
	var chunk: Node = g.chunks[Vector2i.ZERO]
	var lot: Dictionary = chunk._houses[0]
	var other: Dictionary = chunk._houses[1]
	var at := Vector3(lot.center.x, 0, lot.center.y)
	var next := Vector3(other.center.x, 0, other.center.y)
	var front := Vector3.FORWARD * signf(at.z)
	var start: Vector3 = at + front * (lot.size.y * 0.5 + 2.5)
	lead.position = start + Vector3.RIGHT * signf(next.x - at.x) * 5.0
	cam.least_view = 24
	cam.snap()
	await frames(12)
	await shot("street_1_before")
	g.squares.parcels[chunk.coordinate] = [chunk.bounds]
	g.squares.open(g, chunk.coordinate, chunk)
	g.squares.waiting = start
	var b: Node3D = g.call_hunter("executioner")
	b.has_arrived = true
	b.enter("walk", 5.0)
	b._stand_until = 5.0
	await frames(8)
	await shot("street_2_arrival")
	f.check(not lot.house.fallen and lot.root.visible and g._colony.nav.is_blocked_xy(at.x, at.z), "House in view stands at arrival")
	var elite: RefCounted = g.rites.wear(null, g.perks["reach"], "Knight", start)
	elite.person.position = start
	elite.fight._warn(at - start)
	f.check(elite.fight.marks[0].danger_contains(at + front * lot.size.y * 0.45), "Knight marks the wall")
	elite.fight.tick(elite.fight.left)
	f.check(not lot.house.fallen, "Elite leaves the wall standing")
	g.crowd.leave(elite.person)
	g.rites._unwear(elite)
	b.heading = -front
	b.enter("arc", 1.1)
	b.arc(b.REACH, b.HALF)
	await frames(53)
	await shot("street_3_mark")
	await frames(46)
	await shot("street_4_smash")
	await frames(32)
	f.check(lot.house.fallen and not other.house.fallen and not g._colony.nav.is_blocked_xy(at.x, at.z), "Only the marked wall falls and opens to the Colony")
	lead.position = at + Vector3.BACK * (lot.size.y * 0.5 + 1.2)
	cam.snap()
	Input.action_press("move_up")
	for i in 120:
		if lead.position.z <= at.z:
			break
		await frames(1)
	await shot("street_5_cross")
	await frames(45)
	Input.action_release("move_up")
	f.check(lead.position.z < at.z - lot.size.y * 0.5, "Lead Rat walks across the rubble")
	b.position = next + front * (other.size.y * 0.5 + 2.0)
	lead.position = next - front * (other.size.y * 0.5 + 1.5)
	cam.snap()
	b.heading = -front
	b.enter("walk", 6.0)
	await frames(70)
	await shot("street_6_walk")
	await frames(95)
	f.check(other.house.fallen and b.position.distance_to(next) < other.size.y * 0.5, "Boss walks through the second wall")
	lead.position = b.position + Vector3.RIGHT * 7.0
	if film and "--feast-film" in OS.get_cmdline_user_args():
		reel = 0
		cam.least_view = 14
		cam.snap()
	b.infection._set_value(100.0)
	await roll(180)
	var feast: Node3D = g.get_tree().get_first_node_in_group("boss_feast")
	f.check(is_instance_valid(feast) and feast.meals_left == 8 and feast.max_gorge, "Boss leaves eight heavy meals")
	if not is_instance_valid(feast):
		return
	lead.position = feast.position + Vector3.RIGHT * 2.7
	cam.least_view = 14
	cam.snap()
	var near: Node3D = g.crowd.drop_corpse(lead.position)
	f.check(g._colony.find_corpse(lead.position, 3.5) == feast, "Boss chosen before nearer body")
	g._colony.feed_time = 0.28 if reel < 0 else 0.6
	g._colony.breed_cooldown = 0.12 if reel < 0 else 0.25
	lead._feed_left = g._colony.feed_time
	await shot("street_7_feast")
	var eating := false
	var half := false
	f.check(not feast.halved, "Boss lies whole before the first meal")
	for i in 650:
		if not is_instance_valid(feast) or feast.meals_left <= 0:
			break
		if feast.meals_left == 4 and not eating:
			# Half of him gone: what is left lies where he fell (feast.gd), drawn so.
			half = feast.halved and (not is_instance_valid(feast.body) or feast.body.pose_key == "half_eaten")
			await shot("street_8_eating")
			eating = true
		await roll(1)
	f.check(half, "Feast shows what is left at four meals")
	f.check(not is_instance_valid(feast) and near.meals_left == 1, "Last meal clears only the boss")
	await shot("street_9_gone")
	if reel >= 0:
		await roll(60)
		print("FEAST_FILM frames=", reel)


func elite_tells() -> void:
	const Play := preload("res://scripts/modes/endless/elites/play.gd")
	# In turn order: distance, move, warning floor, number of marks, radius, standing rest.
	const TURNS := {
		"Butcher": [[5, "", 0.90, 4, 1.42, 1.5], [3, "chop", 0.90, 1, 1.4, 1.6]],
		"Leper": [[5, "", 1.20, 1, 3.05, 1.5], [3.5, "embrace", 1.20, 1, 1.6, 1.8]],
		"Sexton": [[6, "", 1.40, 1, 2.25, 1.9], [3, "coffin", 1.40, 1, 1.9, 1.9]],
		"Bear": [[4, "rush", 0.72, 1, 2.5, 1.5], [2, "maul", 0.80, 1, 2.2, 1.2]],
		"Manticore": [[3, "pounce", 1.15, 1, 1.6, 1.6], [7, "spines", 1.20, 5, 0.9, 1.8]],
		"Knight": [[3, "", 0.70, 1, 4.8, 0.5], [4, "thrust", 0.80, 1, 1.5, 1.2]],
		"Houndmaster": [[3, "bite", 0.72, 3, 1.93, 1.6], [6, "fire", 1.10, 3, 1.48, 1.6], [3, "dogs", 1.10, 1, 2.35, 1.6]],
		"Torchbearer": [[6, "", 1.00, 4, 1.30, 1.5], [6, "hurl", 1.00, 1, 1.5, 1.0]],
	}
	for kind: String in TURNS:
		var missing := PackedStringArray()
		for key: String in Play.PLAY[kind]:
			for row: Array in Play.PLAY[kind][key]:
				for pose: String in row[1]:
					var poses: Dictionary = Play.KINDS[kind].POSES
					if not poses.has(pose):
						missing.append(pose)
		f.check(missing.is_empty(), kind + " missing poses " + str(missing))
		var t: RefCounted = g.rites.wear(null, g.perks["reach"], kind, home)
		var fight: RefCounted = t.fight
		for turn: Array in TURNS[kind]:
			reset()
			t.person.position = home - Vector3.RIGHT * turn[0]
			var label := kind + " " + str(turn[1])
			var meal: Node3D
			if kind == "Sexton" and turn[1] == "":
				# Use the other side of the square, clear of earlier kills.
				# Rendered bodies put the meal at their middle, away from the drop point.
				meal = g.crowd.drop_corpse(home + Vector3.RIGHT * turn[0] + Vector3.BACK * 4.0)
				t.person.position = meal.position + Vector3.FORWARD * 4.0
				lead.position = t.person.position + Vector3.LEFT * turn[0]
			fight._warn(lead.position - t.person.position)
			var told: bool = fight.move == turn[1] and fight.left >= turn[2] and fight.marks.size() == turn[3]
			for mark: DangerZone in fight.marks:
				# The Bear's lane starts at its drawn jaws, ahead of the body: its length is a sum.
				told = told and mark.danger_time_left >= turn[2] and is_equal_approx(mark.danger_radius, turn[4])
			f.check(told, label + " tell")
			var sim: ColonySim = g._colony.sim
			var roster: RefCounted = g.rites.roster
			var mark0: DangerZone = fight.marks[0]
			var edge := mark0.lane_half_width if mark0.lane_half_width else mark0.danger_radius
			var test_edge: bool = fight.move in ["maul", "rush", "pounce", "thrust", "spines", "hurl"]
			var outside := -1
			var caught_edge := -1
			if test_edge:
				var side := Vector3.BACK if fight.move != "spines" else Vector3.LEFT
				outside = sim.add_rat(false, mark0.danger_center + side * (edge + 0.05))
				caught_edge = sim.add_rat(false, mark0.danger_center + side * (edge - 0.05))
			if not fight.shots.is_empty():
				var flames: RefCounted = fight.Vfx.get_vfx(g.get_tree()).flames
				var before: int = flames.n
				fight.tick(fight.left - 0.3)
				f.check(fight.shots[0].visible and flames.n == before, label + " no fire trail")
			if fight.move in ["fire", "spines"]:
				var torch: RefCounted = fight.Vfx.get_vfx(g.get_tree()).enemy_flames
				var lit: int = torch.n
				var ball = fight._fire[fight._fire.size() / 2]
				f.check(ball.line.danger_time_left >= turn[2] and ball.from.y > 1.0, label + " release")
				if fight.move == "spines":
					f.check(fight._fire.size() == 5 and is_equal_approx(fight._fire[0].line.direction.angle_to(fight._fire[4].line.direction), PI / 3), "Five lanes over 60 degrees")
				lead.position = ball.line.start.lerp(ball.line.finish, 0.5)
				var caught := sim.add_rat(false, lead.position)
				var burst: Vector3 = fight.marks[0].danger_center + Vector3.RIGHT * (0.7 if fight.move == "spines" else 1.0)
				var landing := sim.add_rat(false, burst)
				fight.tick(fight.left)
				f.check(sim.has_rat(caught) and lead.health == lead.max_health, label + " safe through the full tell")
				fight.tick(ball.travel * 0.5)
				f.check(not sim.has_rat(caught) and sim.has_rat(landing) and lead.health < lead.max_health, label + " wounds and kills in flight")
				reset()
				lead.position = ball.line.start.lerp(ball.line.finish, 0.5)
				fight.tick(0.01)
				f.check(lead.health == lead.max_health, label + " one wound per projectile")
				lead.position = burst
				fight.tick(fight.left)
				f.check(not sim.has_rat(landing), label + " kills beyond the lane")
				f.check(torch.n == lit, label + " no torch particles in flight or at impact")
			else:
				if fight.move == "thrust":
					fight.tick(0.39)
					f.check(fight.marks.size() == 1, "Second thrust waits for aim")
					fight.tick(0.01)
					f.check(fight.marks.size() == 2 and fight.marks[1].danger_time_left >= 0.8 and fight.marks[1].start == fight.goal, "Second thrust warned from first end")
					for strip: DangerZone in fight.marks:
						f.check(strip.has_meta(&"spear") and strip.has_meta(&"priority_telegraph") and strip.lane_half_width == 0.35, "Priority spear print spans the thrust")
				if fight.move != "hurl":
					lead.position = mark0.danger_center
				fight.tick(fight.left)
				if fight.move in ["rush", "pounce"]:
					f.check(lead.health == lead.max_health, label + " waits for travel")
					fight.tick(0.21)
					if fight.move == "pounce":
						f.check(fight.height > 1.0 and lead.health == lead.max_health, "Pounce still airborne")
					fight.tick(fight.left)
			if test_edge:
				f.check(sim.has_rat(outside) and not sim.has_rat(caught_edge), label + " sides of mark")
				if sim.has_rat(outside):
					sim.kill_rat(outside)
			if fight.phase == "hazard" and fight.move == "":
				fight.tick(0.01)
			var hit := is_equal_approx(lead.max_health - lead.health, 1.0)
			if fight.move != "" and kind != "Houndmaster":
				hit = hit and lead.wound_cause == kind.to_snake_case() + "_" + fight.move
				hit = hit and lead.stun_left == 0 and lead.bleed_ticks == 0 and lead._knock_left == 0
			f.check(hit, label + " contact")
			if fight.move == "thrust":
				var start: Vector3 = fight.origin
				reset()
				lead.position = fight.marks[0].danger_center
				fight.tick(0.39)
				f.check(is_equal_approx(start.distance_to(t.person.position), 3.0) and lead.health == lead.max_health, "First lunge and recoil")
				fight.tick(0.01)
				f.check(lead.health < lead.max_health and fight.move == "thrust2", "Second thrust 0.4 s later")
				fight.tick(fight.left)
				f.check(is_equal_approx(start.distance_to(t.person.position), 6.0), "Two lunges carry the Knight 6 m")
			if fight.move in ["hurl", "spines"]:
				var hurl: bool = fight.move == "hurl"
				var left_on_street: Array = roster.lines if hurl else roster.patches
				f.check(left_on_street.size() == (1 if hurl else 5), label + " landed")
				if not left_on_street.is_empty():
					var zone: DangerZone = left_on_street[0].zone
					reset()
					lead.position = home + Vector3.LEFT * 15.0
					roster.step_ground(0.5)
					if hurl:
						f.check(zone.danger_radius == 2.5 and is_equal_approx(zone.finish.distance_to(fight.goal), 3.0), "Brand rolls three metres across the street")
					lead.position = zone.danger_center + Vector3.RIGHT * (0.67 if hurl else 0.97)
					var safe := sim.add_rat(false, lead.position)
					roster.step_ground(0.1)
					f.check(lead.health == lead.max_health and sim.has_rat(safe), label + " outside lasting mark")
					sim.kill_rat(safe)
					lead.position = zone.danger_center
					var late := sim.add_rat(false, lead.position)
					roster.step_ground(7.39 if hurl else 9.39)
					f.check(not sim.has_rat(late) and lead.health < lead.max_health and zone.is_active(), label + " late entry")
					roster.step_ground(0.01)
					f.check(left_on_street.is_empty() and not zone.is_active(), label + " expires on time")
			if meal:
				f.check(meal.eaten and is_equal_approx(t.person.yaw, 0.0), "Sexton faces and eats a corpse at 4 m")
			if fight.phase != "approach":
				fight.tick(fight.left)
			lead.position = t.person.position + Vector3.RIGHT * 15.0
			var ready: bool = fight.rest == turn[5] and fight.left >= fight.KINDS[kind][6] * 0.86
			fight.tick(turn[5] - 0.01)
			fight.walk(1.0)
			ready = ready and fight.phase == "approach" and t.person.velocity.is_zero_approx()
			lead.position = t.person.position + Vector3.RIGHT
			fight.tick(fight.left - 0.001)
			fight.walk(1.0)
			f.check(ready and fight.phase == "approach", label + " rest")
		if kind == "Knight":
			reset()
			t.person.position = home - Vector3.RIGHT * 4.0
			fight.forced = "thrust"
			fight._warn(lead.position - t.person.position)
			lead.position = fight.goal + Vector3.BACK * 2.0
			fight.tick(0.4)
			f.check(fight.marks[1].direction.is_equal_approx(Vector3.BACK), "Second strip tracks a sidestep")
		if kind == "Bear":
			var body: Node3D = g.crowd.drop_corpse(home + Vector3.FORWARD * 8.0)
			t.person.position = body.position + Vector3.RIGHT
			fight.tick(0.13)
			t.person.infection._set_value(15.0)
			fight.walk(1.0)
			fight.tick(1.49)
			f.check(body.eaten and fight.phase == "eat" and t.person.velocity.is_zero_approx(), "Bear stops for one meal")
			fight.tick(0.011)
			f.check(fight.phase == "approach" and t.person.infection.value == 15.0, "Bear leaves without healing")
		if kind in ["Houndmaster", "Torchbearer"]:
			reset()
			t.person.position = home - Vector3.RIGHT * 6.0
			fight.second = "Torchbearer" if kind == "Houndmaster" else "Houndmaster"
			fight._recover()
			fight.forced = "hurl" if kind == "Houndmaster" else "fire"
			fight._warn(lead.position - t.person.position)
			var torch: RefCounted = fight.Vfx.get_vfx(g.get_tree()).enemy_flames
			var lit: int = torch.n
			if kind == "Houndmaster":
				f.check(fight.brand_key() == "hellfire0" and fight._torch_from == fight._mouth(1), "Hurl from the middle jaw")
			else:
				f.check(fight._fire[1].from.y > 2.5 and Play.borrowed(kind, fight.kind, "hazard", 0.1, false, "fire") == "idle0+r", "Anointed spits without a torch swing")
			fight.tick(fight.left)
			fight.tick(0.1)
			fight.tick(fight.left)
			f.check(torch.n == lit, kind + " Anointed fire has no torch particles")
			g.rites.roster.step_ground(8.0)
		g.crowd.leave(t.person)
		g.rites._unwear(t)
	reset()

## The Harbour's blows land on the drawings that strike (docs/work/gods/anim/harbour.md):
## the drawing on the page as each mark ends, or as what he throws leaves his hand.
func harbour_blows() -> bool:
	var seen := [
		struck_at("quarantine_master", "mark_pen", 1.35, 1.35),
		struck_at("quarantine_master", "mark_pen", 1.6, 1.6),
		struck_at("quarantine_master", "mark_boat", 1.35, 0.35 * 1.35),
		struck_at("net_caster", "cast_mark", 1.15, 0.35 * 1.15),
		struck_at("net_caster", "cast_mark", 1.15, 1.15),
		struck_at("net_caster", "cast_throw", 1.85, 1.3),
		struck_at("net_caster", "cast_throw", 1.85, 1.85),
		# The four new attacks on their own blows as their ring or strip bites, and none of
		# them (nor the pen) on its blow in its first drawing.
		struck_at("quarantine_master", "gavel", 1.45, 1.45),
		struck_at("quarantine_master", "cordon", 1.5, 1.5),
		struck_at("net_caster", "bolas", 1.3, 1.3),
		struck_at("net_caster", "trawl", 1.3, 1.3),
		struck_at("quarantine_master", "mark_pen", 1.35, 0.01),
		struck_at("quarantine_master", "gavel", 1.45, 0.01),
		struck_at("quarantine_master", "cordon", 1.5, 0.01),
		struck_at("net_caster", "bolas", 1.3, 0.01),
		struck_at("net_caster", "trawl", 1.3, 0.01),
	]
	print("HARBOUR blows ", seen)
	return seen == ["thump", "thump", "hurl", "throw0", "snap0", "slam", "slam",
		"gavel_hit", "cordon_hit", "lash", "trawl_heave", "gather", "gather", "cordon0", "whirl0", "measure1"]


## Unchanged Pits drawings, including the Captain's cave-in order.
func pits_blows() -> bool:
	var seen := [
		struck_at("fumigator", "flask", 1.15, 0.6 * 1.15),
		struck_at("fumigator", "prime", 1.65, 1.65),
		struck_at("fumigator", "vapour", 2.0, 0.01),
		struck_at("gravedigger_captain", "mark_dig", 1.05, 1.05),
		struck_at("gravedigger_captain", "mark_dig", 2.4, 1.2),
		struck_at("gravedigger_captain", "ward_dig", 1.05 * 0.85, 1.05 * 0.85),
		struck_at("gravedigger_captain", "cave", 1.35, 1.35),
		struck_at("fumigator", "flask", 1.15, 0.01),
		struck_at("gravedigger_captain", "mark_dig", 1.05, 0.01),
		struck_at("fumigator", "jet", 1.65, 0.01),
		struck_at("fumigator", "censer", 1.65, 0.01),
		struck_at("gravedigger_captain", "tamp", 1.35, 0.01),
		struck_at("gravedigger_captain", "spadeful", 1.4, 0.01),
		struck_at("gravedigger_captain", "cave", 1.35, 0.01),
		struck_at("bone_burner", "lantern", 1.4, 0.01),
		struck_at("bone_burner", "lantern", 1.4, 1.4),
		struck_at("bone_burner", "lantern_rest", 1.3, 0.01),
		struck_at("bone_burner", "wall", 1.4, 0.01),
		struck_at("bone_burner", "wall", 1.4, 1.4),
		struck_at("bone_burner", "wall_rest", 1.3, 0.01),
		struck_at("bone_burner", "bones", 0.65, 0.01),
		struck_at("bone_burner", "bones_rest", 2.15, 0.01),
		struck_at("bone_burner", "ward_hurl", 1.4, 0.9),
		struck_at("bone_burner", "barrage", 1.55, 1.55),
	]
	print("PITS blows ", seen)
	return seen == ["throw", "prime3", "burst", "drive", "drive", "drive", "order_hit", "swing", "raise0",
		"jet0", "censer0", "tamp0", "load0", "order0",
		"lant0", "lant_hit", "lant_hit", "wall0", "wall_hit", "wall_hit", "pluck", "sow", "sow", "sky0"]


## Sample the contacts on the drawing clock. The rides and the spin loop
## on the street beat. Check both lengths of the wound-up chain, then the spin out
## to the arc, whose ball and chain are the hunter's.
func country_blows() -> bool:
	var seen := [
		struck_at("mother_of_cats", "recover", 1.45, 0.01),
		struck_at("mother_of_cats", "ward_poured", 1.0, 0.01),
		struck_at("mother_of_cats", "rakes", 2.2, 1.3),
		struck_at("mother_of_cats", "rakes_rest", 1.65, 0.01),
		struck_at("mother_of_cats", "mark_pour", 1.05, 1.05),
		struck_at("mother_of_cats", "mark_pour", 1.05, 0.01),
		struck_at("mother_of_cats", "rakes", 2.2, 0.01),
		struck_at("mother_of_cats", "tom", 1.5, 0.825),
		struck_at("mother_of_cats", "tom_rest", 1.3, 0.01),
		struck_at("mother_of_cats", "claw_rest", 1.2, 0.01),
		struck_at("mother_of_cats", "claw", 1.35, 0.01),
		struck_at("field_burner", "rear", 1.5, 0.01),
		struck_at("field_burner", "gallop", 1.6, 0.01),
		struck_at("field_burner", "turn", 1.65, 0.01),
		struck_at("field_burner", "ring_ride", 4.0, 0.01),
		struck_at("field_burner", "bale", 1.6, 0.8),
		struck_at("field_burner", "bale_rest", 1.3, 0.01),
		struck_at("field_burner", "charge", 1.25, 0.01),
		struck_at("field_burner", "charge_rest", 1.65, 0.01),
		struck_at("field_burner", "ward", 4.0, 0.01),
		struck_at("rat_knotter", "swing", 1.45, 0.01),
		struck_at("rat_knotter", "swing_rest", 1.35, 0.01),
		struck_at("rat_knotter", "slam", 1.65, 0.01),
		struck_at("rat_knotter", "slam_rest", 1.3, 0.01),
		struck_at("rat_knotter", "throw", 1.5, 0.01),
		struck_at("rat_knotter", "throw", 1.5, 1.5),
		struck_at("rat_knotter", "drag", 1.1, 0.01),
		struck_at("rat_knotter", "spin", 1.5, 0.01),
		struck_at("rat_knotter", "spin", 1.5, 0.76),
		struck_at("rat_knotter", "whirling", 3.0, 2.01),
		struck_at("rat_knotter", "spin_rest", 1.65, 0.01),
		struck_at("rat_knotter", "ward_swing", 1.45, 0.01),
		struck_at("rat_knotter", "ward_swung", 0.33, 0.01),
	]
	print("COUNTRY blows ", seen)
	return seen == ["spring", "spring", "rake0", "rake1", "hold1", "gather", "gather",
		"fling_tom", "tom_back", "rake0", "gather",
		"rear0", "gal0", "turn0", "ring0", "fling", "bale_back", "charge0", "skid0", "ring0",
		"brace", "swing_hit", "slam0", "slam_hit", "throw0", "throw1", "drag0",
		"spin0", "spin4", "spinning0", "spun", "brace", "swing_hit"]


func gate_blows() -> bool:
	const TELLS := {"chop": [1.05, "cock"], "delayed": [1.85, "cock"], "sweep": [0.95, "wind"],
		"thrust": [0.85, "draw"], "hook": [1.1, "hook0"], "lantern": [1.15, "hoist"],
		"dash": [0.42, "spring"], "drop": [1.75, "drop_hang"], "knock": [0.95, "knock_lift0"]}
	const HITS := {"stuck": "smite", "swept": "swept", "lunged": "lunge", "smashed": "smash",
		"landed": "plunged", "hooked": "hooked"}
	const KNOCKED := ["knock1", "knock2", "knock3"]
	for move: String in TELLS:
		var length: float = TELLS[move][0]
		for i in ceili(length * 12.0):
			var key := struck_at("gatewarden", move, length, i / 12.0 + 0.01)
			if (i == 0 and key != TELLS[move][1]) or key in HITS.values() or key in KNOCKED or key in ["bury", "plant", "hooked2"]:
				return false
	for move: String in HITS:
		if struck_at("gatewarden", move, 0.6, 0.01) != HITS[move]:
			return false
	# Each knock on its own drawing, on its contact and not a drawing before it.
	for i in 3:
		var at: float = [0.95, 1.55, 2.15][i]
		if struck_at("gatewarden", "knock", 2.15, at) in KNOCKED or struck_at("gatewarden", "knock", 2.15, at + 0.01) != KNOCKED[i]:
			return false
	return true


func gate_tells() -> void:
	reset()
	var b: Gatewarden = preload("res://scenes/modes/endless/first_night/gatewarden.tscn").instantiate()
	var start := home - Vector3.RIGHT * 7.0
	b.position = start
	b._down_at = INF
	g.add_child(b)
	b.set_physics_process(false)
	var sim: ColonySim = g._colony.sim
	var wound: float = lead.max_health / 3.0
	for turn: Array in [["chop", 1.05, 6.2, 0.20], ["delayed", 1.85, 6.2, 0.20], ["sweep", 0.95, 4.9, 1.30],
			["thrust", 0.85, 9.0, 0.13], ["lantern", 1.15, 3.2, 0.0]]:
		b._swing(lead, turn[0])
		f.check(b.duration >= turn[1] and b.zone.danger_time_left >= turn[1] and is_equal_approx(b.zone.danger_radius, turn[2])
			and b.zone.arc_half == turn[3], "Gate tell and mark " + turn[0])
	b._physics_process(b.remaining)
	b._physics_process(0.08)
	f.check(b.action == "dash" and b.duration >= 0.42 and b.position.is_equal_approx(start) and b.zone.is_active(), "Gate springs in place")
	b._physics_process(b.remaining)
	var fires := 0
	var oil: Array[DangerZone] = []
	for patch in g.get_tree().get_nodes_in_group("fire_patches"):
		if patch.name.begins_with("WardenOil_"):
			if patch.flame_effect == &"enemy_flame" and is_equal_approx(patch.position.distance_to(home), 2.6):
				fires += 1
			oil.append(patch)
	f.check(b.action == "smashed" and b.position.is_equal_approx(home) and fires == 10, "Gate lands in his ring of enemy fire")
	reset()
	b.position = start
	b._swing(lead, "hook")
	b._physics_process(b.remaining)
	# Both endpoints are clear, but the lantern's oil cuts across the haul.
	b._physics_process(0.05)
	b._physics_process(b.PULL_TIME - 0.05)
	f.check(lead.health < lead.max_health and lead.position.x < home.x and lead.position.x > home.x - 2.0
		and not b._pull_to.is_finite(), "Hook stops before burning oil")
	for patch in oil:
		patch.retire()
	b.position = home
	b._pounce()
	var crouch := b.duration
	b._physics_process(b.remaining)
	var leap := b.duration
	b._physics_process(b.remaining)
	f.check(crouch >= 0.55 and leap >= 0.5 and b.action == "drop" and b.duration >= 1.75
		and b.zone.danger_radius == 3.0 and b.DROP_TRACK == 0.5, "Gate leap and drop")
	b._physics_process(b.remaining)
	reset()
	b.position = start
	b.phase = 2
	b._round = b.ROUNDS_TWO.find(["thrust", "hook"])
	b._strike(lead)
	b._physics_process(b.remaining)
	var first := b.position.distance_to(start)
	b._physics_process(1.0 / 12.0)
	f.check(b.action == "lunged" and is_equal_approx(first, 1.6) and is_equal_approx(b.position.distance_to(start), 2.2), "Gate lunge in two drawings")
	reset()
	b._strike(lead)
	f.check(b.action == "hook" and b.zone.danger_time_left >= 1.1 and b.zone.danger_radius == 9.0
		and b.zone.arc_half == 0.16 and not b.zone.danger_contains(home + Vector3.BACK), "Hook line")
	# A feast in an earlier fight may have bred more Pups. This Hook
	# needs exactly three Adults and a Pup on its line.
	clear_rats()
	for i in 3:
		sim.add_rat(false, home)
	var pup := sim.add_rat(true, home)
	b._physics_process(1.09)
	f.check(lead.health == lead.max_health and sim.rat_count() == 4 and b.zone.is_active(), "Hook waits")
	b._physics_process(b.remaining)
	f.check(b.action == "hooked" and b.duration == 0.8 and is_equal_approx(lead.max_health - lead.health, wound)
		and sim.rat_count() == 2 and is_equal_approx(sim.rat_position(pup).distance_to(home), 2.0), "Hook wounds and hauls survivors")
	b._physics_process(0.125)
	var midway := lead.position.distance_to(b.position)
	b._physics_process(0.125)
	f.check(is_equal_approx(midway, 3.65) and is_equal_approx(lead.position.distance_to(b.position), 2.5), "Hook pulls over a quarter second")
	b._physics_process(b.remaining)
	f.check(b.action == "spent" and b.weak and b.duration == 2.5, "Hook ends on the opening")
	clear_rats()
	reset()
	b.position = home - Vector3.RIGHT * 3.5
	b._strike(lead)
	f.check(b.action == "delayed", "Knock follows the feint")
	b._strike(lead)
	f.check(b.action == "knock" and b.duration >= 2.15, "Knock round")
	for i in 3:
		var radius: float = [1.5, 3.5, 5.5][i]
		var at := b.position + Vector3.RIGHT * radius
		if i == 2:
			# Running out with the blows cannot take a second wound.
			lead.position = at
			lead._invulnerable_left = 0.0
		for j in 3:
			sim.add_rat(false, at)
		if b._knocks.size() <= i:
			f.check(false, "Missing Knock band " + str(i))
			b.queue_free()
			clear_rats()
			reset()
			return
		var z := b._knocks[i]
		f.check(is_equal_approx(z.danger_time_left, 0.95 if i == 0 else 0.6) and z.danger_radius == radius + 1.0 and z.danger_contains(at)
			and (i == 0 or not z.danger_contains(at - Vector3.RIGHT * 1.01)), "Knock band " + str(i))
		if i < 2:
			b._physics_process(0.6 if i == 0 else 0.25)
			f.check(b._knocks.size() == i + 2 and is_equal_approx(b._knocks[i + 1].danger_time_left, 0.95), "Next band opens " + str(i))
		b._physics_process(z.danger_time_left - 0.01)
		f.check(z.is_active() and sim.rat_count() == i + 3, "Knock waits " + str(i))
		b._physics_process(z.danger_time_left)
		f.check(not z.is_active() and sim.rat_count() == i + 1 and is_equal_approx(lead.max_health - lead.health, 0.0 if i == 0 else wound), "Knock lands " + str(i))
	f.check(b.action == "knock_rest" and b.duration == 0.9 and b.weak and b.infection.gain_cap == b.OPEN_CAP, "Knock opens him")
	clear_rats()
	reset()
	b.position = start
	b._swing(lead, "hook")
	lead.position += Vector3.FORWARD * 2.0
	var move: RefCounted = g.rites.movement
	var dodged: bool = move.activate(Vector3.BACK)
	move.step(0.2)
	var crossing := b.zone.danger_contains(lead.position)
	b._physics_process(b.remaining)
	b._physics_process(b.PULL_TIME)
	move.step(0.2)
	f.check(dodged and crossing and lead.health == lead.max_health and lead.position.z > home.z + 1.5
		and is_equal_approx(lead.position.x, home.x), "Burrow through the Hook")
	move._finish()
	reset()
	# Bring the First Night's closed gate to the review Square.
	var yard := preload("res://scripts/modes/endless/first_night/gate_yard.gd").new()
	var wall := home + Vector3.FORWARD * 3.5
	yard.position = wall - Vector3(yard.gate_x(), 0, yard.wall_z())
	yard.setup(null)
	g.add_child(yard)
	b.position = wall + Vector3.FORWARD * 3.5
	b._swing(lead, "hook")
	b._physics_process(b.remaining)
	b._physics_process(b.PULL_TIME)
	f.check(lead.position.z < home.z and lead.position.z > wall.z + 0.9 and not b._pull_to.is_finite(), "Hook stops at the shut gate")
	reset()
	b.position = wall + Vector3.BACK * 1.6 - Vector3.RIGHT * 1.75
	lead.position = b.position + Vector3.RIGHT * 5.5
	b._swing(lead, "knock")
	b._physics_process(0.95)
	b._physics_process(0.61)
	lead.move_and_collide(Vector3.LEFT * 2.0)
	b._physics_process(b.remaining)
	f.check(is_equal_approx(lead.position.distance_to(b.position), 3.5) and lead.health == lead.max_health,
		"Step back through a spent Knock beside the gate")
	yard.free()
	b.queue_free()
	clear_rats()
	reset()
	await frames(3)


## Advance the hunters through the same landings used for the rendered stills.
func lasting_throws() -> void:
	if film:
		await frames(250) # Let the Town title pass.
	var sim: ColonySim = g._colony.sim
	for kind in ["doctor", "catcher", "net_caster", "quarantine_master", "fumigator"]:
		reset()
		lead.god_mode = true
		clear_rats()
		var b := hunter(kind)
		b.position = home - Vector3.RIGHT * 8.0
		b.enter("walk", 0.1)
		var move: String = {"doctor": "flask", "fumigator": "pots"}.get(kind, "barrage")
		b.playground_move(move)
		if kind == "fumigator":
			b.wind_dir = Vector3.BACK
		if film:
			cam.least_view = 21
			cam.snap()
			await frames(4)
			# Wait until the bottle clears the Doctor's raised glove.
			for i in (15 if kind == "doctor" else 13 if kind == "fumigator" else 12):
				b._physics_process(0.075)
			await frames(2)
			await shot(kind + "_flight")
		b._physics_process(b.remaining)
		await frames(3)
		await shot(kind + "_land")
		match kind:
			"fumigator":
				b.playground_move("bellows")
				f.check(b.duration >= 1.65 and b.zone.danger_radius == 9.0 and is_equal_approx(b.zone.arc_half, deg_to_rad(25)), "Bellows cone")
				b._physics_process(1.0)
				await shot("bellows_tell")
				b._physics_process(b.remaining)
				var first: Vector3 = b.pots[0].pos
				f.check(first.z > home.z and b.pots[0].push == 1.5 and b.pots[1].push == 1.5, "Wind drifts, both clouds caught")
				var toward := first.direction_to(home)
				lead.god_mode = false
				lead._invulnerable_left = 0.0
				b._physics_process(0.75)
				f.check(b.is_in_smoke(first + toward * 4.0) and lead.health < lead.max_health, "Poison moves and hurts in gust")
				await shot("bellows_mid")
				b._physics_process(0.75)
				f.check(b.pots[0].pos.is_equal_approx(first + toward * 8.0), "Gust carries eight metres")
				await shot("bellows_end")
				b._step_pots(7.99 - b.pots[0].age, lead)
				f.check(b.pots.size() == 2, "Poison lasts")
				if film:
					await frames(45)
				await shot("fumigator_late")
				b._step_pots(0.02, lead)
				f.check(b.pots.is_empty(), "Poison clears at eight seconds")
			"quarantine_master":
				f.check(b.pens.size() == 1 and not b.fence([home, home + Vector3.RIGHT * 6.0], home), "Row stands, rejects a fence on the rat")
				b._step_pens(9.99)
				f.check(not b.pens.is_empty() and b.pens[0].blocking, "Fence lasts")
				if film:
					await frames(45)
				await shot(kind + "_late")
				b._step_pens(0.02)
				f.check(b.pens.is_empty(), "Fence clears at ten seconds")
			_:
				var count: int = b.sites.size()
				f.check(count == {"doctor": 1, "catcher": 5, "net_caster": 4}[kind], kind + " landings")
				if not count:
					b.queue_free()
					continue
				var site: DangerZone = b.sites.back()
				lead.position = site.danger_center
				if kind == "net_caster":
					var rat := sim.add_rat(false, site.danger_center)
					await frames(15)
					f.check(lead.ground_pace() == 0.6 and sim.rat_position(rat).distance_to(site.danger_center) < 0.1, "Latecomer held, Lead slowed")
					clear_rats()
				else:
					lead.god_mode = false
					lead._invulnerable_left = 0.0
					b._step_sites(0.8)
					f.check(lead.health < lead.max_health and (lead.ground_pace() == 0.7 if kind == "doctor" else b.sites.size() == 4), kind + " contact")
				lead.position = home + Vector3.BACK * 7.0
				f.check(lead.ground_pace() == 1.0, "Full pace outside")
				if kind == "catcher":
					var victim := sim.add_rat(false, b.sites.back().danger_center)
					await frames(2)
					b._step_sites(0.0)
					f.check(not sim.has_rat(victim) and b.sites.size() == 3, "One trap spent on a follower")
				b._step_sites((10.0 if kind == "catcher" else 6.0) - (0.0 if kind == "net_caster" else 0.8) - 0.01)
				f.check(not b.sites.is_empty(), kind + " lasts")
				if film:
					# Keep the entire front in view. The middle of the nets is open.
					lead.position = home if kind == "net_caster" else home - Vector3.RIGHT * 3.2
					await frames(45)
				await shot(kind + "_late")
				b._step_sites(0.02)
				f.check(b.sites.is_empty() and lead.slow_ground.is_empty(), kind + " clears")
		b.queue_free()
		await frames(110 if film else 3) # Let spent marks fade between stills.
	reset()


## Two ordinary blows and the third turn, through the real Hunt clock. Stand
## still for the first, dodge the second (the Tide must have missed), then step
## into the new mark. Check the drawing at contact or at the moving front's start.
func wrath_blows() -> bool:
	# Tell, seconds, radius (lane half-width for the Tide), hole or half-angle.
	const TURNS := {
		"great_crow": ["stoop_sun", 1.6, 3.0], "tide": ["undertow", 1.35, 3.5],
		"great_bubo": ["spatter", 1.5, 1.8], "danse": ["ring", 1.6, 4.0, 1.2],
		"maw": ["bellow", 1.35, 6.0, 0.55], "drowned": ["sweep", 1.2, 9.0, 0.7],
		"rat_wheel": ["bound", 1.35, 2.45], "rat_king": ["crush", 1.5, 4.0],
		"wyrm": ["wide", 1.5, 7.0, 0.6], "rider": ["reap", 1.5, 4.4, 2.0],
	}
	var sim: ColonySim = g._colony.sim
	var seen := []
	for kind: String in TURNS:
		var b: Node3D = g.Wrath.instantiate()
		b.kind = kind
		b.title = kind
		var from := home - Vector3.RIGHT * 3.2
		b.position = from
		g.add_child(b)
		b.set_physics_process(false)
		reset()
		# Clear the pack with two real Swipes before measuring the boss alone.
		var count: int = b.swarm.points.size()
		for j in count:
			b.swarm.points[j] = home + Vector3.RIGHT
		lead._bite._lash(Vector3.RIGHT)
		f.check(count >= 12 and count <= 30 and b.swarm.points.size() == count / 2, "First Swipe through sludge")
		lead._bite._lash(Vector3.RIGHT)
		f.check(b.swarm.points.is_empty(), "Second Swipe clears sludge")
		var floor_s := 1.2 if kind == "maw" else 11.0 / 12.0 if kind == "drowned" else 1.35
		for i in 2:
			reset()
			b.position = from
			b.enter("walk", 0.1)
			b.advance(lead)
			f.check(not b.special and b.duration >= floor_s and b.zone and b.zone.danger_time_left >= floor_s and b.zone.danger_contains(home), kind + " original tell")
			if i == 1:
				lead.position += Vector3.BACK * 10.0
			b._physics_process(b.remaining - 0.001)
			f.check(lead.health == lead.max_health, kind + " waits")
			var vfx: Node = b.Vfx.get_vfx(g.get_tree()) if kind == "great_bubo" else null
			var flames: int = vfx.enemy_flames.n if vfx else 0
			b._physics_process(b.remaining)
			if vfx:
				f.check(vfx.enemy_flames.n > flames, "Wrath bursts in the enemy's ink")
			if i == 0:
				match kind:
					"maw", "great_bubo": f.check(b.copy_pose(0) == "slam", kind + " lands")
					"drowned": f.check(b.slam.limb.drawing == 11, "Limb flat")
					"tide", "wyrm", "rider": f.check(b.copy_pose(0) == "lunge", kind + " opens")
					_: f.check(b.action == "rush", kind + " rush opens")
			if b.action == "rush":
				if kind == "great_crow":
					b._physics_process(0.21)
					f.check(b.position.is_equal_approx(from), "Crow drops before crossing")
				b._physics_process(b.remaining)
			f.check(is_equal_approx(lead.max_health - lead.health, 1.6875 if i == 0 else 0.0) and b.weak and b.duration == 1.75, kind + " original contact")
		reset()
		b.advance(lead)
		if kind != "tide":
			b.position = from
			b.advance(lead)
		var turn: Array = TURNS[kind]
		var move: String = turn[0]
		var warning: float = b.duration
		var marks: Array = [b.zone] if b.zone else b.landings.duplicate()
		f.check(b.action == move and b.duration >= maxf(turn[1], floor_s) and marks.size() == (3 if move in ["bound", "spatter"] else 1), kind + " third turn")
		if b.action != move or marks.is_empty():
			b.depart()
			continue
		var safe := home + Vector3.BACK * 9.0
		var centre := home
		var z: DangerZone = marks[0]
		match move:
			"undertow":
				f.check(z.start.is_equal_approx(home + Vector3.RIGHT * 4.0) and z.finish.is_equal_approx(from) and z.lane_half_width == turn[2], "Reverse break")
			"ring", "reap":
				safe = home
				lead.position += Vector3.RIGHT * 3.0
				f.check(z.inner == turn[3] and not z.danger_contains(home), move + " safe middle")
			"bellow", "sweep", "wide":
				centre = from + Vector3.RIGHT * (1.4 if move == "wide" else 0.0)
				safe = centre + Vector3.BACK * 2.0
				f.check(z.arc_dir.is_equal_approx(Vector3.RIGHT) and z.arc_half == turn[3], move + " arc")
			"bound": centre = from + Vector3.RIGHT * 2.0
		var caught := sim.add_rat(false, lead.position)
		var spared := sim.add_rat(true, safe)
		for i in marks.size():
			var spot: DangerZone = marks[i]
			var delay := i * 0.3 if move == "bound" else 0.0
			var at := centre
			if move == "bound":
				at += Vector3.RIGHT * 4.0 * i
			if move == "spatter":
				at += Vector3.BACK * [0.0, -3.0, 3.0][i]
			f.check(spot.is_active() and spot.danger_time_left >= turn[1] + delay and (move == "undertow" or
				(spot.danger_center.is_equal_approx(at) and spot.danger_radius == turn[2])), move + " mark " + str(i))
		b._physics_process(b.remaining - 0.001)
		f.check(sim.has_rat(caught) and lead.health == lead.max_health and z.is_active(), move + " waits")
		if move in ["stoop_sun", "spatter"]:
			f.check(b.copy_pose(17) == "lunge", move + " in flight")
		b._physics_process(b.remaining)
		match move:
			"stoop_sun": seen.append(b.copy_pose(0) == "slam" and b.copy_pose(4) == "gather")
			"undertow": seen.append(b.action == "drag" and b.copy_pose(0) == "lunge")
			"spatter": seen.append(b.landings.is_empty() and b.flights.is_empty() and b.Marks.Tokens.POSES.has("sore") and b.Marks.Tokens.ASKED.has("sore"))
			"ring": seen.append(b.action == "close")
			"bellow": seen.append(b.copy_pose(0) == "slam")
			"sweep": seen.append(b.action == "swept" and b.slam.limb.drawing == 5)
			"bound":
				for i in 3:
					seen.append(b.position.is_equal_approx(marks[i].danger_center) and is_zero_approx(b._wheel_height()) and not marks[i].is_active()
						and b.copy_pose(0) == "slam")
					if i < 2:
						b._physics_process(0.15)
						f.check(is_equal_approx(b._wheel_height(), 1.2) and marks[i + 1].is_active() and b.duration == 0.3 and b.copy_pose(1) == "roll", "Wheel in the air")
						b._physics_process(b.remaining)
			"crush": seen.append(b.position.is_equal_approx(home) and b.action == "rest")
			"wide": seen.append(b.copy_pose(0) == "lunge")
			"reap": seen.append(b.copy_pose(0) == "lunge" and b.action == "ring" and b.duration == 1.0)
		if move in ["undertow", "wide", "reap"]:
			b._physics_process(b.remaining * 0.35)
			f.check(lead.health == lead.max_health and sim.has_rat(caught), move + " waits for front")
		if not b.weak:
			b._physics_process(b.remaining)
		f.check(is_equal_approx(lead.max_health - lead.health, 1.6875) and not sim.has_rat(caught) and sim.has_rat(spared)
			and not z.is_active() and b.weak and b.duration == 1.75, move + " contact and recovery")
		print("WRATH blow ", move, " warning=", warning, " loss=", lead.max_health - lead.health)
		clear_rats()
		b.depart()
	reset()
	return seen.size() == 12 and not seen.has(false)


## The Church's street foes on their drawings (docs/work/gods/anim/church.md), every 60th of
## a second through each tell: the Inquisitor's cross gathered first and never driven down
## before it lights, driven down on the tick it lights; the chain coiled first and flung only
## as it is thrown; the Bell rocked forward first, hauled back past its old reach, never
## tolled in its tell, tolled (squashed, the ringer thrown down) on the tick it rings and
## swinging from its fore reach; the Reliquary dipped first, never open in its tell, burst open
## on the tick it blazes. Each line: the first drawing, whether a strike showed early, and the
## drawing on the blow.
func church_blows() -> bool:
	var Inq: GDScript = load("res://scripts/modes/endless/church/inquisitor_meshes.gd")
	var Bell: GDScript = load("res://scripts/modes/endless/church/bell_meshes.gd")
	var Rel: GDScript = load("res://scripts/modes/endless/church/reliquary_meshes.gd")
	var seen := []
	for tell: Array in [["raise", 1.25, "brand"], ["great", 2.2, "great_strike"]]:
		var early := false
		for k in roundi(tell[1] * 60.0):
			early = early or Inq.drawing(tell[0], k / 60.0, tell[1], k / 60.0)[0] in ["inq_brand", "inq_brand_past"]
		seen.append("%s:%s:%s:%s" % [tell[0], Inq.drawing(tell[0], 0.0, tell[1], 0.0)[0], early, Inq.drawing(tell[2], 0.0, 1.5, 0.0, 0.0)[0]])
	var flung := false
	for k in 70:
		flung = flung or Inq.drawing("cast", k / 60.0, 1.17, k / 60.0)[0] in ["inq_fling", "inq_fling_past"]
	seen.append("cast:%s:%s:%s" % [Inq.drawing("cast", 0.0, 1.17, 0.0)[0], flung, Inq.drawing("haul", 0.0, 6.0, 0.0)[0]])
	for deep: float in [1.05, 1.15]:
		var tolled := false
		var back := 0.0
		for k in 102:
			var t: Array = Bell.tell(k / 102.0, k / 60.0, deep)
			tolled = tolled or t[1] == "ringer_drop"
			back = minf(back, t[0])
		var first: Array = Bell.tell(0.04, 0.0, deep)
		var rung: Array = Bell.tolled(0.0, 2.8, 0.0, deep)
		seen.append("toll:%s:%s:%s:%s:%s:%s" % [first[1], first[0] > 0.0, tolled, back < -1.0, rung[2], rung[0] > 1.0 and rung[1] == Bell.STRUCK])
	var opened := false
	for k in 78:
		opened = opened or Rel.tell(k / 78.0, k / 60.0)[0] in ["shrine_burst", "shrine2", "shrine1"]
	var dip: Array = Rel.tell(0.05, 0.0)
	seen.append("blaze:%s:%s:%s:%s" % [dip[0], dip[1] < 0.0, opened, Rel.blaze(0.0, 0.0)[0]])
	print("CHURCH blows ", seen)
	return seen == ["raise:inq_gather:false:inq_brand", "great:inq_gather:false:inq_brand", "cast:inq_coil:false:inq_fling",
		"toll:ringer_reach:true:false:true:ringer_drop:true", "toll:ringer_reach:true:false:true:ringer_drop:true",
		"blaze:shrine0:true:false:shrine_burst"]
const CHERUB_DRAWN := "res://scripts/modes/endless/bosses/cherub_meshes.gd"
const FORSWORN_DRAWN := "res://scripts/modes/endless/bosses/forsworn_meshes.gd"
const ARCHANGEL_DRAWN := "res://scripts/modes/endless/church/seraph.gd"


## The Church's three sealed bosses (docs/work/gods/anim/church.md): every warning opens on
## its gather and holds to its end; the strike drawing comes as the blow lands, never
## before; the cut's downswing only on its last drawing; the new attacks pre-wired.
func sealed_blows() -> bool:
	var seen := [
		_sealed_at(CHERUB_DRAWN, "yoke", 2.3, 0.01), _sealed_at(CHERUB_DRAWN, "yoke", 2.3, 2.3), _sealed_at(CHERUB_DRAWN, "plough", 1.0, 0.01),
		_sealed_at(CHERUB_DRAWN, "roar_warn", 1.55, 0.01), _sealed_at(CHERUB_DRAWN, "roar_warn", 1.55, 1.55), _sealed_at(CHERUB_DRAWN, "roar", 1.5, 0.01),
		_sealed_at(CHERUB_DRAWN, "tuck", 0.55, 0.01), _sealed_at(CHERUB_DRAWN, "tuck", 0.55, 0.55), _sealed_at(CHERUB_DRAWN, "land", 0.3, 0.01),
		_sealed_at(CHERUB_DRAWN, "wind", 1.9, 0.01), _sealed_at(CHERUB_DRAWN, "wind", 1.9, 1.9), _sealed_at(CHERUB_DRAWN, "sweep", 1.5, 0.01),
		_sealed_at(CHERUB_DRAWN, "aim", 2.25, 0.01), _sealed_at(CHERUB_DRAWN, "aim", 2.25, 2.25), _sealed_at(CHERUB_DRAWN, "throw", 0.55, 0.01),
		_sealed_at(CHERUB_DRAWN, "dart_warn", 1.9, 0.01), _sealed_at(CHERUB_DRAWN, "dart", 0.35, 0.01),
		_sealed_at(CHERUB_DRAWN, "ways_warn", 1.6, 0.01), _sealed_at(CHERUB_DRAWN, "ways", 1.2, 0.01),
		_sealed_at(FORSWORN_DRAWN, "set", 2.2, 0.01), _sealed_at(FORSWORN_DRAWN, "set", 2.2, 2.2), _sealed_at(FORSWORN_DRAWN, "drag", 2.0, 0.01),
		_sealed_at(FORSWORN_DRAWN, "cut_warn", 1.7, 0.01), _sealed_at(FORSWORN_DRAWN, "cut_warn", 1.7, 1.6), _sealed_at(FORSWORN_DRAWN, "cut_warn", 1.7, 1.7),
		_sealed_at(FORSWORN_DRAWN, "cut", 0.5, 0.01),
		_sealed_at(FORSWORN_DRAWN, "raise", 2.0, 0.01), _sealed_at(FORSWORN_DRAWN, "raise", 2.0, 2.0), _sealed_at(FORSWORN_DRAWN, "plant", 1.0, 0.01),
		_sealed_at(FORSWORN_DRAWN, "split", 1.4, 0.01), _sealed_at(FORSWORN_DRAWN, "glare", 1.9, 0.01), _sealed_at(FORSWORN_DRAWN, "gaze", 1.8, 0.01),
		_sealed_at(FORSWORN_DRAWN, "clench", 1.8, 0.01), _sealed_at(FORSWORN_DRAWN, "reach", 0.25, 0.01),
		_sealed_at(FORSWORN_DRAWN, "round_warn", 1.8, 0.01), _sealed_at(FORSWORN_DRAWN, "round", 0.3, 0.01),
		_sealed_at(FORSWORN_DRAWN, "hooks_warn", 1.6, 0.01), _sealed_at(FORSWORN_DRAWN, "hooks", 0.25, 0.01),
		_sealed_at(ARCHANGEL_DRAWN, "right_warn", 2.4, 0.01), _sealed_at(ARCHANGEL_DRAWN, "right_warn", 2.4, 2.4), _sealed_at(ARCHANGEL_DRAWN, "right_hit", 0.75, 0.01),
		_sealed_at(ARCHANGEL_DRAWN, "raise_warn", 2.76, 0.01), _sealed_at(ARCHANGEL_DRAWN, "raise_hit", 0.65, 0.01),
		_sealed_at(ARCHANGEL_DRAWN, "call_warn", 3.4, 0.01), _sealed_at(ARCHANGEL_DRAWN, "call_warn", 3.4, 3.4), _sealed_at(ARCHANGEL_DRAWN, "call_hit", 1.4, 0.01),
		_sealed_at(ARCHANGEL_DRAWN, "curse_warn", 1.6, 0.01), _sealed_at(ARCHANGEL_DRAWN, "curse_hit", 6.0, 0.01),
		_sealed_at(ARCHANGEL_DRAWN, "close_warn", 2.0, 0.01), _sealed_at(ARCHANGEL_DRAWN, "close_hit", 0.3, 0.01),
		_sealed_at(ARCHANGEL_DRAWN, "cleave_warn", 1.8, 0.01), _sealed_at(ARCHANGEL_DRAWN, "cleave_hit", 1.0, 0.01),
	]
	print("CHURCH_SEALED blows ", seen)
	return seen == ["land0", "yoke1", "plough0", "inhale0", "inhale1", "roar", "tuck0", "tuck1", "land0",
		"wind0", "wind1", "swing0", "aim0", "aim1", "throw0", "dart0", "dash", "ways0", "ways_hit",
		"set0", "set1", "drag", "lift", "heave2", "chop", "cut", "raise0", "raise1", "plant",
		"burst", "glare0", "gaze", "clench0", "reach", "round0", "round_hit", "hooks0", "hooks_hit",
		"right_g", "right", "swing_r", "raise_g", "down_hit", "call_g", "call", "call_hit", "curse_g", "curse_hit",
		"call_g", "down_hit", "raise_g", "down_hit"]


## No warning of the three is shorter than it was before their redraw (church.md).
func sealed_tells() -> bool:
	var at_least := {
		"res://scripts/modes/endless/church/cherub_sealed.gd": {"DART_WARN": 1.9, "RETURN_WARN": 0.8, "WAYS_WARN": 1.6, "HUNT_TIME": 2.5, "PLOUGH_WARN": 2.3, "ROAR_WARN": 1.55, "LOCK_TIME": 0.55, "STOOP_TIME": 0.35, "SWEEP_WARN": 1.9, "MARK_FOLLOW": 2.8, "MARK_LOCK": 0.55, "SPENT_WARN": 1.7},
		"res://scripts/modes/endless/church/forsworn_sealed.gd": {"ROUND_WARN": 1.8, "HOOKS_WARN": 1.6, "HAUL_AFTER": 0.6, "DRAG_WARN": 2.2, "DRAG_AGAIN_WARN": 1.0, "CUT_WARN": 1.7, "CUT_AGAIN_WARN": 1.1, "PLANT_WARN": 2.0, "NOOSE_WARN": 1.7, "CROW_WARN": 1.5, "GAZE_WARN": 1.9, "REACH_WARN": 1.8, "SPENT_WARN": 1.7},
		"res://scripts/modes/endless/church/archangel.gd": {"CLOSE_WARN": 2.0, "CLEAVE_WARN": 1.8, "RECALL_WARN": 1.05},
	}
	var short: Array[String] = []
	for path: String in at_least:
		var consts: Dictionary = (load(path) as Script).get_script_constant_map()
		for key: String in at_least[path]:
			if float(consts.get(key, 0.0)) < float(at_least[path][key]) - 0.0001:
				short.append(key)
	print("CHURCH_SEALED short ", short)
	return short.is_empty()


## On the review Square, a bare Lead Rat eight metres along +X from each foe.
## Snap the clock to either side of contact, then follow the return or opening.
func sealed_turns() -> void:
	# Boss, move, warning, burn, wound share, first mark size, strike drawing.
	for turn: Array in [
		["cherub_end", "dart", 1.9, 0.35, 0.60, Vector2(42, 1.5), "dash"],
		["cherub_end", "ways", 1.6, 1.2, 0.46, Vector2(21, 1.3), "ways_hit"],
		["forsworn", "round", 1.8, 0.3, 0.70, Vector2(6.5, 4), "round_hit"],
		["forsworn", "hooks", 1.6, 0.25, 0.60, Vector2(21, 1.5), "hooks_hit"],
		["archangel", "close", 2.0, 0.3, 0.20, Vector2(44, 22.0 / 3.0), "down_hit"],
		["archangel", "cleave", 1.8, 1.0, 0.20, Vector2(220, 1.5), "down_hit"],
	]:
		reset()
		var move: String = turn[1]
		var at: Vector3 = home - Vector3.RIGHT * 8.0
		var b: Node3D = g.church.KINDS[turn[0]].new()
		g.church.add_child(b)
		b.setup(g.church, at)
		b.raid.setup(g, b, turn[0], b.raid_meter(), 1)
		b.position = at
		b.ring_at = at
		var angel: bool = turn[0] == "archangel"
		if angel:
			if b.blaze:
				b.blaze.close()
			b.phase = 1 if move == "close" else 2
			b.plan = b.PLANS[b.phase].duplicate()
			while not b.plan.is_empty() and b.plan.front() != move:
				b.plan.pop_front()
			b._next()
		else:
			b.state = b.FIGHT
			b.lift = 0.0
			match move:
				"dart":
					b.ward = 2
					b._dart()
					b.tick(2.0)
				"ways":
					b.ward = 3
					b.head_yaw = PI * 0.5
					b._ways()
				"round": b._round()
				"hooks":
					b.ward = 3
					b._step_i = 1
					b._begin_pattern()
		var blow: RefCounted = b.blows.front()
		f.check(blow.name == move and blow.warn >= turn[2] and blow.burn == turn[3]
			and blow.patches[0].size.is_equal_approx(turn[5] * (1.0 if turn[0] == "forsworn" else 1.5)) and is_equal_approx(b._wound(blow), lead.max_health * turn[4]), move + " tell and mark")
		b.tick(blow.warn - 0.01)
		var held: String = b._drawn()[0] if angel else b._drawn_action()[0]
		var expected := ("call" if move == "close" else "raise") if angel else move + "_warn"
		f.check(not blow.live() and lead.health == lead.max_health and held == expected, move + " held " + held)
		b.tick(0.01001)
		var pose: String = b._drawn()[0] if angel else b._drawing()[0]
		if move == "dart":
			f.check(lead.health == lead.max_health, "Dart has not crossed yet")
			b.tick(0.25)
		f.check(pose == turn[6] and is_equal_approx(lead.max_health - lead.health, lead.max_health * turn[4]), move + " strike " + pose)
		print("CHURCH_SEALED ", move, " ", pose, " wound=", lead.max_health - lead.health)
		match move:
			"dart":
				b.tick(0.11)
				var back: RefCounted = b.blows.front()
				f.check(back.warn >= 0.8 and back.lanes[0][1] == -blow.lanes[0][1], "Dart reverses")
				b.tick(back.warn + back.burn + 0.01)
				f.check(b.lowered == "eagle" and b._drawing()[0] == "land1", "Eagle open")
			"ways":
				f.check(b.blows.size() == 8 and is_equal_approx(b.blows[4].angle - blow.angle, PI / 4.0), "Four diagonals told")
				b.tick(1.21)
				f.check(b.blows.size() == 4 and b._drawn_action()[0] == "ways_warn", "Gather for the diagonals")
				b.tick(b.blows[0].until() + 0.01)
				f.check(b.blows[0].live() and not b.burns(home), "Diagonals spare the first lanes")
			"round":
				f.check(not b.burns(at + Vector3.RIGHT * 2.49) and not b.burns(at + Vector3.RIGHT * 10.51), "Round spares centre and edge")
				b.tick(0.31)
				# Still round at full length as the turn ends (cut2, then the wrench, after it).
				f.check(b.task != null and b.left == 1.2 and b._pose() == "round_hit", "Round opens a seal")
			"hooks":
				b.tick(0.26)
				f.check(b.blows.size() == 5 and b.blows[0].warn >= 0.6, "Five hauls told")
				b.tick(0.61)
				f.check(b._pose() == "haul" and b.burns(home) and b.blows.back().lanes == blow.lanes, "Hooks hauled together")
			"close":
				f.check(blow.group == b.strokes and blow.patches.size() == 2 and b.want_wide == "low" and not b.burns(at)
					and b.burns(at - Vector3.RIGHT * 8.0), "Wings spare middle")
			"cleave":
				f.check(not b.burns(home + Vector3.RIGHT * 2.26) and not b.quills.is_empty(), "Cleave quills")
				b.tick(1.61)
				f.check(b.blows.back().name == "recall" and b.blows.back().group == blow.group, "Cleave recalled")
		b.hush()
		b.free()
	reset()


## Every body drawing of the three cut whole, under 6000 triangles; and how long the
## longest takes (noted: the review allows 20 ms).
func sealed_cuts() -> bool:
	var cherub: Variant = load(CHERUB_DRAWN)
	var forsworn: Variant = load(FORSWORN_DRAWN)
	var seraph: Variant = load(ARCHANGEL_DRAWN)
	var ok := true
	for kind: String in ["cherub", "forsworn", "archangel"]:
		var keys: Array = (cherub.BODY if kind == "cherub" else forsworn.BODY if kind == "forsworn" else seraph.POSES.keys())
		var worst := 0
		var worst_key := ""
		var most := 0
		for key: String in keys:
			# The best of three, so a run sharing the machine times the cut, not the wait.
			var took := 1 << 30
			var n := 0
			for _try in 3:
				var t0 := Time.get_ticks_usec()
				var k: RefCounted = cherub.body(key) if kind == "cherub" else forsworn.body(key) if kind == "forsworn" else seraph.body(seraph.POSES[key])
				k.prepare()
				var m := ArrayMesh.new()
				n = 0
				for block: String in ["dark", "trim", "pale", "marks", "flag"]:
					var b: Variant = k.get(block)
					if b != null:
						b.commit(m, null)
						n += (b.points as Array).size() / 3
				took = mini(took, Time.get_ticks_usec() - t0)
			if took > worst:
				worst = took
				worst_key = key
			most = maxi(most, n)
		print("CHURCH_SEALED cut_%s:drawings=%d,worst_ms=%.1f(%s),most_tris=%d" % [kind, keys.size(), worst / 1000.0, worst_key, most])
		ok = ok and most < 6000
	return ok


func _sealed_at(path: String, action: String, length: float, at: float) -> String:
	var meshes: Variant = load(path)
	var key := ""
	var last := -1
	var k := 0
	while k / 60.0 < at - 0.00001:
		var e := k / 60.0
		var tick := floori(e * 12.0 + 0.00001)
		if tick != last:
			last = tick
			key = meshes.drawing(action, e / length, (tick + 0.5) / 12.0, e, 0.0)[0]
		k += 1
	return key


## Ordinary street turns on the Square. Check the requested keys before STAND_IN.
func church_tells() -> void:
	const Inq := preload("res://scripts/modes/endless/church/inquisitor.gd")
	const Bell := preload("res://scripts/modes/endless/church/bell.gd")
	const Rel := preload("res://scripts/modes/endless/church/reliquary.gd")
	const Shrine := preload("res://scripts/modes/endless/church/reliquary_sealed.gd")
	const Cart := preload("res://scripts/modes/endless/church/bell_sealed.gd")
	const Pyre := preload("res://scripts/modes/endless/church/inquisitor_sealed.gd")
	const Cherub := preload("res://scripts/modes/endless/church/cherub_sealed.gd")
	const Angel := preload("res://scripts/modes/endless/church/archangel.gd")
	f.check(Vector3(Rel.REACH, Rel.HALF, Rel.GREAT_HALF).is_equal_approx(Vector3(16, 0.36, 0.34) * 1.5)
		and Vector3(Shrine.WARD1_ARM_HALF, Shrine.WARD2_ARM_HALF, Shrine.CANDLE_FLARE_R).is_equal_approx(Vector3(0.34, 0.28, 3.8) * 1.5)
		and Vector3(Bell.REACH, Bell.THICK, Bell.GREAT_THICK).is_equal_approx(Vector3(25, 0.95, 1.35) * 1.5)
		and Vector2(Cart.TOLL_START_R, Cart.TOLL_THICK).is_equal_approx(Vector2(1.5, 0.95) * 1.5), "Shrine and Bell mark scale")
	f.check(Vector3(Inq.ARM, Inq.LENGTH, Inq.CHAIN_HALF).is_equal_approx(Vector3(9.5, 15, 0.85) * 1.5)
		and Vector3(Pyre.TRENCH_HALF, Pyre.LATTICE_HALF, Pyre.PYRE_R).is_equal_approx(Vector3(1.1, 1.2, 3.1) * 1.5)
		and Vector3(Cherub.ROAR_HALF, Cherub.FURROW_HALF, Cherub.STOOP_R).is_equal_approx(Vector3(0.46, 1.05, 4.2) * 1.5)
		and Vector3(Cherub.SWEEP_HALF, Cherub.SPENT_R, Cherub.MARK_R).is_equal_approx(Vector3(0.85, 4.4, 3) * 1.5)
		and Vector3(Angel.REACH, Angel.ARM_HOLE, Angel.QUILL_HALF).is_equal_approx(Vector3(110, 8, 0.6) * 1.5), "Crosses, fire and wing mark scale")
	f.check(Shrine.WARD1_WARN >= 1.9 and Shrine.WARD2_WARN >= 1.9 and Shrine.CANDLE_FLARE_WARN >= 1.85
		and Cart.WARD1_WIND_TIME >= 1.9 and Cart.WARD1_ECHO_WARN >= 1.85 and Cart.WARD2_WARN >= 1.95 and Cart.WARD2_IN_WARN >= 2.0
		and Pyre.CROSS_WARN >= 1.9 and Pyre.TRENCH_WARN >= 1.9 and Cherub.ROAR_WARN >= 1.55
		and Cherub.LOCK_TIME >= 0.55 and Cherub.MARK_LOCK >= 0.55 and Cherub.SWEEP_WARN >= 1.9
		and Cherub.SPENT_WARN >= 1.7 and Angel.RECALL_WARN >= 1.05, "Sealed warning floors")
	f.check(Inq.CROSS_WARN >= 1.25 and Inq.CAST_AIM >= 0.75 and Inq.CAST_LOCK >= 0.42
		and Bell.WIND >= 1.7 and Bell.COUNTER_WAIT >= 1.15 and Rel.WARN >= 1.3
		and Rel.GreatBlow.CHARGE_TIME >= 2.2, "Church warning floors")
	# Distance, warning, damage, recovery, first drawing and blow.
	const TURNS := {
		"inquisitor": {"brand": [4, 1.7, 1.0, 1.5, "inq_drive0", "inq_driven"],
			"sentence": [14, 1.7, 1.0, 1.3, "inq_read0", "inq_sentence"]},
		"bell": {"knell": [4, 2.1, 1.25, 2.8, "ringer_over", "ringer_drop"],
			"run": [10, 2.1, 1.25, 2.8, "pull_brace", "pull_run0"]},
		"reliquary": {"setdown": [4, 1.7, 0.75, 1.5, "bearer_brace0", "bearer_drop"],
			"hand": [14, 1.7, 0.75, 0.8, "shrine_cock", "shrine_fling"]},
	}
	var sim: ColonySim = g._colony.sim
	for kind: String in TURNS:
		for move: String in TURNS[kind]:
			reset()
			var turn: Array = TURNS[kind][move]
			var at: Vector3 = home - Vector3.RIGHT * turn[0]
			var b: Node3D = g.church.KINDS[kind].new()
			g.church.add_child(b)
			b.setup(g.church, at)
			b.raid.setup(g, b, kind, b.raid_meter(), 1)
			if kind == "inquisitor":
				b.turns = 1 if move == "sentence" else 0
			else:
				b._turns = 2
			b.left = 0.0
			b.tick(0.0)
			var first := church_pose(b, move)
			f.check(b.left >= turn[1] and first == turn[4], move + " tell " + first)
			var safe: Vector3 = at
			match move:
				"brand", "sentence":
					var single := move == "brand"
					safe = at + Vector3(1.8, 0, 1.8)
					f.check(b.crosses.size() == (1 if single else 3), move + " cross count")
					for i in b.crosses.size():
						var c: RefCounted = b.crosses[i]
						var centre: Vector3 = at if single else at + Vector3.RIGHT * (6 + i * 4)
						f.check(c.patch.at.is_equal_approx(centre) and c.wait >= 1.4 + i * 0.3
							and c.patch.size.is_equal_approx((Vector2(7, 1.15) if single else Vector2(4.5, 1)) * 1.5), move + " mark")
				"run":
					safe = home + Vector3.BACK * 3.61
					f.check(b.preview.size.is_equal_approx(Vector2(13, 2.4) * 1.5) and b.preview.at.is_equal_approx(at + Vector3.RIGHT * b.FRONT), "Run lane")
				"knell":
					f.check(b.preview.size.is_equal_approx(Vector2(4.35, 2.15) * 1.5) and b.preview.at == at, "Knell band")
				"setdown":
					f.check(b._patch.size.is_equal_approx(Vector2(3.5, 1.5) * 1.5) and b._patch.at == at, "Set Down band")
				"hand":
					f.check(b._patch.size.is_equal_approx(Vector2(2.4, 0) * 1.5) and b._patch.at == home, "Hand spot")
					b.heading = Vector3.BACK # Throw across the shrine, towards the locked spot.
			var caught := sim.add_rat(false, home)
			var spared := sim.add_rat(true, safe)
			var release: float = turn[1] * (0.55 if move == "hand" else 1.0)
			b.tick(release - 0.01)
			f.check(church_pose(b, move) != turn[5] and lead.health == lead.max_health and sim.has_rat(caught), move + " held")
			b.tick(0.01001)
			var strike := church_pose(b, move)
			print("CHURCH ", move, " ", first, " -> ", strike)
			f.check(strike == turn[5], move + " strike")
			if move == "run":
				b.tick(0.18)
				f.check(sim.has_rat(caught) and lead.health == lead.max_health, "Cart hits only as it crosses")
				b.tick(0.62)
				f.check(b.position.is_equal_approx(at + Vector3.RIGHT * 18) and church_pose(b, move) == "pull_spent", "Cart stop")
			elif move == "hand":
				var hand: Vector3 = b._fling_hand()
				f.check(hand.x > at.x + 3.5 and hand.x < at.x + 5.5 and hand.y > b.POLE, "Relic leaves the extended palm")
				b.tick(b.left - 0.01)
				f.check(sim.has_rat(caught) and lead.health == lead.max_health, "Wait for the bone")
				b.tick(b.left)
				f.check(b._burn_left == 2.0, "Hand burn")
			elif move == "sentence":
				for i in [1, 2]:
					b.tick(0.29)
					f.check(not b.crosses[i].lit and sim.has_rat(caught), "Sentence waits")
					b.tick(0.01)
					f.check(b.crosses[i].lit and church_pose(b, move) == "inq_sentence", "Sentence pound")
			var rest: float = turn[3] - (0.6 if move == "sentence" else 0.0)
			f.check(is_equal_approx(lead.max_health - lead.health, turn[2]) and not sim.has_rat(caught)
				and sim.has_rat(spared) and is_equal_approx(b.left, rest), move + " wound, followers and rest")
			if move == "knell":
				var post: Vector3 = b._out(Vector3(0, 0, b.RINGER_AT.z))
				var rail: Vector3 = b._out(b.BellMeshes.out_at("ringer_drop", b._out_side).origin) - at
				var dropped: Vector3 = b.ringer.global_position
				b.tick(0.31)
				f.check(dropped.is_equal_approx(post + rail) and b.ringer.global_position.is_equal_approx(post), "Bite follows the ringer back to his post")
			if kind == "bell":
				f.check(b.holy.size() == 1 and b.holy[0].kind == "arcs" and b.swing != 0.0, move + " rings")
			b.raid_pose(true)
			if kind == "bell":
				f.check(b.swing == 0.0 and b.holy.is_empty(), move + " silenced on Ward")
			if move == "run":
				f.check(b.ringer.global_position.is_equal_approx(b._out(Vector3(0, 0, b.RINGER_AT.z))), "Ward returns the ringer to his post")
			b.free()
			clear_rats()
	reset()


func holy_marks() -> void:
	const Encounter := preload("res://scripts/modes/endless/church/encounter.gd")
	var right := Vector3.RIGHT
	for action: String in ["_wind", "_knell", "_run", "_begin_great"]:
		reset()
		lead.god_mode = true
		var bell: Node3D = g.church.KINDS.bell.new()
		g.church.add_child(bell)
		bell.setup(g.church, home - right * 10)
		bell.raid.setup(g, bell, "bell", bell.raid_meter(), 1)
		bell.tolls = 2 # Exercise the counter too.
		bell.call(action)
		var tolls := 0
		var last := -INF
		for i in 400:
			bell.tick(0.05)
			if bell._tolled != last:
				last = bell._tolled
				tolls += 1
			if bell.state == bell.ROLL:
				break
		f.check(bell.state == bell.ROLL and absf(bell.swing) <= 0.1 and tolls == (2 if action == "_wind" else 1),
			action + " rings and settles")
		bell.free()
	reset()
	var sun := Encounter.Holy.new(g.church.light, "sunburst", home, right)
	f.check(not sun.hits(home + right * 5) and sun.patches[0].holy, "Holy warning is harmless")
	sun.advance(sun.warn)
	f.check(sun.patches.size() == 12 and sun.hits(home + right * 17.9) and not sun.hits(home + right * 18.1)
		and not sun.hits(home + right.rotated(Vector3.UP, PI / 12) * 10), "Sunburst ends and wedges")
	var stakes := Encounter.Holy.new(g.church.light, "stakes", home, right)
	var between := right.rotated(Vector3.UP, PI / 10)
	stakes.advance(stakes.warn)
	f.check(stakes.patches.size() == 10 and stakes.hits(home + right * 7) and not stakes.hits(home + between * 7), "Early stake gap")
	stakes.advance(stakes.warn + 2.99)
	f.check(stakes.hits(home + between * 2) and not stakes.hits(home + right * 7) and not stakes.hits(home), "Closing stakes")
	var arcs := Encounter.Holy.new(g.church.light, "arcs", home, right)
	arcs.advance(arcs.warn + 1.0)
	var bands := true
	for i in 3:
		var r := 9.0 * (1.0 - i * 0.35) + 0.7
		bands = bands and arcs.hits(home + right * r) and not arcs.hits(home + right * (r + 0.8))
		bands = bands and not arcs.hits(home + right.rotated(Vector3.UP, deg_to_rad(31)) * r)
	f.check(bands, "Three separate 60 degree toll arcs")
	for h in [sun, stakes, arcs]:
		for patch in h.patches:
			patch.close()
	for kind: String in ["cherub_end", "archangel"]:
		reset()
		var b: Node3D = g.church.KINDS[kind].new()
		g.church.add_child(b)
		b.setup(g.church, home - right * 8)
		b.raid.setup(g, b, kind, b.raid_meter(), 1)
		if kind == "cherub_end":
			b._wheel()
			var w: RefCounted = b.blows.front()
			b._step_blow(w, w.warn + 2.0)
			var mid: Vector3 = w.patches[1].at
			f.check(not b._hits(w, mid) and b._hits(w, mid + right * 1.4) and not b._hits(w, mid + right * 1.8)
				and is_equal_approx(mid.distance_to(w.at), 10.0), "Wheel rolls with a safe hole")
		else:
			b._cast_seals()
			var ordered := true
			var struck := 0
			for i in 330:
				lead.position = home + Vector3.BACK * (i / 60.0)
				b._step_blows(1.0 / 60.0)
				if b._seals_left:
					b._step_seals(1.0 / 60.0)
				for s in b.blows:
					if s.struck and not s.has_meta("counted"):
						s.set_meta("counted", true)
						ordered = ordered and absf(s.at.z - home.z - struck * 0.45) < 0.03 and s.warn >= b._warn_time()
						ordered = ordered and b._hits(s, s.at) and not b._hits(s, s.at + right * 2.21)
						struck += 1
			f.check(ordered and struck == 7, "Seven warned seals re-aim and land in order")
		b.free()
	reset()


func church_pose(b: Node3D, move: String) -> String:
	match move:
		"brand", "sentence": return b.pose_now()[0]
		"run": return b.pull_now(b.living("pull")[0])
		"knell": return b.ringer_now()[0]
		"setdown": return b.shown_now()[3]
	return b.shown_now()[0]


## The drawing on the page `at` seconds into a blow `length` long, on figure.gd's clock
## for BLOWS and the hunt's phase, at 60 frames a second.
func struck_at(kind: String, action: String, length: float, at: float) -> String:
	var meshes: Variant = load("res://scripts/modes/endless/bosses/%s_meshes.gd" % kind)
	var key := ""
	var last := -1
	var k := 0
	while k / 60.0 < at - 0.00001:
		var e := k / 60.0
		var clock := Gatewarden.knock_clock(e) if kind == "gatewarden" and action == "knock" else e
		var tick := floori(clock * 12.0 + 0.00001)
		if tick != last:
			last = tick
			key = meshes.drawing(action, e / length, (tick + 0.5) / 12.0, e, 0.0)[0]
		k += 1
	return key


func gnaw(t: RefCounted, kind: String) -> void:
	g.finds.clear()
	var card: Control = g.get_node("HUD")._drop_card
	card.clear()
	var count := int(g.stacks.get(t.perk, 0))
	lead.position = t.at + Vector3.RIGHT * 0.6
	cam.snap()
	await frames(24)
	print("GNAW ", kind, " ", t.perk, " ", t.state, " feeding=", lead.is_feeding, " card=", card.current_kind())
	f.check(t.state == "gnaw" and lead.is_feeding and not card.is_showing() and int(g.stacks.get(t.perk, 0)) == count, "Gnaw first " + kind)
	await shot("gnaw_" + kind)
	await frames(46)
	print("GNAW ", kind, " ", t.state, " feeding=", lead.is_feeding, " card=", card.current_kind())
	f.check(not lead.gnawing and card.is_showing() and card.current_kind() == "perk" and int(g.stacks.get(t.perk, 0)) == count+1, "Card second " + kind)
	await shot("perk_" + kind)

# As in defend(), hold the Colony still so it cannot make way or kill the walker.
func swarm_crossing() -> void:
	reset()
	lead.god_mode = true
	clear_rats()
	var sim: ColonySim = g._colony.sim
	g._colony.set_physics_process(false)
	var start := home - Vector3.RIGHT * 12.0
	for i in 300:
		sim.add_rat(false, start + Vector3(0.5 + 0.18 * (i % 20), 0, 0.2 * (i / 20 - 7)))
	sim.relayout()
	g._colony.settle()
	for kind in ["gatewarden", "executioner", "inquisitor"]:
		var boss: Node3D
		if kind == "inquisitor":
			boss = g.church.KINDS[kind].new()
			g.church.add_child(boss)
			boss.setup(g.church, start)
			boss.raid.setup(g, boss, kind, boss.raid_meter(), 1)
			boss.left = 5.0
		else:
			if kind == "gatewarden":
				boss = preload("res://scenes/modes/endless/first_night/gatewarden.tscn").instantiate()
				g.add_child(boss)
			else:
				boss = hunter(kind)
			boss.position = start
			boss.heading = Vector3.RIGHT
			boss.enter("walk", 5.0)
			boss.set_physics_process(true)
		for frame in 235:
			await frames(1)
			if kind == "inquisitor":
				boss.tick(g.get_physics_process_delta_time())
			if boss.position.distance_to(home) <= 7.5:
				break
		print("SWARM_CROSS ", kind, " rats=", sim.rat_count(), " distance=", boss.position.distance_to(home))
		f.check(sim.rat_count() >= 300 and boss.position.distance_to(home) <= 7.5, kind + " walks through a packed Colony")
		boss.queue_free()
		await frames(2)
	clear_rats()
	g._colony.set_physics_process(true)


func defend() -> void:
	reset()
	lead.god_mode = true
	clear_rats()
	var b := hunter("executioner")
	b.position = home
	lead.position = home + Vector3.RIGHT * 9.0
	cam.least_view = 16
	cam.snap()
	cam.hold_at = home + Vector3.RIGHT*2.7
	cam.hold = 1.0
	g._colony.set_physics_process(false)
	# Thirty out of reach come first in the Colony's order: a sample of the first
	# 24 never saw the knot (the final review's finding 7).
	for i in 30:
		g._colony.sim.add_rat(false, home + Vector3(-14.0 - 0.45 * (i % 6), 0, -3.0 + 0.5 * (i / 6)))
	for i in 18:
		g._colony.sim.add_rat(false, home + Vector3(0.5*(i%5)-1.0, 0, 3.4-0.44*(i/5)) if i < 15 else home + Vector3.FORWARD * 3)
	g._colony.sim.relayout()
	g._colony.step_sim(1.0 / 60.0)
	g._colony._emit_counts_changed()
	g._colony.settle()
	b.enter("walk", 4.12)
	b.walk_speed = 0.0
	b.set_physics_process(true)
	await frames(235)
	f.check(not b.defence.knot.is_finite(), "No premature defence")
	await frames(18)
	print("DEFEND away=", b.defence.away, " ", b.action, " aim=", b.focus-home, " count=", g._colony.sim.rat_count())
	f.check(b.action == "arc" and b.zone and b.zone.danger_contains(home + Vector3.BACK * 3), "Arc at knot")
	await frames(42)
	await shot("defence")
	await frames(21)
	await shot("strike")
	await frames(3)
	cam.hold = 0.0
	print("DEFEND left=", g._colony.sim.rat_count())
	f.check(g._colony.sim.rat_count() == 33, "Only the knot was struck")
	lead.position = home + Vector3.RIGHT * 3
	await frames(2)
	f.check(b.defence.away == 0, "Defence resets")
	b.queue_free()
	clear_rats()
	g._colony.set_physics_process(true)
	await frames(5)

func inquisitor() -> void:
	lead.position = home
	lead.god_mode = true
	g.church.spawn("inquisitor")
	var a: Node3D = g.church.active.inquisitor
	a.position = home - Vector3.RIGHT * 5
	await frames(265)
	g.church.set_physics_process(false)
	a.hush()
	a.him.global_position = a.position
	a.cross_at(home + Vector3.BACK, 0.34, 1.25, home+Vector3.BACK*14.0)
	a._step_crosses(0.75)
	await pair("cross")
	a.hush()
	a._aim_chain()
	a.step(0.68)
	await pair("chain")
	a._throw()
	a._haul(0.05, a.to_lead())
	await pair("pyre")
	print("INQUISITOR ", a.state, " prints=", g.get_tree().get_node_count_in_group(DangerZone.PRINT_ONLY))

func pair(id: String) -> void:
	for h in [13,34]:
		cam.least_view = h
		cam.snap()
		await frames(7)
		await shot(id + "_" + str(h))
