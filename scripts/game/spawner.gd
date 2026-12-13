## Brings new townsfolk into the town during a run. Every `interval()`
## seconds (Run.config.minute_intervals: quicker each minute) it picks a type
## from those the street has by now (Run.config.minute_types: one more each
## minute), weighted by base_weight * (1 + vigilance * tier) so Vigilance
## favours the strong types, and spawns it at a gate (an open street end) or out
## of the door of a living house; never within LEAD_CLEARANCE of the Lead Rat
## and never while CAP outdoor townsfolk are alive. Types with look "cat" spawn
## scenes/game/cat.tscn instead (at most MAX_CATS alive). Vigilance is read
## from the RoundDirector. The town also asks it for the look of its residents
## (resident_def(): a type for RESIDENT_TYPE_CHANCE of them).
##
## Exterminators: one comes every Run.config.exterminator_period seconds
## (the scene the town's DistrictDef names), at a Square the town makes or the
## nearest street end out of the picture; at most two at once.
## --force-exterminator brings one in after FORCE_EXTERMINATOR_AFTER s instead.
class_name Spawner
extends Node3D

const RunState := preload("res://scripts/game/run.gd")
const PressureLadder := preload("res://scripts/modes/endless/pressure_ladder.gd")
const LADDER_PATH := "res://data/endless/pressure_ladder.tres"
const HARBOUR_LADDER_PATH := "res://data/endless/harbour_pressure_ladder.tres"
const HARBOUR_MINUTE_TYPES: Array[String] = [
	"harbour_docker", "harbour_fishwife", "harbour_sailor",
	"harbour_watch_lantern", "harbour_watch_pike", "harbour_sailor",
]
const PITS_LADDER_PATH := "res://data/endless/pits_pressure_ladder.tres"
const PITS_MINUTE_TYPES: Array[String] = [
	"pits_corpse_bearer", "pits_flagellant", "pits_gravedigger",
	"pits_watch", "pits_pyre_keeper", "pits_gravedigger",
]
const COUNTRYSIDE_LADDER_PATH := "res://data/endless/countryside_pressure_ladder.tres"
const COUNTRYSIDE_MINUTE_TYPES: Array[String] = [
	"countryside_peasant", "countryside_pilgrim", "countryside_shepherd",
	"countryside_reaper", "countryside_levy", "countryside_reaper",
]
const CAT_SCENE := "res://scenes/game/cat.tscn"
## Seeds the spawn dice: 77 plus the old Year 1347, so seeded runs replay as before.
const SEED_BASE := 1424
## Alive outdoor townsfolk above which nobody new spawns (scaled for expanded 68x68 maps & huge swarms).
const CAP := 85
## Cats are not townsfolk; keep their number small on their own.
const MAX_CATS := 4
const LEAD_CLEARANCE := 7.0
## Share of the residents that get a type (the rest plain).
const RESIDENT_TYPE_CHANCE := 0.55
## Chance a spawn comes in at a gate rather than out of a house door.
const GATE_CHANCE := 0.5
const FORCE_EXTERMINATOR_AFTER := 3.0

signal exterminator_arrived(exterminator: Node3D)

const Vfx := preload("res://scripts/vfx/vfx.gd")

## Set by the District before add_child.
var district: Node3D
var person_scene: PackedScene
var container: Node3D
## Counts of everything spawned this Round, by type id ("plain" without data).
var counts := {}
var spawned := 0
## The Exterminator once it has arrived (stays set after it is beaten).
var exterminator: Node3D

var _next_hunt := 0.0
var _minute_defs: Array[Resource] = []
var _force_exterminator := -1.0  # s left with --force-exterminator, else < 0
var _arrived_at := 0.0           # _elapsed when the Exterminator arrived

var _cat_scene: PackedScene
var _gates: Array[Vector3] = []
var _left := 0.0
var _elapsed := 0.0
var _rng := RandomNumberGenerator.new()
var _seed_next := 5000
var _director: Node
var _lead: Node3D
var _cats: Array[Node3D] = []
var _ladder: PressureLadder
var townsfolk_set := "town"


@onready var _run: RunState = get_node("/root/Run")


