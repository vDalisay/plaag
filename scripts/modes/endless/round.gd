extends "res://scripts/town/chunk_round.gd"

signal awakened(kind: String, title: String, text: String)

const Abominations := preload("res://scripts/modes/endless/abominations.gd")
const FirstNight := preload("res://scripts/modes/endless/first_night/first_night.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")
const HarbourChunk := preload("res://scripts/town/harbour_chunk.gd")
const PitsChunk := preload("res://scripts/town/pits_chunk.gd")
const FieldChunk := preload("res://scripts/town/field_chunk.gd")
const AbbeyChunk := preload("res://scripts/town/abbey_chunk.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
## Current Area on the Road (areas.gd) and its per-Area difficulty multipliers.
var area_id := "town"
var area_def: Dictionary = {}
var area_step := 0
var area_health_mult := 1.0
var area_damage_mult := 1.0
var area_pressure_mult := 1.0
## Built of the Harbour's own streets (harbour_chunk.gd): quays, basins, moles.
var harbour := false
## What became of the Harbour's boats this Area, Vector3i(street x, street y,
## boat) -> {"stage", "char"}: a boat burnt through stays gone when its street is
## built again.
var boat_fates := {}
## Built of the Plague Pits' own streets (pits_chunk.gd): open pits, pyres, graves.
var pits_ground := false
## Built of the Countryside's own streets (field_chunk.gd): fields, hedges, the road.
var field_ground := false
var abbey_ground := false
## Exact acquisition order of Perks so Walk on replays Evolutions & Abominations cleanly.
var perk_order: Array[String] = []
var _carry: Dictionary = {}
var _restoring := false
var abomination := ""
var pursuing := ""
var evolved: Array[String] = []    # Evolutions as they awoke
var crossroads := {}
var awakened_at := -1.0
var next_feel := 0
var arrival_pending := false
var arrival_large := false
var escort_at := INF
var sending_escort := false
var profile_frames := false
var stream_us := 0
var reinforcement_us := 0
## Per-step street build timings (ms) and cache-hit flags from _ready().
var build_times := {}


static func clear_street_caches() -> void:
	clear_warm_kit()
	preload("res://scripts/modes/endless/crowd_figures.gd").clear_cache()
	preload("res://scripts/modes/endless/bodies.gd").clear_cache()
	preload("res://scripts/modes/endless/stains.gd").clear_cache()
	preload("res://scripts/modes/endless/archer_figures.gd").clear_cache()
	preload("res://scripts/modes/endless/siege_engine.gd").clear_cache()
	preload("res://scripts/modes/endless/elites/street_meshes.gd").clear_cache()
	preload("res://scripts/modes/endless/street_figures.gd").clear_cache()
	preload("res://scripts/modes/endless/rat_meshes.gd").clear_cache()
	preload("res://scripts/modes/endless/maw_meshes.gd").clear_cache()
	preload("res://scripts/modes/endless/tentacles.gd").clear_cache()
	preload("res://scripts/modes/endless/deep_figures.gd").clear_cache()
	preload("res://scripts/modes/endless/calamity_meshes.gd").clear_cache()
	preload("res://scripts/modes/endless/pox_meshes.gd").clear_cache()
	preload("res://scripts/modes/endless/lead_figure.gd").clear_cache()
	preload("res://scripts/modes/endless/prey_figures.gd").clear_cache()
const STREETS := ["alley", "market", "churchyard", "riverside", "merchant_row", "square", "well", "chapel", "granary"]
## The open yard a Landmark, an Altar or a Bonfire stands in (rites.gd).
const YARD := "rite"
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const Arsenal := preload("res://scripts/modes/endless/arsenal.gd")
const Effects := preload("res://scripts/modes/endless/effects.gd")
var effects := Effects.new()
var figure: Node3D             # the Lead Rat as drawn; none headless
var wide_street: Node
var lean := preload("res://scripts/modes/endless/lean.gd").new()
var rites := preload("res://scripts/modes/endless/rites.gd").new()
var crowd := preload("res://scripts/modes/endless/crowd.gd").new()
var prey := preload("res://scripts/modes/endless/prey.gd").new()
var motes := preload("res://scripts/modes/endless/blight_motes.gd").new()
var finds := preload("res://scripts/modes/endless/finds.gd").new()
## The King's signet (church/signet.gd): a named Elite's rare drop, carried across
## Walk on; under the Hanged King's tree it calls the Forsworn.
var signet := preload("res://scripts/modes/endless/church/signet.gd").new()
## The Hanged King's tree (church/hanged_tree.gd), in the Countryside only; its
## lea's four streets from `hanged_top` (Vector2i.MAX where there is none).
var hanged: Node3D = null
var hanged_top := Vector2i.MAX
## The First Night (docs/adr/0013): its conductor when this Round is the tutorial
## (first_night/first_night.gd), else null. The town then sends nobody of its own.
var first_night: Node = null
## What the night was started with: {"lesson", "snapshot"} (Run.start_first_night).
var _night := {}
var rat_burst := preload("res://scripts/modes/endless/rat_burst.gd").new()
var chain := preload("res://scripts/modes/endless/chain.gd").new()
var picker := preload("res://scripts/modes/endless/picker.gd").new()
var meter := preload("res://scripts/modes/endless/meter.gd").new()
## Rage (rage.gd): its meter, its key and the Adults it enrages; its mark under the
## Colony's count (rage_mark.gd).
const RageMark := preload("res://scripts/modes/endless/rage_mark.gd")
var rage := preload("res://scripts/modes/endless/rage.gd").new()
var director: RoundDirector
## The Vigilance director (vigilance_director.gd): spends what Vigilance earns.
var vigil: Node
var dice := RandomNumberGenerator.new()
var draft_dice := RandomNumberGenerator.new()
var perks := {}
var recipes := {}
var stacks := {}
var requests: Array[String] = []
## Earned Blight levels wait for the next hand. Several can be taken together.
var banked := 0
var hands := 0
const FIRST_HAND := 45.0
var next_hand := FIRST_HAND
var choice_after := 0.0
const START_HEALTH := 4.0
const START_CHUNK := 5.0
const RIPE_SECONDS := 130.0
const RIPE := 10               # Blight levels until it is fully grown
const CARDS := 5
const HAND_GAP := 36.0
const CHOICE_GAP := 20.0
var current_offer := ""
## What the hand belongs to besides its reason: a family, or a worn Perk.
var offer_about := ""
## Perks thrown into a Plague Bonfire.
var burnt := {}
var hand_picks := 1
var quiet_until := 0.0
var awakening := preload("res://scripts/modes/endless/awakening.gd").new()
var announce := preload("res://scripts/modes/endless/announce/announcer.gd").new()
## Awakenings that wait for the page.
var waking := 0
var plates := preload("res://scripts/modes/endless/plates.gd").new()
var church := preload("res://scripts/modes/endless/church/schedule.gd").new()
var level := 0
var blight := 0.0
var infections := 0
var level_times := []
var rerolls := 2
var skips := 2
## Offered Perks the player may burn for the Run (the Nest's Banish).
var banishes := 0
## Offered Perk held into the next Blight hand (the Nest's Lock).
var locked_perk := ""
var distance := 0.0
var last_position := Vector3.ZERO
var explored := {}
var reservations := {}
var unvisited := {}
var fallen := {}
var target := Vector3.INF
var squares := preload("res://scripts/modes/endless/bosses/squares.gd").new()
var hunts := 0
var beaten := 0
var reinforcement_queue: Array[Vector2i] = []
var hunters := preload("res://scripts/modes/endless/bosses/roster.gd").new()

## Endless draws the town in four inks only: black, cream, red and FOURTH_INK. The
## fourth sits exactly on the black-to-bone line, so the palette moves it as a grey.
const FOURTH_INK := Color("6b6355")
## A run starts in the town's full colour and drains to the four inks as the dead,
## people and Prey together, reach INK_DEATHS; it never comes back within the run.
## Our red, the crown and the enemy ink stay as they are throughout.
const INK_DEATHS := 50.0
## The most the drain moves in a second, so a burst of deaths still fades in.
const INK_RATE := 0.3
var ink_drain := 0.0
var _ink_page: ShaderMaterial

func _enter_tree() -> void:
	_use_four_inks()
	$Camera3D.swarm_view = true
	if "--endless-probe" in OS.get_cmdline_user_args() or "--endless-check" in OS.get_cmdline_user_args():
		var slot := "user://endless_probe_%d.cfg" % OS.get_process_id()
		if Run.save_path != slot or get_tree().has_meta("endless_pair_index"):
			Run.save_path = slot
			Run.reset()
		Nest.probe_ranks(OS.get_cmdline_user_args())
		Arsenal.probe_mode(OS.get_cmdline_user_args())
	Nest.migrate()

## A rank bought in the Nest (nest_upgrades.gd).
func rank_of(id: String) -> int:
	return Nest.rank(id)

## Banked levels buy separate, paced decisions. Grasp widens Blight hands.
func picks_per_hand() -> int:
	return 1

func configure_town() -> void:
	_carry = Run.take_carry()
	# Dev and checks: --first-night=N starts the night at lesson N (first_night.gd).
	if _carry.is_empty():
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with("--first-night="):
				_carry = {"first_night": {"lesson": int(arg.trim_prefix("--first-night=")), "snapshot": {}}}
	if _carry.has("first_night"):
		_night = _carry["first_night"]
		_carry = (_night.get("snapshot", {}) as Dictionary).duplicate(true)
		_carry["area_id"] = FirstNight.AREA
	var carried_area: String = str(_carry.get("area_id", "")) if not _carry.is_empty() else ""
	var flag_area: String = Areas.from_args(OS.get_cmdline_user_args())
	if carried_area != "" and Areas.has_id(carried_area):
		area_id = carried_area
	elif flag_area != "":
		area_id = flag_area
	else:
		area_id = Areas.first_id()
	# A threshold bitten on the Shire (Run.start_in) carries only where to start:
	# a fresh run there, with nothing of a run to restore.
	if bool(_carry.get("fresh", false)):
		_carry = {}
	if _carry.is_empty() and _night.is_empty():
		Run.started_in = area_id
	area_def = Areas.of(area_id)
	area_step = Areas.step_of(area_id)
	area_health_mult = Areas.health_mult(area_id)
	area_damage_mult = Areas.damage_mult(area_id)
	area_pressure_mult = Areas.pressure_mult(area_id)
	var folk_set: String = str(area_def.get("townsfolk", "town"))
	if folk_set != "town" and _spawner != null and _spawner.has_method("configure_area"):
		_spawner.call("configure_area", folk_set)
	harbour = Areas.ground_kit_of(area_id) == "harbour"
	pits_ground = Areas.ground_kit_of(area_id) == "pits"
	field_ground = Areas.ground_kit_of(area_id) == "fields"
	abbey_ground = Areas.ground_kit_of(area_id) == "abbey"
	round_title = str(area_def["name"])
	district_def = district_def.duplicate()
	chunk_loaded.connect(_loaded)
	var town_seed := randi()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			town_seed = int(arg.trim_prefix("--seed=")) + int(Engine.get_meta("probe_seed", 0))
		if arg.begins_with("--versus=") and DisplayServer.get_name() == "headless" and not get_tree().has_meta("endless_pair_index"):
			get_tree().set_meta("endless_pair_index", 0)
	if get_tree().has_meta("endless_pair_index"):
		town_seed += int(get_tree().get_meta("endless_pair_index")) / 2
		seed(town_seed)
	elif Run.pinned:
		seed(town_seed)   # a pinned check's every throw of the common dice follows its seed
	if area_step > 0:
		town_seed += area_step * 9973
	dice.seed = town_seed
	hunters.dice.seed = town_seed
	hunters.set_allowed(Areas.exterminators_of(area_id))
	district_def.exterminator_scene = hunters.next()
	draft_dice.seed = town_seed
	for file in ResourceLoader.list_directory("res://data/endless/perks"):
		if file.ends_with(".tres"):
			var perk = load("res://data/endless/perks/" + file)
			perks[perk.id] = perk
			if perk.partner != "":
				# Each Perk keeps every recipe it is half of, its own first (PerkDef.recipes_in).
				recipes[perk.id] = [perk] + PerkDef.recipes_in(recipes, perk.id)
				recipes[perk.partner] = PerkDef.recipes_in(recipes, perk.partner) + [perk]
	lean.roll(perks, town_seed)
	var area_streets: Array[String] = Areas.streets_of(area_id)
	if not _night.is_empty():
		first_night = FirstNight.new()
		first_night.name = "FirstNight"
		first_night.plan(self, _night)
	if field_ground and first_night == null:
		# The Hanged King's lea, every Countryside run: its four streets are its own,
		# so no rite, Square or green takes them.
		hanged_top = FieldChunk.hanged_of(town_seed)
		if hanged_top != Vector2i.MAX:
			for c: Vector2i in [hanged_top, hanged_top + Vector2i.RIGHT, hanged_top + Vector2i.DOWN, hanged_top + Vector2i.ONE]:
				reservations[c] = FieldChunk.HANGED
	streaming_build(town_seed, lean.streets(area_streets))
	if first_night != null:
		first_night.lay_bounds()


func allows_exterminators() -> bool:
	return not hunters.pool().is_empty()

func _ready() -> void:
	var t_total := Time.get_ticks_msec()
	second_stage_budget_us = 1600
	profile_frames = "--endless-probe" in OS.get_cmdline_user_args()
	super()
	LoadingScreen.pump()   # the loading screen's ring, while the run sets itself up
	if field_ground:
		_start_clear_of_hedges()
	_rat.grow(0.0)
	_tint_swarm()
	var t_furn := Time.get_ticks_msec()
	if DisplayServer.get_name() != "headless":
		_warm_furnishings()
		LoadingScreen.pump()
		squares.cover_camera(self, true)
		wide_street = preload("res://scripts/modes/endless/wide_street.gd").new()
		add_child(wide_street)
		wide_street.setup(self)
		LoadingScreen.pump()
	var furnish_ms := Time.get_ticks_msec() - t_furn
	director = $RoundDirector
	last_position = _rat.position
	rerolls += rank_of("reroll")
	skips += rank_of("skip")
	banishes = rank_of("banish")
	_rat.revivals = rank_of("revival")
	_rat.risen.connect(_risen)
	# The Lead Rat starts alone; the Nest's Max Health adds whole wounds.
	_rat.max_health = START_HEALTH
	_rat.health = _rat.max_health
	_rat.invulnerable_time = 1.25
	_colony.street_defaults()
	_colony.start_adults = 0
	_colony.hide_unlocked = false
	_colony.raid_unlocked = false
	add_child(chain)
	chain.setup(self)
	var t_arms := Time.get_ticks_msec()
	add_child(effects)
	effects.setup(self, _colony, _rat, director)
	var arms_ms := Time.get_ticks_msec() - t_arms
	LoadingScreen.pump()
	var t_lead := Time.get_ticks_msec()
	figure = preload("res://scripts/modes/endless/lead_figure.gd").attach(_rat, effects.arms.figures)
	var lead_ms := Time.get_ticks_msec() - t_lead
	_rat.violent_bite.connect(_mauled)
	var t_crowd := Time.get_ticks_msec()
	add_child(crowd)
	crowd.setup(self)
	var crowd_ms := Time.get_ticks_msec() - t_crowd
	LoadingScreen.pump()
	# The Nest's Curse: under the Vigilance director it quickens Vigilance (once,
	# vigilance_director.gd), which thickens and hardens the town; the old clocks
	# thickened the Crowd and hardened each person with it directly.
	crowd.curse = 1.0 + Nest.boost("curse") if director.old_clocks else 1.0
	var t_prey := Time.get_ticks_msec()
	add_child(prey)
	prey.scripted = first_night != null
	prey.setup(self)
	var prey_ms := Time.get_ticks_msec() - t_prey
	LoadingScreen.pump()
	add_child(motes)
	motes.setup(self)
	motes.magnet = 1.0 + Nest.boost("magnet")
	add_child(finds)
	finds.setup(self)
	add_child(rat_burst)
	add_child(rites)
	rites.setup(self)
	add_child(signet)
	signet.setup(self)
	if field_ground and hanged_top != Vector2i.MAX:
		hanged = preload("res://scripts/modes/endless/church/hanged_tree.gd").new()
		add_child(hanged)
		hanged.setup(self, hanged_top)
	LoadingScreen.pump()
	vigil = preload("res://scripts/modes/endless/vigilance_director.gd").new()
	add_child(vigil)
	vigil.setup(self)
	add_child(rage)
	rage.setup(self)
	$HUD.news = false
	$HUD.add_mode_control(meter, true)
	var rage_mark := RageMark.new()
	rage_mark.rage = rage
	$HUD.add_mode_control(rage_mark)
	$HUD.make_room_under_colony(RageMark.ROOM)
	$HUD.add_mode_control(rites.marks)
	$HUD.add_mode_control(signet.mark)
	var marks := preload("res://scripts/modes/endless/chain_marks.gd").new()
	marks.chain = chain
	$HUD.add_mode_control(marks)
	LoadingScreen.pump()
	$HUD.add_child(picker)
	$HUD.add_child(plates)
	plates.setup(self)
	$HUD.add_child(awakening)
	awakening.done.connect(_woke)
	announce.game = self
	$HUD.add_child(announce)
	add_child(church)
	picker.chosen.connect(_chosen.bind(true))
	picker.rerolled.connect(_reroll)
	picker.banished.connect(_banish)
	picker.locked.connect(_lock)
	_spawner.exterminator_arrived.connect(_hunt)
	if first_night != null:
		if _carry.size() > 1:
			_restore_run(_carry)
		_carry = {}
		add_child(first_night)
	elif not _carry.is_empty():
		_restore_run(_carry)
		_carry = {}
	var total_ms := Time.get_ticks_msec() - t_total
	var rest_ms := maxi(0, total_ms - _glbs_ms - _chunks_ms - furnish_ms - arms_ms - lead_ms - crowd_ms - prey_ms)
	var arms_cached: bool = effects.arms != null and effects.arms.figures != null and bool(effects.arms.figures.get("cache_hit"))
	var lead_cached: bool = figure != null and bool(figure.get("cache_hit"))
	var crowd_cached: bool = crowd.figures != null and bool(crowd.figures.get("cache_hit"))
	var prey_cached: bool = prey.figures != null and bool(prey.figures.get("cache_hit"))
	build_times = {
		"total_ms": total_ms,
		"glbs_ms": _glbs_ms, "glbs_cached": _glbs_cached,
		"chunks_ms": _chunks_ms,
		"furnish_ms": furnish_ms,
		"arms_ms": arms_ms, "arms_cached": arms_cached,
		"lead_ms": lead_ms, "lead_cached": lead_cached,
		"crowd_ms": crowd_ms, "crowd_cached": crowd_cached,
		"prey_ms": prey_ms, "prey_cached": prey_cached,
		"rest_ms": rest_ms,
	}
	if profile_frames:
		print("STREET_BUILD total_ms=%d chunks_ms=%d furnish_ms=%d rest_ms=%d" % [total_ms, _chunks_ms, furnish_ms, rest_ms])
		print("STREET_BUILD step=glbs ms=%d cached=%s" % [_glbs_ms, _glbs_cached])
		print("STREET_BUILD step=arms ms=%d cached=%s" % [arms_ms, arms_cached])
		print("STREET_BUILD step=lead ms=%d cached=%s" % [lead_ms, lead_cached])
		print("STREET_BUILD step=crowd ms=%d cached=%s" % [crowd_ms, crowd_cached])
		print("STREET_BUILD step=prey ms=%d cached=%s" % [prey_ms, prey_cached])
	# The F9 dev menu, never in an exported release.
	if OS.is_debug_build() and DisplayServer.get_name() != "headless":
		add_child(preload("res://scripts/modes/endless/dev_menu.gd").new(self))
	if "--endless-probe" in OS.get_cmdline_user_args():
		add_child(preload("res://scripts/modes/endless/probe.gd").new())
	elif "--endless-check" in OS.get_cmdline_user_args() and not get_tree().get_first_node_in_group("endless_flow_check"):
		add_child(preload("res://scripts/modes/endless/check_flow.gd").new())

func _warm_furnishings() -> void:
	# The starting nine chunks need not use every material. Prime the missing
	# furniture batches here, before the first moving frame triggers them.
	var present := {}
	for chunk: Chunk in chunks.values():
		present[chunk.kind] = true
	var kinds: Array = STREETS + [YARD]
	if abbey_ground:
		kinds = Areas.streets_of(area_id) + [YARD]
	elif harbour:
		kinds = Areas.streets_of(area_id) + [YARD]
		# Each street's stone and boats are cut once for either way a row faces.
		for kind: String in kinds:
			for cam: float in [1.0, -1.0]:
				HarbourChunk._cut_of(HarbourChunk.RITE if kind == YARD else kind, cam)
	elif pits_ground:
		kinds = Areas.streets_of(area_id) + [YARD]
		# Each street's pits and timber are cut once for either way a row faces.
		for kind: String in kinds:
			for cam: float in [1.0, -1.0]:
				PitsChunk._cut_of(PitsChunk.RITE if kind == YARD else kind, cam)
	elif field_ground:
		kinds = Areas.streets_of(area_id) + [FieldChunk.GREEN, FieldChunk.HANGED, YARD]
		# Each street's hedges and fields are cut once for either way a row
		# faces (and a green's or the lea's for either side its middle lies).
		for kind: String in kinds:
			for cam: float in [1.0, -1.0]:
				for variant: int in ([1, -1] if kind == FieldChunk.GREEN or kind == FieldChunk.HANGED else [0]):
					FieldChunk._cut_of(FieldChunk.RITE if kind == YARD else kind, cam, variant)
	for kind in kinds:
		if present.has(kind) or harbour and kind == YARD and present.has(HarbourChunk.RITE):
			continue
		if pits_ground and kind == YARD and present.has(PitsChunk.RITE):
			continue
		if field_ground and kind == YARD and present.has(FieldChunk.RITE):
			continue
		var sample := _new_chunk()
		sample.visible = false
		add_child(sample)
		sample.visual_stage = visual_stage
		sample.begin(Vector2i.ZERO, world_seed, [kind])
		for slot in sample.house_count():
			sample.build_house(slot)
		sample.dress_ground()
		sample.pave()
		sample.furnish()
		sample.place_scenery()
		sample.stock()
		sample.free()

func _schedule(cell: Vector2i) -> void:
	super(cell)
	if first_night != null:
		pending = pending.filter(first_night.on_road)
	if DisplayServer.get_name() != "headless":
		squares.pave_ahead(self)


func themes_at(at: Vector2i) -> Array:
	if first_night != null:
		return first_night.themes_at(at)
	return [reservations[at]] if reservations.has(at) else themes


func _new_chunk() -> Chunk:
	if abbey_ground:
		return AbbeyChunk.new()
	if pits_ground:
		return PitsChunk.new()
	if field_ground:
		return FieldChunk.new()
	return HarbourChunk.new() if harbour else Chunk.new()


# ---------------------------------------------------------------- the Harbour's water
## Whether the street at `to` carries its basin on into `from`, the street next
## to it along its row: as built, or as its dice will build it.
func harbour_runs(to: Vector2i, from: Vector2i) -> bool:
	var next: Chunk = chunks.get(to)
	if next == null and active != null and active.coordinate == to:
		next = active
	if next != null:
		return next.has_method("water_toward") and next.water_toward(from)
	return HarbourChunk.harbour_plan(to, world_seed, themes_at(to))[0] != "harbour_square"


## Where an Exterminators' Square may straddle four streets: in the Harbour
## only where two quays meet back to back (an odd row above an even one), so
## it is whole land with the basins at its north and south. The Plague Pits'
## rows meet the same way, so there it is whole ground with the pits at its
## north and south. The Countryside's rows meet the same way, and there a
## Square takes a village green where one lies near (field_chunk.gd).
func square_cell(cell: Vector2i, ahead: Vector3) -> Vector2i:
	if field_ground:
		return FieldChunk.square_cell(cell, ahead, world_seed)
	if not (harbour or pits_ground) or posmod(cell.y, 2) == 1:
		return cell
	return cell + (Vector2i.UP if ahead.z - cell.y * Chunk.SIZE < Chunk.SIZE * 0.5 else Vector2i.DOWN)


## The street's kind at `cell`: as built, or as its dice will build it.
func street_kind_at(cell: Vector2i) -> String:
	if chunks.has(cell):
		return (chunks[cell] as Chunk).kind
	if harbour:
		return HarbourChunk.harbour_plan(cell, world_seed, themes_at(cell))[0]
	if pits_ground:
		return PitsChunk.pits_plan(cell, world_seed, themes_at(cell))[0]
	if field_ground:
		return FieldChunk.field_plan(cell, world_seed, themes_at(cell))[0]
	if abbey_ground:
		return AbbeyChunk.hall_at(cell, world_seed, themes_at(cell))
	return Chunk.plan(cell, world_seed, themes_at(cell))[0]


# ---------------------------------------------------------------- the Plague Pits' ground
## The open pits in the streets that stand: {"rect" (Rect2, the whole pit),
## "poly" (the ragged mouth the eye sees, inside the rect), "open" (Rect2s of
## the rect less its planks),
## "planks" ([{"a" on the lane's side, "b" on the far bank}]), "depth",
## "street", "cell"}. Empty out of the Pits.
func pits() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for chunk: Chunk in chunks.values():
		if chunk.has_method("pit_list"):
			out.append_array(chunk.pit_list())
	return out


## The point of a pit's lip nearest `p` over the streets that stand: {"at",
## "out" (unit, from the lip into the pit), "distance", "inside" (p is over the
## pit's rect, planks included), "cell"}; empty where no pit stands.
func pit_edge(p: Vector3) -> Dictionary:
	var best := {}
	var best_d := INF
	var q := Vector2(p.x, p.z)
	for pit: Dictionary in pits():
		var r: Rect2 = pit["rect"]
		var at := Vector2(clampf(q.x, r.position.x, r.end.x), clampf(q.y, r.position.y, r.end.y))
		var out := Vector2.ZERO
		var inside := r.has_point(q)
		if inside:
			# The nearest of the four lips.
			var gaps := [q.x - r.position.x, r.end.x - q.x, q.y - r.position.y, r.end.y - q.y]
			var k := gaps.find(gaps.min())
			var normals := [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]
			out = normals[k]
			at = q - out * float(gaps[k])
		else:
			var dx := maxf(r.position.x - q.x, q.x - r.end.x)
			var dz := maxf(r.position.y - q.y, q.y - r.end.y)
			if dx >= dz:
				out = Vector2.RIGHT if q.x < r.position.x else Vector2.LEFT
			else:
				out = Vector2.DOWN if q.y < r.position.y else Vector2.UP
		var d := q.distance_to(at)
		if d < best_d:
			best_d = d
			best = {"at": Vector3(at.x, 0.0, at.y), "out": Vector3(out.x, 0.0, out.y), "distance": d, "inside": inside, "cell": pit["cell"]}
	return best


## True if `p` is over an open pit (not a plank or a bank).
func is_in_pit(p: Vector3) -> bool:
	var chunk: Node = chunks.get(coordinate_at(p))
	return chunk != null and chunk.has_method("in_pit") and chunk.in_pit(p)


## The pyres standing in the streets that stand, burning or cold, as
## positions on the ground. Empty out of the Pits.
func pyres() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for pyre: Dictionary in pyre_info():
		out.append(pyre["at"])
	return out


## The same pyres told whole: {"at", "burning", "radius" (of the ash round
## it), "cell"}.
func pyre_info() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for chunk: Chunk in chunks.values():
		if chunk.has_method("pyre_list"):
			out.append_array(chunk.pyre_list())
	return out


## The trenches cut across the pits' square(s) that stand, as segments at
## ground level: {"a", "b", "width", "cell"}. Walkable; they are not the
## Gravedigger Captain's. Empty out of the Pits.
func pits_trenches() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for chunk: Chunk in chunks.values():
		if chunk.has_method("trench_list"):
			out.append_array(chunk.trench_list())
	return out


## The cell of the pits' square street standing nearest `p`, or null where
## none stands.
func pits_square_cell(p: Vector3) -> Variant:
	var best: Variant = null
	var best_d := INF
	for cell: Vector2i in chunks.keys():
		if (chunks[cell] as Chunk).kind != "pits_square":
			continue
		var d := Vector2(p.x, p.z).distance_squared_to(Vector2(cell * Chunk.SIZE))
		if d < best_d:
			best_d = d
			best = cell
	return best


# ---------------------------------------------------------------- the Countryside's ground
## The fields in the streets that stand: {"rect" (Rect2), "kind" ("stubble",
## "pasture", "ploughed" or "orchard"), "cell"}. Empty out of the Countryside.
func fields() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for chunk: Chunk in chunks.values():
		if chunk.has_method("field_list"):
			out.append_array(chunk.field_list())
	return out


## The hedges, dry-stone walls and hurdles standing in the streets that stand,
## as straight runs on the ground: {"a", "b", "kind" ("hedge", "wall" or
## "hurdle"), "cell"}. Walls to the Colony, the Lead Rat and the Crowd. Empty
## out of the Countryside and in streets a Square has cleared.
func hedges() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for chunk: Chunk in chunks.values():
		if chunk.has_method("hedge_list"):
			out.append_array(chunk.hedge_list())
	return out


## The Lead Rat's start lies in the middle of the first street, which in the
## Countryside is a field and may be a hedge between two: there it is set down
## on the nearest open ground, or it would start walled in.
func _start_clear_of_hedges() -> void:
	var nav: NavField = _colony.nav
	if nav == null or not nav.is_blocked_xy(_rat.position.x, _rat.position.z):
		return
	var to := nav.resolve_xy(Vector2(_rat.position.x, _rat.position.z))
	_rat.position = Vector3(to.x, _rat.position.y, to.y)
	last_position = _rat.position


## The ways through those hedges, walls and hurdles: {"at" (the middle of the
## opening), "across" (unit, the way into the field it opens on), "width",
## "gate" (a gate hangs open there), "cell"}. Empty out of the Countryside.
func field_gates() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for chunk: Chunk in chunks.values():
		if chunk.has_method("gate_list"):
			out.append_array(chunk.gate_list())
	return out


## Each road through the streets that stand, as the middle of the road in
## points 4 m apart west to east; the roads north to south, one where the
## streets standing along it run unbroken. Empty out of the Countryside.
func roads() -> Array[PackedVector3Array]:
	var by_seam := {}
	for cell: Vector2i in chunks.keys():
		var chunk: Chunk = chunks[cell]
		if not chunk.has_method("road_line"):
			continue
		# A road runs where an even row meets the odd row under it.
		var seam := cell.y if posmod(cell.y, 2) == 0 else cell.y - 1
		if not by_seam.has(seam):
			by_seam[seam] = {}
		var row: Dictionary = by_seam[seam]
		if not row.has(cell.x) or posmod(cell.y, 2) == 0:
			row[cell.x] = chunk.road_line()
	var seams := by_seam.keys()
	seams.sort()
	var out: Array[PackedVector3Array] = []
	for seam: int in seams:
		var row: Dictionary = by_seam[seam]
		var xs := row.keys()
		xs.sort()
		var line := PackedVector3Array()
		var last := 0
		for x: int in xs:
			if not line.is_empty() and x != last + 1:
				out.append(line)
				line = PackedVector3Array()
			line.append_array(row[x])
			last = x
		if not line.is_empty():
			out.append(line)
	return out


## The road to the Abbey through the streets that stand, the one nearest the
## Lead Rat, west to east: where Pilgrims walk. Empty out of the Countryside.
func road_points() -> PackedVector3Array:
	var best := PackedVector3Array()
	var best_d := INF
	var at: Vector3 = _rat.global_position if _rat != null else Vector3.ZERO
	for line: PackedVector3Array in roads():
		for p: Vector3 in line:
			var d := Vector2(p.x - at.x, p.z - at.z).length_squared()
			if d < best_d:
				best_d = d
				best = line
	return best


## The village green nearest `p`, as the streets are planned whether they
## stand yet or not, passing over any a rite has taken a street of: its top-left
## street (Vector2i); its middle, where its four streets meet, lies at
## cell * 28 + (14, 14). Null out of the Countryside.
func green_cell(p: Vector3) -> Variant:
	if not field_ground:
		return null
	for top: Vector2i in FieldChunk.greens_near(p, world_seed):
		var cells: Array[Vector2i] = [top, top + Vector2i.RIGHT, top + Vector2i.DOWN, top + Vector2i.ONE]
		if cells.any(func(c: Vector2i) -> bool: return reservations.has(c)):
			continue
		return top
	return null


## The point of the Harbour's water's edge nearest `p` over the streets that
## stand: {"at", "out" (unit, towards the water), "distance", "kind" ("lip",
## "mole" or "end"), "cell"}; empty where no water stands.
func water_edge(p: Vector3) -> Dictionary:
	var best := {}
	var best_d := INF
	for line: Dictionary in quays():
		var a: Vector3 = line["a"]
		var b: Vector3 = line["b"]
		var ab := b - a
		var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
		var at := a + ab * t
		var d := Vector2(p.x - at.x, p.z - at.z).length()
		if d < best_d:
			best_d = d
			best = {"at": Vector3(at.x, 0.0, at.z), "out": line["out"], "distance": d, "kind": line["kind"], "cell": line["cell"]}
	return best


## The Harbour's quay edges over the streets that stand, as segments: {"a",
## "b", "out" (unit, towards the water), "kind" ("lip" the quay's wall, "mole"
## the mole's, "end" where a basin ends), "cell"}. Empty out of the Harbour.
func quays() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for chunk: Chunk in chunks.values():
		if chunk.has_method("quay_lines"):
			out.append_array(chunk.quay_lines())
	return out


## The boats moored in the streets that stand: {"at", "yaw", "half" (half its
## length and beam), "kind" ("lighter", "cog", "fisher", "rowing"), "deck"
## (Rect2 of deck one may stand on; only for boats one may board), "gangplanks"
## ([{"a" on the stone, "b" on the deck, "to" "lip"/"mole"}]), "cell", "index",
## "stage" ("moored", "list" or "gone": a burnt boat goes down where it burned)}.
func boats() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for chunk: Chunk in chunks.values():
		if chunk.has_method("boat_list"):
			out.append_array(chunk.boat_list())
	return out


## The node of a boat from boats(), or null where its street is not built or it
## lies under the water.
func boat_node(boat: Dictionary) -> Node3D:
	var found: Variant = chunks.get(boat.get("cell"))
	if not is_instance_valid(found) or not (found as Node).has_method("boat_node"):
		return null
	return (found as Node).call("boat_node", int(boat.get("index", -1))) as Node3D


## What became of the boats of the street at `cell` this Area: index -> {"stage", "char"}.
func boat_fates_of(cell: Vector2i) -> Dictionary:
	var out := {}
	for key: Vector3i in boat_fates:
		if key.x == cell.x and key.y == cell.y:
			out[key.z] = boat_fates[key]
	return out


## A fire on its deck chars a boat over `seconds`.
func char_boat(boat: Dictionary, seconds: float) -> void:
	var node := boat_node(boat)
	if node != null:
		node.call("char_over", seconds)


## The fire on its deck was put out before it burned through: the boat stays,
## as charred as it got.
func quench_boat(boat: Dictionary) -> void:
	var node := boat_node(boat)
	var key := Vector3i(boat["cell"].x, boat["cell"].y, int(boat.get("index", -1)))
	if node != null:
		node.call("quench")
		boat_fates[key] = {"stage": "moored", "char": float(node.get("charred"))}


## The fire on its deck has burnt out: the boat goes down where it burned and
## stays gone for the rest of the Area. False if it had already gone.
func sink_boat(boat: Dictionary) -> bool:
	var key := Vector3i(boat["cell"].x, boat["cell"].y, int(boat.get("index", -1)))
	if str(boat_fates.get(key, {}).get("stage", "")) == "gone":
		return false
	boat_fates[key] = {"stage": "gone", "char": 1.0}
	var node := boat_node(boat)
	if node != null:
		node.call("sink")
	return true


## True if `p` is over the Harbour's open water (not a deck, plank or jetty).
func is_open_water(p: Vector3) -> bool:
	var chunk: Node = chunks.get(coordinate_at(p))
	return chunk != null and chunk.has_method("in_open_water") and chunk.in_open_water(p)


## Decide once when each street is discovered. Keep slot zero (the street's
## defining building) and all authored encounters. Trim before building lots,
## doors, navigation or yard props, so a missing house never leaves a blocker.
var street_lots := {}


func _begin_chunk(at: Vector2i) -> void:
	super(at)
	if not streaming or reservations.has(at) or active.house_count() < 2:
		return
	if not street_lots.has(at):
		var count := maxi(_colony.sim.rat_count(), (_carry.get("rats", []) as Array).size())
		var share := 0.56 * smoothstep(45.0, 620.0, float(count))
		var fraction := float(hash([world_seed, at, "lots"]) & 65535) / 65536.0
		var remove := floori(active.house_count() * share + fraction)
		street_lots[at] = maxi(1, active.house_count() - remove)
	active.frontage.resize(mini(active.house_count(), int(street_lots[at])))


## The yard of a rite is dressed before its walls are baked.
func _advance_chunk() -> void:
	if build_stage == active.house_count() + 2:
		if reservations.has(active.coordinate):
			rites.dress(active)
		var first := active._blockers.size()
		super()
		for i in range(first, active._blockers.size()):
			active._blockers[i]["yard"] = true
		return
	super()

func _process(delta: float) -> void:
	var started := Time.get_ticks_usec() if profile_frames else 0
	super(delta)
	_drain_colour(delta)
	if streaming and DisplayServer.get_name() != "headless":
		squares.cover_camera(self)
	if profile_frames:
		stream_us = Time.get_ticks_usec() - started
		reinforcement_us = 0
	if not director or director.has_ended() or get_tree().paused:
		return
	if first_night == null and not abbey_ground and _spawner._next_hunt - _spawner._elapsed < 10.0 and not get_tree().has_group("archangel"):
		squares.prepare(self)
	if director.elapsed >= escort_at and first_night == null and not get_tree().has_group("archangel"):
		escort_at = INF
		if hunters_out() < 2:
			sending_escort = true
			_spawner.spawn_exterminator()
			sending_escort = false
	if light_frame and not reinforcement_queue.is_empty():
		var cell: Vector2i = reinforcement_queue.pop_front()
		if chunks.has(cell) and not fallen.has(cell):
			_add_reinforcement(chunks[cell])
	var motion := _rat.position - last_position
	distance += motion.length()
	last_position = _rat.position
	target = rites.nearest()
	while blight >= threshold():
		blight -= threshold()
		level_up()
	meter.banked = banked
	meter.level = level
	meter.elapsed = director.elapsed
	meter.fill = blight / threshold()
	if picker.visible or awakening.playing() or announce.playing() or rites.paying() or church.holds_page():
		return
	if first_night != null:
		return
	if director.elapsed < choice_after:
		return
	if requests.size() and director.elapsed >= quiet_until:
		var about: PackedStringArray = (requests.pop_front() as String).split(":")
		current_offer = about[0]
		offer_about = about[1] if about.size() > 1 else ""
		hand_picks = 1
		_offer()
	elif banked and director.elapsed >= next_hand:
		hand_picks = mini(banked, picks_per_hand())
		banked -= hand_picks
		meter.banked = banked
		current_offer = "Blight %d" % (level - banked)
		offer_about = ""
		hands += 1
		next_hand = director.elapsed + HAND_GAP
		_offer()

## Credit collected Blight (scaled by the Nest's Growth and Curse, and Ink, doubled
## under a Black Candle) and level up.
func add_blight(base_amount: float) -> void:
	if base_amount <= 0.0:
		return
	blight += base_amount * blight_gain() * finds.blight_mult()
	if first_night != null:
		# The night's meter fills, but its levels come on the lessons' beats (first_night.gd).
		blight = minf(blight, threshold() * 0.95)
		return
	while blight >= threshold():
		blight -= threshold()
		level_up()

## What a mote of Blight is worth: the Nest's Growth and Curse, and Ink.
func blight_gain() -> float:
	return 1.0 + Nest.boost("growth") + Nest.boost("curse") + float(effects.amount("ink"))

## One Blight level: what it births, and a Perk owed.
func level_up() -> void:
	level += 1
	_ripen()
	level_times.append(snappedf(director.elapsed, 0.1))
	effects.birth(int(effects.amount("birth") + effects.amount("muster") * (_colony.sim.rat_count() / 40)))
	if effects.amount("firstborn"):
		for i in 4:
			_colony.spawn_adult_at(_rat.position)
	banked += 1

## The first Blight levels make a Lead Rat of it: every second one a hit more,
## every one a deeper Bite and a little more rat.
func _ripen() -> void:
	if level > RIPE:
		return
	if level % 2 == 0 and level <= 8 and not effects.amount("glass"):
		_rat.max_health += 1
		_rat.health += 1
	effects.apply({})
	if first_night == null:
		_rat.grow(level / float(RIPE))

## What one Bite adds before any Perk.
func bite_chunk() -> float:
	return lerpf(START_CHUNK, 15.0, ripeness())

## 0..1: neither levels nor minutes alone make a grown Lead Rat.
func ripeness() -> float:
	return minf(1.0, minf(level / float(RIPE), director.elapsed / RIPE_SECONDS))

func threshold() -> float:
	return 1.5 * (6.0 + level * 1.1 + 0.08 * level * level + 0.01 * level * level * level)

## A Landmark ahead, for whoever asks (the checks and the dev menu do).
func _reserve(heading: Vector3) -> void:
	rites.reserve("landmark", heading)


## A Landmark's keepers are dead: the street round it goes with them.
func landmark_fell(cell: Vector2i) -> void:
	fallen[cell] = true
	unvisited.erase(cell)
	if chunks.has(cell):
		_stain(chunks[cell], true)


const LANDMARK_PULL := 1.30
const RITE_PULL := 1.12
## How the odds of a Perk answer to what is held. The lean speaks first; these
## only keep a run together, so that a build is steered and not poured.
const HELD := Vector2(0.65, 1.65)               # another stack of it
const KIN := 0.10               # for each other Perk of its family held
const KIN_MOST := 4
const PARTNER := Vector2(0.9, 1.8)            # the other half of its recipe is held
const NEARLY := 1.85             # and it is the last thing wanting
func offer_weight(perk: PerkDef) -> float:
	var weight: float = lean.of(perk.archetype)
	var maturity := smoothstep(85.0, 205.0, director.elapsed)
	weight *= lerpf(HELD.x, HELD.y, maturity) if stacks.has(perk.id) else 1.0
	if perk.archetype != lean.GENERAL:
		var kin := 0
		for held: String in stacks:
			kin += int(held != perk.id and perks[held].archetype == perk.archetype)
		weight *= 1.0 + KIN * mini(KIN_MOST, kin)
	# The recipe it is nearest to finishing counts (a Perk may be half of several).
	var recipe := _open_recipe(perk.id)
	if recipe and not recipe.awake(stacks):
		if stacks.has(recipe.other_half(perk.id)):
			weight *= lerpf(PARTNER.x, PARTNER.y, maturity)
			var then := stacks.duplicate()
			then[perk.id] = int(then.get(perk.id, 0)) + 1
			if recipe.awake(then):
				weight *= NEARLY
	return weight * (0.5 if perk.cursed else 1.0)
## The early streets hint at one favoured weapon every third hand. Later
## crossroads open several paths and keep a previously chosen road in view.
const CROSSROADS := 3

func _would_awaken(perk: PerkDef) -> bool:
	if abomination != "" or not recipes.has(perk.id):
		return false
	var then := stacks.duplicate()
	then[perk.id] = int(then.get(perk.id, 0)) + 1
	return Abominations.wakes(perks, then)

func _invested(road: String) -> int:
	return int(stacks.get(road, 0)) + int(stacks.has(perks[road].partner))

func _recipe_slots(options: Array, opening: bool, rare: bool) -> Array:
	crossroads.clear()
	var slots := []
	if rare:
		return slots
	if opening:
		for option in options:
			var card: PerkDef = option[1]
			if card.id in Abominations.WEAPONS and not slots.any(func(held: PerkDef): return held.archetype == card.archetype):
				slots.append(card)
				if slots.size() == 2:
					break
		return slots
	var late := director.elapsed >= 245.0
	var interval := 2 if late else CROSSROADS
	if director.elapsed < 110.0 or hands % interval:
		return slots
	# The first eligible leaf per weapon keeps the shuffled order and odds.
	# Include invested Breed and feeding recipes, even on an unfavoured Run.
	for option in options:
		var candidate: PerkDef = option[1]
		var started := _open_recipe(candidate.id)
		if started and not started.awake(stacks) and (stacks.has(started.id) or stacks.has(started.partner)):
			if candidate.id == started.id or not stacks.has(candidate.id):
				slots.append(candidate)
				break
	if abomination != "":
		return slots
	var roads := {}
	for option in options:
		var card: PerkDef = option[1]
		var recipe := PerkDef.recipe_among(recipes, card.id, Abominations.WEAPONS)
		if not recipe or recipe.awake(stacks) or roads.has(recipe.id):
			continue
		if card.id != recipe.partner or not stacks.has(card.id):
			roads[recipe.id] = card
	var branches := Abominations.branches(perks, stacks)
	if not late:
		# A player can take the town's hint or hunt another family at its board.
		for road: String in roads:
			if not lean.liked.has(perks[road].archetype):
				continue
			if not (stacks.has(road) if branches.is_empty() else branches.has(road)):
				continue
			var card: PerkDef = roads[road]
			if not slots.has(card):
				slots.append(card)
			if branches.has(road):
				crossroads[card.id] = road
			break
		return slots
	if branches.is_empty():
		# Help someone who has spent several streets assembling a starved weapon.
		if director.elapsed >= 265.0:
			var closest := ""
			var most := 1
			for road: String in roads:
				var have := _invested(road)
				if have > most:
					most = have
					closest = road
			if closest != "" and not slots.has(roads[closest]):
				slots.append(roads[closest])
		return slots
	# Keep the chosen road open, with two other ways out if the player changes course.
	if branches.has(pursuing) and roads.has(pursuing):
		if not slots.has(roads[pursuing]):
			slots.push_front(roads[pursuing])
		crossroads[roads[pursuing].id] = pursuing
	var alternatives := roads.keys()
	if director.elapsed >= 350.0:
		# An investment in a second weapon still counts when another road
		# owns the first slot. Give the started alternatives first refusal.
		alternatives.sort_custom(func(a: String, b: String) -> bool: return _invested(a) > _invested(b))
	for road: String in alternatives:
		if road == pursuing or not branches.has(road):
			continue
		if not slots.has(roads[road]):
			if slots.size() >= 2:
				continue
			slots.append(roads[road])
		crossroads[roads[road].id] = road
	return slots

## No Abomination is dealt before this second. The street has to matter first.
var earliest := 150.0

## The recipe of `perk_id` to score, ignoring recipes whose other half is locked.
func _open_recipe(perk_id: String) -> PerkDef:
	var allowed: Array = []
	for r: PerkDef in PerkDef.recipes_in(recipes, perk_id):
		if Arsenal.open(r.id) and Arsenal.open(r.partner):
			allowed.append(r)
	if allowed.is_empty():
		return null
	return PerkDef.recipe_in({perk_id: allowed}, perk_id, stacks)

## Whether a hand could hold it now, whatever its rarity.
func open_perk(perk: PerkDef, held: Dictionary = stacks) -> bool:
	if not Arsenal.open(perk.id) or burnt.has(perk.id):
		return false
	if perk.max_stacks > 0 and int(held.get(perk.id, 0)) >= perk.max_stacks:
		return false
	# Porcelain Teeth fixes the Lead Rat at one health. A pure health
	# reward would be wasted, particularly on a binding Chest replacement.
	if held.has("glass") and perk.effects.size() == 1 and perk.effects.has("lead_health"):
		return false
	if perk.prerequisite != "" and not held.has(perk.prerequisite):
		return false
	if perk.needs_street_arm and not Abominations.WEAPONS.any(func(id: String) -> bool: return held.has(id)):
		return false
	if director.elapsed < earliest and abomination == "" and recipes.has(perk.id):
		var next := held.duplicate()
		next[perk.id] = int(next.get(perk.id, 0)) + 1
		return not Abominations.wakes(perks, next)
	return true


## `allowed` by the odds, best first. `favour` multiplies a family. A Perk only one
## foe gives (PerkDef.only_from: the Forsworn's Champion's Sword) is never drawn.
func shuffled(allowed: Callable, favour := "", by := 1.0) -> Array:
	var options := []
	for perk: PerkDef in perks.values():
		if perk.only_from != "" or not open_perk(perk) or not allowed.call(perk):
			continue
		var weight := offer_weight(perk) * (by if perk.archetype == favour else 1.0)
		options.append([pow(draft_dice.randf(), 1.0 / weight), perk])
	options.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return options


const OWN := 5.0                # a Landmark's own family in its hand

## The hand for what is owed now.
func deal() -> Array:
	var rare := not current_offer.begins_with("Blight")
	var opening := current_offer == "Blight 1"
	var options := shuffled(func(perk: PerkDef) -> bool:
		return perk.rare == rare and not (picker.visible and picker.taken.has(perk.id)) and not (opening and perk.partner == ""),
		offer_about if rare else "", OWN)
	var reserved := _recipe_slots(options, opening, rare)
	# Leave a place for a surprise, including when a player has locked a card.
	if not rare and not opening and locked_perk != "" and reserved.size() > 1:
		if not reserved.has(perks.get(locked_perk)):
			reserved.resize(1)
	# Priority changes the order, never the rules for the hand as a whole.
	for i in range(reserved.size() - 1, -1, -1):
		options.push_front([1.0, reserved[i]])
	# The Nest's Lock: keep the held Perk at the front of the next Blight hand.
	if locked_perk != "" and (not perks.has(locked_perk) or burnt.has(locked_perk) or (perks[locked_perk].max_stacks > 0 and int(stacks.get(locked_perk, 0)) >= perks[locked_perk].max_stacks)):
		locked_perk = ""
	if not rare and locked_perk != "" and open_perk(perks[locked_perk]) and not (picker.visible and picker.taken.has(locked_perk)):
		options.push_front([1.0, perks[locked_perk]])
	var hand := []
	# A banked hand is paid all at once, including cards kept through a reroll.
	# Two individually legal halves must not bypass the opening protection.
	var early_bundle := hand_picks > 1 and director.elapsed < earliest and abomination == ""
	var together := stacks.duplicate() if early_bundle else {}
	if early_bundle:
		for id: String in picker.taken:
			together[id] = int(together.get(id, 0)) + 1
	var seen := {}
	var has_curse := false
	var width := mini(CARDS, 3 + int(Nest.boost("wide_hand")) + (int(effects.amount("choice")) if not rare else 0))
	if not rare:
		width += rank_of("grasp")
	for option in options:
		var perk: PerkDef = option[1]
		if hand.size() >= width:
			break
		if hand.has(perk) or (opening and seen.has(perk.archetype)) or (has_curse and perk.cursed):
			continue
		if early_bundle and recipes.has(perk.id):
			together[perk.id] = int(together.get(perk.id, 0)) + 1
			if Abominations.wakes(perks, together):
				together[perk.id] -= 1
				if together[perk.id] == 0:
					together.erase(perk.id)
				continue
		seen[perk.archetype] = true
		has_curse = has_curse or perk.cursed
		hand.append(perk)
	# The Nest's Luck: now and then a rare Perk takes a Blight hand's last free place.
	var luck := Nest.boost("luck")
	var legendary := not rare and not opening and draft_dice.randf() < 0.01
	if not rare and not opening and hand.size() > 1 and (legendary or (luck > 0.0 and draft_dice.randf() < luck)):
		var rares := shuffled(func(perk: PerkDef) -> bool:
			return perk.tier == (PerkDef.Tier.LEGENDARY if legendary else PerkDef.Tier.RARE) and not perk.cursed and (not early_bundle or not recipes.has(perk.id)) and not hand.has(perk) and not (picker.visible and picker.taken.has(perk.id)))
		for i in range(hand.size() - 1, -1, -1):
			if not rares.is_empty() and not reserved.has(hand[i]) and hand[i].id != locked_perk:
				hand[i] = rares[0][1]
				break
	# A lock or a nearly exhausted pool can leave too few safe picks.
	# Always make it possible to finish the hand without taking a curse.
	if has_curse and hand.size() <= hand_picks:
		hand = hand.filter(func(p: PerkDef) -> bool: return not p.cursed)
	return hand


func _offer() -> void:
	choice_after = director.elapsed + CHOICE_GAP
	# Banish burns ordinary Perks only; a rite's own hand and the Movement hand keep theirs.
	picker.burns = 0 if rites.owns(current_offer) else banishes
	picker.can_lock = not rites.owns(current_offer) and rank_of("lock") > 0 and current_offer.begins_with("Blight")
	picker.locked_id = locked_perk if picker.can_lock else ""
	if rites.owns(current_offer):
		rites.offer(current_offer, offer_about)
		return
	var hand := deal()
	if current_offer == "Landmark":
		rites.prizes.earned("Landmark", offer_about, hand, rites.landmark_at)
		return
	var terms: Dictionary = rites.reward_print(current_offer, offer_about)
	if effects.amount("rib") and rerolls > 0:
		var price: int = rites.cost()
		terms.reroll_cost = rites.prizes.reroll_quote(price)
		terms.no_reroll = rites.prizes.available() < price
	picker.present(hand, stacks, current_offer, rerolls, skips, recipes, perks, hand_picks, terms)

## Banish (the Nest's): the offered Perk burns for the Run, and the hand is dealt
## again without it, for no reroll.
func _banish(id: String) -> void:
	if banishes <= 0 or not perks.has(id):
		return
	banishes -= 1
	burnt[id] = true
	if id == locked_perk:
		locked_perk = ""
	_offer()

## Lock (the Nest's): holds one offered Perk into the next Blight hand.
func _lock(id: String) -> void:
	if id == "":
		locked_perk = ""
	elif rank_of("lock") > 0 and perks.has(id) and not burnt.has(id):
		locked_perk = id

func _reroll() -> void:
	if rites.prizes.active():
		rites.prizes.action()
		return
	if rerolls > 0:
		if effects.amount("rib") and not rites.prizes.pay(rites.cost(), _rat.global_position):
			return
		rerolls -= 1
		_offer()

func _chosen(id: String, from_hand := false) -> void:
	if rites.prizes.active():
		rites.prizes.commit(id)
		return
	if rites.asking != "" and rites.answer(id):
		return
	if id.is_empty():
		if skips > 0:
			skips -= 1
			director.bones += 2
	else:
		if from_hand and current_offer.begins_with("Blight") and crossroads.has(id):
			pursuing = crossroads[id]
			crossroads.clear()  # the first branch chosen in a banked hand
		if id == locked_perk:
			locked_perk = ""
		grant_perk(id)

func grant_trophy(id: String, _from_boss := false) -> void:
	if not perks.has(id) or not open_perk(perks[id]):
		director.bones += 3
		$HUD.show_bones_drop(3)
		return
	grant_perk(id)
	lean.pull(perks[id].archetype, RITE_PULL)
	$HUD.show_perk_drop(perks[id], int(stacks.get(id, 1)), recipes, perks, stacks)

func grant_perk(id: String) -> void:
	stacks[id] = int(stacks.get(id, 0)) + 1
	perk_order.append(id)
	var perk = perks[id]
	effects.apply(perk.effects)
	if perk.custom_hook != "":
		effects.call(perk.custom_hook, int(stacks[id]))
	# A stack can finish more than one recipe at once (Miasma is half of two).
	var woke := []
	for recipe: PerkDef in PerkDef.recipes_in(recipes, id):
		if recipe.awake(stacks) and not effects.amount(recipe.evolved_hook):
			effects.apply({recipe.evolved_hook: 1})
			evolved.append(recipe.id)
			woke.append(recipe)
	if not woke.is_empty():
		var progress := perk_progress(id)
		var arrived := false
		if abomination == "":
			for path: Dictionary in progress.abominations:
				if path.have == path.need:
					abomination = path.id
					awakened_at = director.elapsed
					effects.arms.transform_into(abomination)
					arrived = true
					break
		if not _restoring:
			for recipe: PerkDef in woke:
				awakened.emit("Evolution", recipe.evolution, recipe.evolved_text)
			if arrived:
				var entry: Array = Abominations.PAIRS[abomination]
				awakened.emit("Abomination", entry[2], entry[3])
			_arrival(arrived)
			if arrived:
				_awaken_plate(abomination, Abominations.PAIRS[abomination][2])

## The block that comes down over the street. A check or a headless run has no page.
func _awaken_plate(key: String, title: String) -> void:
	if DisplayServer.get_name() == "headless" or get_tree().get_first_node_in_group("endless_flow_check"):
		return
	# The Rat King can knot while a hand is already coming up: the hand goes first.
	waking += 1
	while picker.visible or announce.playing() or church.holds_page():
		await get_tree().process_frame
		if director.has_ended():
			waking -= 1
			return
	# Nothing comes up over the Lead Rat's death, not even in the frame it dies.
	(func() -> void:
		waking -= 1
		if not director.has_ended():
			awakening.play(key, title)).call_deferred()

## The street is there again, and something stands in it.
func _woke() -> void:
	quiet_until = director.elapsed + 8.0
	next_hand = maxf(next_hand, director.elapsed + 12.0)
	_rat._invulnerable_left = maxf(_rat._invulnerable_left, 1.0)
	GameFeel.shake_camera(get_tree(), 0.5)
	effects.InkEffects.play(get_tree(), &"endless_wave", _rat.position, Vector3.ZERO, 13.0)
	effects.pulse(_rat.position, 13.0, 60.0 * effects.arms.scale_damage())

## Read-only snapshot for an offered or owned Perk, including both tiers.
func perk_progress(id: String) -> Dictionary:
	return Abominations.progress(id, perks, recipes, stacks, abomination, evolved)

func _arrival(transformed: bool) -> void:
	arrival_large = arrival_large or transformed
	if not arrival_pending:
		arrival_pending = true
		_play_arrival.call_deferred()

func _play_arrival() -> void:
	var transformed := arrival_large
	arrival_pending = false
	arrival_large = false
	# Walk on can remove this Round before the deferred Evolution effects run.
	if not is_inside_tree():
		return
	var now := Run.now_ms()
	if now < next_feel and not transformed:
		return
	next_feel = now + 1000
	if transformed:
		GameFeel.hitstop(get_tree(), 0.10, 0.12, 2, GameFeel.Stop.AWAKENING)
	GameFeel.punch_camera(get_tree(), _colony.heading, 0.35 if transformed else 0.18)
	GameFeel.shake_camera(get_tree(), 0.4 if transformed else 0.2)
	effects.InkEffects.play(get_tree(), &"endless_litter", _rat.position)
	if transformed:
		for i in 6:
			var dir := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 6)
			effects.InkEffects.play(get_tree(), &"pup_mature", _rat.position + dir * 2.6, dir)

