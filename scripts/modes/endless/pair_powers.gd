extends RefCounted
## Combination powers listen to the Round's actual actions. Only active pairs
## own memory. Hits wait for the street weapons' next budget and cannot prime
## another power, even through a death, a birth or a delayed secondary Bite.
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Birds := preload("res://scripts/modes/endless/bird_meshes.gd")
const Breeds := preload("res://scripts/modes/endless/breeds.gd")
const SAMPLE := 0.10
const BEAT := 0.72
const LIMIT := 32
const REACH := 22.0
const WAVE := &"endless_wave"
const JAW := &"maul"
const BELL := &"endless_toll"
const CUT := &"swipe"
const POX := &"bubo_burst"

class Memory:
	var at := Vector3.INF
	var end := Vector3.INF
	var aim := Vector3.ZERO
	var target: Node3D
	var pup := -1
	var count := 0
	var armed := false
	var due := 0.0
	var until := 0.0
	var ready := 0.0
	var points: Array[Vector3] = []
	var ids: Array[int] = []

var game: Node
var arms: Node
var lead: Node3D
var colony: Colony
var sim: ColonySim
var states: Dictionary[String, Memory] = {}
var jobs: Array[Dictionary] = []
var birds: Array[Dictionary] = []
var protected_until: Dictionary[int, float] = {}
var clock := 0.0
var sampling := 0.0
var last := Vector3.ZERO
var forward := Vector3.FORWARD
var path: Array[Vector3] = []
var angle := 0.0
var spin := 0.0
var pressing := false
var aimed := Vector3.FORWARD
var tip := Vector3.ZERO
var start := Vector3.ZERO
var held := 0.0
var steady := 0.0
var initial := Vector3.FORWARD
var eating := 0
var beat := 0.0
var resolving := false


func setup(round_node: Node) -> void:
	game = round_node
	arms = game.effects.arms
	lead = game._rat
	colony = game._colony
	sim = colony.sim
	last = lead.position
	colony.connect("pup_born", _born)
	colony.connect("corpse_finished", _meal)


func _live(id: String) -> bool:
	return game != null and game.sources.active_pairs.has(id)


func _state(id: String) -> Memory:
	if not states.has(id):
		states[id] = Memory.new()
	return states[id]


func _direct() -> bool:
	return game != null and not resolving and arms.depth == 0 and not game.sources.active_pairs.is_empty()


func tick(delta: float) -> void:
	if not game or not colony.sim or lead.is_dead:
		return
	sim = colony.sim
	clock += delta
	if not protected_until.is_empty():
		_release_shelters()
	var active: Dictionary = game.sources.active_pairs
	if active.is_empty() and states.is_empty():
		return
	for id: String in states.keys():
		if not active.has(id):
			states.erase(id)
	if active.is_empty():
		jobs.clear()
		birds.clear()
		path.clear()
		last = lead.position
		pressing = false
		return
	arms.active = true
	var pos := lead.position
	if lead.surging:
		var dir := colony.surge_heading()
		tip = pos + (colony.surge_center() - pos).limit_length(REACH)
		if pos.distance_squared_to(tip) < 1.0:
			tip = pos + dir * 4.0
		if not pressing:
			pressing = true
			start = pos
			initial = dir
			aimed = dir
			held = 0.0
			steady = 0.0
			for id: String in active:
				_send(id, _state(id))
		held += delta
		steady += delta
		aimed = dir
		if aimed.dot(initial) < 0.45:
			for id: String in active:
				_bend(id, _state(id), initial)
			initial = aimed
			steady = 0.0
	elif pressing:
		pressing = false
		for id: String in active:
			_recall(id, _state(id))
	var body: Node3D = lead.feeding_corpse
	var feeding := body.get_instance_id() if is_instance_valid(body) else 0
	if feeding and eating != feeding and _live("pair_3_6"):
		_scatter(body.global_position, 7.0, body.global_position, 2.4)
	eating = feeding
	sampling -= delta
	if sampling > 0.0:
		return
	sampling = SAMPLE
	var moved := pos.distance_to(last)
	if moved > 0.32:
		var dir := last.direction_to(pos)
		var turn := forward.signed_angle_to(dir, Vector3.UP)
		var reverse := absf(turn) > 0.28 and spin * turn < 0.0
		var crossing := false
		for i in maxi(0, path.size() - 5):
			if pos.distance_squared_to(path[i]) < 0.95:
				crossing = true
				break
		if absf(turn) > 0.28:
			spin = signf(turn)
		angle += turn
		var loop := absf(angle) >= TAU - 0.4 or crossing and absf(angle) > PI
		for id: String in active:
			_move(id, _state(id), dir, turn, reverse, crossing, loop)
		if loop:
			angle = 0.0
			path.clear()
		path.append(pos)
		if path.size() > 42:
			path.pop_front()
		forward = dir
		last = pos
	beat -= SAMPLE
	var pulse := beat <= 0.0
	if pulse:
		beat += BEAT
	for id: String in active:
		_wait(id, _state(id), pulse)