func _ready() -> void:
	_rng.seed = SEED_BASE + _run.round_seed()
	_next_hunt = _run.config.exterminator_period
	for id in _run.config.minute_types:
		_minute_defs.append(load("res://data/townsfolk/%s.tres" % id))
	if ResourceLoader.exists(LADDER_PATH):
		_ladder = load(LADDER_PATH) as PressureLadder
	if ResourceLoader.exists(CAT_SCENE):
		_cat_scene = load(CAT_SCENE) as PackedScene
	_left = interval()
	if OS.get_cmdline_user_args().has("--force-exterminator"):
		_force_exterminator = FORCE_EXTERMINATOR_AFTER


## Switches resident/spawner types and hostile ladder to an Area's townsfolk set.
## Leaving it uncalled (or passing "town") keeps the town's tables bit-for-bit.
func configure_area(folk_set: String) -> void:
	if folk_set == "" or folk_set == "town" or folk_set == townsfolk_set:
		return
	if folk_set == "abbey":
		# No houses, gate arrivals or hunts. AbbeyFolk stocks the side rooms.
		townsfolk_set = folk_set
		_minute_defs.clear()
		_next_hunt = INF
		set_physics_process(false)
		return
	if folk_set == "harbour":
		townsfolk_set = "harbour"
		_minute_defs.clear()
		for id: String in HARBOUR_MINUTE_TYPES:
			_minute_defs.append(load("res://data/townsfolk/%s.tres" % id))
		if ResourceLoader.exists(HARBOUR_LADDER_PATH):
			_ladder = load(HARBOUR_LADDER_PATH) as PressureLadder
	elif folk_set == "pits":
		townsfolk_set = "pits"
		_minute_defs.clear()
		for id: String in PITS_MINUTE_TYPES:
			_minute_defs.append(load("res://data/townsfolk/%s.tres" % id))
		if ResourceLoader.exists(PITS_LADDER_PATH):
			_ladder = load(PITS_LADDER_PATH) as PressureLadder
	elif folk_set == "countryside":
		townsfolk_set = "countryside"
		_minute_defs.clear()
		for id: String in COUNTRYSIDE_MINUTE_TYPES:
			_minute_defs.append(load("res://data/townsfolk/%s.tres" % id))
		if ResourceLoader.exists(COUNTRYSIDE_LADDER_PATH):
			_ladder = load(COUNTRYSIDE_LADDER_PATH) as PressureLadder


## Positions of the Marker3D children (gates placed in the scene).
func marker_gates() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for c: Node in get_children():
		if c is Marker3D:
			out.append((c as Marker3D).global_position)
	return out


## Sets the gates; only spots the town says are free are kept.
func set_gates(points: Array[Vector3]) -> void:
	_gates.clear()
	for p in points:
		if district == null or district.call("is_free", p, 0.5):
			_gates.append(p)


func gates() -> Array[Vector3]:
	return _gates


func _physics_process(delta: float) -> void:
	_elapsed += delta
	_check_exterminator(delta)
	_left -= delta
	if _left > 0.0:
		return
	_left = interval()
	spawn_one()


## Current Vigilance by whole steps: the RoundDirector's, else one step per
## minute this spawner has been running.
func vigilance() -> float:
	if _director == null or not is_instance_valid(_director):
		_director = get_tree().get_first_node_in_group("round_director")
	if _director:
		var v: Variant = _director.get("vigilance")
		if v is float:
			return floorf(v)
	return floorf(_elapsed / 60.0)


## Seconds until the next spawn at the current Vigilance.
func interval() -> float:
	var curve := _run.config.minute_intervals
	if curve.is_empty():
		return 5.2
	return curve[mini(int(_elapsed / 60.0), curve.size() - 1)]


func _town_minutes() -> float:
	if _director == null or not is_instance_valid(_director):
		_director = get_tree().get_first_node_in_group("round_director")
	if _director and _director.has_method("town_minutes"):
		return float(_director.call("town_minutes"))
	return _elapsed / 60.0


