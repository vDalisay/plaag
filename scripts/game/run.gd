## The Run (autoload `Run`): everything that lasts between Endless runs. Holds
## the wallet (Pestilence, Bones), the Nest's ranks and the Church's tally
## (mode_progress), the Results' personal bests (bests, record_bests()) and how
## many runs were played; gives the Colony's base stats
## (stat()) and saves to a ConfigFile after every change.
## Command-line user args (after `--`): --fresh wipes the save on boot, --dev
## turns on developer shortcuts (dev_mode: the HUD's R restart; Hide, Raid,
## Fleas, Contagion, Feeding on touch, Colony Feeding and Miasma unlocked).
## start_round(), open_nest(), open_shire() and go() change the scene behind the
## Transition autoload's swarm of rats when it exists.
##
## The Shire (docs/adr/0011, scenes/modes/endless/shire.tscn) is the land between
## runs. What it keeps: the Areas whose black page has been cut away
## (shire_revealed, [run] shire_revealed), the Areas whose ruin it has shown
## (shire_ravaged, [run] shire_ravaged; see is_ravaged()), the threshold the last run left from
## (shire_at, [run] shire_at) and a best time for each Area (area_bests, [run]
## area_bests: the most seconds survived in a run started in it or passed through
## it). start_in() starts a fresh run in any Area reached; started_in says where
## the run under way began (in memory only).
##
## Plaag is one game (docs/adr/0007). Saves of the removed Candle and Prospect
## games (user://plaag_run.cfg, user://plaag_prospect.cfg) are never read, and
## what an older Endless save holds for them (the Year, the District, Upgrade
## Tree levels, best Rounds) is ignored and dropped at the next save.
extends Node

const ModeConfig := preload("res://scripts/data/mode_config.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")
const SAVE_PATH := "user://plaag_endless.cfg"
const LOADING_SCENE := "res://scenes/ui/loading.tscn"
## Bumped when the save layout changes; a save without this version is wiped
## on load. It stays 2 so the Nest's ranks in saves from before the one game
## carry over.
const SAVE_VERSION := 2
## The Colony's base stats. Endless sets most of them again from its Perks and
## the Nest; the rest are the plain numbers a run starts from.
const BASE_STATS := {
	"rat_speed": 6.0, "bite_range": 1.6, "bite_cooldown": 1.2, "bite_chunk": 15.0,
	"bite_rate_bonus": 0.5, "start_adults": 3.0, "feed_time": 1.5, "pup_maturity": 15.0,
	"extra_pups_per_feed": 0.0, "death_pups": 0.0,
	"plague_burst_radius": 0.0, "lead_cleave": 1.0,
	"unlock_hide": 0.0, "unlock_raid": 0.0, "unlock_fleas": 0.0, "unlock_contagion": 0.0,
	"unlock_feed_touch": 0.0, "unlock_colony_feed": 0.0, "unlock_miasma": 0.0,
	"rat_health": 3.0,         # an Adult's health pool (hits of 1 damage)
	"pup_health": 1.0,         # a Pup's smaller pool
	"lead_health": 6.0,        # the Lead Rat's pool
	"miasma_radius": 3.0,      # u the Lead Rat's Miasma ring reaches
	"miasma_strength": 12.0,   # Infection per person per pulse
	"miasma_interval": 2.0,    # s between pulses
	"scrap_radius": 1.6,       # u: Scraps drift to the Lead Rat from this far
	"surge_radius": 6.0,       # u: Surging rats take prey this close to the Lead Rat
	"plague_burst_amount": 12.0, # Infection a Bubo Rupture gives each person in reach
	"bites_per_spawn": 0.0,    # every n Colony Bites spawns an Adult (0 = off)
	"swarm_bite_scale": 0.0,   # Bites grow by this share per rat in the Colony
	"frenzy_duration": 0.0,    # s of faster Bites after a corpse is eaten (0 = off)
	"frenzy_mult": 1.4,        # Bite speed during a Frenzy
	"cleanse_pressure_mult": 1.0, # Bites push Exterminators' Infection rate this much harder
	"hide_duration": 6.0,      # s the Colony stays hidden in a house (half if nobody is inside)
	"hide_cooldown": 3.0,      # s after leaving before Hide works again
	"raid_size": 3.0,          # follower Adults sent on a Raid
	"raid_duration": 4.0,      # s the raiders Bite inside
	"raid_cooldown": 10.0,     # s between Raids
	"flea_radius": 2.0,        # u: Fleas reach townsfolk this close to an Adult
	"flea_chance": 0.15,       # per Adult, per townsperson in reach, per roll
	"flea_interval": 1.0,      # s between Flea rolls
	"contagion_radius": 1.8,   # u: an infected townsperson spreads it this far
	"contagion_chance": 0.10,  # per infected, per healthy neighbour, per roll
	"contagion_interval": 1.5, # s between Contagion rolls
	"pup_shelter": 0.0,        # 1 = Pups travel inside the Follow, not at its tail
}
const DEV_UNLOCKS := ["unlock_hide", "unlock_raid", "unlock_fleas", "unlock_contagion",
	"unlock_feed_touch", "unlock_colony_feed", "unlock_miasma"]

