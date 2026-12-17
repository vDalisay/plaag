extends StreetStrikes
## The street weapons: what they hit, what that sets off, and the budgets that
## bound both. Each Abomination has its own body (titan.gd). A Rat King Perk
## lets births beyond the threshold feed Giants (giants.gd).

const Figures := preload("res://scripts/modes/endless/street_figures.gd")
const Titan := preload("res://scripts/modes/endless/titan.gd")
const Giants := preload("res://scripts/modes/endless/giants.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Graves := preload("res://scripts/modes/endless/open_graves.gd")
const Pox := preload("res://scripts/modes/endless/pox.gd")
const Sickness := preload("res://scripts/modes/endless/sickness.gd")
const Murder := preload("res://scripts/modes/endless/murder.gd")
const Maws := preload("res://scripts/modes/endless/maw_meshes.gd")
const DEPTH := 4
const QUEUE_CAP := 64
const FLIGHT_CAP := 56
const ROLLING_CAP := 5
const TARGET_CAP := 520
const TEST_BUDGET := 5000
const HIT_BUDGET := 26
const LAUNCH_BUDGET := 14
const STEP_BUDGET := 10
const TRAIL_CAP := 90
const REACH := 46.0
const CELL := 4.0
const SPILLS := 26             # cauls, carts and graves bursting at once, as drawn
const SPILL_TIME := 0.62
const THUD_GAP := 0.07          # between two impacts that make their own marks

var effects: Node
var scene: Node
var lead: Node3D
# Other controllers draw through this same batch. Keep their clocks, effects
# and hit callbacks running on every frame, holding only the instance writes.
class SteppedFigures extends Figures:
	var holding := false

	func place(key: String, xf: Transform3D) -> void:
		if not holding:
			super(key, xf)

	func draw_wheel(at: Vector3, dir: Vector3, size: float, turned: float) -> void:
		if not holding:
			super(at, dir, size, turned)


var figures: SteppedFigures
var _drawing := -1
var _draw_now := false
## In Manifest order. Each Titan owns its own controller, growth and timers.
var forms: Dictionary[String, Titan] = {}
var absent := {} # growth of a manifested Patron while away in Wrath
var returning := "" # owned again, but Wrath still has the body through its fall
var _prepared: Dictionary[String, Titan] = {}
var houses := preload("res://scripts/modes/endless/street_houses.gd").new()
var giants := Giants.new()
# Both arrive with a green Perk. Manifest changes the same companion.
var wyrm := preload("res://scripts/modes/endless/bone_wyrm.gd").new(self)
var rider := preload("res://scripts/modes/endless/pale_rider.gd").new(self)
var glutton: RefCounted
var cows := preload("res://scripts/modes/endless/cows.gd").new(self)
var graves: Graves
var pox: Pox
var sickness: Sickness
var murder: Murder
var well := preload("res://scripts/modes/endless/well.gd").new(self)
var grabs := preload("res://scripts/modes/endless/grabs.gd").new(self)
var press := preload("res://scripts/modes/endless/press.gd").new(self)
var limbs := preload("res://scripts/modes/endless/tentacles.gd").new()
var deep: Node3D               # deep_figures.gd, when there is a page
var calamities := preload("res://scripts/modes/endless/calamities.gd").new(self)
var active := false
# StreetStrikes keeps live tests, hits, depth, cause, blast and proc counters.
var jobs: Array[Dictionary] = []
var flights: Array[Dictionary] = []
var stitches: Array[Dictionary] = []
var spills: Array[Dictionary] = []
var prey: Array[Node] = []
var targets: TownTargets
var cells: Dictionary:
	get:
		return targets.arm_cells()
var trail: Array[Vector3] = []
var clock := 0.0
var phase := 0.0
var index_left := 0.0
const BEAT := 0.24
var beat_left := 0.0
const ROOT_TIME := 4.0
const ROOT_RANGE := 8.0
var roots: Array[Vector3] = []
var _sink_at := 0.0
## The March's strikes so far: which way its Young lash (drawing only).
var _lashes := 0
var mortar_left := 0.0
var runner_left := 0.0
var thud_left := 0.0
var winding := 0.0
var fallen := 0.0
## Every tier the Chain has reached in this Round adds to the weapons for good.
var fury := 0
var launches := 0
var peak_flights := 0
var peak_tests := 0
var peak_hits := 0
var last_us := 0
var peak_us := 0
var total_us := 0
var ticks := 0
var _last_carts_active := false
var _p_tithe := 0.0
var _p_relic := 0.0
var _p_runt := 0.0
var _p_numbers := 0.0
var _p_glass := 0.0
var _p_rib := 0.0
var _p_shoulder := 0.0
var _p_lash := 0.0
var _p_march := 0.0
var _p_mortar := 0.0
var _p_runner := 0.0
var _p_deep := 0.0
var _p_press := 0.0
var _p_wyrm := 0.0
var _p_rider := 0.0


func sync_death_queue() -> void:
	if effects != null:
		_p_tithe = effects.amount("tithe")
		_p_relic = effects.amount("relic")
		_p_runt = effects.amount("runt")
		_p_numbers = effects.amount("numbers")
		_p_glass = effects.amount("glass")
		_p_rib = effects.amount("rib")
		_p_shoulder = effects.amount("shoulder")
		_p_lash = effects.amount("lash")
		_p_march = effects.amount("march")
		_p_mortar = effects.amount("mortar")
		_p_runner = effects.amount("runner")
		_p_deep = effects.amount("deep")
		_p_press = effects.amount("press")
		_p_wyrm = effects.amount("wyrm")
		_p_rider = effects.amount("rider")
	var dq := get_death_queue()
	if dq == null:
		return
	var carts_now := sickness != null and not sickness.carts.is_empty()
	_last_carts_active = carts_now
	var complex: bool = (pox != null and pox.stacks() > 0.0) \
			or carts_now \
			or forms.has("danse") or forms.has("tide") or forms.has("hellmouth") \
			or (effects != null and effects._runner_evolved != 0.0)
	dq.set_arms_state(complex, forms.values())
	dq.set_arms_active(active)

func _exit_tree() -> void:
	if pox:
		pox.close()

func setup(owner_effects: Node) -> void:
	process_physics_priority = -1  # before movement, Colony sampling and new hits
	add_to_group("street_arms")
	effects = owner_effects
	targets = effects.colony._targets
	setup_hits(Run, InfectionComponent, BiteComponent, WorldOverlay.Hit, WorldOverlay.NUMBER_HEIGHT,
			InfectionComponent.HIT_MS, InfectionComponent.FLASH_GAP_MS, InfectionComponent.CALM_GAP_MS)
	targets.set_strikes(self)
	scene = effects.round_node
	lead = effects.lead
	trail.assign([lead.position])
	if DisplayServer.get_name() != "headless":
		figures = SteppedFigures.new()
		add_child(figures)
		Maws.pools(figures)
		LoadingScreen.pump()   # the loading screen's ring, while a run sets itself up
		deep = preload("res://scripts/modes/endless/deep_figures.gd").new()
		figures.add_child(deep)
		deep.setup(figures, limbs)
		LoadingScreen.pump()
		grabs.deep = deep
		calamities.setup(figures)
		LoadingScreen.pump()
	else:
		add_child(limbs)
	graves = Graves.new(self)
	pox = Pox.new(self)
	sickness = Sickness.new(self)
	murder = Murder.new(self)
	add_child(houses)
	add_child(giants)
	press.scene = scene
	scene.director.round_ended.connect(func(_reason): press.release())
	houses.setup(self)
	giants.setup(self)

const Encounter := preload("res://scripts/modes/endless/church/encounter.gd")


func colony_kill(victim: Node, source: StringName) -> void:
	if victim is StreetWalker or victim is Townsperson or victim is Encounter.Soul or victim is Encounter or victim.is_in_group("prey") or victim.is_in_group("exterminator"):
		scene.sources.colony_kill()
		if source == &"hellmouth":
			rider.claim(victim)


func gain(key: String) -> void:
	var was_active := active
	if key == "wyrm":
		active = true
		wyrm.gain()
	if key == "rider":
		active = true
		rider.gain()
	if key == "press":
		press.prepare()
	if key in ["pounce", "cannibal", "haunch", "bellow", "retch", "blubber", "table"] and not glutton:
		glutton = preload("res://scripts/modes/endless/glutton.gd").new(self)
		active = true
	if key in ["lash", "mortar", "march", "runner", "overbite", "shard", "chain", "fuse", "cow", "pox", "lancet", "fire", "carts", "quarantine",
			"deep", "press", "star", "locusts", "vitus", "hunt", "crow_call", "crow_wings", "crow_peck", "crow_feast"]:
		active = true
	calamities.gain(key)
	if active and not was_active:
		sync_death_queue()

func overflow(count := 1) -> void:
	if not scene.sources.count.has("Rat King") or scene.sources.sleeping == "Rat King" or scene._restoring:
		return
	var was_active := active
	active = true
	if not was_active:
		sync_death_queue()
	giants.feed(count * (2 if effects.amount("knot") else 1))


func manifest(key: String) -> void:
	if forms.has(key) or forms.size() >= scene.Abominations.MAX_FORMS:
		return
	active = true
	if key == "maw" and not glutton:
		gain("pounce")
	if key == "tide":
		press.release()
	if key == "rat_king":
		giants.knot()
	forms[key] = prepare_form(key)
	if key == "wyrm":
		forms[key].stage = wyrm.stage
	sync_death_queue()


## The Great Crow and Living Tide prepare their own figures asynchronously.
## Keep those controllers for either side, ticking only the Colony's forms.
func prepare_form(key: String) -> Titan:
	if _prepared.has(key):
		return _prepared[key]
	var body := Titan.new()
	add_child(body)
	body.setup(self)
	body.awaken(key)
	if key in ["great_crow", "tide"]:
		_prepared[key] = body
	return body


func withdraw(key: String) -> void:
	targets.withdraw_areas_form(key)
	var body: Titan = forms.get(key)
	if body:
		absent[key] = body.snapshot()
		forms.erase(key)
		if not _prepared.has(key):
			body.queue_free()
	match key:
		"wyrm":
			wyrm.leave()
		"rider":
			rider.leave()
		"rat_wheel":
			flights = flights.filter(func(f): return f.kind != "wheel")
			for i in range(jobs.size() - 1, -1, -1):
				if jobs[i].kind == "repeat":
					jobs.remove_at(i)
		"great_crow":
			if body:
				body.god.rest()
		"great_bubo":
			pox.close()
		"maw":
			if glutton:
				glutton.leave()
				glutton = null
		"tide":
			press.release()
			if body:
				body.god.leave()
		"drowned":
			grabs.release()
			sickness.unboard()
			if body:
				body.god.leave()
		"rat_king":
			giants.king = false
			giants.beasts.clear()
	sync_death_queue()


func resume(key: String) -> void:
	if returning == key:
		returning = ""
	else:
		reclaim(key)


func reclaim(key: String) -> void:
	if scene.stacks.has("manifest_" + key):
		manifest(key)
		if absent.has(key):
			forms[key].restore(absent[key])
		# Preserve Manifest order if another form arrived during the fight.
		var ordered: Dictionary[String, Titan] = {}
		for id: String in scene.perk_order:
			if id.begins_with("manifest_"):
				var form := id.trim_prefix("manifest_")
				if forms.has(form):
					ordered[form] = forms[form]
		forms = ordered
	elif key == "rat_king":
		giants.feed(0)
	absent.erase(key)
	sync_death_queue()


func forget(key: String) -> void:
	absent.erase(key)
	if _prepared.has(key):
		_prepared[key].restore({})
	# The Wyrm keeps its Adults for the rest of the Run, even after Renounce.
	if key == "rider":
		rider.restore({})
	if key == "rat_king":
		giants.mass = 0
	if key == "maw":
		lead.swallowed = 0.0


func growth() -> Dictionary:
	var result := {}
	for key in forms:
		result[key] = forms[key].snapshot()
	return result


func tier() -> int:
	return scene.chain.tier

## Radii of the street weapons: the Chain's tiers and the Nest's Area.
func reach() -> float:
	return (1.0 + 0.06 * tier()) * effects.widen

## Cooldowns of the street weapons: the Chain's tiers and the Nest's Cooldown.
func haste() -> float:
	var denom: float = 1.0 + 0.0002 * _p_shoulder * scene._colony.sim.rat_count() if _p_shoulder != 0.0 else 1.0
	return pow(0.93, tier()) / denom * effects.cool

## One more of each counted thing a weapon throws (the Nest's Amount).
func more() -> int:
	return effects.more

## How long what the weapons leave lasts (the Nest's Duration).
func lasting() -> float:
	return effects.lasting

## Damage of the street weapons; the Nest's Might is the last factor.
func scale_damage() -> float:
	var wealth: float = 1.0 + _p_tithe * scene.director.bones * 0.01 if _p_tithe != 0.0 else 1.0
	var pilgrim: float = 1.0 + _p_relic * scene.fallen.size() * 0.4 if _p_relic != 0.0 else 1.0
	var wounded: float = 1.0 + _p_runt * (lead.max_health - lead.health) * 0.12 if _p_runt != 0.0 else 1.0
	var many: float = 1.0 + 0.0005 * _p_numbers * scene._colony.sim.rat_count() if _p_numbers != 0.0 else 1.0
	return wealth * pilgrim * wounded * many * (3.0 if _p_glass != 0.0 else 1.0) * (2.0 if _p_rib != 0.0 else 1.0) \
			* scene.chain.power() * (1.0 + 0.04 * fury) * lerpf(0.4, 1.0, scene.ripeness()) * effects.might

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

func _lancet_bite_native(target: Node3D) -> void:
	sickness.on_bite(target)

func on_bite(target: Node3D, chunk: float) -> void:
	var dq := get_death_queue()
	if dq and dq.has_pending_counters():
		dq.sync_counters()
	if not active or depth >= DEPTH:
		return
	bites += 1
	if effects._lancet != 0.0 and depth == 0:
		sickness.on_bite(target)
	var fork: float = effects._chain
	if fork != 0.0 or (effects._shard != 0.0 and (bites % 4 == 0 or cause == "jump")):
		var factor := 0.35 * fork if fork != 0.0 else 0.5
		if depth > 0:
			factor = minf(0.8, factor)
		enqueue("jump", target.global_position, chunk * factor, depth + 1, target.get_instance_id())
	if effects._overbite != 0.0 and bites % 4 == 0 and cause != "repeat":
		enqueue("repeat", target.global_position, chunk * pow(2.0, effects._overbite - 1), depth + 1, target.get_instance_id())

func on_death(pos: Vector3) -> void:
	var dq := get_death_queue()
	if dq and dq.has_pending_counters():
		dq.sync_counters()
	for key in forms:
		forms[key].on_death(pos)
	pox.on_death(pos)
	if not sickness.carts.is_empty():
		sickness.on_death(pos)
	if forms.has("danse") and cause == "dancer":
		effects.birth(2, pos)
		burst(pos, 0.8, 3, false)
	elif forms.has("tide") and cause == "tide_break":
		effects.birth(1, pos)
	if depth < DEPTH and cause == "pup" and effects._runner_evolved != 0.0:
		for i in 2:
			enqueue("pup", pos, 96.0 * scale_damage(), depth + 1)
	if dq:
		sync_death_queue()

func _index() -> void:
	var measured_at := Time.get_ticks_usec() if PerfCounters.on else 0
	var indoors: Array[Node] = []
	if not forms.is_empty():
		indoors = get_tree().get_nodes_in_group("indoors")
	targets.index_arms(get_tree().get_nodes_in_group("townsfolk"), indoors, lead.position, REACH, TARGET_CAP, prey)
	if PerfCounters.on:
		PerfCounters.add(&"arms_index_us", Time.get_ticks_usec() - measured_at)
		PerfCounters.add(&"arms_index_calls", 1000)

## Everyone a weapon could reach, by street cell.
func place(near: Array) -> void:
	targets.index_arms(near, [], Vector3.ZERO, INF, near.size(), prey)


func infection_of(person: Node3D) -> InfectionComponent:
	if person is StreetWalker:
		return person.meter as InfectionComponent
	return person.get_node_or_null(^"Infection") as InfectionComponent


func around(pos: Vector3, radius: float, out := []) -> Array:
	return targets.around(pos, radius, out)


func _nearest(pos: Vector3, span: float, exclude := 0) -> Node3D:
	var best := targets.nearest(pos, span, exclude, TEST_BUDGET - tests)
	tests += targets.last_tests()
	return best


## Anyone in reach: where the street is thickest, the likeliest.
func any(pos: Vector3, span: float) -> Node3D:
	for attempt in 5:
		if prey.is_empty():
			return null
		var p: Variant = prey[randi() % prey.size()]
		if is_instance_valid(p) and pos.distance_squared_to(p.global_position) <= span * span and not infection_of(p).is_dead():
			return p
	return _nearest(pos, span)

func _hit(target: Node3D, power: float, kind: String, generation: int) -> void:
	if is_instance_valid(target):
		land(target, power, kind, generation, HIT_BUDGET)


func _deep_reach(target: Node3D) -> bool:
	return target.global_position.distance_squared_to(lead.position) <= well.reach() * well.reach()


func _sweep(pos: Vector3, radius: float, power: float, kind: String, gen := 0, force := 5.0, lead_limit := INF) -> int:
	blast_at = pos
	blast_force = force
	var struck := targets.sweep(pos, radius, lead.position, lead_limit, self, HIT_BUDGET, TEST_BUDGET, power, kind, gen)
	blast_force = 0.0
	scene.crowd.siege.struck(pos, radius, power)
	return struck

func _launch(kind: String, start: Vector3, power: float, gen: int, exclude := 0) -> void:
	if flights.size() >= FLIGHT_CAP or launches >= LAUNCH_BUDGET:
		dropped += 1
		return
	var span := 24.0 if not forms.is_empty() else 14.0
	var target := any(start, span) if not forms.is_empty() else _nearest(start, span, exclude)
	var dest: Vector3 = target.global_position if target else start + scene._colony.heading.rotated(Vector3.UP, randf_range(-0.8, 0.8)) * 9.0
	dest.y = 0.0
	launches += 1
	flights.append({"kind": kind, "start": start, "end": dest, "power": power, "depth": gen, "t": 0.0,
		"spin": randf_range(0.7, 1.2), "id": target.get_instance_id() if target else 0})
	peak_flights = maxi(peak_flights, flights.size())

## A wheel that breaks loose and rolls on down the street by itself.
func roll(start: Vector3, dir: Vector3, length: float, size: float, power: float) -> void:
	var rolling := 0
	for f in flights:
		rolling += int(f.kind == "wheel")
	if rolling >= ROLLING_CAP:
		return
	flights.append({"kind": "wheel", "start": start, "end": start + dir * length, "power": power, "depth": 1, "t": 0.0,
		"size": size, "id": 0, "time": length / 13.0, "bite": 0.0})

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
			"grave":
				graves.open(job.pos, job.power, job.depth, job.victim * 0.001)
			_:
				_launch(job.kind, job.pos, job.power, job.depth, job.victim)

func _flight_tick(delta: float) -> void:
	for i in range(flights.size() - 1, -1, -1):
		var f := flights[i]
		if f.kind == "wheel":
			if _roll_tick(f, delta):
				flights.remove_at(i)
			continue
		var shell: bool = f.kind == "shell"
		f.t = minf(1, f.t + delta / (0.85 if shell else 0.52))
		if _draw_now:
			var pos: Vector3 = f.start.lerp(f.end, f.t)
			var heading: Vector3 = f.end - f.start
			var yaw := atan2(-heading.x, -heading.z)
			var arc := sin(PI * float(f.t))
			if shell:
				var size := 1.1
				var pitch: float = floorf(float(f.t) * 10) * 0.5 * f.spin + 0.4
				var center := pos + Vector3.UP * (1.3 + arc * 6.0)
				var foot := center - Basis.from_euler(Vector3(pitch, yaw, 0.58)).y * size * 1.2
				figures.draw_body("caul", foot, yaw, 0.58, size, pitch)
			else:
				var pose := floori(clock * 12) % 4
				figures.draw_body("rat", pos + Vector3.UP * (pose * 0.13 + arc * 0.6), yaw, 0, 1.9, -arc * 0.25)
		if f.t < 1:
			continue
		var radius := (3.8 if shell else 2.8) * reach()
		var struck := _sweep(f.end, radius, f.power, f.kind, f.depth, 9.0 if shell else 5.0)
		if f.has("return_at"):
			f.start = f.end
			f.end = f.return_at + (f.end as Vector3).direction_to(f.return_at) * 1.5
			f.erase("return_at")
			f.depth = 1
			f.t = 0.0
			continue
		flights.remove_at(i)
		if shell:
			burst(f.end, 1.1, 5 if f.depth == 0 else 3, f.depth < 2)
			thud(f.end, radius, struck, 0.19)

## Her caul splits: the rats in it run out, and what is left lies where it fell,
## her torn caul unless the pool named by 'left' says otherwise.
func burst(at: Vector3, size: float, count: int, rag := true, left := "caul_torn") -> void:
	if not figures or spills.size() >= SPILLS:
		return
	spills.append({"pos": Vector3(at.x, 0.0, at.z), "t": 0.0, "n": count, "turn": randf() * TAU, "size": size})
	if rag:
		figures.drop_rag(at, size * 0.9, left)

func _draw_spills(delta: float) -> void:
	for i in range(spills.size() - 1, -1, -1):
		var s := spills[i]
		s.t += delta / SPILL_TIME
		if s.t >= 1.0:
			spills.remove_at(i)
			continue
		if not _draw_now:
			continue
		var t := floorf(float(s.t) * SPILL_TIME * 12.0) / (SPILL_TIME * 12.0)
		for k: int in s.n:
			var a: float = s.turn + TAU * k / s.n + 0.5 * t
			var out := Vector3(cos(a), 0, sin(a))
			var far := (0.3 + 3.4 * t * (1.2 - 0.4 * t)) * float(s.size)
			figures.draw_body("rat", s.pos + out * far + Vector3.UP * maxf(0.0, sin(PI * minf(1.0, t * 2.2))) * 0.9, atan2(-out.x, -out.z), 0.0, 1.25 * float(s.size) * minf(1.0, (1.0 - t) * 4.0))

## An impact's mark and jolt. Budgeted: a barrage is one continuous rumble.
func thud(at: Vector3, radius: float, struck: int, shake: float) -> void:
	if not figures or thud_left > 0.0:
		return
	thud_left = THUD_GAP
	InkEffects.mark(get_tree(), &"crack", at, phase, radius * 0.42, 2.4)
	InkEffects.play(get_tree(), &"endless_crater", at, Vector3.ZERO, radius)
	if struck:
		GameFeel.shake_camera(get_tree(), minf(0.45, shake + struck * 0.012))

func _roll_tick(f: Dictionary, delta: float) -> bool:
	f.t = minf(1.0, f.t + delta / f.time)
	f.bite -= delta
	var pos: Vector3 = f.start.lerp(f.end, f.t)
	var dir: Vector3 = (f.end - f.start).normalized()
	if _draw_now:
		figures.draw_wheel(pos, dir, f.size, float(f.t) * f.time * 13.0 / f.size)
	if f.bite <= 0.0:
		f.bite = 0.08
		_sweep(pos, f.size + 0.5, f.power, "lash", f.depth, 9.0)
	return f.t >= 1.0

func hand(angle: float, radius: float) -> Vector3:
	return lead.position + Vector3(cos(angle), 0, sin(angle)) * radius

## How grown the Tail Flail is, 0..1: at its first stack a braid a little longer
## than the Lead Rat, of lean rats smaller than him; at its third (and evolved) as
## it was first cut, 4 m out with rats half again a rat's size.
func _flail_grown() -> float:
	if effects.amount("lash_evolved"):
		return 1.0
	return clampf((effects.amount("lash") - 1.0) / 2.0, 0.0, 1.0)

func _flail_radius() -> float:
	var radius := 6.0 if effects.amount("lash_evolved") else lerpf(2.3, 4.0, _flail_grown())
	return (radius + 2.0 if lead.surging and effects.amount("sinew") else radius) * reach()

## Links of running rats, knotted into a head at the end of the lash. It grows
## with its stacks (_flail_grown): reach, rats, knot and the ground it Bites.
func _flails(strike: bool) -> void:
	var radius := _flail_radius()
	var stacks: float = effects.amount("lash")
	var grown := _flail_grown()
	var body := lerpf(0.62, 1.5, grown)
	var lean := lerpf(0.72, 1.0, grown)
	var knot := lerpf(0.66, 1.89, grown)
	var ring := lerpf(0.30, 1.04, grown)
	var head := lerpf(0.5, 0.9, grown)
	var lashes := (2 if effects.amount("lash_evolved") else 1) + more()
	for arm in lashes:
		var a := phase + TAU * arm / lashes
		var tip := hand(a, radius)
		if _draw_now:
			var links := clampi(roundi(radius / (1.9 * maxf(body / 1.5, 0.45))), 2, 6)
			for link in links:
				var along := (link + 1.0) / links
				_braid_rat(hand(a - 0.14 * (1.0 - along), (radius - head) * along) + Vector3.UP * 0.35 * lean * sin(along * PI), -a - PI / 2 + 0.18 * (1 - link % 2 * 2), 0.0, body + lerpf(0.12, 0.3, grown) * along, lean, 0.46)
			for k in 4:
				var turn := TAU * k / 4 + floorf(clock * 12) * 0.5
				_braid_rat(tip + Vector3(cos(turn), 0.5 + 0.5 * sin(turn * 2.0), sin(turn)) * ring, turn, 0.3, knot, lean, 0.45)
		if strike:
			_sweep(tip, lerpf(1.3, 2.4, grown) * reach(), 22 * stacks * scale_damage(), "lash", 0, 6.0)

## One rat of the braid, `thin` of its width and height to its length.
func _braid_rat(pos: Vector3, yaw: float, roll: float, size: float, thin: float, pitch: float) -> void:
	figures.place("rat", Transform3D(Basis.from_euler(Vector3(pitch, yaw, roll)) * Basis.from_scale(Vector3(thin, thin, 1.0) * size), pos))

## Score the living street positions once per planting. The next Young
## prefers people outside the reach of all the ones already planted.
func _plant(count: int, radius: float) -> void:
	var nearby := PackedVector3Array()
	var others := PackedVector3Array()
	for person: Node3D in around(lead.position, ROOT_RANGE):
		if not is_instance_valid(person) or not person.is_in_group(&"townsfolk"):
			continue
		var at := person.global_position
		at.y = 0.0
		if at.distance_squared_to(lead.position) > ROOT_RANGE * ROOT_RANGE:
			continue
		var meter := infection_of(person)
		if not meter or meter.is_dead():
			continue
		if person.is_in_group(&"crowd"):
			nearby.append(at)
		else:
			others.append(at)
	# Still works against Prey or a lone boss in a cleared street.
	if nearby.is_empty():
		nearby = others
	var r2 := radius * radius
	while roots.size() < count and not nearby.is_empty():
		var best := -1
		var centre := Vector3.ZERO
		for at in nearby:
			var score := 0
			for other in nearby:
				if at.distance_squared_to(other) <= r2:
					score += 1
			if score > best:
				best = score
				centre = at
				if best == nearby.size():
					break
		roots.append(centre)
		for j in range(nearby.size() - 1, -1, -1):
			if nearby[j].distance_squared_to(centre) <= r2:
				nearby.remove_at(j)
	# A lone target can still be lashed by all three. Keep their feet apart.
	if roots.is_empty() or roots.size() == count:
		return
	for gap in [1.8, 0.9]:
		for i in 12:
			var at := roots[0] + Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 12.0) * float(gap)
			if at.distance_squared_to(lead.position) > ROOT_RANGE * ROOT_RANGE or scene._colony.nav.is_blocked_xy(at.x, at.z):
				continue
			if roots.all(func(p: Vector3): return p.distance_squared_to(at) >= gap * gap * 0.75):
				roots.append(at)
				if roots.size() == count:
					return