## A type picked from those the street has by now (one more each minute, with
## hostile types rotated by PressureLadder): weight base_weight * (1 + v * tier).
## `no_cats` leaves out the cat type. Null when there is no data (plain).
func pick_def(v: float, no_cats := false) -> Resource:
	if _minute_defs.is_empty():
		return null
	var minute_cap := int(_elapsed / 60.0)
	var town_min := _town_minutes()
	var total := 0.0
	var weights: Array[float] = []
	var last_valid: Resource = null
	for i in _minute_defs.size():
		var t: Resource = _minute_defs[i]
		var w := 0.0
		if t and not (no_cats and _is_cat(t)):
			var factor := _ladder.spawner_factor(str(t.get("id")), town_min) if _ladder != null else -1.0
			if factor < 0.0:
				if i <= minute_cap:
					w = maxf(0.0, float(t.get("base_weight")) * (1.0 + v * float(t.get("tier"))))
			elif factor > 0.0:
				w = maxf(0.0, float(t.get("base_weight")) * (1.0 + v * float(t.get("tier"))) * factor)
		weights.append(w)
		total += w
		if w > 0.0:
			last_valid = t
	if total <= 0.0:
		return null
	var roll := _rng.randf() * total
	for i in _minute_defs.size():
		roll -= weights[i]
		if roll <= 0.0 and weights[i] > 0.0:
			return _minute_defs[i]
	return last_valid


## For residents: a type (never a cat) for RESIDENT_TYPE_CHANCE of them,
## else null (the person keeps its plain look; in the Harbour, a Docker).
func resident_def(rng: RandomNumberGenerator) -> Resource:
	if rng.randf() >= RESIDENT_TYPE_CHANCE:
		if (townsfolk_set == "harbour" or townsfolk_set == "pits" or townsfolk_set == "countryside") and not _minute_defs.is_empty():
			return _minute_defs[0]
		return null
	return pick_def(vigilance(), true)


## Calls person.setup(def) when both the method and the type exist.
func apply_def(person: Node, def: Resource) -> void:
	if def and person.has_method("setup"):
		person.call("setup", def)


# ---------------------------------------------------------------------- exterminator
## The town's Infection from the RoundDirector (0 without one).
func district_infection() -> float:
	vigilance()  # finds the director
	if _director and _director.has_method("district_infection"):
		return float(_director.call("district_infection"))
	return 0.0


func _check_exterminator(delta: float) -> void:
	var forced := _force_exterminator >= 0.0
	if forced:
		_force_exterminator = maxf(0.0, _force_exterminator - delta)
		if _force_exterminator > 0.0:
			return
	elif _elapsed < _next_hunt:
		return
	var arrivals: RefCounted = district.get("arrivals") if district else null
	if arrivals and not arrivals.ready("hunt"):
		return
	if not spawn_exterminator():
		return
	if arrivals:
		arrivals.arrived("hunt")
	if forced:
		_force_exterminator = -1.0
	else:
		_next_hunt += _run.config.exterminator_period


## Brings in the town's next Exterminator at a Square or a street end out of
## the picture. Returns it, or null with two about already or no scene.
func spawn_exterminator() -> Node3D:
	if townsfolk_set == "abbey":
		return null
	# A lesser one (an Endless Journeyman) gives way to the real one.
	if get_tree().get_node_count_in_group("exterminator") >= 2 and district and district.has_method("make_room_for_exterminator"):
		district.call("make_room_for_exterminator")
	if get_tree().get_node_count_in_group("exterminator") >= 2:
		return null
	var def: DistrictDef = district.get("district_def") as DistrictDef if district else null
	var scene := def.exterminator_packed() if def else null
	if scene == null:
		if district != null and district.has_method("allows_exterminators") and not bool(district.call("allows_exterminators")):
			return null
		push_warning("Spawner: no Exterminator scene")
		return null
	var gate: Vector3 = district.squares.take(district) if district and "squares" in district else farthest_gate()
	var ext := scene.instantiate() as Node3D
	ext.add_to_group("exterminator")
	ext.position = gate
	if district != null and district.get("bounds") is Rect2:
		ext.set("wander_bounds", district.get("bounds"))
	# Face into the town.
	var c: Vector2 = (district.get("bounds") as Rect2).get_center() if district else Vector2.ZERO
	ext.rotation.y = atan2(c.x - gate.x, c.y - gate.z)
	var parent: Node = container if container else (district if district else get_parent())
	parent.add_child(ext)
	exterminator = ext
	_arrived_at = _elapsed
	# A dust burst at the gate (it also scares the crows: Vfx.disturbance).
	Vfx.play(get_tree(), &"ext_arrive", gate)
	print("spawner: exterminator %s arrived at (%.1f, %.1f) after %.1f s, district_infection=%.2f" % [
		ext.name, gate.x, gate.z, _elapsed, district_infection()])
	if ext.has_signal("beaten"):
		ext.connect("beaten", _on_exterminator_beaten)
		ext.connect("beaten", _retire_exterminator.bind(ext), CONNECT_ONE_SHOT)
	exterminator_arrived.emit(ext)
	return ext