## Damage is consumed alongside the normal street hits. A line tests each
## victim once, irrespective of how many frames its travelling mark takes.
func resolve() -> void:
	if not game:
		return
	resolving = true
	var used := 0
	for i in range(jobs.size() - 1, -1, -1):
		var job := jobs[i]
		if not _live(job.id):
			jobs.remove_at(i)
			continue
		if clock < job.due or used >= 4 or arms.hits >= arms.HIT_BUDGET:
			continue
		jobs.remove_at(i)
		used += 1
		var a: Vector3 = job.at
		var b: Vector3 = job.end
		var r: float = job.radius
		var power: float = job.power * arms.scale_damage()
		if a.is_equal_approx(b):
			arms._sweep(a, r, power, "combination", 1, 5.0)
			_mark(job.fx, a, r)
		else:
			for p in _near(a.lerp(b, 0.5), a.distance_to(b) * 0.5 + r):
				if arms.hits >= arms.HIT_BUDGET:
					break
				if _on_line(p.global_position, a, b, r):
					arms._hit(p, power, "combination", 1)
			if arms.figures and arms.stitches.size() < 8:
				arms.stitches.append({"start": a, "end": b, "until": arms.clock + 0.22})
			_mark(job.fx, b, r * 1.4, a.direction_to(b))
	for i in range(birds.size() - 1, -1, -1):
		var bird := birds[i]
		var t := (clock - float(bird.born)) / 0.38
		if t > 1.0 or not _live(bird.id):
			birds.remove_at(i)
		elif arms.figures:
			var dir: Vector3 = bird.end - bird.at
			var pos: Vector3 = bird.at.lerp(bird.end, t) + Vector3.UP * (0.65 + 4.2 * (1.0 - t * t))
			arms.murder.draw_crow(Birds.GLIDE, pos, atan2(dir.x, dir.z), 1.25)
	resolving = false


func _line(id: String, a: Vector3, b: Vector3, r := 1.65, power := 68.0, fx := CUT, delay := 0.0) -> void:
	if jobs.size() < LIMIT and a.is_finite() and b.is_finite():
		jobs.append({"id": id, "at": a, "end": b, "radius": r, "power": power, "fx": fx, "due": clock + delay})


func _burst(id: String, at: Vector3, r := 3.2, power := 70.0, fx := WAVE, delay := 0.0) -> void:
	_line(id, at, at, r, power, fx, delay)


func _bird(id: String, a: Vector3, b: Vector3) -> void:
	if birds.size() < 5:
		birds.append({"id": id, "at": a, "end": b, "born": clock})
	_line(id, a, b, 1.35, 75.0, &"bitten", 0.38)


func _mark(kind: StringName, at: Vector3, size: float, dir := Vector3.ZERO) -> void:
	if arms.figures and at.is_finite():
		Vfx.play(game.get_tree(), kind, at, dir, size)


func _on_line(p: Vector3, a: Vector3, b: Vector3, width: float) -> bool:
	var edge := b - a
	var u := clampf((p - a).dot(edge) / maxf(0.001, edge.length_squared()), 0.0, 1.0)
	return p.distance_squared_to(a + edge * u) <= width * width


func _near(at: Vector3, radius: float, cap := 28) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for p in arms.around(at, radius):
		if arms.tests >= arms.TEST_BUDGET or out.size() >= cap:
			break
		arms.tests += 1
		if is_instance_valid(p) and p.is_in_group("townsfolk") and at.distance_squared_to(p.global_position) <= radius * radius:
			if not p.get_node("Infection").is_dead():
				out.append(p)
	return out


func _loose(p: Node3D) -> bool:
	return is_instance_valid(p) and p is Person and p.is_in_group("townsfolk") and p.band and not p.held and p.perch.y <= 0.0 and not p.band.host and not p.infection.is_dead()


func _shift(p: Node3D, to: Vector3, distance := 3.0) -> void:
	if not _loose(p):
		return
	var end := p.position.move_toward(to, distance)
	var free := colony.nav.resolve_xy(Vector2(end.x, end.z))
	if colony.clear_line(p.position, Vector3(free.x, p.position.y, free.y)):
		p.position = Vector3(free.x, p.position.y, free.y)


func _scatter(at: Vector3, radius: float, to: Vector3, distance: float, stun := 0.0) -> void:
	for p in _near(at, radius, 10):
		if not _loose(p):
			continue
		if distance < 0.0:
			_shift(p, p.position + to.direction_to(p.position) * -distance, -distance)
		else:
			_shift(p, to, distance)
		if stun > 0.0:
			game.crowd.blind(p, stun)


func _infected(at: Vector3) -> bool:
	if _sore(at, 4.0) or colony.find_corpse(at, 3.5):
		return true
	for p in _near(at, 3.5, 6):
		if p.get_node("Infection").is_infected():
			return true
	return false


func _sore(at: Vector3, radius: float) -> RefCounted:
	for s in arms.pox.sores:
		if not s.house and s.split < 0 and at.distance_squared_to(s.at) <= radius * radius:
			return s
	return null


func _water(at: Vector3, size := 3.4) -> void:
	if arms.figures:
		arms.deep.splash(at, size, 1.35)
	_mark(&"endless_seep", at, size)


func _pup(id: int) -> bool:
	return sim and id >= 0 and sim.has_rat(id) and sim.rat_is_pup(id)


