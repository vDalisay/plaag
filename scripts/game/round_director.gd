## Runs one Endless run: keeps the town's plague tally and pays the currencies
## (Pestilence on a first infection, Bones on a death). When the run ends it
## pauses the world; the director itself keeps running. The run ends when the
## Lead Rat (group "lead_rat") dies or the Archangel is beaten (the reasons in
## Run.config.end_reasons). At the end it builds `result` for
## Run.finish_round(): {pestilence, bones, reason, colony_size, dead_houses
## (the `index` of every dead house in "houses"), bounty, stats}.
## Exterminators (group "exterminator") and the terrier (group "terrier") are
## never counted in population, Pestilence or Bones. When an Exterminator
## emits `beaten`, the director pays EXTERMINATOR_BONES.
## Vigilance scales wounds and the displayed Year. Curse and Pilgrimage
## can raise it without moving any appointment. Each whole unit is a step:
## `vigilance_step(step, year)` fires as it is reached, and the HUD tolls the bell
## and shows the year (year_of()). It still reads as four named tiers
## (VIGILANCE_TIERS: Calm, Wary, Alarmed, Hunting); `vigilance_tier_changed`
## fires when the tier changes. --old-clocks freezes pace at one step per
## minute. --vigilance=N changes the initial Year only.
## `payout(kind, amount, world_pos)` for every currency paid ("pestilence" on a
## first infection, "bones" on a death, the Exterminator bounty as one big
## "bones" payout at the boss) so the HUD can fly icons to the wallet;
## `bite_landed(target, chunk)` per Bite on a counted person or an Exterminator;
## `house_fallen(house)` when a house dies. It also tallies `bites`,
## `peak_colony`, `pups_born` and `houses_fallen`, which go with `elapsed`,
## the infected / dead counts, the town's Infection and the bounty into
## result["stats"] (the results screen).
class_name RoundDirector
extends Node

const ModeConfig := preload("res://scripts/data/mode_config.gd")

signal stats_changed
signal round_ended(reason: String)       # one of Run.config.end_reasons
signal vigilance_changed(v: float)
signal vigilance_tier_changed(tier: int)
## A whole step of Vigilance reached, and the year it stands for (year_of()).
signal vigilance_step(step: int, year: int)
## "pestilence" or "bones"; world_pos is where it was earned.
signal payout(kind: String, amount: int, world_pos: Vector3)
signal bite_landed(target: Node3D, chunk: float)
signal house_fallen(house: Node3D)

## Bones paid per person killed and for beating an Exterminator. People pay their
## higher reward inside the Run (Blight and Pups, effects.gd); the Nest's prices are
## set against one Bone a person, so this stays 1.
const PERSON_BONES := 1
const EXTERMINATOR_BONES := 10
## Vigilance tiers: the upper bound of each and its name (the last has none).
const VIGILANCE_TIERS := [[0.5, "Calm"], [1.0, "Wary"], [2.0, "Alarmed"], [INF, "Hunting"]]
## Vigilance a minute before `pace`: one step a minute, as the old clock.
const RATE := 1.0
## The year at step k is YEAR_START + round(k * YEAR_STEP): AD 476, the fall of
## Rome, at the start; the tenth toll reads 1347, the Black Death.
const YEAR_START := 476
const YEAR_STEP := 87.1