func _retire_exterminator(ext: Node3D) -> void:
	var timer := get_tree().create_timer(1.0, false)
	timer.timeout.connect(ext.queue_free)


func _on_exterminator_beaten() -> void:
	var colony := get_tree().get_first_node_in_group("colony")
	print("spawner: exterminator beaten %.1f s after it arrived; colony adults=%s pups=%s (rats out %d)" % [
		_elapsed - _arrived_at, colony.get("adult_count") if colony else "?", colony.get("pup_count") if colony else "?",
		get_tree().get_nodes_in_group("rats").size()])


## The gate farthest from the Lead Rat (the first gate without a Lead Rat).
func farthest_gate() -> Vector3:
	if _lead == null or not is_instance_valid(_lead):
		_lead = get_tree().get_first_node_in_group("lead_rat") as Node3D
	if _gates.is_empty():
		return Vector3.ZERO
	if _lead == null:
		return _gates[0]
	var best := _gates[0]
	var best_d := -1.0
	if district != null and district.has_method("view_rect"):
		# A town without an edge: the nearest street end out of the picture.
		var shown: Rect2 = district.call("view_rect", 5.0)
		best_d = INF
		for g in _gates:
			var off := _flat_dist(g, _lead.global_position)
			if not shown.has_point(Vector2(g.x, g.z)) and off < best_d and off < 60.0:
				best_d = off
				best = g
		if best_d < INF:
			return best
		best_d = -1.0
	for g in _gates:
		var d := _flat_dist(g, _lead.global_position)
		if d > best_d:
			best_d = d
			best = g
	return best


# ---------------------------------------------------------------------- spawning
## Spawns one person (or cat) now if the cap allows. Returns it, or null.
func spawn_one() -> Node3D:
	if townsfolk_set == "abbey":
		return null
	var def := pick_def(vigilance())
	if def and _is_cat(def):
		_cats.assign(_cats.filter(func(c: Variant) -> bool: return is_instance_valid(c)))
		if _cat_scene == null or _cats.size() >= MAX_CATS:
			def = pick_def(vigilance(), true)
		else:
			return _spawn_cat(def)
	if person_scene == null or container == null or alive_outdoors() >= CAP:
		return null
	var spot := _pick_spot()
	if spot.is_empty():
		return null
	var p: Vector3 = spot["pos"]
	var house: House = spot["house"]
	var person := person_scene.instantiate() as Node3D
	var half: float = float(district.get("wander_size")) * 0.5 if district else 7.0
	var b: Rect2 = district.get("bounds") if district else Rect2(-22, -22, 44, 44)
	person.set("wander_bounds", Rect2(p.x - half, p.z - half, half * 2.0, half * 2.0).intersection(b.grow(-1.0)))
	person.set("rng_seed", _seed_next)
	_seed_next += 1
	person.position = p
	var home: House = house if house else (district.call("nearest_house", p) as House if district else null)
	person.set("home", home)
	apply_def(person, def)
	var holder := container
	if district and district.has_method("chunk_at"):
		holder = district.call("chunk_at", home.door_position if home else p)
	holder.add_child(person)
	if home and not home.is_dead_house():
		home.add_resident(person)
	if house:
		var n := house.door_normal
		person.rotation.y = atan2(n.x, n.z)
	_count(def)
	return person


func _spawn_cat(def: Resource) -> Node3D:
	var spot := _pick_spot()
	if spot.is_empty() or container == null:
		return null
	var cat := _cat_scene.instantiate() as Node3D
	cat.position = spot["pos"]
	apply_def(cat, def)
	var holder := container
	if district and district.has_method("chunk_at"):
		holder = district.call("chunk_at", cat.position)
	holder.add_child(cat)
	_cats.append(cat)
	_count(def)
	return cat


func _count(def: Resource) -> void:
	var id := str(def.get("id")) if def else "plain"
	counts[id] = int(counts.get(id, 0)) + 1
	spawned += 1