func is_pup(id: int) -> bool:
	return _pup(id)


func youngest() -> int:
	return _youngest()


func draw_wake(bow: Vector3, dir: Vector3, size: float) -> void:
	var behind := bow - dir * (6.0 * size)
	_scatter(behind, 6.0 * size, bow, 5.0 * size)
	_water(behind, 3.0 * size)


func _place_rat(id: int, pos: Vector3) -> void:
	if not sim.has_rat(id) or sim.rat_state(id) >= ColonySim.STATE_FUNNEL_IN:
		return
	var free := colony.nav.resolve_xy(Vector2(pos.x, pos.z))
	sim.set_rat_position(id, Vector3(free.x, 0, free.y))


func _youngest(young := true) -> int:
	var found := -1
	var most := -INF
	if sim and sim.pup_count() > 0:
		for id in sim.rat_ids():
			if sim.rat_is_pup(id):
				var age := sim.rat_maturity(id) * (1.0 if young else -1.0)
				if age > most:
					found = id
					most = age
	return found


func _shelter(id: int, at: Vector3) -> void:
	if _pup(id):
		_place_rat(id, at)
		if not protected_until.has(id):
			sim.set_rat_hp(id, sim.rat_hp(id) + 1.0)
		protected_until[id] = clock + 1.2
		_mark(WAVE, at, 1.25)


## One temporary wound. Maturing applies a health delta in the simulation,
## so remove any unused bonus against the new Adult pool as well.
func _release_shelters() -> void:
	for id: int in protected_until.keys():
		if not sim.has_rat(id):
			protected_until.erase(id)
		elif clock >= protected_until[id] or not sim.rat_is_pup(id):
			var full := colony.pup_health if sim.rat_is_pup(id) else _adult_health(id)
			if sim.rat_hp(id) > full:
				sim.set_rat_hp(id, full)
			protected_until.erase(id)


func _adult_health(id: int) -> float:
	return colony.rat_health * Breeds.HEALTH[sim.rat_breed(id)]


func _heal() -> void:
	for id in sim.rat_ids():
		if not sim.rat_is_pup(id) and sim.rat_hp(id) < _adult_health(id):
			sim.set_rat_hp(id, minf(_adult_health(id), sim.rat_hp(id) + 1.0))
			return


## Bites are already scaled by the victim's Infection gain here. A fresh
## target has only this chunk on its meter. Street sweeps can only mark it.
func bite(target: Node3D, chunk: float, cause: String) -> void:
	if not _direct() or not is_instance_valid(target):
		return
	var at := target.global_position
	if _live("pair_0_1") and (cause == "lash" or cause == "" and not arms.effects.amount("lash") and lead.position.distance_squared_to(at) <= 16.0):
		var s := _state("pair_0_1")
		s.target = target
		s.at = at
		s.until = clock + 4.0
	if _live("pair_0_8") and cause == "lash":
		var s := _state("pair_0_8")
		if s.armed and clock < s.until and s.at.distance_squared_to(at) < 10.0:
			s.armed = false
			_burst("pair_0_8", s.at, 3.2, 45.0, JAW, 0.3)
	if _live("pair_1_6") and cause in ["", "crow", "great_crow"]:
		var s := _state("pair_1_6")
		s.target = target
		s.end = at
	if cause != "":
		return
	for id: String in game.sources.active_pairs:
		var s := _state(id)
		match id:
			"pair_1_9": # The Thirteenth Bird
				s.count += 1
				if s.count >= 12 and not s.armed:
					s.count = 0
					s.armed = true
					s.at = lead.position + forward.cross(Vector3.UP) * 7.0
					var near := INF
					for house in game.get_tree().get_nodes_in_group("houses"):
						var gap := lead.position.distance_squared_to(house.global_position)
						if gap < near and gap < 144.0:
							near = gap
							s.at = house.global_position
					_mark(WAVE, s.at, 1.5)
			"pair_2_3": # Abscess
				if s.armed and target.get_node("Infection").value <= chunk + 0.001:
					_seed(at + lead.position.direction_to(at) * 2.0)
					s.armed = false
			"pair_2_9": # Incubation
				if is_instance_valid(s.target) and s.target == target and s.count >= 3 and clock <= s.until:
					_burst(id, at, 4.6, 130.0, POX)
					s.target = null
					s.ready = clock + 1.0
				elif clock >= s.ready and not is_instance_valid(s.target):
					s.target = target
					s.count = 0
					s.due = clock + BEAT
			"pair_3_8": # Second Mouth
				if s.armed:
					_burst(id, s.at, 3.4, 95.0, JAW)
					s.armed = false
			"pair_5_9": # Sounding Line
				s.count += 1
				if s.count >= 4:
					s.count = 0
					s.at = at
					s.end = lead.position
					s.until = clock + 2.4
					_mark(WAVE, at, 1.55)
			"pair_8_9": # Chattering Teeth
				if s.armed:
					s.armed = false
					if clock >= s.due and clock < s.until:
						_burst(id, s.at, 3.4, 105.0, JAW)
				if not s.ids.has(target.get_instance_id()):
					s.ids.append(target.get_instance_id())
					if s.ids.size() >= 3:
						s.ids.clear()
						s.at = at + lead.position.direction_to(at) * 1.65
						s.armed = true
						s.due = clock + 0.32
						s.until = clock + 3.0
						_mark(CUT, s.at, 1.4, forward)