var pestilence := 0     # +1 per townsperson on first infection
var bones := 0          # +1 per death
var population := 0     # townsfolk registered this Round (indoors and outdoors)
var infected_count := 0 # currently infected (alive)
var dead_count := 0     # dead anywhere, hidden indoor corpses included
var end_reason := ""    # set when the Round ends
var result := {}        # for Run.finish_round(); set when the Round ends
var vigilance := 0.0    # 0 at the start, RATE * pace more each minute (uncapped)
var elapsed := 0.0      # s of the run played
## Total run `elapsed` when the current Area began (0.0 for the first Area).
var area_started_at := 0.0
var vigilance_tier := 0 # index into VIGILANCE_TIERS
var step := 0           # whole steps of Vigilance reached (tolled)
## --old-clocks holds Vigilance pace at one. Appointments still use Area time.
var old_clocks := false
## How much faster than RATE Vigilance climbs (Endless: Curse x pilgrimages).
var pace := 1.0
var bites := 0          # Bites landed on counted townsfolk and Exterminators
var peak_colony := 0    # most Adults + Pups at once
var pups_born := 0      # Pups born this Round (the Colony's births)
var houses_fallen := 0  # houses whose residents all died this Round
var bounty := 0         # Bones paid for beating the Exterminator
var scraps := 0         # Scraps the Lead Rat picked up
var scrap_pestilence := 0  # of `pestilence`, what Scraps paid
var scrap_bones := 0       # of `bones`, what Scraps paid

var _registered := {}   # instance id -> true
var _ended := false
var _vigilance_sent := -1.0
var _births_at_start := -1
var _pups_born_base := 0
var _watched := {}      # Vector2i(instance id, signal kind) -> true (bound signals connected once)
var _bites_for_spawn := 0
# Run.stat reads the constant BASE_STATS table. No scene lookup per Bite.
var _bites_per_spawn := 0
## Vigilance is _v_from at elapsed _t_from, and climbs at RATE * pace from there,
## so a change of pace never makes it jump.
var _v_from := 0.0
var _t_from := 0.0
var _crown_earned := false
var _rope_earned := false
var death_queue: StreetDeathQueue


var config: ModeConfig = preload("res://data/endless/config.tres")


func _ready() -> void:
	var run := get_node_or_null("/root/Run")
	if run:
		config = run.config
		if run.has_method("stat"):
			_bites_per_spawn = int(run.call("stat", "bites_per_spawn"))
	add_to_group("round_director")
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	old_clocks = args.has("--old-clocks")
	for a in args:
		if a.begins_with("--vigilance="):
			_v_from = maxf(0.0, float(a.trim_prefix("--vigilance=")))
	vigilance = vigilance_at(0.0)
	vigilance_tier = tier_of(vigilance)
	step = floori(vigilance)
	get_tree().node_added.connect(_on_node_added)
	_register_existing.call_deferred()


func _process(delta: float) -> void:
	if _ended or get_tree().paused:
		return
	elapsed += delta
	if death_queue:
		death_queue.set_director_elapsed(elapsed)
	vigilance = vigilance_at(elapsed)
	if absf(vigilance - _vigilance_sent) >= 0.005:
		_vigilance_sent = vigilance
		vigilance_changed.emit(vigilance)
		var tier := tier_of(vigilance)
		if tier != vigilance_tier:
			vigilance_tier = tier
			vigilance_tier_changed.emit(tier)
	while floori(vigilance) > step:
		step += 1
		vigilance_step.emit(step, year_of(step))
	_track_colony()


## Seconds played in the current Area (resets to 0 on Walk on while `elapsed` keeps total run time).
func area_elapsed() -> float:
	return maxf(0.0, elapsed - area_started_at)


## Resets the current Area's Vigilance / 15-minute clock while preserving total `elapsed`.
func start_area_clock(start_vigilance := 0.0) -> void:
	area_started_at = elapsed
	_t_from = elapsed
	_v_from = maxf(0.0, start_vigilance)
	vigilance = _v_from
	vigilance_tier = tier_of(vigilance)
	step = floori(vigilance)
	_vigilance_sent = -1.0


## Vigilance after `t` seconds of the run. --old-clocks: one whole step a minute.
func vigilance_at(t: float) -> float:
	if old_clocks:
		return _v_from + floorf(maxf(0.0, t - area_started_at) / 60.0)
	return _v_from + maxf(0.0, t - _t_from) / 60.0 * RATE * pace


## A new pace from now on (a pilgrimage, the Nest's Curse); Vigilance keeps its value.
func set_pace(p: float) -> void:
	if old_clocks or is_equal_approx(p, pace):
		return
	_v_from = vigilance_at(elapsed)
	_t_from = elapsed
	pace = maxf(0.01, p)