## Lasting progress between runs: the Nest's ranks by upgrade id, and the
## Church's tally (archangels_beaten, last_won_run, last_won_area). Saved as [mode] progress.
var mode_progress := {}
## The Results' bests, across runs: time (whole seconds survived), toll (the Death
## Toll), colony (the most the Colony held) and bones (banked). A key
## not yet set has no best. Saved as [run] bests, apart from mode_progress, whose
## keys the Nest reads as its ranks.
var bests := {}
const BEST_KEYS := ["time", "toll", "colony", "bones"]
## Furthest Area reached along the road (areas.gd), saved under [run] furthest_area.
var furthest_area := ""
## Transient in-memory state carried across LoadingScreen on Walk on (never saved).
var carry: Dictionary = {}
const SHIRE_SCENE := "res://scenes/modes/endless/shire.tscn"
## The Areas the Shire has shown cut free of the black page, in road order.
var shire_revealed: Array[String] = []
## The Areas the Shire has shown laid waste (is_ravaged()), in the order it burnt them.
var shire_ravaged: Array[String] = []
## The threshold the last run left from (an Area's id, "nest" or "starstone"):
## after a run the Lead Rat lands in front of it.
var shire_at := ""
## The best time (whole seconds) survived in a run started in or passed through each
## Area, by its id: the threshold's plate shows it.
var area_bests := {}
## Where the run under way began (round.gd sets it on a fresh start).
var started_in := ""
var retry_area := "" # only while visiting the Nest from a death
## The Telling's earned beats (story.gd), each met once in some run and kept: the
## stone set in the crown (a Death Toll of TOLL_CROWN in one run), the kings kneeling
## (an Exterminator beaten), the daughter who would not (a Church foe beaten), the
## rope (a Death Toll of TOLL_ROPE in one run) and the crows (the Archangel beaten).
## Saved as [run] telling; marked quietly, with no word in the run.
const TELLING_BEATS := ["crown", "kneel", "daughter", "rope", "crows"]
const TOLL_CROWN := 100
const TOLL_ROPE := 1000
var telling := []
var config: ModeConfig = preload("res://data/endless/config.tres")
## The First Night (docs/adr/0013; scripts/modes/endless/first_night/): finished or
## skipped once. Saved as [run] first_night_done.
var first_night_done := false
## The lessons whose Bones the wallet has had, so a lesson pays once ([run] night_paid).
var night_paid: Array[int] = []
## The Nest's own lesson has been shown ([run] nest_taught).
var nest_taught := false
## Where a Lead Rat that died in the First Night comes back after the Nest:
## {"lesson": int, "snapshot": Dictionary}; empty when there is nowhere. Not saved:
## quitting from the Nest leaves the night.
var night_return := {}

var pestilence := 0             # wallet
var bones := 0                  # wallet: the Nest spends it
var rounds_played := 0
## Where the Run is saved; probes and checks point this somewhere else.
var save_path := SAVE_PATH
## True with --dev (developer shortcuts such as R to restart a run).
var dev_mode := false
## True under --endless-check: the run keeps to its seed and to the frames' own
## time, never to the wall clock or to how fast the machine is, so one seed plays
## out the same way every time (docs/work/tests/STEADY.md).
var pinned := false
var _frames_s := 0.0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	dev_mode = args.has("--dev")
	pinned = args.has("--endless-check")
	if pinned:
		process_mode = Node.PROCESS_MODE_ALWAYS
		seed(round_seed())
	set_process(pinned)
	if args.has("--fresh"):
		reset()
	else:
		load_run()


func _process(delta: float) -> void:
	_frames_s += delta / Engine.time_scale if Engine.time_scale > 0.0 else 0.0


## Milliseconds since start, for what keeps time by the clock on the wall
## (hit flashes, rate limits, a check's patience). When `pinned` it is the
## frames' own unscaled time instead, the same on every run of a seed.
func now_ms() -> int:
	return int(_frames_s * 1000.0) if pinned else Time.get_ticks_msec()