func death(at: Vector3) -> void:
	if not _direct():
		return
	for id: String in game.sources.active_pairs:
		var s := _state(id)
		match id:
			"pair_1_6": # Passing Bell
				if (is_instance_valid(s.target) and s.target.global_position.distance_squared_to(at) < 1.0) or s.end.distance_squared_to(at) < 1.0:
					s.at = at
					s.armed = true
					_mark(BELL, at, 2.3)
			"pair_2_6": # Bronze Blister
				s.count += 1
				if s.count >= 3 and not s.armed:
					s.count = 0
					s.at = at
					s.armed = true
					_mark(BELL, at, 2.5)
			"pair_2_8": # Festering Teeth
				if not s.armed and clock > s.ready:
					# This specific sore should raise the waiting jaw on its own burst.
					# Other combination sores must never feed another combination.
					var sore: RefCounted = arms.pox.sow(at)
					if sore:
						s.ready = clock + sore.ripe
			"pair_4_6": # Breakwater
				if pressing and s.armed and _on_line(at, start, tip, 4.0):
					s.armed = false
					s.count = 1
					_scatter(at, 5.2, at, -3.2)
					_burst(id, at, 4.5, 65.0, BELL)
			"pair_5_6": # Drowned Bell
				if clock < s.until and at.distance_squared_to(s.at) <= 16.0:
					_burst(id, s.at, 4.0, 90.0, BELL)
					s.until = 0.0
				elif arms.form == "drowned" and clock >= s.ready and arms.titan.god.in_water(at):
					_burst(id, at, 4.0, 90.0, BELL)
					s.ready = clock + 1.6
				elif pressing and _on_line(at, start, tip, 2.8):
					s.at = at
					s.until = clock + 4.0
					_water(at, 4.0)
			"pair_6_8": # Funeral Rites
				s.at = at
				s.until = clock + 4.0
				_mark(&"endless_seep", at, 2.7)
			"pair_6_9": # Midnight Mass
				if s.points.size() < 3 and s.points.all(func(p: Vector3): return p.distance_squared_to(at) > 5.0):
					s.points.append(at)
					_mark(BELL, at, 1.4)


func _born(pup: int, at: Vector3) -> void:
	if not _direct():
		return
	for id: String in game.sources.active_pairs:
		var s := _state(id)
		match id:
			"pair_1_7", "pair_2_7", "pair_5_7": # Foster Wings, Fever Brood, Reed Cradle
				if not _pup(s.pup):
					s.pup = pup
					if id == "pair_1_7":
						_shelter(pup, lead.position - forward * 2.2)
					if id == "pair_5_7":
						s.until = clock + colony.pup_maturity
			"pair_6_7": # Christening
				s.count += 1
				if s.count >= 5:
					s.pup = pup
					s.armed = true
					s.count = 0
					_mark(BELL, at, 1.6)
			"pair_7_9": # Growing Pains
				s.count += 1
				if s.count >= 3 and not s.armed:
					s.count = 0
					s.armed = true
					s.due = clock + 1.6
					s.pup = pup
					_mark(WAVE, at, 1.5)


func _meal(at: Vector3) -> void:
	if not _direct() or not sim:
		return
	for id: String in game.sources.active_pairs:
		var s := _state(id)
		match id:
			"pair_0_3", "pair_3_7", "pair_3_8", "pair_3_10":
				s.armed = true
				s.at = at
				_mark(WAVE, at, 1.55)
			"pair_1_3": # Table Scraps
				var far := 0.0
				for p in _near(at, REACH, 56):
					var d := at.distance_squared_to(p.global_position)
					if _loose(p) and d > far and game.crowd.in_sight(p.global_position, 0.0):
						far = d
						s.target = p
						s.at = at
				if is_instance_valid(s.target):
					_mark(CUT, s.target.global_position, 1.6, forward)
			"pair_2_3":
				if _infected(at):
					s.armed = true
			"pair_3_5": # Bottom Feeder
				var close := _near(at, 7.0, 8)
				if not close.is_empty():
					var p := close[0]
					var far := p.global_position + at.direction_to(p.global_position) * 3.0
					_water(far)
					_line(id, far, at)
					_shift(p, lead.position, 4.0)
			"pair_3_6": # Dinner Bell
				_scatter(at, 4.5, at, -0.75, 1.25)
				_burst(id, at, 4.5, 36.0, BELL)
			"pair_3_9": # Fasting Hour
				if s.count >= 3:
					_burst(id, at, 5.0, 145.0)
				else:
					lead.health = minf(lead.max_health, lead.health + 0.5)
				s.count = 0
			"pair_6_7":
				if s.armed and _pup(s.pup) and at.distance_squared_to(sim.rat_position(s.pup)) < 36.0:
					s.armed = false
					var centre := sim.rat_position(s.pup)
					_scatter(centre, 4.5, centre, -2.0, 1.25)
					_burst(id, centre, 4.5, 54.0, BELL)


