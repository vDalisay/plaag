extends Node
## The Colony's Breeds (GLOSSARY: Breed; docs/adr/0009): the kinds of rat a Perk
## of the same name brings in, what each is (its numbers, handed to the native
## Colony once) and what each does in the street. Every stack of a Breed's Perk
## takes SHARE of births, up to MOST stacks; several Breeds share them in
## proportion, and plain rats keep only what is left. The sim rolls each new rat
## against those shares; a Pup shows its Breed when it Matures.
##
## - A Bloater bursts when it dies, hurting the people round it (Bubo Rupture's
##   burst: endless_rupture and the Infection pulse).
## - A Plague-bearer's Bite leaves a cloud of Infection where it lands (Plague
##   Trail's seep, ticking as Miasma does).
## - A Sewer Brute is big and slow and takes several blows; its Bite knocks the
##   person and those at their back down (the Crowd's fling).
## - A Runner is fast and darts ahead at people near the Lead Rat (native); its
##   Bite drags them down toward it. It Bites softly.
## Every effect has a budget a second, so a Colony of a thousand costs the same.

const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")

enum { PLAIN, BLOATER, BEARER, BRUTE, RUNNER }
const COUNT := 5
## For flags, logs and the probe.
const NAMES := ["plain", "bloater", "bearer", "brute", "runner"]
## The Perk that brings each in, and the effect key its stacks count under.
const PERKS := ["", "bloaters", "plague_bearers", "sewer_brutes", "runners"]
const KEYS := ["", "breed_bloater", "breed_bearer", "breed_brute", "breed_runner"]
const SHARE := 0.15
const MOST := 5

## What each is, as multiples of the plain Adult (the sim's BreedStats, PLAIN
## first): its run, the blows it takes, its Bite, its drawn size, the room it
## takes in the crowd, and how far it darts (m).
const SPEED := [1.0, 0.92, 1.0, 0.78, 1.40]
const HEALTH := [1.0, 1.0, 1.0, 3.0, 1.0]
const BITE := [1.0, 0.9, 0.85, 1.6, 0.5]
const SIZE := [1.0, 1.12, 1.0, 1.6, 1.0]
const SPACE := [1.0, 1.2, 1.0, 1.45, 0.9]
const DART := [0.0, 0.0, 0.0, 0.0, 7.0]
## The town weighs Adults only. Giants live outside the native Colony.
const WEIGHT := [1.0, 1.5, 1.5, 3.0, 1.0]
const GIANT_WEIGHT := 10.0

## A Bloater's burst: m, Infection (times the street weapons' scale), how many
## fire in one frame, how many wait, and how many a second are drawn.
const BURST_RADIUS := 3.0
const BURST_POWER := 24.0
const BURST_STEP := 3
const BURST_CAP := 48
const BURST_DRAWN := 10
## A Plague-bearer's cloud: m, Infection a tick, ticks (a second apart), one to a
## CLOUD_CELL square at once, and at most CLOUD_CAP at once.
const CLOUD_RADIUS := 1.8
const CLOUD_POWER := 4.0
const CLOUD_TICKS := 3
const CLOUD_CELL := 2.2
const CLOUD_CAP := 28
## A Sewer Brute's knock: m round the person, m thrown, at most a second.
const KNOCK_RADIUS := 1.1
const KNOCK_THROW := 2.2
const KNOCK_RATE := 8.0
## A Runner's drag: m pulled toward it, at most a second.
const DRAG_PULL := 1.3
const DRAG_RATE := 10.0