## Whether a worker task is done, for a caller that waits on it once it is. When
## `pinned` it is done at the first asking (the caller's wait then finishes it), so
## what the worker makes arrives on the same frame whatever the machine's speed.
func task_done(task: int) -> bool:
	return pinned or WorkerThreadPool.is_task_completed(task)


## task_done() for a group task.
func group_done(task: int) -> bool:
	return pinned or WorkerThreadPool.is_group_task_completed(task)


# ---------------------------------------------------------------------- stats
## The Colony's base stat `key` (0 for an unknown key).
func stat(key: String) -> float:
	return BASE_STATS.get(key, 0.0)


## Unlock stats read as on/off; --dev unlocks them all.
func is_unlocked(key: String) -> bool:
	if dev_mode and key in DEV_UNLOCKS:
		return true
	return stat(key) >= 1.0


## Adults the Colony starts a run with (Endless sets its own from the Nest).
func start_colony_size() -> int:
	return int(floor(stat("start_adults")))


# ---------------------------------------------------------------------- runs
## result: {pestilence: int, bones: int, ...} from the RoundDirector. Adds the
## earnings, counts the run and saves.
func finish_round(result: Dictionary) -> void:
	clear_carry()
	pestilence += int(result.get("pestilence", 0))
	bones += int(result.get("bones", 0))
	rounds_played += 1
	save_run()


## The seed for what a run re-rolls. It changes every run (rounds_played);
## `--seed=<n>` (after `--`) pins it.
func round_seed() -> int:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			return int(arg.trim_prefix("--seed=")) + int(get_tree().get_meta("endless_pair_index", 0)) / 2
	return absi(hash(rounds_played)) % 1000003


## Keeps the run's numbers ({time, toll, colony, bones}) as bests where they beat
## the ones kept, saves, and returns the keys whose kept best was beaten. The first
## number kept for a key is its best quietly: nothing was beaten. A key the run
## lacks is left alone.
func record_bests(values: Dictionary) -> Array:
	var beaten := []
	var changed := false
	for key: String in BEST_KEYS:
		if not values.has(key):
			continue
		var v := int(values[key])
		if not bests.has(key):
			bests[key] = v
			changed = true
		elif v > int(bests[key]):
			bests[key] = v
			beaten.append(key)
			changed = true
	if changed:
		save_run()
	return beaten


## Keeps the furthest Area reached along the road. Returns true only when this
## run reached further than the previously saved Area (first run records quietly).
func record_area(area_id: String) -> bool:
	if not Areas.has_id(area_id):
		return false
	if furthest_area == "":
		furthest_area = area_id
		save_run()
		return false
	if Areas.index_of(area_id) > Areas.index_of(furthest_area):
		furthest_area = area_id
		save_run()
		return true
	return false


## Whether the Area `area_id` has been reached by some run: it, and every Area
## before it on the road, up to furthest_area. The Town always is.
func is_reached(area_id: String) -> bool:
	var i := Areas.index_of(area_id)
	if i < 0:
		return false
	return i == 0 or i <= Areas.index_of(furthest_area)


## The reached Areas whose black page the Shire has not yet cut away, in road
## order. The Town never waits for one.
func pending_reveals() -> Array[String]:
	var out: Array[String] = []
	for id: String in Areas.ids():
		if Areas.index_of(id) > 0 and is_reached(id) and not id in shire_revealed:
			out.append(id)
	return out


## Walking on ravages the Area left behind. The Archangel used to come
## directly after the Cherub. Keep a ruin already shown on an old scroll,
## but that victory cannot burn the Abbey the first time its gate opens.
func is_ravaged(area_id: String) -> bool:
	var i := Areas.index_of(area_id)
	if i < 0:
		return false
	if i < Areas.index_of(furthest_area):
		return true
	return is_reached(area_id) and (area_id in shire_ravaged or
			(Areas.is_last(area_id) and mode_progress.get("last_won_area", "") == area_id))


## The ravaged Areas whose ruin the Shire has not yet shown burning, in road order.
func pending_ravages() -> Array[String]:
	var out: Array[String] = []
	for id: String in Areas.ids():
		if is_ravaged(id) and not id in shire_ravaged:
			out.append(id)
	return out


## The Shire has burnt `area_id` down before the player: its ruin is shown from now on.
func mark_ravaged(area_id: String) -> void:
	if Areas.has_id(area_id) and not area_id in shire_ravaged:
		shire_ravaged.append(area_id)
		save_run()