func _seed(at: Vector3) -> void:
	var sore: RefCounted = arms.pox.sow(at)
	if sore:
		sore.paired = true


func rupture(at: Vector3) -> void:
	if _live("pair_2_8") and not resolving:
		var s := _state("pair_2_8")
		s.at = at
		s.due = clock
		s.armed = true
		s.ready = clock + 2.0


func dive(at: Vector3, dir: Vector3) -> void:
	if not _live("pair_1_2") or resolving:
		return
	var s := _state("pair_1_2")
	if s.ready <= clock and _infected(at):
		_seed(at + dir.normalized() * 2.0)
		s.ready = clock + 1.2



func _send(id: String, s: Memory) -> void:
	var pos := lead.position
	match id:
		"pair_0_1": # Carrion Spokes
			if clock < s.until:
				var marked := s.target.global_position if is_instance_valid(s.target) and not s.target.get_node("Infection").is_dead() else s.at
				_bird(id, pos, marked + pos.direction_to(marked) * 2.0)
				s.until = 0.0
		"pair_0_2": # Lancing Wheel
			if s.armed:
				s.armed = false
				arms.roll(s.at, aimed, 12.0, 1.15, 72.0 * arms.scale_damage())
				_burst(id, s.at + aimed * 12.0, 3.2, 70.0, POX, 0.9)
		"pair_0_5": # Millrace
			if s.armed:
				s.armed = false
				for i in 6:
					var d := s.aim.rotated(Vector3.UP, s.count * i * TAU / 6.0)
					_burst(id, s.at + d, 2.1, 50.0, WAVE, 0.085 * i)
		"pair_0_10", "pair_1_10", "pair_2_4", "pair_2_10", "pair_4_5", "pair_4_8", "pair_4_10", "pair_5_8", "pair_7_10", "pair_8_10":
			s.armed = false
			s.ids.clear()
			s.at = tip
		"pair_1_2": # Pestilent Flight
			if not arms.murder.active():
				_bird(id, pos, tip)
			for p in _near(pos.lerp(tip, 0.5), pos.distance_to(tip) * 0.5 + 2.0):
				if p.get_node("Infection").is_infected() and _on_line(p.global_position, pos, tip, 2.0):
					_seed(tip)
					s.ready = clock + 1.2
					break
		"pair_1_3": # Table Scraps
			if is_instance_valid(s.target) and _loose(s.target):
				_bird(id, pos, s.target.global_position)
				_shift(s.target, s.at, 4.0)
				s.target = null
		"pair_1_6":
			if s.armed:
				_line(id, s.at, s.at + aimed * 12.0, 1.45, 80.0, BELL)
				s.armed = false
		"pair_1_8": # Black Gullet
			s.at = pos
			s.armed = true
		"pair_3_4": # Open Wide
			s.target = null
			var distance := pos.distance_to(tip)
			for i in mini(9, ceili(distance / 2.0)):
				var body := colony.find_corpse(pos + aimed * (1.0 + 2.0 * i), 2.1)
				if body and "generation" in body:
					s.target = body
					s.count = body.generation
					break
		"pair_4_6":
			s.count = 0
			s.armed = _near(tip, 4.5, 3).size() >= 3
		"pair_4_7": # Nursery Shoal
			if clock < s.ready:
				return
			var old := _youngest(false)
			if _pup(old):
				s.ready = clock + 1.7
				var protected := 0
				sim.set_rat_maturity(old, maxf(0.01, sim.rat_maturity(old) - 1.25))
				for pup in sim.rat_ids():
					if sim.rat_is_pup(pup) and _on_line(sim.rat_position(pup), start, tip, 3.0):
						_shelter(pup, sim.rat_position(pup))
						protected += 1
						if protected >= 6:
							break
		"pair_4_9": # High Water
			s.count = (s.count + 1) % 3
			if s.count == 0:
				s.armed = true
				_mark(WAVE, tip, 4.0)
		"pair_6_9":
			if s.points.size() == 3:
				var from := pos
				for i in 3:
					_line(id, from, s.points[i], 1.65, 58.0, BELL, i * 0.23)
					_burst(id, s.points[i], 3.0, 60.0, BELL, i * 0.23)
					from = s.points[i]
				s.points.clear()
		"pair_6_10": # Ship's Bell
			if s.armed and s.at.distance_squared_to(pos) < 20.25:
				_line(id, s.at, tip, 2.7, 85.0, WAVE)
				_scatter(tip, 4.0, tip, -3.0)
				s.armed = false
		"pair_7_8": # Foster Teeth
			if s.armed and s.aim.dot(aimed) < 0.8:
				_burst(id, s.at, 3.2, 90.0, JAW)
				s.armed = false


