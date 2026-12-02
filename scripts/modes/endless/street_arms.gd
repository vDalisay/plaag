extends Node

const Figures := preload("res://scripts/modes/endless/street_figures.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const DEPTH := 4
const QUEUE_CAP := 32
const FLIGHT_CAP := 16
const TARGET_CAP := 64
const TEST_BUDGET := 1024
const HIT_BUDGET := 16
const LAUNCH_BUDGET := 6
const STEP_BUDGET := 6
const TRAIL_CAP := 24

var effects: Node
var scene: Node
var lead: Node3D
var figures: Figures
var form := ""
var active := false
var depth := 0
var cause := ""
var jobs: Array[Dictionary] = []
var flights: Array[Dictionary] = []
var stitches: Array[Dictionary] = []
var prey: Array[Node] = []
var trail: Array[Vector3] = []
var clock := 0.0
var phase := 0.0
var index_left := 0.0
var beat_left := 0.0
var mortar_left := 0.0
var runner_left := 0.0
var bites := 0
var winding := 0.0
var toll := 0
const HOURS := 12
var hour := HOURS
var hour_left := 0.0
var dial_origin := Vector3.ZERO
var dial_angle := 0.0
var toll_radius := 4.5
var midnight_count := 0
var dancers := 3
var giant_mass := 0
var intake := 0
var tests := 0
var hits := 0
var launches := 0
var peak_jobs := 0
var peak_flights := 0
var peak_depth := 0
var peak_tests := 0
var peak_hits := 0
var last_us := 0
var peak_us := 0
var proc_hits := 0
var dropped := 0

func setup(owner_effects: Node) -> void:
	effects = owner_effects
	scene = effects.round_node
	lead = effects.lead
	trail.assign([lead.position])
	if DisplayServer.get_name() != "headless":
		figures = Figures.new()
		add_child(figures)

func gain(key: String) -> void:
	if key in ["lash", "mortar", "march", "runner", "overbite", "shard", "chain", "fuse"]:
		active = true

func overflow(count := 1) -> void:
	active = true
	giant_mass = mini(100000, giant_mass + count)

func transform_into(key: String) -> void:
	form = key
	mortar_left = 0.0
	runner_left = 0.0
	beat_left = 0.0
	if key == "danse":
		dancers = 5

func scale_damage() -> float:
	var wealth: float = 1.0 + effects.amount("tithe") * scene.director.bones * 0.01
	var pilgrim: float = 1.0 + effects.amount("relic") * scene.fallen.size() * 0.4
	var wounded: float = 1.0 + effects.amount("runt") * (lead.max_health - lead.health) * 0.12
	return wealth * pilgrim * wounded * (3.0 if effects.amount("glass") else 1.0) * (2.0 if effects.amount("rib") else 1.0)

## All descendants carry the depth of the impact that caused them, including
## synchronous death payouts inside Infection.bite(). A fresh native Bite is 0.
func enqueue(kind: String, at: Vector3, power: float, generation: int, victim := 0) -> void:
	if generation > DEPTH:
		return
	if jobs.size() >= QUEUE_CAP or intake >= QUEUE_CAP:
		dropped += 1
		return
	intake += 1
	jobs.append({"kind": kind, "pos": at, "power": power, "depth": generation, "victim": victim})
	peak_jobs = maxi(peak_jobs, jobs.size())

func on_bite(target: Node3D, chunk: float) -> void:
	if not active or depth >= DEPTH:
		return
	bites += 1
	var fork: float = effects.amount("chain")
	if fork or (effects.amount("shard") and (bites % 4 == 0 or cause == "jump")):
		var factor := 0.35 * fork if fork else 0.5
		if depth > 0:
			factor = minf(0.8, factor)
		enqueue("jump", target.global_position, chunk * factor, depth + 1, target.get_instance_id())
	if effects.amount("overbite") and bites % 4 == 0 and cause != "repeat":
		enqueue("repeat", target.global_position, chunk * pow(2.0, effects.amount("overbite") - 1), depth + 1, target.get_instance_id())

func on_death(pos: Vector3) -> void:
	if form == "danse":
		dancers = mini(10, dancers + 1)
		if cause == "dancer":
			effects.birth(2, pos)
	if depth >= DEPTH:
		return
	if form == "caffa":
		enqueue("shell", pos, 100.0 * scale_damage(), depth + 1)
	if cause == "pup" and effects.amount("runner_evolved"):
		for i in 2:
			enqueue("pup", pos, 96.0 * scale_damage(), depth + 1)

func _index() -> void:
	prey.clear()
	var origin := lead.position
	var people := get_tree().get_nodes_in_group("townsfolk")
	if form != "":
		people.append_array(get_tree().get_nodes_in_group("indoors"))
	for i in mini(192, people.size()):
		var person: Node3D = people[i]
		if origin.distance_squared_to(person.global_position) <= 38.0 * 38.0:
			prey.append(person)
			if prey.size() == TARGET_CAP:
				break

func _nearest(pos: Vector3, reach: float, exclude := 0) -> Node3D:
	var best: Node3D
	var dist := reach * reach
	for p in prey:
		if tests >= TEST_BUDGET:
			break
		tests += 1
		if not is_instance_valid(p) or p.get_instance_id() == exclude:
			continue
		var gap := pos.distance_squared_to(p.global_position)
		if gap <= dist and not p.get_node("Infection").is_dead():
			dist = gap
			best = p
	return best

func _hit(target: Node3D, power: float, kind: String, generation: int) -> void:
	if hits >= HIT_BUDGET or not is_instance_valid(target):
		return
	var inf := target.get_node("Infection") as InfectionComponent
	if inf.is_dead():
		return
	hits += 1
	if kind == "dancer" and form == "clock":
		phase += 0.12
		toll += 1
		if toll == HOURS:
			toll = 0
			power *= 16
			if hour == HOURS:
				hour = 0
				hour_left = 0.0
				dial_origin = lead.position
				dial_angle = phase
				toll_radius = 4.5
				midnight_count += 1
			if figures:
				InkEffects.play(get_tree(), &"endless_wave", target.global_position, Vector3.ZERO, 4)
	depth = generation
	peak_depth = maxi(peak_depth, depth)
	proc_hits += int(depth > 0)
	cause = kind
	inf.bite(power, 0.3)
	depth = 0
	cause = ""

func _sweep(pos: Vector3, radius: float, power: float, kind: String, gen := 0) -> void:
	for p in prey:
		if hits >= HIT_BUDGET or tests >= TEST_BUDGET:
			return
		tests += 1
		if is_instance_valid(p) and pos.distance_squared_to(p.global_position) <= radius * radius:
			_hit(p, power, kind, gen)

func _launch(kind: String, start: Vector3, power: float, gen: int, exclude := 0) -> void:
	if flights.size() >= FLIGHT_CAP or launches >= LAUNCH_BUDGET:
		dropped += 1
		return
	var target := _nearest(start, 22.0 if form != "" else 14.0, exclude)
	var dest: Vector3 = target.global_position if target else start + scene._colony.heading * 8.0
	launches += 1
	flights.append({"kind": kind, "start": start, "end": dest, "power": power, "depth": gen, "t": 0.0,
		"id": target.get_instance_id() if target else 0})
	peak_flights = maxi(peak_flights, flights.size())

func _drain() -> void:
	# Snapshot length. A Bite cannot drain its own descendants in this pass.
	for i in mini(STEP_BUDGET, jobs.size()):
		var job: Dictionary = jobs.pop_front()
		match job.kind:
			"jump":
				var next := _nearest(job.pos, 6.0 if effects.amount("shard") else 4.0, job.victim)
				if figures and next and stitches.size() < 8:
					stitches.append({"start": job.pos, "end": next.global_position, "until": clock + 0.16})
				_hit(next, job.power, "jump", job.depth)
			"repeat":
				if is_instance_id_valid(job.victim):
					_hit(instance_from_id(job.victim) as Node3D, job.power, "repeat", job.depth)
			_:
				_launch(job.kind, job.pos, job.power, job.depth, job.victim)

func _flight_tick(delta: float) -> void:
	for i in range(flights.size() - 1, -1, -1):
		var f := flights[i]
		var shell: bool = f.kind == "shell"
		f.t = minf(1, f.t + delta / (0.8 if shell else 0.52))
		if figures:
			var pos: Vector3 = f.start.lerp(f.end, f.t)
			var heading: Vector3 = f.end - f.start
			var yaw := atan2(-heading.x, -heading.z)
			var arc := sin(PI * float(f.t))
			var pose := floori(clock * 12) % 4
			if shell:
				var size := 1.75 if form == "caffa" else 1.15
				var pitch := floorf(float(f.t) * 10) * 0.37 + 0.4
				var roll := 0.58
				var center := pos + Vector3.UP * (1.3 + arc * (5.6 if form == "caffa" else 4.0))
				var foot := center - Basis.from_euler(Vector3(pitch, yaw, roll)).y * size * 1.2
				figures.draw_body("bones", foot, yaw, roll, size, pitch)
				if form == "caffa":
					figures.draw_body("bier", foot, yaw, roll, size, pitch)
			else:
				figures.draw_body("rat", pos + Vector3.UP * pose * 0.13, yaw, 0, 1.7, -arc * 0.25)
		if f.t < 1:
			continue
		flights.remove_at(i)
		_sweep(f.end, (5.5 if form == "caffa" else 3.8) if shell else 2.8, f.power, f.kind, f.depth)
		if shell:
			if form == "foundry":
				winding = minf(6, winding + 1)
			if f.depth == 0 and effects.amount("mortar_evolved"):
				enqueue("shell", f.end, f.power * 0.8, 1, f.id)
			if figures:
				InkEffects.mark(get_tree(), &"crack", f.end, phase, 1.4, 1.2)

func _hand(angle: float, radius: float) -> Vector3:
	return lead.position + Vector3(cos(angle), 0, sin(angle)) * radius

func _flail_radius() -> float:
	var radius := 6.0 if effects.amount("lash_evolved") else 4.0
	return radius + 2.0 if lead.surging and effects.amount("sinew") else radius

func _flails(strike: bool) -> void:
	var size := 1.0 + minf(1.3, sqrt(scene._colony.adult_count) * 0.055) if form == "rat_wheel" else 1.0
	var radius := _flail_radius()
	for arm in (2 if effects.amount("lash_evolved") else 1):
		var a := phase + PI * arm
		var tip := _hand(a, radius)
		if figures:
			for link in 3:
				figures.draw_body("rat", _hand(a, radius * (link + 1) / 3), -a - PI / 2, 0, 0.85)
			if form == "rat_wheel":
				for spoke in 8:
					var spin := TAU * (spoke % 4) / 4 + floorf(clock * 12) * 0.35
					var axle := a + (1.18 if spoke >= 4 else 0.0)
					if spoke >= 4:
						spin += PI / 4
					var out := Vector3(-sin(axle), 0, cos(axle))
					var rim := tip + size * (out * cos(spin) + Vector3.UP * (1.2 + sin(spin)))
					figures.draw_body("rat", rim, -axle, 0.18 * cos(spin), size * 1.45, PI / 2 + spin)
			elif form == "foundry":
				figures.draw_body("bell", tip + Vector3.UP * 1.35, -a, sin(a) * 0.38, 2.2, 1.10 + sin(a) * 0.45)
		if strike:
			var power: float = 22 * effects.amount("lash") * scale_damage()
			if form == "rat_wheel":
				power *= 2.0 + scene._colony.adult_count * 0.18
			_sweep(tip, 2.4 * size, power, "lash")

func _procession(strike: bool) -> void:
	var count := 3 if effects.amount("march_evolved") else 1
	if form == "danse":
		count = dancers
	elif form == "clock":
		count = 8
		if figures:
			var hub := lead.position + Vector3.UP * 0.18
			figures.draw_body("hand", hub, PI / 2 - phase, 0, 1.0)
			figures.draw_body("hand", hub, PI / 2 + phase * 2, 0, 0.65)
	for i in count:
		var pos := trail[mini(i + 1, trail.size() - 1)]
		var angle := phase + (PI if i % 2 else 0.0)
		if form == "clock":
			angle = phase if i < 5 else -phase * 2.0
			pos = _hand(angle, 2.0 + (i if i < 5 else i - 5) * 1.5)
		elif i + 1 >= trail.size():
			# The line already has a silhouette on a stationary awakening.
			pos -= scene._colony.heading * (i + 2 - trail.size()) * 1.35
		var pose := sin((floorf(clock * 12.0) + i * 2.0) * 0.52)
		pos += Vector3(cos(angle), 0, sin(angle)) * 0.32 * pose
		if figures:
			figures.draw_body("dance_left" if pose >= 0 else "dance_right", pos + Vector3.UP * absf(pose) * 0.35, -angle, pose * 0.42, 0.85 + 0.08 * (i % 3))
		if strike:
			var power: float = 24 * effects.amount("march") * scale_damage()
			_sweep(pos, 3.2 if form != "" else 2.2, power, "dancer")

## Midnight leaves the dial in the street. Its twelve figures strike in order
## while the Lead Rat can already be leading the two hands around the corner.
## One hour per frame at most. Only the living hands can start another clock.
func _midnight(delta: float) -> void:
	if hour == HOURS:
		return
	hour_left -= delta
	if hour_left <= 0.0:
		var angle := dial_angle + TAU * hour / HOURS
		var point := dial_origin + Vector3(cos(angle), 0, sin(angle)) * 8.0
		var dead: int = scene.director.dead_count
		_sweep(point, toll_radius, 2 * 24 * effects.amount("march") * scale_damage(), "hour", 1)
		toll_radius = minf(7.5, toll_radius + 0.5 * (scene.director.dead_count - dead))
		hour += 1
		hour_left = 0.10
	if figures:
		for i in range(maxi(0, hour - 3), hour):
			var angle := dial_angle + TAU * i / HOURS
			var point := dial_origin + Vector3(cos(angle), 0, sin(angle)) * 8.0
			figures.draw_body("dance_left" if i % 2 else "dance_right", point, -angle, 0.55, 1.6 - 0.25 * (hour - 1 - i))

func _draw_stitches() -> void:
	for i in range(stitches.size() - 1, -1, -1):
		var stitch := stitches[i]
		if stitch.until <= clock:
			stitches.remove_at(i)
			continue
		var offset: Vector3 = stitch.end - stitch.start
		var yaw := atan2(offset.x, offset.z)
		for j in 3:
			var at: Vector3 = stitch.start + offset * (j + 1.0) / 4.0
			figures.draw_body("stitch", at + Vector3.UP * 0.8, yaw, 0, clampf(offset.length() * 0.20, 0.25, 1.2))


func _process(delta: float) -> void:
	if not active or scene.director.has_ended():
		return
	var started := Time.get_ticks_usec()
	tests = 0
	hits = 0
	launches = 0
	intake = 0
	clock += delta
	phase = fmod(phase + delta * (2.4 + winding * 0.4), TAU)
	index_left -= delta
	if index_left <= 0:
		_index()
		index_left = 0.22
	if trail[0].distance_squared_to(lead.position) >= 1.35 * 1.35:
		trail.push_front(lead.position)
		if trail.size() > TRAIL_CAP:
			trail.pop_back()
	beat_left -= delta
	var strike := beat_left <= 0
	if strike:
		beat_left = 0.24
	if figures:
		figures.begin()
	_drain()
	_flight_tick(delta)
	if strike or figures:
		if effects.amount("lash"):
			_flails(strike)
		if effects.amount("march"):
			_procession(strike)
	if form == "clock":
		_midnight(delta)
	if giant_mass:
		var giant_pos: Vector3 = lead.position + scene._colony.heading * 3.8
		if figures:
			figures.draw_body("rat", giant_pos, atan2(-scene._colony.heading.x, -scene._colony.heading.z), 0, 3 + minf(2, giant_mass / 80.0))
		if strike:
			_sweep(giant_pos, 3.4, 30 + giant_mass, "giant")
	mortar_left -= delta
	if effects.amount("mortar") and mortar_left <= 0:
		mortar_left = (0.95 / (1 + winding * 0.12)) if form == "foundry" else 2.4
		var start := _hand(phase, _flail_radius()) + Vector3.UP * 1.5 if form == "foundry" else lead.position
		_launch("shell", start, effects.amount("mortar") * 32 * scale_damage(), 0)
	runner_left -= delta
	if effects.amount("runner") and runner_left <= 0:
		runner_left = 2.0
		_launch("pup", lead.position, effects.amount("runner") * 36 * scale_damage(), 0)
	if figures:
		_draw_stitches()
		figures.finish()
	peak_tests = maxi(peak_tests, tests)
	peak_hits = maxi(peak_hits, hits)
	last_us = Time.get_ticks_usec() - started
	peak_us = maxi(peak_us, last_us)