## The Abomination took a further form.
func evolve_abomination(stage: int) -> void:
	GameFeel.hitstop(get_tree(), 0.06, 0.15, 2)
	GameFeel.shake_camera(get_tree(), 0.35)
	effects.InkEffects.play(get_tree(), &"endless_wave", _rat.position, Vector3.ZERO, 8.0 + stage * 2.0)

func _kept_in_view() -> Array[Vector3]:
	return effects.arms.giants.in_view()

## The giants knotted their tails.
func crown_rat_king() -> void:
	if _restoring:
		return
	awakened.emit("Rat King", "The Rat King", "")
	_awaken_plate("rat_king", "The Rat King")
	GameFeel.hitstop(get_tree(), 0.10, 0.12, 2, GameFeel.Stop.AWAKENING)
	GameFeel.shake_camera(get_tree(), 0.45)
	effects.InkEffects.play(get_tree(), &"endless_wave", _rat.position, Vector3.ZERO, 12.0)


## Snapshots everything that carries into the next Area on Walk on:
## the Colony, Perks, Evolutions, Abominations, Bones, Death Toll and run time.
func snapshot_run() -> Dictionary:
	var sim: ColonySim = _colony.sim
	var rats: Array = []
	for id: int in sim.rat_ids():
		var is_pup: bool = sim.rat_is_pup(id)
		rats.append([
			is_pup,
			sim.rat_breed(id),
			sim.rat_hp(id),
			sim.rat_maturity(id) if is_pup else 0.0,
		])
	var grown_counts: Array = []
	for c: int in sim.grown_counts():
		grown_counts.append(c)
	var order_out: Array[String] = perk_order.duplicate()
	var accounted := {}
	for pid: String in order_out:
		accounted[pid] = int(accounted.get(pid, 0)) + 1
	for raw_id: Variant in stacks.keys():
		var pid: String = str(raw_id)
		var missing: int = int(stacks[raw_id]) - int(accounted.get(pid, 0))
		for _i in maxi(0, missing):
			order_out.append(pid)
	return {
		"elapsed": director.elapsed,
		"pestilence": director.pestilence,
		"bones": director.bones,
		"dead_count": director.dead_count,
		"peak_colony": maxi(director.peak_colony, _colony.adult_count + _colony.pup_count),
		"bites": director.bites,
		"pups_born": director.pups_born,
		"houses_fallen": director.houses_fallen,
		"bounty": director.bounty,
		"scraps": director.scraps,
		"scrap_pestilence": director.scrap_pestilence,
		"scrap_bones": director.scrap_bones,
		"level": level,
		"blight": blight,
		"infections": infections,
		"level_times": level_times.duplicate(),
		"banked": banked,
		"hands": hands,
		"rerolls": rerolls,
		"skips": skips,
		"banishes": banishes,
		"locked_perk": locked_perk,
		"burnt": burnt.duplicate(),
		"pursuing": pursuing,
		"distance": distance,
		"hunts": hunts,
		"beaten": beaten,
		"ink_drain": ink_drain,
		"perk_order": order_out,
		"awakened_at": awakened_at,
		"movement_held": rites.movement.held,
		"movement_offered": rites.movement.offered,
		"lean": {
			"liked": lean.liked.duplicate(),
			"spared": lean.spared,
			"rolled": lean.rolled.duplicate(),
			"pulled": lean.pulled.duplicate(),
		},
		"titan": {
			"kills": effects.arms.titan.kills,
			"stage": effects.arms.titan.stage,
			"since": effects.arms.titan.since,
			"midnight_count": effects.arms.titan.midnight_count,
			"girth": effects.arms.titan._girth,
		},
		"giants_mass": effects.arms.giants.mass,
		"arms_fury": effects.arms.fury,
		"chain_longest": chain.longest,
		"chain_best_tier": chain.best_tier,
		"rage": {
			"level": rage.level,
			"fired": rage.fired,
			"seconds": rage.seconds,
			"peak": rage.peak,
			"kills_seen": rage.kills_seen,
			"bites_seen": rage.bites_seen,
		},
		"lead": {
			"max_health": _rat.max_health,
			"health": _rat.health,
			"revivals": _rat.revivals,
			"swallowed": _rat.swallowed,
			"bulk": _rat.bulk,
		},
		"rats": rats,
		"grown_counts": grown_counts,
		"church_wins": church.wins,
		"church_log": church.log.duplicate(true),
		"signet": signet.carried,
		"forsworn_beaten": signet.beaten,
	}