## The Breeds' Evolutions (Decision 11): each Breed's Perk at MOST stacks with a
## partner from its Archetype (its .tres: partner, evolved_hook). effects.apply()
## calls awaken() with the hook. Name for flags, the Breed, the partner, the hook.
const EVOLUTIONS := {
	"swollen": [BLOATER, "flung", "swollen"],
	"fog": [BEARER, "miasma", "black_fog"],
	"kings": [BRUTE, "table", "kings"],
	"lightning": [RUNNER, "red_heels", "lightning"],
}
## The Swollen Dead: a burst throws the dead it kills this hard (street_arms'
## blast_force), each thrown body bursts again where it lands, and a chain ends
## after SWELL_LINKS such bursts; one burst throws on at most SWELL_BODIES. The
## bodies fly under crowd.gd's own gravity. Few die to a burst's 24 Infection alone,
## so for SWELL_LINGER s after it those who die where it struck (the swarm finishing
## whom it weakened) are thrown too, from the bodies it had left to throw; at most
## SWELL_SITES such places at once. Every Bloater's burst strikes for SWELL_POWER,
## and the landings have SWELL_ROOM in the queue past BURST_CAP of their own, as a
## street's mass of Bloater deaths would otherwise fill it and end every chain.
const SWELL_FORCE := 6.0
const SWELL_LINGER := 1.2
const SWELL_SITES := 24
const SWELL_POWER := 30.0
const SWELL_ROOM := 24
const SWELL_BODIES := 3
const SWELL_LINKS := 4
const GRAVITY := 26.0
## Black Fog: the Bearers' Bites feed patches of one fog (at most FOG_CAP; a Bite
## within FOG_JOIN of one feeds it, wider by FOG_GROW up to FOG_WIDEST m) that
## thin by FOG_FADE a second and drift with the swarm's run. Each second everyone
## inside takes FOG_POWER Infection (times the street weapons' scale), once
## however many patches they stand in.
const FOG_CAP := 24
const FOG_JOIN := 3.5
const FOG_FIRST := 2.6
const FOG_GROW := 0.3
const FOG_WIDEST := 5.0
const FOG_FADE := 0.12
const FOG_POWER := 5.0
const FOG_FOLLOW := 0.9
## Sewer Kings: a Brute grows by KING_SIZE of itself and KING_HEALTH of its blows
## each meal, up to KING_MOST meals (native, Rats::grown); each meal adds
## KING_BITE to its Bite, KING_REACH to its knock's reach and KING_THROW to its throw.
const KING_MOST := 6
const KING_SIZE := 0.16
const KING_HEALTH := 0.5
const KING_BITE := 0.15
const KING_REACH := 0.45
const KING_THROW := 0.25
## Black Lightning: after BOLT_KILLS kills (standing .. at a full run) and at
## least BOLT_GAP s, the Runners leap as one along a zigzag of BOLT_HOPS people,
## BOLT_HOP m apart, picked within BOLT_REACH m of the Lead Rat. BOLT_PER_HOP
## Runners leap each hop, BOLT_STEP s after the last, BOLT_AIR s in the air, and
## each Bites on landing for BOLT_BITE of a Runner's Bite.
const BOLT_KILLS := Vector2(7.0, 3.0)
const BOLT_GAP := Vector2(2.4, 0.9)
const BOLT_HOPS := Vector2(10.0, 24.0)
const BOLT_HOP := Vector2(4.5, 9.0)
const BOLT_REACH := Vector2(20.0, 40.0)
const BOLT_PER_HOP := 3
const BOLT_STEP := 0.045
const BOLT_AIR := 0.2
const BOLT_BITE := 1.0

var effects: Node
var colony: Colony
var crowd: Node
## Stacks of each Breed's Perk (PLAIN unused), and whether a flag set them.
var stacks := PackedInt32Array([0, 0, 0, 0, 0])
var forced := false
## What the Breeds did this Run (the probe and the checks read them).
var bursts := 0
var clouds := 0
var knocks := 0
var drags := 0
var dropped := 0
## Bursts and cloud ticks that reached someone.
var burst_hits := 0
var cloud_hits := 0
## The Evolutions awake, by hook (EVOLUTIONS' third field).
var awake := {}
## The Swollen Dead: chains begun (a first burst that threw a body on), bursts
## where a thrown body landed, bodies thrown, the longest chain (in bursts after the first).
var chains := 0
var links := 0
var thrown := 0
var longest := 0
## Black Fog: Bites that fed it, seconds in which it reached someone, people it
## sickened (summed over those seconds), and its most patches at once.
var fog_feeds := 0
var fog_ticks := 0
var fog_people := 0
var fog_most := 0
## Sewer Kings: meals that grew a Brute, and the largest King's meals.
var king_largest := 0
## Black Lightning: bolts, their hops and Bites, their summed reach (m from the
## Lead Rat to the farthest person), and bolts and seconds while the Lead Rat ran
## (above 60% of his top speed) and while he stood or walked (below 30%).
var bolts := 0
var bolt_hops := 0
var bolt_bites := 0
var bolt_leaps := 0
var bolt_reach := 0.0
var bolts_running := 0
var bolts_slow := 0
var run_seconds := 0.0
var slow_seconds := 0.0

var _clock := 0.0
## The burst firing now: its place in a chain (-1: none), the bodies it may still
## throw on, and whether it threw any.
var _swell_gen := -1
var _swell_left := 0
var _swell_threw := false
## Where Swollen bursts struck lately: {pos, until, gen, left, chain} (thrown_near).
var _swell_sites: Array[Dictionary] = []
## Black Fog's patches: {pos, r, thick}.
var _fog: Array[Dictionary] = []
var _fog_due := 0.0
var _fog_vel := Vector3.ZERO
var _fog_lead := Vector3.INF
var _fog_view: Node
## Black Lightning: kills since the last bolt, the dead counted so far, the
## earliest next bolt, and the leaps and Bites waiting: {due, id, from, to, person}.
var _kills := 0
var _dead_seen := -1
var _bolt_after := 0.0
var _leaps: Array[Dictionary] = []
var _bolt_bites: Array[Dictionary] = []
var _bolt_view: Node
var _bursts: Array[Dictionary] = []
# Only the synchronous settled deaths of a paid transaction can overflow.
var sacrificing := false
var _paid_pending := 0
var _clouds: Array[Dictionary] = []
var _cloud_cells := {}
var _drawn_left := 0.0
var _knock_left := 0.0
var _drag_left := 0.0