func _procession(strike: bool) -> void:
	var radius := 2.4 * reach()
	if figures and roots.is_empty():
		figures.prepare_rooted()
	if clock >= _sink_at:
		roots.clear()
	# Give a fresh street one beat to populate before picking its first cluster.
	if strike and roots.is_empty() and clock >= BEAT:
		_plant((3 if effects.amount("march_evolved") else 1) + more(), radius)
		_sink_at = clock + ROOT_TIME
	if strike:
		_lashes += 1
	# Wound in the last drawing before a strike, when the beat is slow enough to see it.
	var wound := beat_left < 1.0 / 12.0 and BEAT * haste() > 2.0 / 12.0
	for i in roots.size():
		var pos := roots[i]
		if _draw_now:
			# Up out of the stones, lashing on each strike, and down again (young_meshes.gd rooted_at).
			var left := _sink_at - clock
			figures.draw_rooted(pos, ROOT_TIME - left, left, _lashes + i, wound, 0.9 + 0.07 * (i % 3))
		if strike:
			_sweep(pos, radius, 24 * effects.amount("march") * scale_damage(), "dancer")

## A point `back` metres behind the Lead Rat on the way it came.
func along_trail(back: float) -> Vector3:
	var i := back / 1.35
	var k := int(i)
	if k + 1 < trail.size():
		return trail[k].lerp(trail[k + 1], i - k)
	# The line already has a silhouette on a stationary awakening.
	return trail[-1] - scene._colony.heading * (i - trail.size() + 1.0) * 1.35