func _restore_run(data: Dictionary) -> void:
	_restoring = true
	director.elapsed = float(data.get("elapsed", 0.0))
	var start_v := 0.0
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--vigilance="):
			start_v = maxf(0.0, float(arg.trim_prefix("--vigilance=")))
	director.start_area_clock(start_v)
	director.pestilence = int(data.get("pestilence", 0))
	director.bones = int(data.get("bones", 0))
	director.dead_count = int(data.get("dead_count", 0))
	director.peak_colony = int(data.get("peak_colony", 0))
	director.bites = int(data.get("bites", 0))
	director._pups_born_base = int(data.get("pups_born", 0))
	director.pups_born = director._pups_born_base
	director.houses_fallen = int(data.get("houses_fallen", 0))
	director.bounty = int(data.get("bounty", 0))
	director.scraps = int(data.get("scraps", 0))
	director.scrap_pestilence = int(data.get("scrap_pestilence", 0))
	director.scrap_bones = int(data.get("scrap_bones", 0))
	effects.last_dead = director.dead_count
	crowd._last_dead = director.dead_count
	rites._last_dead = director.dead_count
	director.stats_changed.emit()

	level = int(data.get("level", 0))
	blight = float(data.get("blight", 0.0))
	infections = int(data.get("infections", 0))
	var carried_lt: Variant = data.get("level_times", [])
	if carried_lt is Array:
		level_times = (carried_lt as Array).duplicate()
	banked = int(data.get("banked", 0))
	hands = int(data.get("hands", 0))
	rerolls = int(data.get("rerolls", rerolls))
	skips = int(data.get("skips", skips))
	banishes = int(data.get("banishes", banishes))
	locked_perk = str(data.get("locked_perk", ""))
	var carried_burnt: Variant = data.get("burnt", {})
	if carried_burnt is Dictionary:
		burnt = (carried_burnt as Dictionary).duplicate()
	pursuing = str(data.get("pursuing", ""))
	distance = float(data.get("distance", 0.0))
	hunts = int(data.get("hunts", 0))
	beaten = int(data.get("beaten", 0))
	ink_drain = clampf(float(data.get("ink_drain", ink_drain)), 0.0, 1.0)
	if _ink_page != null:
		_ink_page.set_shader_parameter("palette_mix", ink_drain)
	next_hand = director.elapsed + HAND_GAP
	choice_after = director.elapsed + 2.0
	quiet_until = director.elapsed + 2.0
	rites._next = director.elapsed + rites.FIRST
	rites._next_elite = director.elapsed + rites.ELITE_FIRST

	var lean_data: Variant = data.get("lean", {})
	if lean_data is Dictionary:
		var ld: Dictionary = lean_data as Dictionary
		if ld.has("liked") and ld["liked"] is Array:
			lean.liked.assign(ld["liked"])
		if ld.has("spared"):
			lean.spared = str(ld["spared"])
		if ld.has("rolled") and ld["rolled"] is Dictionary:
			lean.rolled = (ld["rolled"] as Dictionary).duplicate()
		if ld.has("pulled") and ld["pulled"] is Dictionary:
			lean.pulled = (ld["pulled"] as Dictionary).duplicate()

	church.began = 0.0
	church.next = 0
	church.pilgrimages = 0
	church.wins = int(data.get("church_wins", 0))
	var carried_log: Variant = data.get("church_log", [])
	if carried_log is Array:
		church.log = (carried_log as Array).duplicate(true)
	signet.carried = bool(data.get("signet", false))
	signet.beaten = bool(data.get("forsworn_beaten", false))

	# Restore Movement ability before replaying Perks so Practice / Mastery PerkDefs exist.
	var move_held: String = str(data.get("movement_held", ""))
	rites.movement.offered = bool(data.get("movement_offered", false))
	if move_held != "":
		rites.movement.choose(move_held)
		rites.movement.offered = true

	var order_var: Variant = data.get("perk_order", [])
	if order_var is Array:
		for raw_id: Variant in order_var as Array:
			var pid: String = str(raw_id)
			if perks.has(pid):
				grant_perk(pid)

	awakened_at = float(data.get("awakened_at", awakened_at))
	var titan_var: Variant = data.get("titan", {})
	if abomination != "" and titan_var is Dictionary:
		var td: Dictionary = titan_var as Dictionary
		effects.arms.titan.kills = int(td.get("kills", 0))
		effects.arms.titan.stage = int(td.get("stage", 0))
		effects.arms.titan.since = float(td.get("since", 0.0))
		effects.arms.titan.midnight_count = int(td.get("midnight_count", 0))
		effects.arms.titan._girth = float(td.get("girth", 1.0))

	var giant_mass: int = int(data.get("giants_mass", 0))
	if giant_mass > 0:
		effects.arms.giants.feed(giant_mass)
	effects.arms.fury = float(data.get("arms_fury", 0.0))
	chain.longest = int(data.get("chain_longest", 0))
	chain.best_tier = int(data.get("chain_best_tier", 0))

	var rage_var: Variant = data.get("rage", {})
	if rage_var is Dictionary:
		var rd: Dictionary = rage_var as Dictionary
		rage.level = float(rd.get("level", 0.0))
		rage.fired = int(rd.get("fired", 0))
		rage.seconds = float(rd.get("seconds", 0.0))
		rage.peak = float(rd.get("peak", 0.0))
		rage.kills_seen = int(rd.get("kills_seen", 0))
		rage.bites_seen = int(rd.get("bites_seen", 0))

	_rat.grow(minf(1.0, float(level) / float(RIPE)))
	var lead_var: Variant = data.get("lead", {})
	if lead_var is Dictionary:
		var ldata: Dictionary = lead_var as Dictionary
		_rat.max_health = maxf(1.0, float(ldata.get("max_health", _rat.max_health)))
		_rat.health = clampf(float(ldata.get("health", _rat.max_health)), 1.0, _rat.max_health)
		_rat.revivals = int(ldata.get("revivals", _rat.revivals))
		_rat.swallowed = float(ldata.get("swallowed", 0.0))
		var carried_bulk: float = float(ldata.get("bulk", 1.0))
		if carried_bulk > 1.0:
			_rat.set_bulk(carried_bulk)
	effects.apply({})

	var sim: ColonySim = _colony.sim
	# The carried Colony is the whole Colony: no start brood (the Colony spawns it
	# deferred, after this) and none of the new street's own.
	_colony.start_adults = 0
	_colony.start_pups = 0
	for existing_id: int in sim.rat_ids():
		sim.kill_rat(existing_id)
	sim.flush_events()
	var rats_var: Variant = data.get("rats", [])
	var brute_adult_ids: Array[int] = []
	if rats_var is Array:
		var rats_arr: Array = rats_var as Array
		var origin := Vector3(_rat.global_position.x, 0.0, _rat.global_position.z)
		var total_rats: int = maxi(1, rats_arr.size())
		var spread: float = minf(4.5, 0.45 * sqrt(float(total_rats)))
		for k in rats_arr.size():
			var entry: Array = rats_arr[k] as Array
			var is_pup: bool = bool(entry[0])
			var breed: int = int(entry[1])
			var hp: float = float(entry[2])
			var mat: float = float(entry[3])
			var a: float = TAU * float(k) / float(total_rats)
			var r: float = spread * sqrt(float(k + 1) / float(total_rats))
			var raw_pos := origin + Vector3(cos(a) * r, 0.0, sin(a) * r)
			var flat: Vector2 = _colony.nav.resolve_xy(Vector2(raw_pos.x, raw_pos.z))
			var rid: int = sim.add_rat(is_pup, Vector3(flat.x, 0.0, flat.y), breed)
			if rid >= 0:
				sim.set_rat_hp(rid, maxf(0.1, hp))
				if is_pup:
					sim.set_rat_maturity(rid, mat)
				elif breed == effects.breeds.BRUTE:
					brute_adult_ids.append(rid)
	var grown_var: Variant = data.get("grown_counts", [])
	if grown_var is Array:
		var grown_arr: Array = grown_var as Array
		var bi := 0
		for g in range(1, grown_arr.size()):
			var cnt: int = int(grown_arr[g])
			for _m in cnt:
				if bi >= brute_adult_ids.size():
					break
				sim.set_rat_grown(brute_adult_ids[bi], g)
				bi += 1
	sim.relayout()
	_colony._emit_counts_changed()
	director.peak_colony = maxi(director.peak_colony, _colony.adult_count + _colony.pup_count)
	_restoring = false

