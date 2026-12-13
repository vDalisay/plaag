extends Resource
## Hostile baseline turnover ladder over an Endless Area (data/endless/pressure_ladder.tres).
## Each rung arrives with a Hue and Cry, at its Area minute.
## Once the clock passes `max_active` rungs, the weakest fades over `retire_seconds`
## and stops being chosen for both Crowd Bands and Spawner single townsfolk.
## Passive Bands (market, pilgrims, flagellants), Prey, Elites and bosses never count here.

@export var area_minutes := 15.0
@export var max_active := 3
@export var retire_seconds := 60.0
@export var hue_base_seconds := 90.0
@export var hue_min_seconds := 48.0
@export var cordon_base_seconds := 180.0
@export var cordon_min_seconds := 110.0
const Clock := preload("res://scripts/modes/endless/area_clock.gd")
const cordon_from_seconds := Clock.WATCH
## Blows a second against ten followers, starting at Tier 1. The Abbey has its own.
@export var blow_rates := [0.4, 0.6, 1.0, 2.0, 2.0, 3.0]
@export var rungs: Array = []:
	set(value):
		rungs = value
		for rung: Dictionary in rungs:
			rung.arrive = Clock.BANDS[rung.id] / 60.0


func rung_count() -> int:
	return rungs.size()


func rung_index(kind: String) -> int:
	for i in rungs.size():
		if str(rungs[i].get("id", "")) == kind:
			return i
	return -1


func has_rung(kind: String) -> bool:
	return rung_index(kind) >= 0


func rung_of(kind: String) -> Dictionary:
	var idx := rung_index(kind)
	return rungs[idx] if idx >= 0 else {}


## 0.0 before arrival or once retired, (0..1) while fading out over `retire_seconds`
## (or ramping in just after arrival), 1.0 while steadily active.
func weight_factor(index: int, town_min: float) -> float:
	if index < 0 or index >= rungs.size():
		return 0.0
	var arrive: float = rungs[index].arrive
	if town_min < arrive:
		return 0.0
	var fade_min := maxf(0.05, retire_seconds / 60.0)
	var out_idx := index + max_active
	if out_idx < rungs.size():
		var retire_at := float(rungs[out_idx].get("arrive", area_minutes))
		if town_min >= retire_at + fade_min:
			return 0.0
		if town_min >= retire_at:
			return clampf(1.0 - (town_min - retire_at) / fade_min, 0.0, 1.0)
	var ramp := clampf((town_min - arrive) / (fade_min * 0.5), 0.0, 1.0)
	return lerpf(0.45, 1.0, ramp)


func kind_factor(kind: String, town_min: float) -> float:
	return weight_factor(rung_index(kind), town_min)


func is_retired(kind: String, town_min: float) -> bool:
	var idx := rung_index(kind)
	if idx < 0:
		return false
	var out_idx := idx + max_active
	if out_idx >= rungs.size():
		return false
	var retire_at := float(rungs[out_idx].get("arrive", area_minutes))
	return town_min >= retire_at + maxf(0.05, retire_seconds / 60.0)


## Hostile baseline kinds currently eligible to be chosen at `town_min`.
func active_kinds(town_min: float) -> Array[String]:
	var out: Array[String] = []
	for i in rungs.size():
		if weight_factor(i, town_min) > 0.0:
			out.append(str(rungs[i].get("id", "")))
	return out


## Newest arrived rung id at `town_min`, or "" before the first rung.
func newest_arrived(town_min: float) -> String:
	var best := ""
	for i in rungs.size():
		if town_min >= float(rungs[i].get("arrive", 0.0)):
			best = str(rungs[i].get("id", ""))
	return best


## Spawner weight multiplier for a TownsfolkDef id. Returns -1.0 for types not
## governed by the hostile ladder (passive villagers, cats), else 0..1.
func spawner_factor(def_id: String, town_min: float) -> float:
	var governed := false
	var best := 0.0
	for i in rungs.size():
		if str(rungs[i].get("spawner_type", "")) == def_id:
			governed = true
			best = maxf(best, weight_factor(i, town_min))
	return best if governed else -1.0


func head_cost(kind: String, fallback := 1.0) -> float:
	var idx := rung_index(kind)
	if idx < 0:
		return fallback
	return float(rungs[idx].get("head_cost", fallback))


## Seconds between timed Hue and Cries, tightening with the minute.
func hue_interval(vigilance: float) -> float:
	return clampf(hue_base_seconds / (1.0 + 0.06 * maxf(0.0, vigilance)), hue_min_seconds, hue_base_seconds)


## Seconds between Cordons, tightening with the minute.
func cordon_interval(vigilance: float) -> float:
	return clampf(cordon_base_seconds / (1.0 + 0.05 * maxf(0.0, vigilance)), cordon_min_seconds, cordon_base_seconds)