func _bend(id: String, s: Memory, old: Vector3) -> void:
	match id:
		"pair_0_10": # Capstan
			s.armed = true
			s.at = start + (old + aimed) * 3.0
		"pair_1_4": # Beating Wings
			if s.ready <= clock:
				var middle := start.lerp(tip, 0.55)
				_bird(id, start + old * 6.0, middle)
				_scatter(middle, 5.2, middle, 3.0)
				s.ready = clock + 1.0
		"pair_2_10": # Bilge
			if s.armed:
				var across := old.cross(Vector3.UP) * 5.5
				_line(id, s.at - across, s.at + across, 2.6, 95.0, POX)
				s.armed = false
		"pair_4_8": # Riptide Maw
			if not s.armed:
				_burst(id, start + (old + aimed) * 3.3, 3.6, 85.0, JAW)
				s.armed = true
		"pair_7_10": # Cradle Barge
			if s.armed:
				var saved := false
				for pup in s.ids:
					if _pup(pup):
						_shelter(pup, lead.position - aimed * 1.9)
						saved = true
				if saved:
					_heal()
				s.ids.clear()
				s.armed = false
		"pair_8_10": # Figurehead
			if s.armed:
				_scatter(s.at, 4.0, s.at + aimed * 4.0, 3.8)
				_burst(id, s.at + aimed * 3.8, 3.3, 105.0, JAW)
				s.armed = false


func _recall(id: String, s: Memory) -> void:
	var pos := lead.position
	match id:
		"pair_0_4": # Undertow
			var side := aimed.cross(Vector3.UP)
			var followers := sim.rat_positions(false)
			var left := followers[0] if not followers.is_empty() else pos - side * 2.0
			var right := followers[0] if not followers.is_empty() else pos + side * 2.0
			for p in followers:
				if p.dot(side) < left.dot(side):
					left = p
				if p.dot(side) > right.dot(side):
					right = p
			for from: Vector3 in [left, right]:
				var flank := -1.0 if from == left else 1.0
				var middle := from.lerp(pos, 0.5) + side * flank * 2.0
				_line(id, from, middle)
				_line(id, middle, pos, 1.8, 62.0, CUT, 0.15)
		"pair_0_7":
			if _pup(s.pup):
				var far := 0.0
				var drop := pos
				for p in sim.rat_positions(false):
					if p.distance_squared_to(pos) > far:
						far = p.distance_squared_to(pos)
						drop = p
				_shelter(s.pup, drop)
				s.pup = -1
				s.ready = clock + 1.0
		"pair_0_10":
			if s.armed:
				_scatter(s.at, 5.5, pos - aimed * 3.0, 4.5)
				_line(id, s.at, pos - aimed * 3.0)
		"pair_1_5": # Fishing Bird
			s.at = start
			s.end = tip
			s.until = clock + 3.0
		"pair_1_7":
			if _pup(s.pup):
				_shelter(s.pup, pos - forward * 1.5)
				_scatter(pos, 4.0, pos, 0.0, 1.8)
				_bird(id, tip, pos)
				s.pup = -1
		"pair_1_8":
			if s.armed:
				s.at = pos.move_toward(tip, clampf(held * 13.0, 1.5, 16.0))
				_bird(id, pos, s.at)
				_burst(id, s.at, 3.2, 91.0, JAW, 0.38)
				s.armed = false
		"pair_1_10":
			if s.armed:
				_bird(id, s.at, pos)
		"pair_2_4": # Red Surf
			if s.armed:
				_burst(id, s.at + aimed * 2.5, 3.7, 86.0, POX)
		"pair_2_7": # Fever Brood
			if _pup(s.pup):
				_burst(id, sim.rat_position(s.pup), 3.5, 98.0, POX)
				s.pup = -1
		"pair_3_4":
			if is_instance_valid(s.target) and s.target.is_in_group("corpses") and s.target.generation == s.count and Colony.meals_left(s.target) > 0:
				if game.crowd.bodies:
					game.crowd.bodies.draw_meal(s.target, pos)
				s.target.global_position = pos
				_mark(WAVE, pos, 1.7)
		"pair_3_10": # Ballast
			if s.armed:
				if held < 0.65:
					_scatter(pos - aimed * 2.0, 4.0, pos, -2.0, 1.0)
					_burst(id, pos - aimed * 2.0)
				else:
					_line(id, start, tip, 2.4, 110.0)
				s.armed = false
		"pair_4_5": # Rip Current
			if s.armed:
				_scatter(s.at, 6.0, s.at, 3.5)
				_water(s.at)
				_burst(id, s.at)
		"pair_4_9":
			if s.armed:
				_line(id, start, tip, 3.7 if held < 0.72 else 2.7, 98.0, WAVE)
				s.armed = false
		"pair_4_10": # Boarding Party
			if s.armed and clock < s.until:
				_line(id, s.at + aimed.cross(Vector3.UP) * 3.0, pos, 2.0, 80.0)
		"pair_5_8": # Sinkhole
			if s.armed:
				_burst(id, s.at, 4.5, 96.0, JAW)
				s.armed = false
		"pair_6_10":
			if steady >= 0.6:
				s.at = tip
				s.armed = true
				_mark(BELL, tip, 3.8)
		"pair_7_8":
			if sim.pup_count() > 0:
				s.at = tip
				s.aim = aimed
				s.armed = true
				_mark(JAW, tip, 1.6)