func _hunt(boss: Node3D) -> void:
	hunts += 1
	if abomination != "" and not sending_escort:
		escort_at = director.elapsed + 12.0
	boss.wander_bounds = Rect2()
	if rites.dress_boss(boss) != "":
		boss.set_meta(&"had_trophy", true)
	boss.beaten.connect(_victory.bind(boss), CONNECT_ONE_SHOT)
	district_def.exterminator_scene = hunters.next(boss.dress_kind())

func call_hunter(kind: String) -> Node3D:
	if not hunters.SCENES.has(kind) or hunters_out() >= 2:
		return null
	district_def.exterminator_scene = hunters.SCENES[kind]
	return _spawner.spawn_exterminator()

## Real Exterminators about (a Journeyman is not one: he gives way to them).
func hunters_out() -> int:
	var n := 0
	for boss: Node in get_tree().get_nodes_in_group("exterminator"):
		n += int(not boss.has_meta("journeyman"))
	return n


## A boss fight is on while any Church encounter is active, a real Exterminator
## lives, or the Archangel (or its seal) stands.
func boss_fight_on() -> bool:
	if church != null and not church.active.is_empty():
		return true
	var tree := get_tree()
	if tree == null:
		return false
	if tree.has_group("archangel") or tree.has_group("archangel_seal"):
		return true
	for boss: Node in tree.get_nodes_in_group("exterminator"):
		if is_instance_valid(boss) and not boss.is_queued_for_deletion() and not boss.has_meta("journeyman") and boss.get("is_beaten") != true:
			return true
	return false