## Appointments use Area time. The Year can still change pace independently.
func town_minutes() -> float:
	return area_elapsed() / 60.0


## The year step `k` of Vigilance stands for.
static func year_of(k: int) -> int:
	return YEAR_START + roundi(k * YEAR_STEP)


## The VIGILANCE_TIERS index for Vigilance `v`.
static func tier_of(v: float) -> int:
	for i in VIGILANCE_TIERS.size():
		if v < float(VIGILANCE_TIERS[i][0]):
			return i
	return VIGILANCE_TIERS.size() - 1


## The name of tier `i` ("Calm" .. "Hunting").
static func tier_name(i: int) -> String:
	return str(VIGILANCE_TIERS[clampi(i, 0, VIGILANCE_TIERS.size() - 1)][1])


## Peak Colony size and Pups born, from the Colony's counters.
func _track_colony() -> void:
	var colony := get_tree().get_first_node_in_group("colony")
	if colony == null:
		return
	peak_colony = maxi(peak_colony, _colony_size())
	var b: Variant = colony.get("births")
	if b is int:
		if _births_at_start < 0:
			_births_at_start = b
		pups_born = _pups_born_base + (b - _births_at_start)


## Share of the registered population that is infected or dead, 0..1.
func district_infection() -> float:
	if population <= 0:
		return 0.0
	return float(infected_count + dead_count) / float(population)


func has_ended() -> bool:
	return _ended


## Ends the Round once: emits round_ended and pauses the world.
func end_round(reason: String) -> void:
	if reason not in config.end_reasons:
		return
	if _ended:
		return
	if death_queue and death_queue.has_pending_counters():
		death_queue.sync_counters()
	_ended = true
	end_reason = reason
	_track_colony()
	result = {
		"pestilence": pestilence,
		"bones": bones,
		"reason": reason,
		"colony_size": 0 if reason == "lead_rat_died" else _colony_size(),
		"dead_houses": dead_houses(),
		"bounty": bounty,
		"stats": {
			"elapsed": elapsed,
			"infected": pestilence - scrap_pestilence,
			"dead": dead_count,
			"population": population,
			"houses_fallen": houses_fallen,
			"peak_colony": peak_colony,
			"bites": bites,
			"pups_born": pups_born,
			"infection": district_infection(),
			"scraps": scraps,
			"scrap_pestilence": scrap_pestilence,
			"scrap_bones": scrap_bones,
		},
	}
	round_ended.emit(reason)
	get_tree().paused = true


## The `index` of every house in "houses" whose residents are all dead.
func dead_houses() -> Array[int]:
	var out: Array[int] = []
	for h: Node in get_tree().get_nodes_in_group("houses"):
		if not h.has_method("is_dead_house") or not h.call("is_dead_house"):
			continue
		var i: Variant = h.get("index")
		if i is int and not out.has(i):
			out.append(i)
	out.sort()
	return out


## True for the nodes the director never counts: the Exterminators and the terrier.
static func is_uncounted(n: Node) -> bool:
	return n is Exterminator or n.is_in_group("exterminator") or n.is_in_group("terrier")


## Adults (Lead Rat included) + Pups of the Colony (group "colony"), or 0.
func _colony_size() -> int:
	var colony := get_tree().get_first_node_in_group("colony")
	if colony == null:
		return 0
	var adults: Variant = colony.get("adult_count")
	var pups: Variant = colony.get("pup_count")
	return (adults as int if adults is int else 0) + (pups as int if pups is int else 0)