func setup(fx: Node, c: Colony, the_crowd: Node) -> void:
	name = "Breeds"
	effects = fx
	colony = c
	crowd = the_crowd
	colony.sim.configure(stats())
	colony.breed_bite = PackedFloat32Array(BITE)
	colony.breed_bit.connect(_bitten)
	colony.breed_died.connect(_died)
	colony.breed_grew.connect(_grew)


## The sim's configure keys for every Breed's numbers.
static func stats() -> Dictionary:
	return {"breed_speed": PackedFloat32Array(SPEED), "breed_health": PackedFloat32Array(HEALTH),
		"breed_size": PackedFloat32Array(SIZE), "breed_space": PackedFloat32Array(SPACE), "breed_dart": PackedFloat32Array(DART)}


## The births' shares for these stacks (PLAIN first): each stack takes SHARE, up
## to MOST; past a whole they share in proportion and no plain rat is born.
static func shares(of: PackedInt32Array) -> PackedFloat32Array:
	var out := PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0])
	var taken := 0.0
	for b in range(1, COUNT):
		out[b] = SHARE * clampi(of[b] if b < of.size() else 0, 0, MOST)
		taken += out[b]
	if taken > 1.0:
		for b in range(1, COUNT):
			out[b] /= taken
	out[PLAIN] = maxf(0.0, 1.0 - taken)
	return out


## The Breed named `id` ("bloater", "runner"...), or -1.
static func of_name(id: String) -> int:
	return NAMES.find(id.strip_edges().to_lower())


## Reads the Perks' stacks from the effects' totals and hands the shares on.
func take_stacks() -> void:
	if forced:
		return
	for b in range(1, COUNT):
		stacks[b] = mini(MOST, int(effects.amount(KEYS[b])))
	_send()


## Sets the stacks outright (--breeds=bloater:7,runner:3), whatever is picked later.
func force(spec: String) -> void:
	stacks = PackedInt32Array([0, 0, 0, 0, 0])
	for part in spec.split(",", false):
		var pair := part.split(":")
		var b := of_name(pair[0])
		if b > 0:
			stacks[b] = clampi(int(pair[1]) if pair.size() > 1 else MOST, 0, MOST)
	forced = true
	_send()


func _send() -> void:
	if colony.has_method("set_breed_shares"):
		colony.call("set_breed_shares", shares(stacks))
	else:
		colony.sim.configure({"breed_shares": shares(stacks)})


## Living rats of each Breed (Pups with them, or Adults only).
func counts(adults_only := false) -> PackedInt32Array:
	return colony.sim.breed_counts(adults_only)


func colony_weight() -> float:
	var adults := counts(true)
	var weight: float = effects.arms.giants.weight_count() * GIANT_WEIGHT
	for b in COUNT:
		weight += adults[b] * WEIGHT[b]
	return weight


func _physics_process(delta: float) -> void:
	_clock += delta
	_drawn_left = minf(float(BURST_DRAWN), _drawn_left + BURST_DRAWN * delta)
	_knock_left = minf(KNOCK_RATE, _knock_left + KNOCK_RATE * delta)
	_drag_left = minf(DRAG_RATE, _drag_left + DRAG_RATE * delta)
	_tick_bursts()
	_tick_clouds()
	if awake.has("black_fog"):
		_tick_fog(delta)
	if awake.has("lightning"):
		_tick_lightning(delta)


# ------------------------------------------------------------------ the Evolutions
## An Evolution's hook was applied (its recipe woke in round.gd grant_perk).
## A flag that holds the Breeds (--breeds=) holds their Evolutions too: one woken
## later by the bot's picks does nothing.
func awaken(hook: String) -> void:
	if forced or awake.has(hook):
		return
	awake[hook] = true
	match hook:
		"kings":
			colony.sim.configure({"king_feeds": true, "king_size": KING_SIZE, "king_health": KING_HEALTH, "king_most": KING_MOST})
			colony.grown_bite = KING_BITE
			colony.set("kings_feed", true)
		"black_fog":
			if DisplayServer.get_name() != "headless" and _fog_view == null:
				_fog_view = preload("res://scripts/modes/endless/breed_fog.gd").new()
				_fog_view.name = "BlackFog"
				add_child(_fog_view)
		"lightning":
			_dead_seen = int(effects.director.dead_count)
			if DisplayServer.get_name() != "headless" and _bolt_view == null:
				_bolt_view = preload("res://scripts/modes/endless/breed_bolt.gd").new()
				_bolt_view.name = "BlackLightning"
				add_child(_bolt_view)