func _draw_stitches() -> void:
	for i in range(stitches.size() - 1, -1, -1):
		var stitch := stitches[i]
		if stitch.until <= clock:
			stitches.remove_at(i)
			continue
		if not _draw_now:
			continue
		var offset: Vector3 = stitch.end - stitch.start
		var yaw := atan2(offset.x, offset.z)
		for j in 3:
			var at: Vector3 = stitch.start + offset * (j + 1.0) / 4.0
			figures.draw_body("stitch", at + Vector3.UP * 0.8, yaw, 0, clampf(offset.length() * 0.20, 0.25, 1.2))


func _physics_process(_delta: float) -> void:
	var dq := get_death_queue()
	if dq:
		var g: Node3D = effects.colony._gnaws
		var v := InkEffects._instance
		dq.update_frame_state(v.cam_up if v != null else Vector3.UP, v.full if v != null else true,
			Settings.reduce_motion, g._clock if g != null else 0.0,
			scene.director.elapsed, scene.director.has_ended(), scene.director.dead_count,
			effects.clock, effects.colony.follower_cap, scene.crowd._meal_tick)
		dq.set_colony_adult_count(effects.colony.adult_count)
		if effects.colony.nav != null:
			dq.set_nav(effects.colony.nav.ops)
		scene.rites.sync_death_queue()
		var carts_now := sickness != null and not sickness.carts.is_empty()
		if carts_now != _last_carts_active:
			_last_carts_active = carts_now
			sync_death_queue()
	profile_strikes(PerfCounters.on)
	var started := Time.get_ticks_usec() if PerfCounters.on else 0
	var carried := begin_hits()
	if PerfCounters.on and carried:
		PerfCounters.add(&"carry_us", Time.get_ticks_usec() - started)
		PerfCounters.add(&"carry_hits", carried * 1000)
		PerfCounters.add(&"carry_expired", expired_hits() * 1000)