func register_townsperson(t: Node3D) -> void:
	if t == null or not is_instance_valid(t):
		return
	var id := t.get_instance_id()
	if _registered.has(id):
		return
	if is_uncounted(t):
		_watch_exterminator(t)
		return
	var inf := t.get_node_or_null("Infection") as InfectionComponent
	if inf == null:
		return
	_registered[id] = true
	if t is StreetWalker:
		t.director_watched = true
	t.tree_exiting.connect(_forget_person.bind(id), CONNECT_ONE_SHOT)
	population += 1
	# Someone registered late may already be sick or dead.
	if inf.is_dead():
		pestilence += 1
		bones += PERSON_BONES
		dead_count += 1
		if death_queue:
			death_queue.set_known_dead(dead_count)
		_toll_marks()
	elif inf.is_infected():
		pestilence += 1
		infected_count += 1
	inf.infected.connect(_on_infected.bind(t))
	inf.died.connect(_on_died.bind(t))
	if inf.has_signal("bitten"):
		inf.bitten.connect(_on_bitten.bind(t))
	stats_changed.emit()


func _register_id(id: int) -> void:
	var t := instance_from_id(id) as Node3D
	if t != null:
		register_townsperson(t)


## Everyone already in the District, outdoors or indoors (corpses too, so a
## late director still counts the dead).
func _register_existing() -> void:
	for g: String in ["townsfolk", "indoors", "corpses"]:
		for n: Node in get_tree().get_nodes_in_group(g):
			if n is Node3D:
				register_townsperson(n as Node3D)
	for n: Node in get_tree().get_nodes_in_group("lead_rat"):
		_watch_lead_rat(n)
	for n: Node in get_tree().get_nodes_in_group("exterminator"):
		_watch_exterminator(n)
	for h: Node in get_tree().get_nodes_in_group("houses"):
		_watch_house(h)
	_track_colony()


## Counts a house falling (its last resident died) once.
func _watch_house(h: Node) -> void:
	if h == null or not h.has_signal("house_died"):
		return
	var key := Vector2i(h.get_instance_id(), 2)
	if not _watched.has(key):
		_watched[key] = true
		h.tree_exiting.connect(_forget_watched.bind(key), CONNECT_ONE_SHOT)
		h.connect("house_died", _on_house_died.bind(h))


func _on_house_died(h: Node) -> void:
	if _ended:
		return
	houses_fallen += 1
	stats_changed.emit()
	house_fallen.emit(h as Node3D)


## Pays the bounty when this Exterminator emits `beaten`.
func _watch_exterminator(n: Node) -> void:
	if n == null or not is_instance_valid(n) or not n.has_signal("beaten"):
		return
	var id := n.get_instance_id()
	if not _watched.has(Vector2i(id, 0)):
		_watched[Vector2i(id, 0)] = true
		n.tree_exiting.connect(_forget_exterminator.bind(id), CONNECT_ONE_SHOT)
		n.connect("beaten", _on_exterminator_beaten.bind(n))
	# Bites on the boss count too (it is never registered as a townsperson).
	var inf := n.get_node_or_null("Infection")
	if inf != null and inf.has_signal("bitten") and n is Node3D and not _watched.has(Vector2i(id, 1)):
		_watched[Vector2i(id, 1)] = true
		inf.connect("bitten", _on_bitten.bind(n))


func _on_exterminator_beaten(n: Node = null) -> void:
	if _ended or (n != null and n.has_meta("journeyman")):
		return  # a Journeyman pays no bounty
	bones += EXTERMINATOR_BONES
	bounty += EXTERMINATOR_BONES
	stats_changed.emit()
	payout.emit("bones", EXTERMINATOR_BONES, _where(n as Node3D))
	_earn("kneel")


## The Telling's beats met by the Death Toll (Run.TOLL_CROWN, Run.TOLL_ROPE), marked
## the moment the toll reaches them.
func _toll_marks() -> void:
	if not _crown_earned and dead_count >= 100:
		_crown_earned = true
		_earn("crown")
	if not _rope_earned and dead_count >= 1000:
		_rope_earned = true
		_earn("rope")


## Marks a Telling beat as met in the Run (quietly; see Run.earn).
func _earn(beat: String) -> void:
	var run := get_node_or_null("/root/Run")
	if run != null and run.has_method("earn"):
		run.call("earn", beat)