## Dev: holds these Evolutions from the start (--evolve=swollen,fog,kings,lightning):
## each Breed's Perk to MOST and its partner, picked as a hand would, then the
## Breeds held at those stacks whatever is picked later.
func evolve(spec: String, game: Node) -> void:
	var held := []
	forced = false
	for part in spec.split(",", false):
		var entry: Array = EVOLUTIONS.get(part.strip_edges(), [])
		if entry.is_empty():
			push_warning("Breeds: no Evolution named %s" % part)
			continue
		var base: String = PERKS[int(entry[0])]
		while int(game.stacks.get(base, 0)) < MOST:
			game._chosen(base)
		if not game.stacks.has("upgrade_" + base):
			game._chosen("upgrade_" + base)
		held.append("%s:%d" % [NAMES[int(entry[0])], MOST])
	if not held.is_empty():
		force(",".join(held))


# ------------------------------------------------------------------ Bloaters
func _died(breed: int, at: Vector3) -> void:
	if breed != BLOATER or absf(at.x) > 50000.0 or absf(at.z) > 50000.0:
		return
	if not sacrificing and _bursts.size() - _paid_pending >= BURST_CAP:
		dropped += 1
		return
	# Queued, as every death burst is (docs/adr/0004): a burst's own dead cannot
	# set off another inside it.
	var delay := randf_range(0.05, 0.25)
	if sacrificing:
		delay += minf(0.48, _paid_pending * 0.006)
		_paid_pending += 1
	_bursts.append({"pos": at, "due": _clock + delay, "gen": 0, "paid": sacrificing})


func _tick_bursts() -> void:
	while not _swell_sites.is_empty() and float(_swell_sites[0].until) < _clock:
		_swell_sites.pop_front()
	var dq: StreetDeathQueue = effects.death_queue
	if dq:
		dq.set_breeds_swell_active(not _swell_sites.is_empty())
	var budget := BURST_STEP + mini(9, _paid_pending / 12)
	var swollen := awake.has("swollen")
	var arms: Node = effects.arms
	var i := 0
	while i < _bursts.size() and budget > 0:
		var burst := _bursts[i]
		if float(burst.due) > _clock:
			i += 1
			continue
		_bursts.remove_at(i)
		if burst.get("paid", false):
			_paid_pending -= 1
		budget -= 1
		bursts += 1
		var pos: Vector3 = burst.pos
		var gen := int(burst.get("gen", 0))
		if gen > 0:
			# A thrown body landing: the Swollen Dead's own burst, always drawn.
			links += 1
			longest = maxi(longest, gen)
			InkEffects.play(get_tree(), &"swollen_land", pos, burst.get("dir", Vector3.ZERO), BURST_RADIUS)
		elif _drawn_left >= 1.0:
			_drawn_left -= 1.0
			InkEffects.play(get_tree(), &"endless_rupture", pos, Vector3.ZERO, BURST_RADIUS)
		if swollen and gen < SWELL_LINKS:
			# Its dead are thrown (crowd.gd _fall reads the blast), and thrown() queues
			# each body's own burst where it will land.
			_swell_gen = gen + 1
			_swell_left = SWELL_BODIES
			_swell_threw = false
			arms.blast_at = pos
			arms.blast_force = SWELL_FORCE
			if dq:
				dq.set_breeds_swell_active(true)
		if _strike(pos, BURST_RADIUS, SWELL_POWER if swollen else BURST_POWER):
			burst_hits += 1
		if _swell_gen > 0:
			arms.blast_force = 0.0
			chains += int(gen == 0 and _swell_threw)
			if _swell_left > 0:
				if _swell_sites.size() >= SWELL_SITES:
					_swell_sites.pop_front()
				_swell_sites.append({"pos": pos, "until": _clock + SWELL_LINGER, "gen": _swell_gen, "left": _swell_left,
					"chain": gen == 0 and not _swell_threw})
			_swell_gen = -1
			if dq:
				dq.set_breeds_swell_active(not _swell_sites.is_empty())


## The Swollen Dead: a body the burst firing now killed is thrown from `at` with
## `toss` (crowd.gd _fall). True if it will burst where it lands.
func thrown_from(at: Vector3, toss: Vector3) -> bool:
	if _swell_gen <= 0 or _swell_left <= 0 or toss.y <= 0.0:
		return false
	if _bursts.size() >= BURST_CAP + SWELL_ROOM:
		dropped += 1
		return false
	_swell_left -= 1
	_swell_threw = true
	_land(at, toss, _swell_gen)
	return true