## The Spawner's real Exterminator needs a place a Journeyman holds.
func make_room_for_exterminator() -> void:
	if vigil:
		vigil.dismiss_journeyman()


func _victory(boss: Node3D = null) -> void:
	beaten += 1
	var drop_at := boss.global_position if boss != null and is_instance_valid(boss) else _rat.position
	motes.drop(drop_at, 10.0)
	finds.on_exterminator_beaten(drop_at)
	var has_trophy: bool = boss != null and (boss.has_meta(&"had_trophy") or rites.trophies.any(func(t: RefCounted) -> bool: return t.boss == boss))
	if not has_trophy:
		$HUD.show_bones_drop(RoundDirector.EXTERMINATOR_BONES)
	# The street saw it fall: a wave of plague goes out over the Crowd.
	GameFeel.hitstop(get_tree(), 0.12, 0.10, 2, GameFeel.Stop.BOSS_DEATH)
	GameFeel.shake_camera(get_tree(), 0.5)
	effects.InkEffects.play(get_tree(), &"endless_wave", _rat.position, Vector3.ZERO, 14.0)
	effects.pulse(_rat.position, 14.0, 80.0 * effects.might)
	crowd.rout(16.0)

## The Lead Rat rose from death (the Nest's Revival): the street near it runs.
func _risen() -> void:
	crowd.rout(12.0)