## Debug (--results-test): ends the Round with `reason` as if it happened;
## "exterminator_beaten" only pays the bounty at the boss (or the Lead Rat).
func debug_end(reason: String) -> void:
	if reason == "exterminator_beaten":
		var b: Node = get_tree().get_first_node_in_group("exterminator")
		if b == null:
			b = get_tree().get_first_node_in_group("lead_rat")
		_on_exterminator_beaten(b)
	else:
		end_round(reason)


## Ends the Round with "lead_rat_died" when this Lead Rat emits `died`.
func _watch_lead_rat(n: Node) -> void:
	if n == null or not is_instance_valid(n) or not n.is_in_group("lead_rat") or not n.has_signal("died"):
		return
	if not n.is_connected("died", _on_lead_rat_died):
		n.connect("died", _on_lead_rat_died)


func _on_lead_rat_died() -> void:
	# The First Night is not a Run (docs/adr/0013): its conductor sends the Lead Rat
	# down to the Nest and back to its lesson instead.
	var scene := get_tree().current_scene
	if scene != null and scene.get("first_night") != null:
		return
	end_round("lead_rat_died")


func _on_node_added(n: Node) -> void:
	if n is Node3D and (n is Townsperson or n is Exterminator or n is Terrier or n.is_in_group("townsfolk") 			or n.is_in_group("indoors")):
		# Deferred so the node's children (the Infection) are in place; by id, as
		# a node may be freed before then (a Journeyman giving way at once).
		_register_id.call_deferred(n.get_instance_id())
	# The Lead Rat joins its group in its own _ready, after node_added: check
	# later, by id in case the node is gone by then.
	if n is House:
		_watch_house(n)
	if n is CharacterBody3D:
		_watch_lead_rat_id.call_deferred(n.get_instance_id())


func _watch_lead_rat_id(id: int) -> void:
	_watch_lead_rat(instance_from_id(id) as Node)


func _on_infected(t: Node3D) -> void:
	if death_queue and death_queue.has_pending_counters():
		death_queue.sync_counters()
	var gain := 1
	pestilence += gain
	infected_count += 1
	stats_changed.emit()
	payout.emit("pestilence", gain, _where(t))


func _on_died(t: Node3D) -> void:
	if death_queue and death_queue.has_pending_counters():
		death_queue.sync_counters()
	var gain := PERSON_BONES
	bones += gain
	dead_count += 1
	if death_queue:
		death_queue.set_known_dead(dead_count)
	_toll_marks()
	infected_count = maxi(0, infected_count - 1)
	stats_changed.emit()
	payout.emit("bones", gain, _where(t))


## A Scrap picked up at `pos`: pays its fixed Pestilence / Bones (as payouts).
func add_scrap(p: int, b: int, pos: Vector3) -> void:
	if _ended:
		return
	scraps += 1
	scrap_pestilence += p
	scrap_bones += b
	if p > 0:
		pestilence += p
		payout.emit("pestilence", p, pos)
	if b > 0:
		bones += b
		payout.emit("bones", b, pos)
	stats_changed.emit()


func _on_bitten(chunk: float, t: Node3D) -> void:
	if _ended:
		return
	if death_queue and death_queue.has_pending_counters():
		death_queue.sync_counters()
	bites += 1
	if _bites_per_spawn > 0:
		_bites_for_spawn += 1
		if _bites_for_spawn >= _bites_per_spawn:
			_bites_for_spawn = 0
			var col := get_tree().get_first_node_in_group("colony")
			if col != null and col.has_method("spawn_adult_at"):
				col.call("spawn_adult_at", _where(t))
	if t != null and is_instance_valid(t):
		bite_landed.emit(t, chunk)


func _where(t: Node3D) -> Vector3:
	return t.global_position if t != null and is_instance_valid(t) and t.is_inside_tree() else Vector3.ZERO


func _forget_person(id: int) -> void:
	_registered.erase(id)


func _forget_watched(key: Vector2i) -> void:
	_watched.erase(key)


func _forget_exterminator(id: int) -> void:
	_watched.erase(Vector2i(id, 0))
	_watched.erase(Vector2i(id, 1))