## The Swollen Dead: one who died where a burst struck in the last SWELL_LINGER s
## (crowd.gd _fall, with no blast of its own). The throw, or zero if none.
func thrown_near(at: Vector3) -> Vector3:
	for site in _swell_sites:
		if int(site.left) <= 0 or float(site.until) < _clock:
			continue
		var out: Vector3 = at - (site.pos as Vector3)
		out.y = 0.0
		if out.length_squared() > BURST_RADIUS * BURST_RADIUS:
			continue
		if _bursts.size() >= BURST_CAP + SWELL_ROOM:
			dropped += 1
			return Vector3.ZERO
		out = out.normalized() if out.length_squared() > 0.01 else Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		var toss := out * SWELL_FORCE * randf_range(0.6, 1.25) + Vector3.UP * SWELL_FORCE * randf_range(0.7, 1.15)
		site.left = int(site.left) - 1
		if site.chain:
			site.chain = false
			chains += 1
		_land(at, toss, int(site.gen))
		return toss
	return Vector3.ZERO


## A thrown body's own burst, queued where it will land.
func _land(at: Vector3, toss: Vector3, gen: int) -> void:
	var air := 2.0 * toss.y / GRAVITY
	var land := Vector3(at.x + toss.x * air, 0.0, at.z + toss.z * air)
	thrown += 1
	_bursts.append({"pos": land, "due": _clock + air, "gen": gen, "dir": Vector3(toss.x, 0.0, toss.z)})


## Infection to everyone within `radius`, as a death burst deals it: whether it
## reached anyone.
func _strike(pos: Vector3, radius: float, power: float) -> bool:
	var arms: Node = effects.arms
	arms.depth = 1
	var reached: bool = effects.pulse(pos, radius, power * float(arms.scale_damage()))
	arms.depth = 0
	return reached


# ------------------------------------------------------------------ the Bitten
func _bitten(breed: int, person: int, at: Vector3, dir: Vector3) -> void:
	match breed:
		BEARER:
			_cloud(at)
		BRUTE:
			if _knock_left >= 1.0 and _knock(person, at, dir):
				_knock_left -= 1.0
		RUNNER:
			if _drag_left >= 1.0 and _drag(person, dir):
				_drag_left -= 1.0


func _cloud(at: Vector3) -> void:
	if awake.has("black_fog"):
		_feed_fog(at)
		return
	var cell := Vector2i(floori(at.x / CLOUD_CELL), floori(at.z / CLOUD_CELL))
	if float(_cloud_cells.get(cell, -1.0)) > _clock or _clouds.size() >= CLOUD_CAP:
		return
	_cloud_cells[cell] = _clock + CLOUD_TICKS
	var pos := Vector3(at.x, 0.0, at.z)
	_clouds.append({"pos": pos, "left": CLOUD_TICKS, "due": _clock})
	clouds += 1
	InkEffects.play(get_tree(), &"endless_seep", pos, Vector3.ZERO, CLOUD_RADIUS, CLOUD_TICKS)


func _tick_clouds() -> void:
	for i in range(_clouds.size() - 1, -1, -1):
		var cloud := _clouds[i]
		if float(cloud.due) > _clock:
			continue
		cloud.due = _clock + 1.0
		if _strike(cloud.pos, CLOUD_RADIUS, CLOUD_POWER):
			cloud_hits += 1
		cloud.left = int(cloud.left) - 1
		if int(cloud.left) <= 0:
			_clouds.remove_at(i)
	if _cloud_cells.size() > 256:
		for cell: Vector2i in _cloud_cells.keys():
			if float(_cloud_cells[cell]) <= _clock:
				_cloud_cells.erase(cell)


## The person knocked down with those at their back: flung from a point a step
## toward the Brute.
func _knock(person: int, at: Vector3, dir: Vector3) -> bool:
	if crowd == null or not is_instance_id_valid(person) or not instance_from_id(person) is Person:
		return false
	var way := Vector3(dir.x, 0.0, dir.z)
	if way.length_squared() < 0.0001:
		return false
	var before: int = crowd.flung
	# A Sewer King knocks a whole band flat: its reach and throw grow with its meals.
	var meals := float(colony.bit_grown) if awake.has("kings") else 0.0
	crowd.fling(at - way.normalized() * 0.6, KNOCK_RADIUS * (1.0 + KING_REACH * meals) + 0.6, KNOCK_THROW * (1.0 + KING_THROW * meals))
	var down: int = int(crowd.flung) - before
	knocks += down
	return down > 0