func _move(id: String, s: Memory, dir: Vector3, turn: float, reverse: bool, crossing: bool, loop: bool) -> void:
	var pos := lead.position
	match id:
		"pair_0_2", "pair_0_5":
			if loop and path.size() >= 5:
				var hub := Vector3.ZERO
				for p in path:
					hub += p
				hub /= path.size()
				s.armed = true
				s.at = hub
				if id == "pair_0_2":
					var sore := _sore(hub, pos.distance_to(hub) + 1.0)
					if sore:
						s.at = sore.at
					else:
						_seed(hub)
					_mark(POX, s.at, 1.5)
				else:
					s.aim = hub.direction_to(pos) * clampf(hub.distance_to(pos), 2.0, 6.0)
					s.count = int(signf(angle))
					_water(hub, s.aim.length())
		"pair_0_3": # Gristle Ring
			if s.armed and absf(turn) > 0.48:
				_burst(id, pos, 5.2, 97.0, BELL)
				s.armed = false
		"pair_0_8": # Wheel of Teeth
			if crossing and clock >= s.ready:
				s.armed = true
				s.until = clock + 1.45
				s.ready = clock + 2.0
				s.at = pos
				_burst(id, pos, 3.2, 76.0, JAW)
		"pair_0_9": # Escapement
			if reverse:
				s.count += 1
				if s.count >= 3:
					_line(id, pos, pos + forward * 6.0, 2.0, 92.0)
					s.count = 0
		"pair_1_9":
			if s.armed:
				s.armed = false
				_bird(id, s.at, pos + dir * 6.0)
		"pair_5_9":
			if clock < s.until and pos.distance_squared_to(s.end) > 1.0 and _on_line(pos, s.at, s.end, 1.4):
				var side := s.at.direction_to(s.end).cross(Vector3.UP)
				_line(id, s.at, pos + side * signf(side.dot(dir)) * 6.0, 2.25, 92.0, WAVE)
				s.until = 0.0
		"pair_5_10": # Keelhaul
			if s.aim.dot(dir) < 0.72:
				if s.aim.dot(dir) < -0.5 and pos.distance_to(s.at) >= 4.0:
					var pick: Node3D
					for p in _near(pos, 9.0):
						if _loose(p):
							pick = p
							if p.band.plated:
								break
					if pick:
						_water(pick.position)
						_line(id, pick.position, s.at, 1.9, 73.0, WAVE)
						_shift(pick, s.at, 6.0)
				s.at = pos
				s.aim = dir


