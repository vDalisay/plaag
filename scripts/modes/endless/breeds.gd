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
const MOST := 7

## What each is, as multiples of the plain Adult (the sim's BreedStats, PLAIN
## first): its run, the blows it takes, its Bite, its drawn size, the room it
## takes in the crowd, and how far it darts (m).
const SPEED := [1.0, 0.92, 1.0, 0.78, 1.40]
const HEALTH := [1.0, 1.0, 1.0, 3.0, 1.0]
const BITE := [1.0, 0.9, 0.85, 1.6, 0.5]
const SIZE := [1.0, 1.12, 1.0, 1.6, 1.0]
const SPACE := [1.0, 1.2, 1.0, 1.45, 0.9]
const DART := [0.0, 0.0, 0.0, 0.0, 7.0]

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

var _clock := 0.0
var _bursts: Array[Dictionary] = []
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


func _physics_process(delta: float) -> void:
	_clock += delta
	_drawn_left = minf(float(BURST_DRAWN), _drawn_left + BURST_DRAWN * delta)
	_knock_left = minf(KNOCK_RATE, _knock_left + KNOCK_RATE * delta)
	_drag_left = minf(DRAG_RATE, _drag_left + DRAG_RATE * delta)
	_tick_bursts()
	_tick_clouds()


# ------------------------------------------------------------------ Bloaters
func _died(breed: int, at: Vector3) -> void:
	if breed != BLOATER or absf(at.x) > 50000.0 or absf(at.z) > 50000.0:
		return
	if _bursts.size() >= BURST_CAP:
		dropped += 1
		return
	# Queued, as every death burst is (docs/adr/0004): a burst's own dead cannot
	# set off another inside it.
	_bursts.append({"pos": at, "due": _clock + randf_range(0.05, 0.25)})


func _tick_bursts() -> void:
	var budget := BURST_STEP
	var i := 0
	while i < _bursts.size() and budget > 0:
		var burst := _bursts[i]
		if float(burst.due) > _clock:
			i += 1
			continue
		_bursts.remove_at(i)
		budget -= 1
		bursts += 1
		var pos: Vector3 = burst.pos
		if _drawn_left >= 1.0:
			_drawn_left -= 1.0
			InkEffects.play(get_tree(), &"endless_rupture", pos, Vector3.ZERO, BURST_RADIUS)
		if _strike(pos, BURST_RADIUS, BURST_POWER):
			burst_hits += 1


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
	crowd.fling(at - way.normalized() * 0.6, KNOCK_RADIUS + 0.6, KNOCK_THROW)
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
	return out