## The person pulled down and toward the Runner that bit them.
func _drag(person: int, dir: Vector3) -> bool:
	if crowd == null or not is_instance_id_valid(person):
		return false
	var p := instance_from_id(person) as Person
	if p == null or p.state == Person.REEL:
		return false
	var way := Vector3(-dir.x, 0.0, -dir.z)
	if way.length_squared() < 0.0001:
		return false
	if not crowd.knock_down(p, way.normalized(), DRAG_PULL):
		return false
	drags += 1
	return true


# ------------------------------------------------------------------ Black Fog
func _feed_fog(at: Vector3) -> void:
	fog_feeds += 1
	var pos := Vector3(at.x, 0.0, at.z)
	var near := -1
	var best := FOG_JOIN * FOG_JOIN
	for k in _fog.size():
		var d: float = pos.distance_squared_to(_fog[k].pos)
		if d < best:
			best = d
			near = k
	if near >= 0:
		var patch := _fog[near]
		patch.r = minf(FOG_WIDEST, float(patch.r) + FOG_GROW * (1.0 - float(patch.r) / FOG_WIDEST * 0.5))
		patch.thick = minf(1.0, float(patch.thick) + 0.3)
		# It leans toward where the Bites are.
		patch.pos = (patch.pos as Vector3).lerp(pos, 0.15)
		return
	if _fog.size() >= FOG_CAP:
		# The thinnest gives way to the new Bite.
		var thin := 0
		for k in _fog.size():
			if float(_fog[k].thick) < float(_fog[thin].thick):
				thin = k
		_fog.remove_at(thin)
	_fog.append({"pos": pos, "r": FOG_FIRST, "thick": 0.6, "seed": randf()})
	fog_most = maxi(fog_most, _fog.size())


## The fog drifts with the swarm's run, thins, joins where patches meet, and once
## a second sickens everyone inside it.
func _tick_fog(delta: float) -> void:
	var lead_at: Vector3 = colony.lead_position()
	if _fog_lead.is_finite() and delta > 0.0:
		var run := (lead_at - _fog_lead) / delta
		run.y = 0.0
		if run.length() < 30.0:
			_fog_vel = _fog_vel.lerp(run, 1.0 - exp(-2.0 * delta))
	_fog_lead = lead_at
	for k in range(_fog.size() - 1, -1, -1):
		var patch := _fog[k]
		var pos: Vector3 = patch.pos + _fog_vel * FOG_FOLLOW * delta
		# One left far behind is drawn back toward the swarm.
		var back := lead_at - pos
		back.y = 0.0
		if back.length() > 18.0:
			pos += back.normalized() * 2.5 * delta
		patch.pos = pos
		patch.thick = float(patch.thick) - FOG_FADE * delta
		if float(patch.thick) <= 0.0:
			_fog.remove_at(k)
	if Engine.get_physics_frames() % 15 == 0:
		_join_fog()
	if _clock >= _fog_due:
		_fog_due = _clock + 1.0
		var people := _sicken()
		if people > 0:
			fog_ticks += 1
			fog_people += people
	if _fog_view:
		_fog_view.call("show_fog", _fog, colony)


## Patches that overlap by more than half the smaller become one.
func _join_fog() -> void:
	var k := 0
	while k < _fog.size():
		var a := _fog[k]
		var joined := false
		for j in range(k + 1, _fog.size()):
			var b := _fog[j]
			var gap: float = (a.pos as Vector3).distance_to(b.pos)
			if gap < maxf(float(a.r), float(b.r)) * 0.6:
				var wa := float(a.r) * float(a.r)
				var wb := float(b.r) * float(b.r)
				b.pos = ((a.pos as Vector3) * wa + (b.pos as Vector3) * wb) / (wa + wb)
				b.r = minf(FOG_WIDEST, sqrt(wa + wb))
				b.thick = maxf(float(a.thick), float(b.thick))
				_fog.remove_at(k)
				joined = true
				break
		if not joined:
			k += 1


## Infection to everyone inside the fog, once each: how many.
func _sicken() -> int:
	var inside := {}
	var arms: Node = effects.arms
	for patch in _fog:
		var pos: Vector3 = patch.pos
		var r2: float = float(patch.r) * float(patch.r)
		for p in arms.around(pos, float(patch.r)):
			if is_instance_valid(p) and not inside.has(p) and p.is_in_group("townsfolk"):
				var off: Vector3 = p.position - pos
				if off.x * off.x + off.z * off.z <= r2:
					inside[p] = true
	if inside.is_empty():
		return 0
	var power := FOG_POWER * float(arms.scale_damage())
	var sick := 0
	arms.depth = 1
	for p: Node3D in inside:
		var infection := p.get_node_or_null("Infection") as InfectionComponent
		if infection and not infection.is_dead():
			infection.catch_plague(0.0, power)
			sick += 1
	arms.depth = 0
	return sick


## The fog's patches, for the film and checks.
func fog() -> Array[Dictionary]:
	return _fog