## The Shire has cut the black page away from `area_id`: it is never cut again.
func mark_revealed(area_id: String) -> void:
	if Areas.has_id(area_id) and not area_id in shire_revealed:
		shire_revealed.append(area_id)
		save_run()


## Keeps `seconds` as the best time for every Area a run started in `from` and
## reached `to` passed through. Returns the ids whose best it beat.
func record_area_bests(from: String, to: String, seconds: int) -> Array:
	var a := Areas.index_of(from)
	var b := Areas.index_of(to)
	if a < 0:
		a = 0
	if b < a:
		b = a
	var beaten := []
	for i in range(a, b + 1):
		var id := str(Areas.ROAD[i]["id"])
		if seconds > int(area_bests.get(id, -1)):
			area_bests[id] = seconds
			beaten.append(id)
	if not beaten.is_empty():
		save_run()
	return beaten


## A fresh run in the reached Area `area_id` (the Shire's threshold bitten through):
## a new Colony with only the Nest's boosts, at that Area's step. The Shire keeps
## the threshold to land in front of after the run.
func start_in(area_id: String) -> void:
	if not is_reached(area_id):
		return
	retry_area = ""
	shire_at = area_id
	save_run()
	carry = {"area_id": area_id, "fresh": true}
	go(config.round_scene, true)


## The Shire, between runs (`forward`: the swarm runs left to right).
func open_shire(forward := true) -> void:
	retry_area = ""
	clear_carry()
	go(SHIRE_SCENE, forward)


## Stages carried run state and opens the next Area through the loading screen.
func walk_on_to(area_id: String, snapshot: Dictionary) -> void:
	if not Areas.has_id(area_id):
		return
	carry = snapshot.duplicate(true)
	carry["area_id"] = area_id
	go(config.round_scene, true)


## Consumes and returns the carried Walk-on state (empty for a fresh run).
func take_carry() -> Dictionary:
	var out: Dictionary = carry
	carry = {}
	return out


func clear_carry() -> void:
	carry = {}


## Marks the Telling's beat `beat` as met and saves; true when it is new. Quiet: the
## Telling shows it the next time it is told.
func earn(beat: String) -> bool:
	if not beat in TELLING_BEATS or beat in telling:
		return false
	telling.append(beat)
	save_run()
	return true


## The earned beats a save from before the Telling kept can still show: the tolls
## from the bests, the crows from the Church's tally.
func _derive_telling() -> void:
	var toll := int(bests.get("toll", 0))
	if toll >= TOLL_CROWN and not "crown" in telling:
		telling.append("crown")
	if toll >= TOLL_ROPE and not "rope" in telling:
		telling.append("rope")
	if int(mode_progress.get("archangels_beaten", 0)) > 0 and not "crows" in telling:
		telling.append("crows")


func start_round() -> void:
	clear_carry()
	go(config.round_scene)


## The First Night (docs/adr/0013) from lesson `lesson`, with the Lead Rat, Colony and
## Perks of `snapshot` (Round.snapshot_run(); empty: as the night begins).
func start_first_night(lesson := 0, snapshot := {}) -> void:
	night_return = {}
	carry = {"first_night": {"lesson": lesson, "snapshot": snapshot.duplicate(true)}}
	go(config.round_scene, true)


## The night is over, by the gate or skipped: it is marked done and the Nest's lesson
## (when it has not been shown) comes before the Shire.
func end_first_night() -> void:
	first_night_done = true
	night_return = {}
	shire_at = "night"
	save_run()
	if not nest_taught:
		open_nest()
	else:
		open_shire(true)


## "Skip the night" (the pause menu in the First Night): marked done, to the Shire.
func skip_first_night() -> void:
	first_night_done = true
	night_return = {}
	shire_at = "night"
	save_run()
	open_shire(true)


## The Nest, between runs.
func open_nest(after_death := "") -> void:
	retry_area = after_death
	clear_carry()
	go(config.nest_scene)


## Changes scene behind the Transition autoload's swarm when it exists (forward:
## it runs left to right, else right to left), else straight away. Unpauses the
## tree either way. The street (config.round_scene) is reached through the loading
## screen (scenes/ui/loading.tscn): the swarm covers and its black stays, the ring
## runs while the street loads, the swarm runs off the street.
func go(path: String, forward := true, load_first := false) -> void:
	if path != config.round_scene:
		clear_carry()
	var t := get_node_or_null("/root/Transition")
	if (path == config.round_scene or load_first) and ResourceLoader.exists(LOADING_SCENE):
		get_tree().root.set_meta(&"loading_to", path)
		get_tree().root.set_meta(&"loading_forward", forward)
		get_tree().root.set_meta(&"loading_menu", load_first)
		if t != null and t.has_method("go"):
			t.call("go", LOADING_SCENE, forward, true)
		else:
			get_tree().paused = false
			get_tree().change_scene_to_file(LOADING_SCENE)
		return
	if t != null and t.has_method("go"):
		t.call("go", path, forward)   # unpauses when the scene changes, under the black
	else:
		get_tree().paused = false
		get_tree().change_scene_to_file(path)