func _wait(id: String, s: Memory, pulse: bool) -> void:
	var pos := lead.position
	match id:
		"pair_0_6": # Broken Clapper
			if clock < s.ready:
				return
			for p in _near(pos, 3.35, 7):
				var key := p.get_instance_id()
				if s.ids.has(key):
					continue
				s.ids.append(key)
				s.points.append(p.global_position)
				if s.ids.size() == 3:
					_line(id, s.points[2], s.points[1], 1.8, 63.0, BELL)
					_line(id, s.points[1], s.points[0], 1.8, 63.0, BELL, 0.14)
					_shift(p, s.points[0], 5.0)
					s.ids.clear()
					s.points.clear()
					s.ready = clock + 1.4
					break
		"pair_0_7": # Cradle Wheel
			if not _pup(s.pup) and clock >= s.ready:
				var pup := _youngest()
				if _pup(pup) and sim.rat_position(pup).distance_squared_to(pos) < 12.25:
					s.pup = pup
					_shelter(pup, pos)
			if _pup(s.pup):
				protected_until[s.pup] = clock + 1.2
				_place_rat(s.pup, pos + Vector3(cos(clock * 4.0), 0.0, sin(clock * 4.0)) * 1.3)
		"pair_1_5":
			if clock < s.until:
				for p in _near(s.at.lerp(s.end, 0.5), s.at.distance_to(s.end) * 0.5 + 1.5):
					if _loose(p) and _on_line(p.position, s.at, s.end, 1.5):
						_bird(id, s.at, p.position)
						_water(p.position, 2.8)
						game.crowd.blind(p, 1.25)
						s.until = 0.0
						break
		"pair_1_10": # Crow's Nest
			if pressing and steady >= 0.6 and not s.armed:
				s.at = tip + aimed * 4.0
				s.armed = true
				_bird(id, tip, s.at)
		"pair_2_4":
			if pressing:
				if not s.armed and s.ready <= clock:
					for p in _near(tip, 4.5):
						if p.get_node("Infection").is_infected():
							s.armed = true
							s.at = p.global_position
							_mark(POX, s.at, 1.6)
							break
				elif s.armed and tip.distance_squared_to(s.at) >= 36.0 and _near(tip, 3.0, 2).size() >= 2:
					s.armed = false
					s.ready = clock + 0.75
		"pair_2_5": # Fever Well
			if s.until > clock:
				if not _near(s.at, 2.25, 1).is_empty():
					_burst(id, s.at, 3.75, 96.0)
					s.until = 0.0
			elif s.ready <= clock and (_sore(pos, 4.0) or colony.find_corpse(pos, 4.0)):
				s.at = pos
				s.until = clock + 3.0
				s.ready = clock + 4.5
				_water(s.at)
		"pair_2_6":
			if s.armed and pos.distance_squared_to(s.at) < 9.0:
				s.armed = false
				var found := false
				for sore in arms.pox.sores:
					if not sore.house and sore.split < 0 and s.at.distance_squared_to(sore.at) < 25.0:
						found = true
						sore.paired = true
						sore.due = arms.pox.clock
				if not found:
					_burst(id, s.at, 4.0, 110.0, BELL)
		"pair_2_8":
			if s.armed and clock >= s.due:
				for p in _near(s.at, 4.2, 8):
					if p.global_position.distance_squared_to(s.at) > 3.6:
						_burst(id, p.global_position, 2.8, 86.0, JAW)
						s.armed = false
						break
				if clock > s.due + 2.6:
					s.armed = false
		"pair_2_9":
			if is_instance_valid(s.target):
				var at := s.target.global_position
				if not s.target.is_in_group("townsfolk") or s.target.get_node("Infection").is_dead() or s.count == 3 and clock > s.until:
					s.target = null
				elif pos.distance_squared_to(at) > 49.0:
					_burst(id, at, 2.7, 45.0, POX)
					s.target = null
				elif s.count < 3 and clock >= s.due:
					s.count += 1
					s.due = clock + BEAT
					s.until = s.due
					_mark(POX, at, 0.6 + 0.48 * s.count)
		"pair_2_10":
			if pressing and steady >= 0.45 and not s.armed and (_infected(pos) or _infected(tip)):
				s.at = tip
				s.armed = true
				_mark(POX, s.at, 1.6)
		"pair_3_7": # Wet Nurse
			if s.armed:
				var pup := _youngest()
				if _pup(pup) and sim.rat_position(pup).distance_squared_to(pos) < 12.25:
					s.armed = false
					var end := pos + forward * 4.0
					sim.set_rat_maturity(pup, maxf(0.01, sim.rat_maturity(pup) - 2.4))
					_place_rat(pup, end)
					_line(id, pos, end)
		"pair_3_9":
			if pulse and s.count < 3:
				s.count += 1
				_mark(WAVE, pos, 0.85 + 0.5 * s.count)
		"pair_4_5", "pair_4_6":
			if pressing and s.count == 0 and not s.armed and _near(tip, 4.5, 3).size() >= (2 if id == "pair_4_5" else 3):
				s.armed = true
				s.at = tip
		"pair_4_10":
			if pressing and steady >= 0.8 and not s.armed:
				s.at = tip + aimed * 5.5
				s.armed = true
				s.until = clock + 0.65
				_line(id, tip, s.at, 2.0, 100.0, WAVE, 0.65)
				_mark(WAVE, tip, 2.1)
		"pair_5_7": # Reed Cradle
			if _pup(s.pup) and clock < s.until:
				for z in game.get_tree().get_nodes_in_group("danger_zones"):
					if z.danger_time_left <= 0.32 and z.danger_contains(sim.rat_position(s.pup)):
						_water(sim.rat_position(s.pup), 1.65)
						_shelter(s.pup, pos - forward * 2.25)
						s.pup = -1
						break
		"pair_5_8": # Sinkhole
			if pressing:
				if s.armed:
					_scatter(s.at, 4.5, s.at, 0.28)
				elif s.at.distance_squared_to(tip) > 4.0:
					s.at = tip
					s.due = clock + 0.45
				elif clock >= s.due and held > 0.52:
					s.armed = true
					_water(s.at, 4.5)
		"pair_6_8":
			if s.until > clock and not _near(s.at, 2.5, 1).is_empty():
				s.until = 0.0
				_burst(id, s.at, 3.5, 108.0, JAW)
		"pair_7_9":
			if s.armed:
				if not _pup(s.pup) or sim.rat_position(s.pup).distance_squared_to(pos) > 36.0:
					s.armed = false
				elif clock >= s.due:
					s.armed = false
					var pup := _youngest(false)
					if _pup(pup):
						var end := pos + forward * 5.5
						var first := sim.rat_maturity(pup)
						var sent := 0
						for rat in sim.rat_ids():
							if sim.rat_is_pup(rat) and sim.rat_maturity(rat) <= first + 1.3:
								_place_rat(rat, end + forward.cross(Vector3.UP) * (sent - 1))
								sent += 1
								if sent >= 3:
									break
						_line(id, pos, end, 2.4, 95.0)
		"pair_7_10":
			if pressing and steady >= 0.5 and s.ids.size() < 5 and sim.pup_count() > 0:
				for pup in sim.rat_ids():
					if sim.rat_is_pup(pup) and not s.ids.has(pup) and _on_line(sim.rat_position(pup), start, tip, 3.0):
						s.ids.append(pup)
						s.armed = true
						if s.ids.size() >= 5:
							break
		"pair_8_10":
			if pressing and steady >= 0.6:
				s.armed = true
				s.at = tip
				_scatter(s.at, 4.0, s.at, 0.6)
		"pair_9_10": # Dead Reckoning
			if pulse:
				if s.armed and pressing and (tip.distance_squared_to(s.at) < 3.24 or pos.distance_squared_to(s.at) < 3.24):
					_line(id, pos, s.at + s.aim * 7.0, 2.8, 112.0, WAVE)
				s.armed = false
				s.count = (s.count + 1) % 3
				if pressing and s.count == 0:
					s.armed = true
					s.at = tip + aimed * 2.7
					s.aim = aimed
					_mark(BELL, s.at, 2.75)