# ------------------------------------------------------------------ Sewer Kings
func _grew(_at: Vector3, meals: int) -> void:
	king_largest = maxi(king_largest, meals)


# ------------------------------------------------------------------ Black Lightning
func _tick_lightning(delta: float) -> void:
	var lead: Node3D = effects.lead
	var dead := int(effects.director.dead_count)
	if _dead_seen >= 0:
		_kills += maxi(0, dead - _dead_seen)
	_dead_seen = dead
	var speed := 0.0
	var v: Variant = lead.get("velocity")
	if v is Vector3:
		speed = Vector2(v.x, v.z).length()
	var run := clampf(speed / maxf(0.1, float(lead.get("max_speed"))), 0.0, 1.0)
	if run >= 0.6:
		run_seconds += delta
	elif run < 0.3:
		slow_seconds += delta
	if _kills >= roundi(lerpf(BOLT_KILLS.x, BOLT_KILLS.y, run)) and _clock >= _bolt_after:
		if _bolt(lead, run):
			_kills = 0
			_bolt_after = _clock + lerpf(BOLT_GAP.x, BOLT_GAP.y, run)
		else:
			_bolt_after = _clock + 0.25
	_run_leaps()


## One bolt: a zigzag of people from the Lead Rat on, each hop leapt by the
## Runners nearest where it starts. False if there is nobody to leap at or no Runner.
func _bolt(lead: Node3D, run: float) -> bool:
	if colony.sim.breed_counts(true)[RUNNER] == 0:
		return false
	var from: Vector3 = lead.position
	var ahead := Vector3.ZERO
	var v: Variant = lead.get("velocity")
	if v is Vector3:
		ahead = Vector3(v.x, 0.0, v.z)
	if ahead.length_squared() < 0.25:
		# Standing, it goes toward someone near.
		ahead = Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
		for p in effects.arms.around(from, BOLT_HOP.y):
			if is_instance_valid(p) and p.is_in_group("townsfolk"):
				var off: Vector3 = p.position - from
				off.y = 0.0
				if off.length_squared() > 2.25:
					ahead = off
					break
	ahead = ahead.normalized()
	var reach := lerpf(BOLT_REACH.x, BOLT_REACH.y, run)
	var hops := roundi(lerpf(BOLT_HOPS.x, BOLT_HOPS.y, run))
	var path := _bolt_path(from, ahead, hops, reach)
	if path.is_empty():
		return false
	bolts += 1
	bolts_running += int(run >= 0.6)
	bolts_slow += int(run < 0.3)
	bolt_hops += path.size()
	var far := 0.0
	var taken := {}
	var at := from
	for k in path.size():
		var person: Node3D = path[k]
		var to := person.position
		far = maxf(far, Vector2(to.x - from.x, to.z - from.z).length())
		var ids: PackedInt32Array = colony.sim.nearest_of_breed(RUNNER, at, 14.0, BOLT_PER_HOP + 4)
		if ids.size() < BOLT_PER_HOP:
			ids = colony.sim.nearest_of_breed(RUNNER, from, 30.0, BOLT_PER_HOP + 8)
		var sent := 0
		for id in ids:
			if sent >= BOLT_PER_HOP or taken.has(id):
				continue
			taken[id] = true
			sent += 1
			# The first hop leaps from the swarm; the rest from the person before.
			_leaps.append({"due": _clock + k * BOLT_STEP + sent * 0.012, "id": id, "from": Vector3.INF if k == 0 else at,
				"to": person, "hop": k})
		at = to
	bolt_reach += far
	return true


## The people a bolt leaps along: each the best of those BOLT_HOP m on from the
## last, to the side the zigzag turns to next, never one twice, all within
## `reach` of where it began.
func _bolt_path(from: Vector3, ahead: Vector3, hops: int, reach: float) -> Array[Node3D]:
	var path: Array[Node3D] = []
	var arms: Node = effects.arms
	var at := from
	var side := 1.0 if randf() < 0.5 else -1.0
	var used := {}
	var way := ahead
	var hop := (BOLT_HOP.x + BOLT_HOP.y) * 0.5
	for k in hops:
		var want := way.rotated(Vector3.UP, side * 0.75)
		var best: Node3D = null
		var score := -INF
		for p in arms.around(at, BOLT_HOP.y):
			if not is_instance_valid(p) or used.has(p) or not p.is_in_group("townsfolk"):
				continue
			var off: Vector3 = p.position - at
			off.y = 0.0
			var d := off.length()
			if d < 1.5 or d > BOLT_HOP.y:
				continue
			var spot: Vector3 = p.position
			if Vector2(spot.x - from.x, spot.z - from.z).length() > reach:
				continue
			var s := off.dot(want) / d - absf(d - hop) / hop * 0.6
			if s > score:
				var inf := p.get_node_or_null("Infection") as InfectionComponent
				if inf == null or inf.is_dead():
					continue
				score = s
				best = p
		# Any way on rather than none: a thin street still carries the bolt.
		if best == null:
			break
		used[best] = true
		path.append(best)
		var step: Vector3 = best.position - at
		step.y = 0.0
		# The bolt bends toward where it went, so it runs on across the page.
		way = (way * 0.65 + step.normalized() * 0.35).normalized()
		at = best.position
		side = -side
	return path