## A violent bite into a big body: red thorns torn out round the Lead Rat's jaws
## (vfx_area.gdshader, maul), larger with the rat and harder with the bite. The mark
## lies on the street, so it is put where the jaws fall on it as the camera sees them.
func _mauled(at: Vector3, strength: float) -> void:
	if figure == null:
		return
	var head: Vector3 = figure.head.global_position
	var face := Vector3(head.x - _rat.global_position.x, 0.0, head.z - _rat.global_position.z)
	if face.length_squared() < 0.0001:
		face = Vector3(at.x - head.x, 0.0, at.z - head.z)
	var grown := clampf(figure.scale.x / 1.26, 1.0, 2.2)
	var jaw := head + face.normalized() * 0.16 * grown - Vector3.UP * 0.10 * grown
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var look := -cam.global_basis.z
		if look.y < -0.1:
			jaw += look * ((0.12 - jaw.y) / look.y)
	var hard := clampf((strength - 0.8) / 0.7, 0.0, 1.0)
	effects.InkEffects.play(get_tree(), &"maul", jaw, face, (1.45 + 0.55 * hard) * grown, hard)

func _loaded(cell: Vector2i, chunk: Chunk) -> void:
	squares.open(self, cell, chunk)
	explored[cell] = true
	if fallen.has(cell):
		_stain(chunk, false)
	elif director and not abbey_ground:
		for i in mini(8 - reinforcement_queue.size(), mini(2, int(director.elapsed / 90))):
			reinforcement_queue.append(cell)
	if motes.magnet == 1.0 and effects.amount("scrap_radius") == 0:
		return
	for item in chunk.get_children():
		if item is Scrap:
			item.pickup_radius = (1.6 + effects.amount("scrap_radius")) * motes.magnet

