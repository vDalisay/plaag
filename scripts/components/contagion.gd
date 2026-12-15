## Contagion (M7, behind the "unlock_contagion" upgrade): townsfolk pass the
## plague to each other. Every `interval` s each infected, living, outdoor
## townsperson rolls `chance` for each living, uninfected, outdoor townsperson
## within `radius` (ground plane); a success gives them the slow plague
## (Infection.catch_plague(SLOW_RATE, BITE_CHUNK)), which kills over time.
## Exterminators (and their terrier) never catch or spread it. Neighbours are found through a coarse grid (cell = radius) rebuilt on
## each roll in reusable buckets. Each success shows a red cough
## cloud drifting from the sick person's mouth to the one who caught it (the
## pooled Vfx "contagion" burst, scripts/vfx/vfx.gd).
## One Contagion per scene: Townsperson calls ensure_for(self) when it enters
## the tree, which adds it next to the current scene's root when the Run has
## Contagion unlocked (or --dev). Tests may add one by hand and set `forced`.
class_name Contagion
extends Node3D

const Vfx := preload("res://scripts/vfx/vfx.gd")

const BITE_CHUNK := 1.0
## %/s the slow plague climbs once caught (about 25 s to death).
const SLOW_RATE := 4.0
const DEFAULT_RADIUS := 1.8
const DEFAULT_CHANCE := 0.10
const DEFAULT_INTERVAL := 1.5
## Mouth / chest heights of the cough cloud.
const MOUTH_HEIGHT := 2.0
const CHEST_HEIGHT := 1.4
## Cough clouds started per roll at most.
const MAX_LINES := 24
## Groups that never catch or spread Contagion.
const IMMUNE_GROUPS: Array[StringName] = [&"exterminator", &"terrier", &"exterminator_pets"]

static var _instance: Contagion

var radius := DEFAULT_RADIUS
var chance := DEFAULT_CHANCE
var interval := DEFAULT_INTERVAL
## True = spread even when the Run has it locked (tests).
var forced := false
## Townsfolk infected by Contagion this Round (debug output).
var hits := 0
var rng := RandomNumberGenerator.new()

var _left := 0.0
## Cough clouds started on the last roll (tests).
var _clouds := 0


## Adds the scene's Contagion if `person`'s Run has it unlocked and there is
## none yet. Safe to call for everyone; a no-op when locked.
static func ensure_for(person: Node) -> void:
	if is_instance_valid(_instance):
		return   # in the tree, or about to be added
	if not person.is_inside_tree() or not is_enabled(person.get_tree()):
		return
	var tree := person.get_tree()
	var host: Node = tree.current_scene
	if host == null or not host.is_ancestor_of(person):
		host = person.get_parent()
	var c := Contagion.new()
	_instance = c
	host.add_child.call_deferred(c)


## Run.is_unlocked("unlock_contagion") (which includes --dev); false without a Run.
static func is_enabled(tree: SceneTree) -> bool:
	var run := tree.root.get_node_or_null("Run")
	return run != null and run.has_method("is_unlocked") and bool(run.call("is_unlocked", "unlock_contagion"))


func _ready() -> void:
	name = "Contagion"
	add_to_group("contagion")
	if not is_instance_valid(_instance):
		_instance = self
	rng.seed = randi()   # the common dice: random in play, a pinned check's own seed
	var run := get_node_or_null("/root/Run")
	if run != null and run.has_method("stat"):
		radius = _stat_or(run, "contagion_radius", DEFAULT_RADIUS)
		chance = _stat_or(run, "contagion_chance", DEFAULT_CHANCE)
		interval = _stat_or(run, "contagion_interval", DEFAULT_INTERVAL)
	_left = interval


func _exit_tree() -> void:
	if _instance == self:
		_instance = null


## Run.stat(key), or `fallback` when the Run doesn't know the stat (0).
static func _stat_or(run: Node, key: String, fallback: float) -> float:
	var v := float(run.call("stat", key))
	return v if v > 0.0 else fallback


func _physics_process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		_left += maxf(interval, 0.05)
		if forced or is_enabled(get_tree()):
			tick()


# The arms index is capped at 520 near the Lead and includes indoor targets.
# Use the Colony's Infection cache but keep the full outdoor range, current
# positions and the old cell and group order for the common dice.
var _colony: Colony
var _grid := {}
var _bins: Array[Array] = []
var _people: Array[Node3D] = []
var _infs: Array[InfectionComponent] = []
var _sick: Array[int] = []


## One round of rolls; returns how many townsfolk caught it.
func tick() -> int:
	var cell := maxf(radius, 0.5)
	if not is_instance_valid(_colony):
		_colony = get_tree().get_first_node_in_group(&"colony") as Colony
	var cache := _colony._folk_infs if _colony else {}
	_people.clear()
	_infs.clear()
	_sick.clear()
	for node in get_tree().get_nodes_in_group(&"townsfolk"):
		var p := node as Node3D
		if p == null:
			continue
		var inf := cache.get(p.get_instance_id()) as InfectionComponent
		if not is_instance_valid(inf):
			inf = p.get_node_or_null(^"Infection") as InfectionComponent
		if inf == null or inf.is_dead():
			continue
		if inf.is_infected():
			if not _can_take_part(p):
				continue
			_sick.append(_people.size())
		_people.append(p)
		_infs.append(inf)
	if _sick.is_empty():
		return 0
	_grid.clear()
	for i in _people.size():
		if _infs[i].is_infected():
			continue
		var at := _people[i].global_position
		var key := Vector2i(floori(at.x / cell), floori(at.z / cell))
		if not _grid.has(key):
			var slot := _grid.size()
			if slot == _bins.size():
				_bins.append([])
			var bin := _bins[slot]
			bin.clear()
			_grid[key] = bin
		_grid[key].append(i)
	if _grid.is_empty():
		return 0
	var r2 := radius * radius
	var n_hit := 0
	_clouds = 0
	for s in _sick:
		var sp := _people[s].global_position
		var kx := floori(sp.x / cell)
		var kz := floori(sp.z / cell)
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var bucket: Variant = _grid.get(Vector2i(kx + dx, kz + dz))
				if bucket == null:
					continue
				for j: int in bucket:
					var tp := _people[j].global_position
					var ddx := tp.x - sp.x
					var ddz := tp.z - sp.z
					if ddx * ddx + ddz * ddz > r2 or _infs[j].is_infected() or _infs[j].is_dead():
						continue
					# Most healthy people never get near a source. Check immunity
					# only for close neighbours, still before consuming a roll.
					if not _can_take_part(_people[j]):
						continue
					if rng.randf() < chance:
						_infs[j].catch_plague(SLOW_RATE, BITE_CHUNK)
						n_hit += 1
						if _clouds < MAX_LINES:
							_clouds += 1
							var mouth := sp + Vector3(0, MOUTH_HEIGHT, 0)
							Vfx.play(get_tree(), &"contagion", mouth, tp + Vector3(0, CHEST_HEIGHT, 0) - mouth)
	hits += n_hit
	return n_hit


## Outdoors, alive and not an Exterminator (or its pet).
static func _can_take_part(p: Node3D) -> bool:
	if not p.is_inside_tree():
		return false
	for g in IMMUNE_GROUPS:
		if p.is_in_group(g):
			return false
	# Exterminators and pets have no is_indoors; get() returns null for them.
	if p.get("is_indoors") == true or p.is_in_group("indoors"):
		return false
	if p.has_method("is_dead") and p.call("is_dead") == true:
		return false
	return true


## Cough clouds started on the last roll (tests).
func line_count() -> int:
	return _clouds