static func _is_cat(def: Resource) -> bool:
	return str(def.get("look")) == "cat"


## Outdoor townsfolk still alive (group "townsfolk" holds only the outdoor
## ones), the Exterminator and its terrier ("exterminator_pets") left out.
func alive_outdoors() -> int:
	var n := 0
	for t: Node in get_tree().get_nodes_in_group("townsfolk"):
		if t.is_in_group("exterminator") or t.is_in_group("exterminator_pets") or t.is_in_group("terrier"):
			continue
		if not (t.has_method("is_dead") and t.call("is_dead")):
			n += 1
	return n


## {"pos": Vector3, "house": House or null}: a gate or a living house's door
## step, at least LEAD_CLEARANCE from the Lead Rat; {} if there is none.
func _pick_spot() -> Dictionary:
	if _lead == null or not is_instance_valid(_lead):
		_lead = get_tree().get_first_node_in_group("lead_rat") as Node3D
	var lead_p := _lead.global_position if _lead else Vector3(INF, 0, INF)
	var gate_ok: Array[Vector3] = []
	# Nobody appears in the picture. A door does it on stage: they step out of it.
	var watched := district != null and district.has_method("view_rect")
	var shown: Rect2 = district.call("view_rect", 2.0) if watched else Rect2()
	for g in _gates:
		if _flat_dist(g, lead_p) >= LEAD_CLEARANCE and not (watched and shown.has_point(Vector2(g.x, g.z))):
			gate_ok.append(g)
	var doors: Array[House] = []
	for n: Node in get_tree().get_nodes_in_group("houses"):
		var h := n as House
		if h == null or h.is_dead_house():
			continue
		if _flat_dist(h.door_position + h.door_normal * 0.8, lead_p) >= LEAD_CLEARANCE:
			doors.append(h)
	var use_gate := not gate_ok.is_empty() and (doors.is_empty() or _rng.randf() < GATE_CHANCE)
	if use_gate:
		var g := gate_ok[_rng.randi() % gate_ok.size()]
		var side := Vector3(_rng.randf_range(-0.6, 0.6), 0.0, _rng.randf_range(-0.6, 0.6))
		var p := g + side
		if district and not district.call("is_free", p, 0.5):
			p = g
		return {"pos": p, "house": null}
	if doors.is_empty():
		return {}
	var h := doors[_rng.randi() % doors.size()]
	return {"pos": h.door_position + h.door_normal * 0.8, "house": h}


static func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## "plain=12 broom=4 ..." for debug output.
func counts_text() -> String:
	var parts: Array[String] = []
	var keys := counts.keys()
	keys.sort()
	for k: Variant in keys:
		parts.append("%s=%d" % [k, counts[k]])
	return "spawner: vigilance=%.2f interval=%.2fs gates=%d spawned=%d alive_outdoors=%d [%s]%s" % [
		vigilance(), interval(), _gates.size(), spawned, alive_outdoors(), " ".join(parts),
		exterminator_text()]


## " exterminator=<Infection>% lead_dist=<u> rats_in_reach=<n>" while one is
## in the District, else "" (debug output, boss tuning).
func exterminator_text() -> String:
	if exterminator == null or not is_instance_valid(exterminator):
		return ""
	var inf := exterminator.get_node_or_null("Infection") as InfectionComponent
	var p := exterminator.global_position
	var col := get_tree().get_first_node_in_group("colony") as Colony
	var near := 0
	var total := 0
	if col != null and col.has_method("query_crowd"):
		var q: Dictionary = col.query_crowd(p, 1.8)
		near = int(q["count"])
		total = col.adult_count + col.pup_count
	else:
		for r: Node in get_tree().get_nodes_in_group("rats"):
			if r is Node3D and _flat_dist((r as Node3D).global_position, p) <= 1.6:
				near += 1
		total = get_tree().get_nodes_in_group("rats").size()
	var lead_d := _flat_dist(_lead.global_position, p) if _lead and is_instance_valid(_lead) else -1.0
	return " exterminator=%.0f%%%s lead_dist=%.1f rats_in_reach=%d/%d" % [
		inf.value if inf else -1.0, " (dead)" if inf and inf.is_dead() else "", lead_d, near, total]