# ---------------------------------------------------------------------- save
func save_run() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("run", "version", SAVE_VERSION)
	cfg.set_value("run", "pestilence", pestilence)
	cfg.set_value("run", "bones", bones)
	cfg.set_value("run", "rounds_played", rounds_played)
	cfg.set_value("run", "bests", bests)
	cfg.set_value("run", "furthest_area", furthest_area)
	cfg.set_value("run", "telling", telling)
	cfg.set_value("run", "shire_revealed", shire_revealed)
	cfg.set_value("run", "shire_ravaged", shire_ravaged)
	cfg.set_value("run", "shire_at", shire_at)
	cfg.set_value("run", "area_bests", area_bests)
	cfg.set_value("run", "first_night_done", first_night_done)
	cfg.set_value("run", "night_paid", night_paid)
	cfg.set_value("run", "nest_taught", nest_taught)
	cfg.set_value("mode", "progress", mode_progress)
	var err := cfg.save(save_path)
	if err != OK:
		push_warning("Run: could not save %s (error %d)" % [save_path, err])


## Loads the save; missing keys (or no save at all) keep their defaults, and
## keys of the removed games are ignored. A save from before SAVE_VERSION is
## wiped instead.
func load_run() -> void:
	_set_defaults()
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return
	if int(cfg.get_value("run", "version", 0)) != SAVE_VERSION:
		push_warning("Run: old save layout, starting a new Run")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
		return
	var progress: Variant = cfg.get_value("mode", "progress", {})
	if progress is Dictionary:
		mode_progress = progress
	pestilence = maxi(0, int(cfg.get_value("run", "pestilence", 0)))
	bones = maxi(0, int(cfg.get_value("run", "bones", 0)))
	rounds_played = maxi(0, int(cfg.get_value("run", "rounds_played", 0)))
	var kept: Variant = cfg.get_value("run", "bests", {})
	if kept is Dictionary:
		for key: String in BEST_KEYS:
			if (kept as Dictionary).has(key):
				bests[key] = maxi(0, int(kept[key]))
	var kept_area: String = str(cfg.get_value("run", "furthest_area", ""))
	if Areas.has_id(kept_area):
		furthest_area = kept_area
	var met: Variant = cfg.get_value("run", "telling", [])
	if met is Array:
		for beat: Variant in met:
			if str(beat) in TELLING_BEATS and not str(beat) in telling:
				telling.append(str(beat))
	var shown: Variant = cfg.get_value("run", "shire_revealed", [])
	if shown is Array:
		for id: Variant in shown:
			if Areas.has_id(str(id)) and not str(id) in shire_revealed:
				shire_revealed.append(str(id))
	var burnt: Variant = cfg.get_value("run", "shire_ravaged", [])
	if burnt is Array:
		for id: Variant in burnt:
			if Areas.has_id(str(id)) and not str(id) in shire_ravaged:
				shire_ravaged.append(str(id))
	shire_at = str(cfg.get_value("run", "shire_at", ""))
	var kept_bests: Variant = cfg.get_value("run", "area_bests", {})
	if kept_bests is Dictionary:
		for id: Variant in kept_bests:
			if Areas.has_id(str(id)):
				area_bests[str(id)] = maxi(0, int(kept_bests[id]))
	first_night_done = bool(cfg.get_value("run", "first_night_done", false))
	var paid: Variant = cfg.get_value("run", "night_paid", [])
	if paid is Array:
		for k: Variant in paid:
			if not int(k) in night_paid:
				night_paid.append(int(k))
	nest_taught = bool(cfg.get_value("run", "nest_taught", false))
	_derive_telling()


## Wipes the save and starts a new Run (--fresh).
func reset() -> void:
	retry_area = ""
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	_set_defaults()


func _set_defaults() -> void:
	mode_progress = {}
	pestilence = 0
	bones = 0
	rounds_played = 0
	bests = {}
	furthest_area = ""
	carry = {}
	telling = []
	shire_revealed = []
	shire_ravaged = []
	shire_at = ""
	area_bests = {}
	started_in = ""
	first_night_done = false
	night_paid = []
	nest_taught = false
	night_return = {}