func _add_reinforcement(chunk: Chunk) -> void:
	var started := Time.get_ticks_usec() if profile_frames else 0
	var person := _spawner.person_scene.instantiate() as Townsperson
	person.position = chunk.origin + Vector3(0, 0, dice.randf_range(1.5, 5.5))
	person.wander_bounds = chunk.bounds
	person.rng_seed = dice.randi()
	_spawner.apply_def(person, _spawner.pick_def(_spawner.vigilance(), true))
	chunk.add_child(person)
	if in_view(person.position, 2.0):
		# On stage nobody appears: they come out of a door.
		var houses: Array[House] = []
		for node: Node in get_tree().get_nodes_in_group("houses"):
			if chunk.bounds.has_point(Vector2(node.door_position.x, node.door_position.z)) and not node.is_dead_house():
				houses.append(node)
		if houses.size():
			person.start_indoors(houses[dice.randi() % houses.size()])
			person._inside_left = dice.randf_range(0.3, 2.5)
	if abomination != "":
		person.get_node("Visual").scale *= 1.25
		person.walk_speed *= 1.22
		person.get_node("Infection").gain_multiplier *= 0.60
	if profile_frames:
		reinforcement_us = Time.get_ticks_usec() - started

func _add_wanderer() -> void:
	if first_night != null:
		return   # the First Night's people are its own (docs/adr/0013)
	if not fallen.has(active.coordinate) and not effects.arms.titan.was_felled(active, active._houses[0].house):
		super()