func _process(delta: float) -> void:
	if scene.director.has_ended():
		# Whatever it had become falls in on itself, in eight drawings.
		if figures and fallen < 1.0:
			fallen = minf(1.0, fallen + delta / 0.7)
			figures.scale.y = 1.0 - 0.97 * floorf(fallen * 8.0) / 8.0
		return
	index_left -= delta
	if index_left <= 0:
		_index()
		index_left = 0.12
	# Have the Rat King ready for his first charge, even with no Giants yet.
	if figures and scene.sources.count.has("Rat King"):
		giants.prepare()
	if not active and giants.mass <= 0:
		return
	var started := Time.get_ticks_usec()
	if PerfCounters.on:
		profile_strikes(true)
	tests = 0
	hits = 0
	launches = 0
	intake = 0
	clock += delta
	thud_left -= delta
	phase = fmod(phase + delta * (2.4 + winding * 0.3) / lerpf(1.0, haste(), 0.6), TAU)
	if trail[0].distance_squared_to(lead.position) >= 1.35 * 1.35:
		trail.push_front(lead.position)
		if trail.size() > TRAIL_CAP:
			trail.pop_back()
	beat_left -= delta
	var strike := beat_left <= 0
	if strike:
		beat_left = maxf(0.09, BEAT * haste())
	var dq := get_death_queue()
	if dq:
		dq.set_defer_retires(true)
	var use_deep: bool = figures != null and (_p_deep != 0.0 or forms.has("drowned") or scene.wrath_boss != null or not deep.is_idle())
	if figures:
		var drawing := floori(clock * 12.0)
		_draw_now = drawing != _drawing
		_drawing = drawing
		figures.holding = not _draw_now
		var lead_at: Vector3 = lead.position + Vector3.UP * lead._visual.position.y
		if _draw_now:
			figures.begin(lead_at)
		else:
			# The hatch follows the Lead between drawings too.
			RenderingServer.global_shader_parameter_set("endless_lead_at", lead_at)
		if use_deep:
			deep.start(lead.position, clock)
	_drain()
	_flight_tick(delta)
	graves.tick(delta)
	murder.tick(delta)
	# All forms see the same Surge. Each replaces only its own base weapon.
	for key in forms:
		if key != returning:
			forms[key].tick(delta, strike)
	if glutton:
		glutton.tick(delta)
	pox.tick(delta)
	sickness.tick(delta)
	if strike or _draw_now:
		if _p_lash != 0.0 and not forms.has("rat_wheel") and not forms.has("foundry") and not forms.has("clock"):
			_flails(strike)
		if _p_march != 0.0 and not forms.has("danse") and not forms.has("clock"):
			_procession(strike)
		elif not roots.is_empty():
			roots.clear()
	if scene.sources.sleeping != "Rat King" and returning != "rat_king":
		giants.tick(delta, strike)
	cows.tick(delta)
	if _p_deep != 0.0:
		if not forms.has("drowned"):
			well.tick(delta)
		grabs.tick(delta)
	if _p_press != 0.0 and not forms.has("tide"):
		press.tick(delta)
	if not calamities.held.is_empty():
		calamities.tick(delta)
	mortar_left -= delta
	if _p_mortar != 0.0 and mortar_left <= 0 and not forms.has("hellmouth") and not forms.has("foundry"):
		mortar_left = 2.4 * haste()
		for i in 1 + tier() / 2 + more():
			graves.dig(lead.position, 14.0, _p_mortar * 32 * scale_damage())
	runner_left -= delta
	if _p_runner != 0.0 and runner_left <= 0:
		runner_left = 2.0 * haste()
		for i in 1 + tier() / 2 + more():
			_launch("pup", lead.position, _p_runner * 36 * scale_damage(), 0)
	if _draw_now:
		if _p_wyrm != 0.0:
			wyrm.show_form()
		if _p_rider != 0.0:
			rider.show_form()
	if figures:
		# Wrath also places the Drowned in the separate deep batch, which
		# gets cleared each frame. Only hold its street instance writes.
		if scene.wrath_boss:
			scene.wrath_boss.show_form(delta)
		_draw_stitches()
		_draw_spills(delta)
		if use_deep:
			deep.stop(delta)
		if _draw_now:
			figures.finish()
		figures.holding = false
	peak_tests = maxi(peak_tests, tests)
	peak_hits = maxi(peak_hits, hits)
	if dq:
		dq.set_defer_retires(false)
		dq.flush_all()
	last_us = Time.get_ticks_usec() - started
	if PerfCounters.on:
		PerfCounters.add(&"arms_body_us", last_us)
		PerfCounters.add(&"arms_hits", hits * 1000)
		PerfCounters.add(&"strike_us", strike_time())
		PerfCounters.add(&"strike_numbers", strike_numbers() * 1000)
		profile_strikes(false)
	peak_us = maxi(peak_us, last_us)
	total_us += last_us
	ticks += 1