## The leaps whose time has come, and the Bites of those that have landed.
func _run_leaps() -> void:
	var i := 0
	while i < _leaps.size():
		var leap := _leaps[i]
		if float(leap.due) > _clock:
			i += 1
			continue
		_leaps.remove_at(i)
		var person: Node3D = leap.to if is_instance_valid(leap.to) else null
		var id := int(leap.id)
		if person == null or not colony.sim.has_rat(id):
			continue
		var to := Vector3(person.position.x, 0.0, person.position.z)
		var height := 0.55 + 0.15 * float(int(leap.hop) % 2)
		var from: Vector3 = leap.from
		if _bolt_view:
			_bolt_view.call("leap", from if from.is_finite() else colony.sim.rat_position(id), to, BOLT_AIR, height)
		colony.sim.leap(id, from, to, BOLT_AIR, height)
		bolt_leaps += 1
		_bolt_bites.append({"due": _clock + BOLT_AIR, "to": person, "from": leap.from})
	i = 0
	var drawn := 0
	while i < _bolt_bites.size():
		var bite := _bolt_bites[i]
		if float(bite.due) > _clock:
			i += 1
			continue
		_bolt_bites.remove_at(i)
		if not is_instance_valid(bite.to):
			continue
		var person: Node3D = bite.to
		var inf := person.get_node_or_null("Infection") as InfectionComponent
		if inf == null or inf.is_dead():
			continue
		var power := float(colony.synced_chunk) * float(BITE[RUNNER]) * BOLT_BITE
		inf.bite(power, 0.3)
		bolt_bites += 1
		if drawn < 3:
			drawn += 1
			var from: Vector3 = bite.from
			var dir := Vector3.FORWARD
			if from.is_finite() and from.distance_squared_to(person.position) > 0.01:
				dir = (person.position - from).normalized()
			InkEffects.play(get_tree(), &"bite", person.position, dir, power / 3.0)


## What the probe prints: each Breed's living count and share, and what they did.
func sample() -> Dictionary:
	var all := counts()
	var total := 0
	for n in all:
		total += n
	var out := {"breed_stacks": Array(stacks), "breed_darts": colony.sim.darts(), "breed_bursts": bursts,
		"breed_clouds": clouds, "breed_knocks": knocks, "breed_drags": drags, "breed_dropped": dropped,
		"breed_burst_hits": burst_hits, "breed_cloud_hits": cloud_hits, "breed_dress_ms": snappedf(float(colony.get("dress_ms") if colony.get("dress_ms") != null else 0.0), 0.1)}
	for b in COUNT:
		out["breed_%s" % NAMES[b]] = all[b]
		out["breed_%s_share" % NAMES[b]] = snappedf(float(all[b]) / maxf(1.0, total), 0.001)
	out["evo_awake"] = awake.keys()
	if awake.has("swollen"):
		out.merge({"evo_chains": chains, "evo_links": links, "evo_thrown": thrown, "evo_longest": longest,
			"evo_chain_mean": snappedf(float(links) / maxf(1.0, chains), 0.01)})
	if awake.has("black_fog"):
		out.merge({"evo_fog_feeds": fog_feeds, "evo_fog_ticks": fog_ticks, "evo_fog_people": fog_people,
			"evo_fog_most": fog_most, "evo_fog_now": _fog.size()})
	if awake.has("kings"):
		var grown: PackedInt32Array = colony.sim.grown_counts()
		out.merge({"evo_king_meals": colony.sim.king_meals(), "evo_kings_by_meals": Array(grown), "evo_king_largest": king_largest})
	if awake.has("lightning"):
		out.merge({"evo_bolts": bolts, "evo_bolt_hops": bolt_hops, "evo_bolt_leaps": bolt_leaps, "evo_bolt_bites": bolt_bites,
			"evo_bolt_reach": snappedf(bolt_reach / maxf(1.0, bolts), 0.1), "evo_bolt_hops_mean": snappedf(float(bolt_hops) / maxf(1.0, bolts), 0.1),
			"evo_bolts_running": bolts_running, "evo_run_s": roundi(run_seconds), "evo_bolts_slow": bolts_slow, "evo_slow_s": roundi(slow_seconds),
			"evo_leaps_native": colony.sim.leaps()})
	return out