func _spawn_resident(scene: PackedScene, container: Node3D, house: House, seed_value: int, region := Rect2()) -> void:
	if first_night != null:
		return
	if active and (fallen.has(active.coordinate) or effects.arms.titan.was_felled(active, house)):
		return
	super(scene, container, house, seed_value, region)

func _stain(chunk: Chunk, first: bool) -> void:
	if DisplayServer.get_name() != "headless":
		_ink(chunk)
	if first:
		for group in ["townsfolk", "indoors"]:
			for person in get_tree().get_nodes_in_group(group):
				if coordinate_at(person.global_position) == chunk.coordinate and (person is Townsperson or person.is_in_group("crowd")):
					person.get_node("Infection").bite(1000 if person.is_in_group("crowd") else 100, 0)
		_bring_down(chunk)
	if DisplayServer.get_name() == "headless":
		return
	_gather_crows(chunk)

## The street round a Landmark goes with it.
func _bring_down(chunk: Chunk) -> void:
	for lot in chunk._houses:
		if lot.house and is_instance_valid(lot.house):
			effects.arms.titan.break_house(lot.house, true)
	if DisplayServer.get_name() == "headless":
		return
	GameFeel.shake_camera(get_tree(), 0.5)
	effects.InkEffects.play(get_tree(), &"endless_wave", chunk.origin, Vector3.ZERO, 15.0)

func _ink(chunk: Chunk) -> void:
	var ink := StandardMaterial3D.new()
	ink.albedo_color = Color(0.20, 0.15, 0.13, 0.54)
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for lot in chunk._houses:
		for part in lot.root.find_children("*", "MeshInstance3D", true, false):
			part.material_overlay = ink
	for mesh in chunk.scenery.find_children("*", "MeshInstance3D", true, false):
		mesh.material_overlay = ink

func _gather_crows(chunk: Chunk) -> void:
	var crows := preload("res://scripts/modes/endless/street_crows.gd").new()
	if prey and prey.figures:
		crows.birds = prey.figures.crows
	crows.reduce_motion = UiKit.reduce_motion()
	chunk.add_child(crows)
	crows.base_count = 5
	crows.setup(_k, chunk.bounds, chunk.chunk_seed)
	for i in 8:
		var a := TAU * i / 8
		crows.add_perch(null, chunk.origin + Vector3(cos(a) * 8, 0.15, sin(a) * 8), a)
	crows.populate()

func configure_results(result: Dictionary, info: Dictionary) -> void:
	church.record(result, info)
	info.district_title = "Endless"
	info.area_id = area_id
	info.area_name = str(area_def.get("name", Areas.name_of(area_id)))
	result.stats.merge({"area_id": area_id, "area_name": info.area_name, "abomination": abomination, "distance": roundi(distance), "perks": stacks.duplicate(), "landmarks": fallen.size(), "exterminators": beaten, "chain": chain.longest, "best_second": crowd.best_second})
	info.rows = [{"label": "Distance walked", "value": "%d m" % roundi(distance)}, {"label": "Landmarks fallen", "value": fallen.size()}, {"label": "Exterminators beaten", "value": beaten}]
	info.dead_label = "Death Toll"
	info.rows.append({"label": "Longest Chain", "value": chain.longest})
	info.rows.append({"label": "Most deaths in a second", "value": crowd.best_second})
	result.bones = int(result.bones) + int(int(result.bones) * (Nest.boost("greed") + Nest.boost("curse")))
	info.rows.append({"label": "Bones earned", "value": result.bones})
	info.rows.append({"label": "Perks", "value": ""})
	_fill_perk_summary.call_deferred()

func _fill_perk_summary() -> void:
	# Keep the shared tally and Continue button visible even after a long run.
	for label in $HUD.find_children("*", "Label", true, false):
		if label.text != "Perks" or not label.is_visible_in_tree():
			continue
		var row: Control = label.get_parent()
		row.get_child(-1).hide()
		var list := RichTextLabel.new()
		list.custom_minimum_size = Vector2(280, 68)
		list.add_theme_font_override("normal_font", UiKit.body_font())
		list.add_theme_color_override("default_color", UiKit.INK)
		list.add_theme_font_size_override("normal_font_size", 16)
		list.focus_mode = Control.FOCUS_ALL
		var names := PackedStringArray()
		if abomination != "":
			names.append(Abominations.PAIRS[abomination][2])
		for id in stacks:
			var perk: PerkDef = perks[id]
			if perk.awake(stacks):
				names.append("%s (%s)" % [perk.evolution, perk.title])
			else:
				names.append("%s ×%d" % [perks[id].title, stacks[id]])
		list.text = " · ".join(names) if names.size() else "—"
		row.add_child(list)
		break


## Gives the run its own copy of the page material (the shared one stays
## untouched) and turns on the four-ink pass. Runs before district.gd grabs the
## material in _ready.
## Dev flags (after `--`): --fourth-ink=RRGGBB tries another fourth ink;
## --early-chroma=<0..1> another share of the early street's colour.
func _use_four_inks() -> void:
	var overlay := get_node_or_null("Camera3D/ParchmentOverlay") as MeshInstance3D
	if overlay == null or not overlay.material_override is ShaderMaterial:
		return
	var page := (overlay.material_override as ShaderMaterial).duplicate() as ShaderMaterial
	overlay.material_override = page
	var fourth := FOURTH_INK
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--fourth-ink="):
			fourth = Color(arg.trim_prefix("--fourth-ink="))
	ink_drain = 0.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--ink-drain="):
			ink_drain = clampf(float(arg.trim_prefix("--ink-drain=")), 0.0, 1.0)
	_ink_page = page
	page.set_shader_parameter("palette_mix", ink_drain)
	page.set_shader_parameter("pal_keys", 1.0)
	page.set_shader_parameter("pal_fourth", fourth)
	var early := Ink.EARLY_CHROMA
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--early-chroma="):
			early = clampf(float(arg.trim_prefix("--early-chroma=")), 0.0, 1.0)
	page.set_shader_parameter("early_chroma", early)
	# A weak vignette in the tone: a strong one kept a cream pool fixed on the
	# Lead Rat with tier edges sliding through the town as it moved.
	var edge := 0.06
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--pal-edge="):
			edge = float(arg.trim_prefix("--pal-edge="))
	page.set_shader_parameter("pal_edge", edge)
	EnemyInk.print_on(page)
	tree_exiting.connect(EnemyInk.lift.bind(page))


## Why the woodcut page is not printing this Round's street, or "" while it is.
## The page is the whole look: its overlay stays shown, carries this Round's own
## page material, keeps the four-ink keys on and holds the drain where the dead
## took it. Only the death plate moves it after that (death_plate.gd).
func page_fault() -> String:
	var overlay := get_node_or_null("Camera3D/ParchmentOverlay") as MeshInstance3D
	if overlay == null:
		return "no page overlay"
	if not overlay.is_visible_in_tree():
		return "page hidden"
	if _ink_page == null or overlay.material_override != _ink_page:
		return "page material replaced"
	if _ink_page.shader == null or not _ink_page.shader.resource_path.ends_with("ink/page.gdshader"):
		return "page shader replaced"
	var cam := get_viewport().get_camera_3d()
	if cam != null and (overlay.layers & cam.cull_mask) == 0:
		return "page culled"
	var effect: Variant = _ink_page.get_shader_parameter("effect_mix")
	if effect != null and float(effect) < 0.999:
		return "page effect off"
	if director != null and director.has_ended():
		return ""
	var keys: Variant = _ink_page.get_shader_parameter("pal_keys")
	if keys == null or float(keys) < 0.5:
		return "four-ink keys off"
	var mix: Variant = _ink_page.get_shader_parameter("palette_mix")
	if mix == null or absf(float(mix) - ink_drain) > 0.001:
		return "drain lost"
	return ""


## The dead so far, people and Prey together: what drains the colour.
func deaths() -> int:
	return (director.dead_count if director != null else 0) + prey.eaten


func _drain_colour(delta: float) -> void:
	if _ink_page == null or ink_drain >= 1.0:
		return
	var target := clampf(float(deaths()) / INK_DEATHS, 0.0, 1.0)
	if target > ink_drain:
		ink_drain = move_toward(ink_drain, target, delta * INK_RATE)
		_ink_page.set_shader_parameter("palette_mix", ink_drain)


## Darkens the swarm's fur so the Colony prints in black ink in the four-ink pass.
const SWARM_TINT := Color(0.22, 0.2, 0.19)

func _tint_swarm() -> void:
	for mmi in _colony.find_children("Swarm*", "MultiMeshInstance3D", true, false):
		var fur := (mmi as MultiMeshInstance3D).material_override as ShaderMaterial
		if fur != null:
			fur = fur.duplicate() as ShaderMaterial
			fur.set_shader_parameter("tint", SWARM_TINT)
			fur.set_shader_parameter("ground_throws", true)
			(mmi as MultiMeshInstance3D).material_override = fur
