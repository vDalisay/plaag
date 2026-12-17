## The Colony: every rat of the player, the Lead Rat included. Owns the
## ColonySim (the C++ GDExtension in native/ that simulates up to 6,000
## follower rats and packs their two MultiMeshes), the NavField obstacle grid,
## Hide (deliberate button press at a doorway), Raid, danger-zone cache, and
## Surge targeting.
##
## The seam with the sim is data in, events out: each physics frame step_sim()
## hands the sim the Lead Rat, townsfolk, corpses, houses, danger zones and
## Surge targets, steps it, then applies its events (Bites, deaths, births,
## maturings, meals). Rats are looked up by stable id (sim.rat_ids()).
class_name Colony
extends Node3D

var losses := 0                     # Followers killed, including strikes settled between ticks.
signal changed                           # rat added/removed, Pup matured
## A Breed's Adult Bit someone (the person's instance id, where, the way it went),
## and a Breed's Adult died (docs/adr/0009). Plain rats send neither.
signal breed_bit(breed: int, person: int, at: Vector3, dir: Vector3)
signal breed_died(breed: int, at: Vector3)
signal adult_fell(at: Vector3)
## A Sewer King (a Brute grown by its meals) Fed and grew; `meals` it has grown by.
signal breed_grew(at: Vector3, meals: int)

const Props := preload("res://scripts/town_props.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const BodyField := preload("res://scripts/vfx/body_field.gd")
const GorgeMouth := preload("res://scripts/modes/endless/gorge_mouth.gd")
## While the Lead Rat Feeds the followers round it go for every other body in
## reach (seen in every mode; only a Colony that has learnt to Feed breeds by it).
const FEAST_SEEK := 7.0
const FEAST_LEAD := 10.0
## Only feasting, a follower takes its time over a body.
const FEAST_SLOW := 2.4
const FAR_OFF := Vector3(1e5, 0.0, 0.0)
## An Adult killed this near the Lead Rat stops the world for a blink, at most
## every FELL_GAP s (the longer gap for a big Colony).
const FELL_NEAR := 3.5
const FELL_GAP := Vector2(0.6, 3.0)
const GORE_GAP := 0.16
const RUN_DUST_GAP := 0.09
const RUN_DUST_SPEED := 3.0
const WORLD_MASK := 1
## Deliberate Hide: distance from a door at which the "[E] Hide" prompt appears.
const HIDE_REACH := 2.2
## The door button Raids an occupied house this close to the Lead Rat while Surging.
const RAID_REACH := 8.0
## Minimum time inside before pressing Hide again exits early.
const HIDE_EXIT_GRACE := 0.45
## Hidden at least this long before "everyone inside is infected" auto-ends it.
const HIDE_MIN_TIME := 2.0
const BOT_RAID_RANGE := 12.0
const DANGER_SCAN := 0.1
const ESCAPE_DIRS := 12
const ESCAPE_STEP := 0.35
const ESCAPE_MARGIN := 0.6
## Surge reaches an Exterminator from this far (bigger than surge_radius: he's the big prize).
const SWARM_ENTER := 7.5
## Surge: seconds between target refreshes, the most targets at once, and how
## far past surge_radius a target is kept once taken.
const SURGE_REFRESH := 0.2
const SURGE_MAX_TARGETS := 12
const SURGE_KEEP := 1.5
const SWARM_RING0 := 0.85
const SWARM_RING_GAP := 0.38
const SWARM_SPACING := 0.52
const DANGER_TEST_EVERY := 3.0
## Per physics frame at most this many Bite / death VFX from the sim's events.
const BITE_VFX_CAP := 14
const BITE_MARKS := 4
const DEATH_VFX_CAP := 12
const RAT_SHADER := preload("res://shaders/swarm_rat_vat.gdshader")
const RAT_VAT := preload("res://Assets/characters/swarm_rat/swarm_rat_vat.png")
const RAT_GLB := preload("res://Assets/characters/swarm_rat/swarm_rat.glb")
const RAT_FUR := "res://Assets/characters/swarm_rat/swarm_rat_fur.png"

@export var start_adults := 0
@export var start_pups := 0
@export var pup_maturity := 15.0
@export var feed_time := 1.5
@export var breed_cooldown := 1.0
@export var pup_feed_bonus := 5.0
@export var extra_pups_per_feed := 0
@export var feed_seek_radius := 3.0
## Followers only seek corpses to Feed on once "unlock_colony_feed" is on
## (--dev); until then only the Lead Rat Feeds.
@export var colony_feed := false
@export var feed_lead_radius := 7.0
@export var speed_factor := 1.15
@export var bite_range := 1.6
@export var bite_cooldown := 1.2
@export var bite_chunk := 3.0
@export var bite_rate_bonus := 0.5
@export var hide_duration := 6.0
@export var hide_cooldown := 3.0
@export var raid_size := 3
@export var raid_duration := 4.0
@export var raid_cooldown := 10.0

## Health pools: Adults take `rat_health` damage to kill, Pups their smaller
## `pup_health` (a matured Pup grows into the rest). No healing.
@export var rat_health := 3.0
@export var pup_health := 1.0

## Surge (hold the surge button): adults break off and hunt townsfolk within
## this radius of the Lead Rat; released, they huddle in close behind.
@export var surge_radius := 6.0
## Hunting rats run this much faster than the follow pace (they outrun fleeing folk).
@export var surge_speed_mult := 1.25
## The Rat Bell (an Endless Find): for `bell_left` seconds the whole Colony
## Surges without the button, this much further and this much faster.
const BELL_REACH := 1.5
const BELL_SPEED := 1.2
var bell_left := 0.0
## Rage (Endless): the round's Rage meter (scripts/modes/endless/rage.gd), or
## null. While it burns every Adult runs faster, Bites harder and Bites again
## sooner; _sync_params reads its multipliers each frame.
var rage: Node = null
## What _sync_params last handed the sim (read by the checks and the probe).
var synced_speed := 0.0
var synced_chunk := 0.0
var synced_cooldown := 0.0
## Colony Bites that landed (on townsfolk, Prey and hidden occupants), all run.
var bites_landed := 0

## The Follow's feel (stream, pool, momentum, crowding). Defaults live in
## data/colony/follow_tuning.tres; F7 in a dev build tunes them live.
@export var follow_tuning: FollowTuning = preload("res://data/colony/follow_tuning.tres")
## Sheltered Brood (Run stat pup_shelter): Pups travel inside the stream,
## ringed by Adults, and pool in the middle, instead of trailing at the tail.
var pup_shelter := false

## State read by the HUD & WorldOverlay.
var hide_unlocked: bool
var raid_unlocked: bool
var is_hidden: bool
var hidden_time_left: float
var raid_cooldown_left: float
var raiders_inside: int
var hide_cooldown_left := 0.0
var hide_house: House
var hides := 0
var raids := 0

var adult_count: int
var pup_count: int
var births := 0
var maturings := 0
var deaths := 0
## Corpse Gorging frenzy intensity (0..1) driving the page vignette and camera easing.
var gorge_intensity := 0.0
var frenzy_left := 0.0

var props := Props.new(41)
var lead: Node3D
var heading := Vector3(1, 0, 0)
var gather := 1.0
var nav: NavField
var _base_nav: NavField
var _dynamic_nav: NavField
var _dynamic_blockers: Dictionary = {}
var sim: ColonySim
var debug_print := false

var _hide_time := 0.0
var _hide_full := false
var _rings := {}
var _zones: Array[Node3D] = []
var _zone_center := PackedVector3Array()
var _zone_radius := PackedFloat32Array()
var _zone_time := PackedFloat32Array()
var _has_persistent_zone := false
var _scan_left := 0.0
## True while the Lead Rat holds Surge (and is out, alive).
var surging := false
## Surge targets in stable slots (null = free); ColonySim indexes rats into it.
var surge_targets: Array[Node3D] = []
var _surge_refresh_left := 0.0
## Debug: seconds spent Surging and Surges begun this Round.
var surge_time := 0.0
var measure_native_step := false
var native_step_total_us := 0
var target_snapshot_total_us := 0
var surges := 0
var _dust_left := 0.0
var _adult_mmi: MultiMeshInstance3D
var _pup_mmi: MultiMeshInstance3D
## The Breeds' Adults, one batch each (Bloaters, Plague-bearers, Sewer Brutes,
## Runners), when this Colony draws them apart (_breed_looks()).
var _breed_mmis: Array[MultiMeshInstance3D] = []
## Each Breed's Bite as a multiple of the plain one's (PLAIN first).
var breed_bite := PackedFloat32Array([1.0, 1.0, 1.0, 1.0, 1.0])
## Sewer Kings: what each meal a Brute has grown by adds to its Bite, and the
## meals of the rat whose Bite breed_bit is sending now.
var grown_bite := 0.0
var bit_grown := 0
var _bite_vfx_used := 0
var _death_vfx_used := 0
## Infection handles persist across snapshots and leave with their component.
var _folk_infs := {}
var _targets := TownTargets.new()
## Houses the sim knows (Hidden in or Raided), sent to it each frame.
var _sim_houses: Array[House] = []
var _house_handles := PackedInt64Array()
var _house_doors := PackedVector3Array()
var _house_normals := PackedVector3Array()
var _house_living := PackedInt32Array()
var _zone_data := PackedFloat32Array()
var _empty_zones := PackedFloat32Array()
var _surge_targets_buf := PackedVector3Array()
var _zones_sent := false
var _lead_cached: Node3D
var _lead_rat: LeadRat
## Where the dead lie, for rats to climb over (null without a screen).
var body_field: BodyField
var _mouth: GorgeMouth
var _fell_left := 0.0
var _gore_left := 0.0
var _devour_left := 0.0


func _ready() -> void:
	add_to_group("colony")
	if nav == null:
		nav = NavField.new()
	_ensure_sim()
	_spawn_start.call_deferred()
	# The F7 Follow tuner, in dev builds only (never in an exported release).
	if OS.is_debug_build() and DisplayServer.get_name() != "headless":
		add_child(FollowTuner.new(self))


## Called by District right after static geometry is built so thousands of rats
## share one O(1) obstacle SDF and flow field.
func setup_nav(rect: Rect2, blockers: Array[Dictionary]) -> void:
	if nav == null:
		nav = NavField.new()
	nav.bake(rect, blockers)
	install_nav(nav)


func install_nav(field: NavField) -> void:
	_base_nav = field
	_dynamic_nav = null
	nav = field
	if not _dynamic_blockers.is_empty():
		_refresh_dynamic_nav(false)
	_ensure_sim()
	sim.set_nav_grid_from_native(nav.ops)
	var rect := nav.bounds
	var area := AABB(Vector3(rect.position.x - 3, -4, rect.position.y - 3), Vector3(rect.size.x + 6, 12, rect.size.y + 6))
	for mmi in swarm_batches():
		mmi.custom_aabb = area
		mmi.multimesh.custom_aabb = area


## Registers dynamic obstacle blockers (e.g., Gravedigger Captain trenches)
## overlaid on the baked NavField without touching static chunk geometry.
func set_dynamic_blockers(owner_id: int, blockers: Array[Dictionary]) -> void:
	if blockers.is_empty():
		clear_dynamic_blockers(owner_id)
		return
	var copy: Array[Dictionary] = []
	for b: Dictionary in blockers:
		copy.append(b)
	_dynamic_blockers[owner_id] = copy
	_refresh_dynamic_nav()


func clear_dynamic_blockers(owner_id: int) -> void:
	if not _dynamic_blockers.has(owner_id):
		return
	_dynamic_blockers.erase(owner_id)
	_refresh_dynamic_nav()


func _refresh_dynamic_nav(send := true) -> void:
	if _base_nav == null or _base_nav.w_cols == 0:
		return
	if _dynamic_nav == null:
		_dynamic_nav = _base_nav.clone()
	_dynamic_nav.replace_blockers(_base_nav, _dynamic_blockers)
	nav = _base_nav if _dynamic_blockers.is_empty() else _dynamic_nav
	if send and sim != null:
		sim.set_nav_grid_from_native(nav.ops, true)


# ---------------------------------------------------------------------- the sim
## Creates the ColonySim and its two rat MultiMeshes (Adults, Pups) once.
func _ensure_sim() -> void:
	if sim != null:
		return
	sim = ColonySim.new()
	if DisplayServer.get_name() != "headless":
		body_field = BodyField.new()
	_sync_params()
	sim.configure({
		"swarm_ring0": SWARM_RING0, "swarm_ring_gap": SWARM_RING_GAP, "swarm_spacing": SWARM_SPACING,
		"coat_light": Ink.BROWN_LIGHT, "coat_cream": Ink.CREAM, "coat_brown": Ink.BROWN,
		"coat_dark": Ink.BROWN_DARK, "hurt_red": Color(0.72, 0.16, 0.11),
	})
	var looks := _swarm_looks()
	_adult_mmi = _rat_multimesh("SwarmAdults", looks[0], looks[1])
	_pup_mmi = _rat_multimesh("SwarmPups", looks[2], looks[3])
	sim.set_multimeshes(_adult_mmi.multimesh, _pup_mmi.multimesh)
	var breeds := _breed_looks()
	if breeds.size() == 8:
		for k in 4:
			_breed_mmis.append(_rat_multimesh("Swarm" + BREED_BATCHES[k], breeds[2 * k], breeds[2 * k + 1]))
		sim.set_breed_multimeshes(_breed_mmis.map(func(m: MultiMeshInstance3D) -> MultiMesh: return m.multimesh))
	if nav != null and nav.w_cols > 0:
		sim.set_nav_grid_from_native(nav.ops)


const BREED_BATCHES := ["Bloaters", "PlagueBearers", "SewerBrutes", "Runners"]


## The Breeds' looks, [mesh, material] for each of the four in turn; empty draws
## their Adults with the plain ones.
func _breed_looks() -> Array:
	return []


## Every batch the sim draws: the Adults, each Breed's, then the Pups.
func swarm_batches() -> Array[MultiMeshInstance3D]:
	var out: Array[MultiMeshInstance3D] = [_adult_mmi]
	out.append_array(_breed_mmis)
	out.append(_pup_mmi)
	return out


## Shows the swarm, or hides it and stops the sim packing it (the Living Tide
## prints the Colony itself meanwhile).
func show_swarm(shown: bool) -> void:
	for mmi in swarm_batches():
		mmi.visible = shown
	if shown:
		sim.set_multimeshes(_adult_mmi.multimesh, _pup_mmi.multimesh)
		if not _breed_mmis.is_empty():
			sim.set_breed_multimeshes(_breed_mmis.map(func(m: MultiMeshInstance3D) -> MultiMesh: return m.multimesh))
	else:
		sim.set_multimeshes(null, null)
		sim.set_breed_multimeshes([])


## The two batches' looks: [the Adults' mesh, their material, the Pups' mesh, theirs].
func _swarm_looks() -> Array:
	var mesh := _rat_mesh()
	var mat := ShaderMaterial.new()
	mat.shader = RAT_SHADER
	mat.set_shader_parameter("run_offsets", RAT_VAT)
	_lay_bodies(mat)
	if ResourceLoader.exists(RAT_FUR):
		mat.set_shader_parameter("albedo_texture", load(RAT_FUR))
	return [mesh, mat, mesh, mat]


## Where the dead lie, for a rat's material to climb over them.
func _lay_bodies(mat: ShaderMaterial) -> void:
	if body_field != null:
		mat.set_shader_parameter("body_field", body_field.texture)
		mat.set_shader_parameter("body_span", BodyField.SPAN)
		mat.set_shader_parameter("body_most", BodyField.MOST)


func _rat_multimesh(node_name: String, mesh: Mesh, mat: Material) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.custom_aabb = AABB(Vector3(-120, -4, -120), Vector3(240, 12, 240))
	add_child(mmi)
	return mmi


static func _rat_mesh() -> ArrayMesh:
	var source := RAT_GLB.instantiate()
	var mi := source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var mesh := mi.mesh as ArrayMesh
	source.free()
	return mesh


# Stats can be written directly (including the live Follow tuner). Compare
# their values before a step or birth, without rebuilding configure dictionaries.
var _last_stats: Array = []
var _last_follow: Array = []
var _stats_init := false
var _ls_pup_maturity := 0.0
var _ls_feed_time := 0.0
var _ls_breed_cooldown := 0.0
var _ls_pup_feed_bonus := 0.0
var _ls_extra_pups := 0
var _ls_feed_seek := 0.0
var _ls_colony_feed := false
var _ls_feed_lead := 0.0
var _ls_speed := 0.0
var _ls_bite_range := 0.0
var _ls_cooldown := 0.0
var _ls_chunk := 0.0
var _ls_rate_bonus := 0.0
var _ls_rat_hp := 0.0
var _ls_pup_hp := 0.0
var _ls_surge_range := 0.0
var _ls_surge_speed := 0.0
var _ls_bell := false
var _ls_bite_scale := 0.0
var _ls_pup_shelter := false
var _ls_feast := false
var _ls_pups_alone := false
var _follow_init := false
var _lf_state: Array = []
var _lf_tuning: FollowTuning
var _lf_spacing := 0.0
var _lf_sep := 0.0
var _lf_align := 0.0
var _lf_coh := 0.0
var _lf_sw := 0.0
var _lf_sl := 0.0
var _lf_pack := 0.0
var _lf_acc := 0.0
var _lf_turn := 0.0
var _lf_rip := 0.0
var _lf_look := 0.0
var _lf_ps := 0.0
var _lf_pc := 0.0
var _lf_ds := 0.0


var _stats_run: Node
var _spawn_maturity := -1.0
var _spawn_health := -1.0
var _spawn_pup_health := -1.0


# add_rat reads only these four live tuning values. Keep a mid-step Perk or
# Rage transition effective for the very next birth without rebuilding both
# tuning arrays on every payout.
func _check_spawn_params() -> void:
	if pup_maturity != _spawn_maturity or rat_health != _spawn_health or pup_health != _spawn_pup_health \
			or bite_cooldown * rage_mult("cooldown") != synced_cooldown:
		_sync_params()


func _sync_params() -> void:
	var measured_at := Time.get_ticks_usec() if PerfCounters.on else 0
	_sync_params_now()
	if PerfCounters.on:
		PerfCounters.add(&"sync_us", Time.get_ticks_usec() - measured_at)
		PerfCounters.add(&"sync_calls", 1000)

func _sync_params_now() -> void:
	if not is_instance_valid(_stats_run) and is_inside_tree():
		_stats_run = get_node_or_null("/root/Run")
	var bite_scale := 0.0
	if is_instance_valid(_stats_run) and _stats_run.has_method("stat"):
		bite_scale = float(_stats_run.call("stat", "swarm_bite_scale"))
	_spawn_maturity = pup_maturity
	_spawn_health = rat_health
	_spawn_pup_health = pup_health
	var feast := is_feasting()
	synced_speed = speed_factor * rage_mult("speed") * _pace()
	synced_chunk = bite_chunk * rage_mult("bite")
	synced_cooldown = bite_cooldown * rage_mult("cooldown")
	var sr := surge_range()
	var bell := bell_left > 0.0
	var pups_alone := _pups_feed_alone()
	_sync_follow()
	if _stats_init \
			and pup_maturity == _ls_pup_maturity and feed_time == _ls_feed_time \
			and breed_cooldown == _ls_breed_cooldown and pup_feed_bonus == _ls_pup_feed_bonus \
			and extra_pups_per_feed == _ls_extra_pups and feed_seek_radius == _ls_feed_seek \
			and colony_feed == _ls_colony_feed and feed_lead_radius == _ls_feed_lead \
			and synced_speed == _ls_speed and bite_range == _ls_bite_range \
			and synced_cooldown == _ls_cooldown and synced_chunk == _ls_chunk \
			and bite_rate_bonus == _ls_rate_bonus and rat_health == _ls_rat_hp \
			and pup_health == _ls_pup_hp and sr == _ls_surge_range \
			and surge_speed_mult == _ls_surge_speed and bell == _ls_bell \
			and bite_scale == _ls_bite_scale and pup_shelter == _ls_pup_shelter \
			and feast == _ls_feast and pups_alone == _ls_pups_alone:
		return
	_stats_init = true
	_ls_pup_maturity = pup_maturity
	_ls_feed_time = feed_time
	_ls_breed_cooldown = breed_cooldown
	_ls_pup_feed_bonus = pup_feed_bonus
	_ls_extra_pups = extra_pups_per_feed
	_ls_feed_seek = feed_seek_radius
	_ls_colony_feed = colony_feed
	_ls_feed_lead = feed_lead_radius
	_ls_speed = synced_speed
	_ls_bite_range = bite_range
	_ls_cooldown = synced_cooldown
	_ls_chunk = synced_chunk
	_ls_rate_bonus = bite_rate_bonus
	_ls_rat_hp = rat_health
	_ls_pup_hp = pup_health
	_ls_surge_range = sr
	_ls_surge_speed = surge_speed_mult
	_ls_bell = bell
	_ls_bite_scale = bite_scale
	_ls_pup_shelter = pup_shelter
	_ls_feast = feast
	_ls_pups_alone = pups_alone
	var params := {
		"pup_maturity": pup_maturity, "feed_time": feed_time * (FEAST_SLOW if feast and not colony_feed else 1.0), "breed_cooldown": breed_cooldown,
		"pup_feed_bonus": pup_feed_bonus if colony_feed else 0.0, "extra_pups_per_feed": extra_pups_per_feed,
		"feed_seek_radius": maxf(feed_seek_radius, FEAST_SEEK) if feast else feed_seek_radius, "colony_feed": colony_feed or feast,
		"feed_lead_radius": maxf(feed_lead_radius, FEAST_LEAD) if feast else feed_lead_radius,
		"speed_factor": synced_speed, "bite_range": bite_range, "bite_cooldown": synced_cooldown,
		"bite_chunk": synced_chunk, "bite_rate_bonus": bite_rate_bonus,
		"rat_health": rat_health, "pup_health": pup_health,
		"surge_radius": sr, "surge_speed_mult": surge_speed_mult * (BELL_SPEED if bell else 1.0),
		"swarm_bite_scale": bite_scale, "pup_shelter": pup_shelter,
	}
	_adjust_feeding(params)
	sim.configure(params)


func _pace() -> float:
	return 1.0


func _pups_feed_alone() -> bool:
	return false


func _adjust_feeding(_params: Dictionary) -> void:
	pass


func _follow_state() -> Array:
	return []


func _follow(_params: Dictionary) -> void:
	pass


func _sync_follow() -> void:
	var state := _follow_state()
	var t := follow_tuning
	var same := _follow_init and state == _lf_state and t == _lf_tuning
	if same and t != null:
		same = t.spacing == _lf_spacing and t.separation == _lf_sep and t.alignment == _lf_align \
			and t.cohesion == _lf_coh and t.stream_width == _lf_sw and t.stream_length == _lf_sl \
			and t.packing == _lf_pack and t.acceleration == _lf_acc and t.turn_rate == _lf_turn \
			and t.ripple == _lf_rip and t.lookahead == _lf_look and t.pool_spacing == _lf_ps \
			and t.pool_churn == _lf_pc and t.drain_speed == _lf_ds
	if same:
		return
	_follow_init = true
	_lf_state = state
	_lf_tuning = t
	if t != null:
		_lf_spacing = t.spacing
		_lf_sep = t.separation
		_lf_align = t.alignment
		_lf_coh = t.cohesion
		_lf_sw = t.stream_width
		_lf_sl = t.stream_length
		_lf_pack = t.packing
		_lf_acc = t.acceleration
		_lf_turn = t.turn_rate
		_lf_rip = t.ripple
		_lf_look = t.lookahead
		_lf_ps = t.pool_spacing
		_lf_pc = t.pool_churn
		_lf_ds = t.drain_speed
	var params := t.to_params() if t else {}
	_follow(params)
	sim.configure(params)


## Rage's multiplier for "speed", "bite" or "cooldown" (1.0 when not raging).
func rage_mult(key: String) -> float:
	if rage == null or not is_instance_valid(rage) or not rage.has_method("mult"):
		return 1.0
	return float(rage.call("mult", key))


## The Lead Rat is at a body (or has only just swallowed one).
func is_feasting() -> bool:
	if lead == null or not is_instance_valid(lead):
		return false
	if lead != _lead_cached:
		_lead_cached = lead
		_lead_rat = lead as LeadRat
	if _lead_rat != null:
		return _lead_rat.gorging()
	return lead.has_method("gorging") and bool(lead.call("gorging"))


## One sim frame: inputs in, step, events out. The Colony's _physics_process
## calls it; tests may call it directly.
func step_sim(delta: float) -> void:
	if body_field != null:
		body_field.update(delta)
	_bite_vfx_used = 0
	_death_vfx_used = 0
	_sync_params()
	var max_speed := 6.0
	var lead_velocity := Vector3.ZERO
	if _lead_ok():
		if lead != _lead_cached:
			_lead_cached = lead
			_lead_rat = lead as LeadRat
		if _lead_rat != null:
			max_speed = _lead_rat.max_speed
			var lv3 := _lead_rat.velocity
			lead_velocity = Vector3(lv3.x, 0.0, lv3.z)
		else:
			max_speed = float(lead.get("max_speed"))
			var v: Variant = lead.get("velocity")
			if v is Vector3:
				lead_velocity = Vector3(v.x, 0.0, v.z)
	sim.set_lead(lead_position(), lead_velocity, max_speed, frenzy_mult())
	_send_surge()
	if sim.rat_count() > 0:
		_send_houses()
		_send_zones()
		# The Follow, flow field and neighbour pass need no street targets.
		# Sample the live scene while they run, then join before moving or biting.
		var before := Time.get_ticks_usec() if measure_native_step else 0
		sim.begin_step(delta, _targets, PerfCounters.on)
		var launched := Time.get_ticks_usec() if measure_native_step else 0
		_targets.sample_tree(get_tree(), _find_infection)
		if measure_native_step:
			target_snapshot_total_us += Time.get_ticks_usec() - launched
		var corpses_at := Time.get_ticks_usec() if PerfCounters.on else 0
		_send_corpses()
		if PerfCounters.on:
			PerfCounters.add(&"corpses_us", Time.get_ticks_usec() - corpses_at)
		var joining := Time.get_ticks_usec() if measure_native_step else 0
		var waited := sim.finish_step()
		if measure_native_step:
			var end := Time.get_ticks_usec()
			native_step_total_us += launched - before + end - joining
			if PerfCounters.on:
				PerfCounters.add(&"step_wall_us", end - before)
				PerfCounters.add(&"finish_us", end - joining)
				PerfCounters.add(&"worker_us", sim.last_prepare_us())
				PerfCounters.add(&"wait_us", waited)
	else:
		sim.step(delta)
	if _apply_sim_events():
		_emit_counts_changed()


func _send_surge() -> void:
	if surging:
		var n := surge_targets.size()
		_surge_targets_buf.resize(n)
		for k in n:
			var t := surge_targets[k]
			var ok := t != null and is_instance_valid(t) and t.is_inside_tree()
			_surge_targets_buf[k] = t.global_position if ok else Vector3.INF
	elif not _surge_targets_buf.is_empty():
		_surge_targets_buf.clear()
	sim.set_surge(surging, _surge_targets_buf)


func _find_infection(person: Node3D) -> InfectionComponent:
	var inf := person.get_node_or_null("Infection") as InfectionComponent
	if inf != null:
		var id := person.get_instance_id()
		_folk_infs[id] = inf
		inf.tree_exiting.connect(_forget_infection.bind(id), CONNECT_ONE_SHOT)
	return inf


func _forget_infection(id: int) -> void:
	_targets.forget(id)
	_folk_infs.erase(id)


func _send_corpses() -> void:
	var taken: Variant = null
	if _lead_ok():
		if lead != _lead_cached:
			_lead_cached = lead
			_lead_rat = lead as LeadRat
		taken = _lead_rat.feeding_corpse if _lead_rat != null else lead.get("feeding_corpse")
	var turn := Engine.get_physics_frames() % 3 if is_feasting() else -1
	_targets.sample_corpses(get_tree(), taken if is_instance_valid(taken) else null, turn)


func _send_houses() -> void:
	for k in range(_sim_houses.size() - 1, -1, -1):
		if not is_instance_valid(_sim_houses[k]):
			_sim_houses.remove_at(k)
	var count := _sim_houses.size()
	_house_handles.resize(count)
	_house_doors.resize(count)
	_house_normals.resize(count)
	_house_living.resize(count)
	for i in count:
		var h := _sim_houses[i]
		_house_handles[i] = h.get_instance_id()
		_house_doors[i] = h.door_position
		_house_normals[i] = h.door_normal
		_house_living[i] = h.living_occupant_count()
	sim.set_houses(_house_handles, _house_doors, _house_normals, _house_living)


## Danger zones: the 10 Hz cull cache plus each zone's live shape, 13 floats each.
func _send_zones() -> void:
	var count := _zones.size()
	if count == 0:
		if _zones_sent:
			sim.set_danger_zones(_empty_zones)
			_zones_sent = false
		return
	_zone_data.resize(count * 13)
	for i in count:
		var z := _zones[i]
		var active := is_instance_valid(z) and z.is_in_group("danger_zones")
		var c := _zone_center[i]
		var r := _zone_radius[i]
		var live_c := c
		var live_r := r
		var half := 0.0
		var dir := Vector3.FORWARD
		var feet := 0.0
		var lane := 0.0
		var dz := z as DangerZone if active else null
		if dz != null:
			live_c = dz.danger_center
			live_r = dz.danger_radius
			half = dz.arc_half
			dir = dz.arc_dir
			feet = dz.arc_feet
			lane = dz.lane_half_width
		var base := i * 13
		_zone_data[base] = c.x
		_zone_data[base + 1] = c.z
		_zone_data[base + 2] = r
		_zone_data[base + 3] = 1.0 if active else 0.0
		_zone_data[base + 4] = live_c.x
		_zone_data[base + 5] = live_c.z
		_zone_data[base + 6] = live_r
		_zone_data[base + 7] = half
		_zone_data[base + 8] = dir.x
		_zone_data[base + 9] = dir.y
		_zone_data[base + 10] = dir.z
		_zone_data[base + 11] = feet
		_zone_data[base + 12] = lane
	sim.set_danger_zones(_zone_data)
	_zones_sent = true


func _track_house(h: House) -> void:
	if not _sim_houses.has(h):
		_sim_houses.append(h)


func _landed(breed: int, person: int, at: Vector3, dir: Vector3, bitten: float) -> void:
	var tree := get_tree()
	bites_landed += 1
	if breed != 0:
		breed_bit.emit(breed, person, at, dir)
	bit_grown = 0
	if _bite_vfx_used < BITE_VFX_CAP:
		_bite_vfx_used += 1
		Vfx.play(tree, &"bite", at, dir, bitten / 3.0)
		if _bite_vfx_used < BITE_MARKS:
			Vfx.play(tree, &"bitten", at + Vector3(0.0, 0.0, -0.5), Vector3.ZERO, 1.0)


## Applies the sim's queued events; true when the rat counts changed.
func _apply_sim_events() -> bool:
	if not sim.has_events():
		return false
	var ev := sim.flush_events()
	var tree := get_tree()
	var chunk: float = ev["bite_chunk"]
	var rate: float = ev["bite_rate"]
	if not (ev["bite_folk"] as PackedInt64Array).is_empty():
		var started := Time.get_ticks_usec() if PerfCounters.on else 0
		_targets.apply_bites(self, ev, _folk_infs)
		if PerfCounters.on:
			PerfCounters.add(&"bites_us", Time.get_ticks_usec() - started)
	for handle: int in ev["house_bites"]:
		var h := instance_from_id(handle) as House
		if h == null:
			continue
		var living := h.living_occupants()
		if living.is_empty():
			continue
		var target := living[randi() % living.size()]
		var inf := target.get_node_or_null("Infection") as InfectionComponent
		if inf != null and not inf.is_dead():
			inf.bite(chunk, rate)
			bites_landed += 1
			h.show_bite()
	for handle: int in ev["meals"]:
		var corpse := instance_from_id(handle) as Node3D
		# The Colony gnaws every body it reaches away.
		if corpse != null:
			Colony.take_meal(corpse)
	var grew: PackedVector3Array = ev.get("grew", PackedVector3Array())
	for g: Vector3 in grew:
		breed_grew.emit(Vector3(g.x, 0.0, g.z), int(g.y))
	for p: Vector3 in ev["maturings"]:
		maturings += 1
		if maturings % 3 == 1 or sim.rat_count() < 80:
			Vfx.play(tree, &"pup_mature", p)
	var dead: PackedVector3Array = ev["deaths"]
	if not dead.is_empty():
		losses += dead.size()
		var dead_pup: PackedByteArray = ev["death_was_pup"]
		var dead_breed: PackedByteArray = ev.get("death_breed", PackedByteArray())
		var burst_node: Node = tree.get_first_node_in_group("rat_burst")
		for k in dead.size():
			deaths += 1
			if k < dead_breed.size() and dead_breed[k] != 0:
				breed_died.emit(int(dead_breed[k]), dead[k])
			# Silent teleports (e.g. Glutton feeding at 1e5) do not burst in the street.
			if absf(dead[k].x) < 50000.0 and absf(dead[k].z) < 50000.0:
				if dead_pup[k] == 0:
					adult_fell.emit(dead[k])
				if burst_node != null:
					burst_node.call("burst", dead[k], 0.72 if dead_pup[k] != 0 else 1.0)
				elif _death_vfx_used < DEATH_VFX_CAP:
					_death_vfx_used += 1
					Vfx.play(tree, &"rat_splat", dead[k], Vector3.ZERO, 0.65 if dead_pup[k] != 0 else 0.95)
			if dead_pup[k] == 0 and _fell_left <= 0.0 and _lead_ok() and dead[k].distance_squared_to(lead_position()) < FELL_NEAR * FELL_NEAR:
				_fell_left = lerpf(FELL_GAP.x, FELL_GAP.y, clampf(adult_count / 150.0, 0.0, 1.0))
				GameFeel.hitstop(tree, 0.035, 0.12, 0)
				Vfx.play(tree, &"fell", dead[k])
	if colony_feed:
		for p: Vector3 in ev["births"]:
			spawn_pup(p)
	return bool(ev["counts_changed"]) or not dead.is_empty()


func _physics_process(delta: float) -> void:
	if not _lead_ok():
		return
	_update_hide(delta)
	_update_raid(delta)
	_scan_left -= delta
	if _scan_left <= 0.0:
		_scan_left = DANGER_SCAN
		_refresh_zones()
	_update_surge(delta)
	_update_run_dust(delta)
	if lead != _lead_cached:
		_lead_cached = lead
		_lead_rat = lead as LeadRat
	var lv: Vector3 = _lead_rat.velocity if _lead_rat != null else lead.get("velocity")
	lv.y = 0.0
	var speed := lv.length()
	if speed > 0.6:
		var want := lv / speed
		if heading.dot(want) < -0.999:
			# slerp has no axis for opposite vectors: turn a hair off-line first.
			want = (want + heading.cross(Vector3.UP) * 0.01).normalized()
		heading = heading.slerp(want, 1.0 - exp(-3.5 * delta)).normalized()
	gather = move_toward(gather, 1.0 if speed < 0.8 else 0.0, delta * (1.2 if speed < 0.8 else 3.0))
	step_sim(delta)
	_update_gorging(delta)


func frenzy_mult() -> float:
	if frenzy_left <= 0.0:
		return 1.0
	var run := get_node_or_null("/root/Run")
	if run != null and run.has_method("stat"):
		return maxf(1.0, float(run.call("stat", "frenzy_mult")))
	return 1.4


func _update_gorging(delta: float) -> void:
	if frenzy_left > 0.0:
		frenzy_left = maxf(0.0, frenzy_left - delta)
	_fell_left -= delta
	_gore_left -= delta
	_devour_left -= delta
	var lead_feed := is_feasting()
	var feeders := sim.active_feeders() + (1 if lead_feed else 0)
	# Only the Lead's current meal decides whether jaws and camera zoom
	# belong here. A crowd eating nearby cannot promote ordinary prey.
	var major: bool = lead_feed and (_lead_rat.major_meal if _lead_rat != null else lead.get("major_meal") == true)
	var want := 0.0
	if major:
		want = 1.0
	elif lead_feed:
		want = 0.18
	elif feeders > 0:
		want = minf(0.16, 0.08 + feeders * 0.008)
	var rate := 6.5 if want > gorge_intensity else 7.0
	gorge_intensity = lerpf(gorge_intensity, want, 1.0 - exp(-rate * delta))
	if gorge_intensity < 0.005:
		gorge_intensity = 0.0
	if feeders > 1 and major and _gore_left <= 0.0:
		_gore_left = GORE_GAP
		_spray_feeder()
	if is_inside_tree() and DisplayServer.get_name() != "headless":
		_show_mouth(delta, lead_feed, major)


## Blood off one of the bodies being eaten near the Lead Rat.
func _spray_feeder() -> void:
	var at := lead_position()
	var near: Array[Node3D] = []
	for n in get_tree().get_nodes_in_group(&"corpses"):
		var c := n as Node3D
		if c != null and c != lead.get("feeding_corpse") and c.global_position.distance_squared_to(at) < FEAST_LEAD * FEAST_LEAD \
				and sim.feed_progress(c.get_instance_id()) > 0.0:
			near.append(c)
	if not near.is_empty():
		var body: Node3D = near.pick_random()
		Vfx.play(get_tree(), &"gore", body.global_position, Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU), 0.8)


func _show_mouth(delta: float, feeding: bool, major: bool) -> void:
	if _mouth == null:
		if gorge_intensity < 0.02 and not _lead_ok():
			return
		var sheet := CanvasLayer.new()
		sheet.name = "GorgeMouth"
		sheet.layer = 0
		add_child(sheet)
		_mouth = GorgeMouth.new()
		sheet.add_child(_mouth)
	_mouth.feed(feeding, major, gorge_intensity, delta)


## One bite of the Lead Rat's meal: the mouth snaps, the view jolts, the body bleeds.
func on_lead_tore(at: Vector3, pull: Vector3) -> void:
	if _mouth != null:
		_mouth.bite()
	if not _lead_ok() or lead.get("major_meal") != true:
		Vfx.play(get_tree(), &"bite", at, pull, 0.55)
		return
	Vfx.play(get_tree(), &"gore", at, pull, 1.5)
	GameFeel.shake_camera(get_tree(), lerpf(0.10, 0.22, gorge_intensity))
	GameFeel.punch_camera(get_tree(), pull, 0.20)
	var cam := get_viewport().get_camera_3d()
	if cam != null and cam.has_method("lunge"):
		cam.call("lunge", 1.1)


## A mouthful in passing: blood, and nothing the view feels.
func on_lead_snatched(at: Vector3, way: Vector3) -> void:
	Vfx.play(get_tree(), &"gore", at, way, 0.7)


## The Lead Rat is hit. The page shows the edge facing the blow in WorldOverlay,
## so the Colony has nothing to draw.
func on_lead_wounded() -> void:
	pass


## Called by Townsperson when a corpse's last meal is devoured: climax crunch + Ravenous Frenzy.
func on_corpse_consumed(pos: Vector3) -> void:
	if not is_inside_tree():
		return
	if gorge_intensity > 0.3 and _devour_left <= 0.0 and is_feasting() and lead.get("major_meal") == true and pos.distance_squared_to(lead_position()) < 6.0:
		_devour_left = 0.6
		GameFeel.hitstop(get_tree(), 0.05, 0.10, 1)
		GameFeel.shake_camera(get_tree(), 0.30)
		if _mouth != null:
			_mouth.bite()
	Vfx.play(get_tree(), &"gnawed", pos, Vector3.ZERO, 1.0)
	var run := get_node_or_null("/root/Run")
	if run != null and run.has_method("stat"):
		var fdur := float(run.call("stat", "frenzy_duration"))
		if fdur > 0.0:
			frenzy_left = maxf(frenzy_left, fdur)


## Adds an Adult near `pos` with a pop; returns its rat id (-1 at MAX_RATS).
func spawn_adult_at(pos: Vector3) -> int:
	_check_spawn_params()
	var id := sim.add_rat(false, pos + _jitter(0.5))
	if id >= 0:
		Vfx.play(get_tree(), &"pup_mature", pos)
		_emit_counts_changed()
	return id


# ---------------------------------------------------------------------- spawning
func _spawn_start() -> void:
	_lead_ok()
	var origin := _flat(lead.global_position) if lead else global_position
	_sync_params()
	for i in start_adults:
		var q := origin + _jitter(minf(3.0, 0.5 * sqrt(float(maxi(1, start_adults)))))
		sim.add_rat(false, q)
	for i in start_pups:
		sim.add_rat(true, origin + _jitter(1.2))
	sim.relayout()
	_emit_counts_changed()


func _update_run_dust(delta: float) -> void:
	_dust_left -= delta
	if _dust_left > 0.0 or sim.rat_count() == 0:
		return
	_dust_left = RUN_DUST_GAP
	var sample := sim.random_runner()
	if sample.is_empty():
		return
	var vel: Vector3 = sample[1]
	if vel.length() < RUN_DUST_SPEED:
		return
	Vfx.run_dust_at(get_tree(), sample[0] as Vector3, vel, 0.7 if bool(sample[2]) else 1.0)


## Adds an Adult near `pos`; returns its rat id (-1 at MAX_RATS).
func spawn_adult(pos: Vector3) -> int:
	_check_spawn_params()
	var id := sim.add_rat(false, pos + _jitter(0.45))
	if id >= 0:
		_emit_counts_changed()
	return id


## A Pup is born near `pos`; returns its rat id (-1 at MAX_RATS).
func spawn_pup(pos: Vector3) -> int:
	_check_spawn_params()
	var p := pos + _jitter(0.45)
	var id := sim.add_rat(true, p)
	if id >= 0:
		births += 1
		if births % 3 == 1 or sim.rat_count() < 60:
			Vfx.play(get_tree(), &"pup_born", p)
		_emit_counts_changed()
	return id


func configure_bite(bite: BiteComponent) -> void:
	bite.bite_range = bite_range
	bite.cooldown = bite_cooldown
	bite.chunk = bite_chunk
	bite.rate_bonus = bite_rate_bonus


func set_bite_stats(range_: float, cooldown: float, chunk: float, rate_bonus: float) -> void:
	bite_range = range_
	bite_cooldown = cooldown
	bite_chunk = chunk
	bite_rate_bonus = rate_bonus
	if _lead_ok():
		var lb := lead.get_node_or_null("BiteComponent") as BiteComponent
		if lb:
			configure_bite(lb)


func _jitter(radius: float) -> Vector3:
	var a := randf() * TAU
	return Vector3(sin(a), 0.0, cos(a)) * radius * sqrt(randf())


func on_lead_died() -> void:
	_emit_counts_changed()


func _emit_counts_changed() -> void:
	var lead_alive := 1 if (_lead_ok() and not lead.get("is_dead")) else 0
	adult_count = sim.adult_count() + lead_alive
	pup_count = sim.pup_count()
	changed.emit()


## Compatibility helper returning total outdoor rats (Lead Rat + outdoor followers).
func total_outdoor_rats() -> int:
	var n := 0
	if _lead_ok() and not lead.get("is_dead") and not lead.get("is_hidden"):
		n += 1
	return n + sim.outdoor_count()


func _lead_ok() -> bool:
	if lead == null or not is_instance_valid(lead):
		lead = get_tree().get_first_node_in_group("lead_rat") as Node3D
	return lead != null


func lead_position() -> Vector3:
	return _flat(lead.global_position) if _lead_ok() else global_position


# ---------------------------------------------------------------------- unified enemy query API
func _lead_damage_point(_origin: Vector3) -> Vector3:
	return lead.global_position

## Same target as query_crowd, without packing a Dictionary per pursuer.
func nearest_rat(center: Vector3, radius: float) -> Vector3:
	var nearest := sim.nearest_follower(center, radius) if sim else Vector3.INF
	if _lead_ok() and not lead.get("is_dead") and not lead.get("is_hidden"):
		var lp := _flat(_lead_damage_point(center))
		var d2 := lp.distance_squared_to(_flat(center))
		if d2 <= radius * radius and (not nearest.is_finite() or d2 < _flat(nearest).distance_squared_to(_flat(center))):
			return lp
	return nearest


## Crowd query combining Lead Rat + the sim's spatial hash (used by Fear, Cat, PlagueDoctor).
func query_crowd(center: Vector3, radius: float) -> Dictionary:
	var res := sim.query_crowd(center, radius) if sim else {"count": 0, "centre": center, "nearest": Vector3.INF, "nearest_d2": INF}
	if _lead_ok() and not lead.get("is_dead") and not lead.get("is_hidden"):
		var lp := _flat(_lead_damage_point(center))
		var d2 := (lp.x - center.x) * (lp.x - center.x) + (lp.z - center.z) * (lp.z - center.z)
		if d2 <= radius * radius:
			var prev_n: int = res["count"]
			var prev_c: Vector3 = res["centre"]
			var new_n := prev_n + 1
			res["count"] = new_n
			res["centre"] = (prev_c * float(prev_n) + lp) / float(new_n)
			if d2 < float(res["nearest_d2"]):
				res["nearest_d2"] = d2
				res["nearest"] = lp
	return res


## Strikes the follower rats only (not the Lead Rat) inside a circle, e.g. a
## fire patch. Returns how many were hit.
func hit_followers_in_circle(center: Vector3, radius: float, pups_only := false, damage := 1.0) -> int:
	var hits := sim.hit_circle(center, radius, pups_only, damage)
	var changed := _apply_sim_events()
	if hits > 0 or changed:
		_emit_counts_changed()
	return hits


## After a strike on the sim itself (Impact): the dead are counted and shown.
func settle() -> void:
	if _apply_sim_events():
		_emit_counts_changed()


## Kills every exposed follower matching `inside(pos: Vector3) -> bool` at once,
## bypassing single-wound clamping and rat health (for Elite, boss, Volley and
## Trebuchet hits). Never touches the Lead Rat.
func kill_followers_where(inside: Callable, spared := PackedInt32Array()) -> PackedVector3Array:
	var killed := PackedVector3Array()
	if sim == null or sim.rat_count() == 0:
		return killed
	for id in sim.rat_ids():
		if sim.rat_state(id) >= ColonySim.STATE_FUNNEL_IN:
			continue
		var p: Vector3 = sim.rat_position(id)
		if inside.call(p) and not spared.has(id):
			killed.append(p)
			sim.kill_rat(id)
	if not killed.is_empty():
		settle()
	return killed


func _strike_marks(centres: PackedVector3Array, radius: float, dir := Vector3.ZERO, half := -1.0, feet := 0.0) -> PackedVector3Array:
	if sim == null:
		return PackedVector3Array()
	var killed := sim.kill_in_marks(centres, radius, dir, half, feet)
	if not killed.is_empty():
		settle()
	return killed


func kill_followers_in_lane(start: Vector3, end: Vector3, half_width: float) -> void:
	if sim and not sim.kill_in_lane(start, end, half_width).is_empty():
		settle()


func kill_followers_in_circle(center: Vector3, radius: float) -> PackedVector3Array:
	return _strike_marks(PackedVector3Array([center]), radius)


func kill_followers_in_circles(centres: PackedVector3Array, radius: float) -> PackedVector3Array:
	return _strike_marks(centres, radius)


func kill_followers_in_arc(origin: Vector3, dir: Vector3, radius: float, half_angle: float, feet_radius := 0.5) -> PackedVector3Array:
	return _strike_marks(PackedVector3Array([origin]), radius, dir, half_angle, feet_radius)


func kill_one_follower_near(center: Vector3, radius: float) -> bool:
	if sim == null or sim.rat_count() == 0:
		return false
	var best_id := -1
	var best_d2 := radius * radius
	var cx := center.x
	var cz := center.z
	for id in sim.rat_ids():
		if sim.rat_state(id) >= ColonySim.STATE_FUNNEL_IN:
			continue
		var p: Vector3 = sim.rat_position(id)
		var dx := p.x - cx
		var dz := p.z - cz
		var d2 := dx * dx + dz * dz
		if d2 <= best_d2:
			best_d2 = d2
			best_id = id
	if best_id < 0:
		return false
	sim.kill_rat(best_id)
	settle()
	return true


func hit_rats_in_circle(center: Vector3, radius: float, pups_only := false, damage := 1.0, origin := Vector3.INF, cause := "circle", source: Node = null) -> int:
	var hits := hit_followers_in_circle(center, radius, pups_only, damage) if sim else 0
	if not pups_only and _lead_ok() and not lead.get("is_dead") and not lead.get("is_hidden"):
		if DangerZone.circle_contains(center, radius, _lead_damage_point(center)):
			var from := center if not origin.is_finite() else origin
			if source:
				lead.call("hit", damage, from, cause, source)
			else:
				lead.call("hit", damage, from, cause)
			hits += 1
	return hits


func hit_rats_in_arc(origin: Vector3, dir: Vector3, radius: float, half_angle: float, feet_radius: float, pups_only := false, damage := 1.0, cause := "sweep") -> int:
	var hits := sim.hit_arc(origin, dir, radius, half_angle, feet_radius, pups_only, damage) if sim else 0
	if _apply_sim_events() or hits > 0:
		_emit_counts_changed()
	if not pups_only and _lead_ok() and not lead.get("is_dead") and not lead.get("is_hidden"):
		if DangerZone.arc_contains(origin, dir, radius, half_angle, feet_radius, _lead_damage_point(origin)):
			lead.call("hit", damage, origin, cause)
			hits += 1
	return hits


func sweep_rats_in_arc(origin: Vector3, dir: Vector3, radius: float, half_angle: float, feet_radius: float, strength: float, pup_damage := 1.0) -> int:
	var hits := sim.sweep_arc(origin, dir, radius, half_angle, feet_radius, strength, pup_damage) if sim else 0
	if _apply_sim_events():
		_emit_counts_changed()
	if _lead_ok() and not lead.get("is_dead") and not lead.get("is_hidden"):
		if DangerZone.arc_contains(origin, dir, radius, half_angle, feet_radius, _lead_damage_point(origin)):
			lead.call("knockback", origin, strength)
			hits += 1
	return hits


func knockback_rats_in_circle(from: Vector3, radius: float, strength: float, kill_pups := true, pup_damage := 1.0) -> int:
	var hits := sim.knockback_circle(from, radius, strength, kill_pups, pup_damage) if sim else 0
	if _apply_sim_events():
		_emit_counts_changed()
	if _lead_ok() and not lead.get("is_dead") and not lead.get("is_hidden"):
		if DangerZone.circle_contains(from, radius, _lead_damage_point(from)):
			lead.call("knockback", from, strength)
			hits += 1
	return hits


## Strikes the nearest single rat (Lead Rat or follower) within `radius` (Cat / SpringTrap).
func hit_one_rat_near(at: Vector3, radius: float, damage := 1.0) -> bool:
	var lead_d2 := INF
	if _lead_ok() and not lead.get("is_dead") and not lead.get("is_hidden"):
		var lp := _flat(_lead_damage_point(at))
		lead_d2 = (lp.x - at.x) * (lp.x - at.x) + (lp.z - at.z) * (lp.z - at.z)
	if lead_d2 <= radius * radius:
		var q := sim.query_crowd(at, radius) if sim else {"nearest_d2": INF}
		if lead_d2 <= float(q["nearest_d2"]):
			lead.call("hit", damage, at, "trap or cat")
			return true
	return hit_one_follower_near(at, radius, damage)


func hit_one_follower_near(at: Vector3, radius: float, damage: float) -> bool:
	if sim == null or not sim.hit_one_near(at, radius, damage):
		return false
	_apply_sim_events()
	_emit_counts_changed()
	return true


## Resolve one simultaneous strike against multiple followers. Deliver their
## individual death events together and publish the resulting Colony count once.
func hit_followers_at(points: PackedVector3Array, radius: float, damage: float) -> PackedVector3Array:
	var hits := PackedVector3Array()
	if sim:
		for point in points:
			if sim.hit_one_near(point, radius, damage):
				hits.append(point)
	if not hits.is_empty():
		_apply_sim_events()
		_emit_counts_changed()
	return hits


## Up to `max_out` outdoor Adult positions spread over the Colony (Fleas, trails).
func sample_adult_positions(max_out := 64) -> PackedVector3Array:
	return sim.sample_adult_positions(max_out) if sim else PackedVector3Array()


# ---------------------------------------------------------------------- danger
func _refresh_zones() -> void:
	_zones.clear()
	_zone_center.clear()
	_zone_radius.clear()
	_zone_time.clear()
	_has_persistent_zone = false
	for n in get_tree().get_nodes_in_group("danger_zones"):
		var z := n as Node3D
		if z == null or z.is_queued_for_deletion() or not z.has_method("danger_contains"):
			continue
		var c: Variant = z.get("danger_center")
		var r: Variant = z.get("danger_radius")
		var t: Variant = z.get("danger_time_left")
		_zones.append(z)
		_zone_center.append(_flat(c) if c is Vector3 else _flat(z.global_position))
		var radius := float(r) if r != null else 1.0
		if z is DangerZone and z.lane_half_width > 0.0:
			radius = Vector2(radius, z.lane_half_width).length()
		_zone_radius.append(radius)
		var left := float(t) if t != null else -1.0
		_zone_time.append(left)
		_has_persistent_zone = _has_persistent_zone or left < 0.0


func has_zones() -> bool:
	return not _zones.is_empty()


## A passing attack warning must neither hide a fire nor make every person
## search all the warnings when the street has no persistent hazards.
func persistent_zone_at(p: Vector3) -> int:
	return zone_at(p, -1.0) if _has_persistent_zone else -1


func zone_at(p: Vector3, max_time := INF) -> int:
	for i in _zones.size():
		var t := _zone_time[i]
		if t >= 0.0 and t > max_time:
			continue
		var c := _zone_center[i]
		var r := _zone_radius[i]
		var dx := p.x - c.x
		var dz := p.z - c.z
		if dx * dx + dz * dz > r * r:
			continue
		var z := _zones[i]
		if is_instance_valid(z) and z.is_in_group("danger_zones") and z.call("danger_contains", p):
			return i
	return -1


func zone_center(i: int) -> Vector3:
	return _zone_center[i]


func zone_persistent(i: int) -> bool:
	return _zone_time[i] < 0.0


func escape_point(here: Vector3, max_time := INF) -> Vector3:
	var reach := 0.0
	for i in _zones.size():
		var dd := here.distance_to(_zone_center[i])
		if dd <= _zone_radius[i]:
			reach = maxf(reach, _zone_radius[i] - dd)
	if reach <= 0.0:
		return Vector3.INF
	reach += ESCAPE_STEP * 2.0
	var best: Array = []
	var a0 := randf() * TAU / ESCAPE_DIRS
	for k in ESCAPE_DIRS:
		var a := a0 + TAU * k / ESCAPE_DIRS
		var dir := Vector3(sin(a), 0.0, cos(a))
		var d := ESCAPE_STEP
		while d <= reach and zone_at(here + dir * d, max_time) >= 0:
			d += ESCAPE_STEP
		if d <= reach:
			best.append([d, dir])
	best.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for k in mini(best.size(), 4):
		var p: Vector3 = here + (best[k][1] as Vector3) * (float(best[k][0]) + ESCAPE_MARGIN)
		if zone_at(p, max_time) < 0 and clear_line(here, p):
			return p
	return Vector3.INF


# ---------------------------------------------------------------------- Surge
func _update_surge(delta: float) -> void:
	bell_left = maxf(0.0, bell_left - delta)
	var want: bool = (bool(lead.get("surging")) or bell_left > 0.0) and not is_hidden and not lead.get("is_dead") and not lead.get("is_hidden")
	if want != surging:
		surging = want
		_surge_refresh_left = 0.0
		if surging:
			surges += 1
		if not surging:
			surge_targets.clear()
			sim.clear_surge_targets()
	var point: Vector3 = lead.get("surge_point") if surging and lead.get("surge_point") is Vector3 else Vector3.INF
	sim.set_surge_point(point)
	if not surging:
		return
	surge_time += delta
	_surge_refresh_left -= delta
	if _surge_refresh_left > 0.0:
		return
	_surge_refresh_left = SURGE_REFRESH
	_refresh_surge_targets()


## Drops targets that died or fell out of reach, then fills free slots with
## the nearest townsfolk in reach (an Exterminator from SWARM_ENTER).
func _refresh_surge_targets() -> void:
	var slots := _targets.select_surge_targets(get_tree(), surge_center(), surge_range(), SWARM_ENTER, SURGE_KEEP, SURGE_MAX_TARGETS, surge_targets)
	sim.refresh_surge_targets(slots)


## The middle of the Surge (docs/adr/0012): the spot the player points at, else
## the Lead Rat. Targets are found round it.
func surge_center() -> Vector3:
	var point: Variant = lead.get("surge_point")
	if surging and point is Vector3 and is_finite(point.x):
		return _flat(point)
	return lead_position()


## Which way whatever acts on Surge aims: toward the pointed spot while it is
## held, else the way the Colony is heading.
func surge_heading() -> Vector3:
	var to := surge_center() - lead_position()
	to.y = 0.0
	return to.normalized() if to.length() > 0.5 else heading


## For a blow that reads the aim once, as Surge begins: on a pad where the stick
## sends the circle, not where it has glided so far (lead_rat.gd surge_goal).
func surge_goal() -> Vector3:
	return _flat(lead.surge_goal()) if lead.has_method("surge_goal") else surge_center()


func surge_goal_heading() -> Vector3:
	var to := surge_goal() - lead_position()
	to.y = 0.0
	return to.normalized() if to.length() > 0.5 else heading


func _surge_reach(t: Node3D) -> float:
	return maxf(surge_range(), SWARM_ENTER) if t.is_in_group("exterminator") else surge_range()


## How far a Surge reaches now: further while the Rat Bell rings.
func surge_range() -> float:
	return surge_radius + (BELL_REACH if bell_left > 0.0 else 0.0)


## The Rat Bell rings: the whole Colony Surges for `seconds`, the button or not.
func ring_bell(seconds: float) -> void:
	bell_left = maxf(bell_left, seconds)


## True when a Surge right now would find at least `n` targets (bot, HUD hint).
func surge_prey_near(n := 1) -> int:
	var p := lead_position()
	var found := 0
	for node in get_tree().get_nodes_in_group("townsfolk"):
		var t := node as Node3D
		if t and _swarm_alive(t) and p.distance_to(_flat(t.global_position)) <= _surge_reach(t):
			found += 1
			if found >= n:
				return found
	return found


static func _swarm_alive(t: Node3D) -> bool:
	if t == null or not is_instance_valid(t) or not t.is_inside_tree():
		return false
	var inf := t.get_node_or_null("Infection") as InfectionComponent
	return inf != null and not inf.is_dead()


# ---------------------------------------------------------------------- houses (deliberate Hide & Raid)
func nearest_house(p: Vector3, max_dist: float, occupied := false) -> House:
	var best: House = null
	var best_d := INF
	for n in get_tree().get_nodes_in_group("houses"):
		var h := n as House
		if h == null:
			continue
		var d := _flat(p).distance_to(h.door_position)
		if d > max_dist:
			continue
		if occupied and h.living_occupants().is_empty():
			d += 1000.0
		if d < best_d:
			best_d = d
			best = h
	return best


func can_hide() -> bool:
	return hide_unlocked and not surging and not is_hidden and hide_cooldown_left <= 0.0 \
		and _lead_ok() and not lead.get("is_dead")


## The house door eligible for deliberate "[E] Hide" right now, or null.
func hide_candidate() -> House:
	if not can_hide():
		return null
	return nearest_house(lead_position(), HIDE_REACH)


## Deliberate Hide button press: enters the nearby door, or exits early if already Hidden.
func try_hide() -> bool:
	if is_hidden:
		if _hide_time >= HIDE_EXIT_GRACE:
			leave_house()
			return true
		return false
	var h := hide_candidate()
	if h == null:
		return false
	hide_in(h)
	return true


func _update_hide(delta: float) -> void:
	hide_cooldown_left = maxf(hide_cooldown_left - delta, 0.0)
	if is_hidden:
		_hide_time += delta
		hidden_time_left = maxf(hidden_time_left - delta, 0.0)
		var done: bool = hidden_time_left <= 0.0 or bool(lead.get("is_dead")) or not is_instance_valid(hide_house)
		if not done and _hide_full and _hide_time >= HIDE_MIN_TIME:
			done = hide_house.healthy_occupants().is_empty()
		if done:
			leave_house()


func hide_in(h: House) -> void:
	if is_hidden or not _lead_ok():
		return
	is_hidden = true
	hide_house = h
	hides += 1
	_hide_time = 0.0
	_hide_full = not h.healthy_occupants().is_empty()
	hidden_time_left = hide_duration * (1.0 if _hide_full else 0.5)
	Vfx.play(get_tree(), &"door_dust", h.door_position + h.door_normal * 0.42, -h.door_normal)
	lead.call("hide_in", h)
	_track_house(h)
	sim.hide_all_in(h.get_instance_id(), h.door_position, h.door_normal)
	print_debug_state("hide: entered house %s (occupants %d, living %d, healthy %d) for %.1fs" % [
		h.name, h.occupants.size(), h.living_occupants().size(), h.healthy_occupants().size(), hidden_time_left])


func leave_house() -> void:
	if not is_hidden:
		return
	var h := hide_house
	is_hidden = false
	hidden_time_left = 0.0
	hide_house = null
	hide_cooldown_left = hide_cooldown
	if h == null or not is_instance_valid(h):
		return
	var out := h.door_position + h.door_normal * 0.9
	Vfx.play(get_tree(), &"door_dust", h.door_position, h.door_normal)
	if lead.get("is_hidden"):
		lead.call("pour_out", h, out)
	sim.pour_all_out(h.get_instance_id(), h.door_position, h.door_normal)
	print_debug_state("hide: left house %s after %.1fs" % [h.name, _hide_time])


func raid_followers_available() -> int:
	return sim.raid_available_count() if sim else 0


func can_raid() -> bool:
	return raid_unlocked and raid_cooldown_left <= 0.0 and not is_hidden \
		and raid_followers_available() > 0


## The one door button: while Surging, Raid the nearest occupied house in
## RAID_REACH; otherwise Hide at (or leave) the nearest door.
func door() -> bool:
	if surging:
		if not can_raid():
			return false
		return raid(nearest_house(lead_position(), RAID_REACH, true))
	return hide_unlocked and try_hide()


## The house a door press would Raid right now (Surging, Raid ready), or null.
func raid_candidate() -> House:
	if not surging or not can_raid():
		return null
	var h := nearest_house(lead_position(), RAID_REACH, true)
	return h if h != null and not h.living_occupants().is_empty() else null


func raid(h: House) -> bool:
	if h == null or not can_raid():
		return false
	_track_house(h)
	var sent := sim.start_raid(h.get_instance_id(), h.door_position, h.door_normal, raid_size, raid_duration)
	if sent <= 0:
		return false
	raid_cooldown_left = raid_cooldown
	raids += 1
	Vfx.play(get_tree(), &"door_dust", h.door_position + h.door_normal * 0.42, -h.door_normal)
	_show_ring(h)
	print_debug_state("raid: %d raiders sent to house %s" % [sent, h.name])
	return true


func _update_raid(delta: float) -> void:
	raid_cooldown_left = maxf(raid_cooldown_left - delta, 0.0)
	raiders_inside = sim.raiders_inside()
	if not _rings.is_empty():
		var targeted := {}
		for handle: int in sim.raid_house_handles():
			var raided := instance_from_id(handle) as House
			if raided != null:
				targeted[raided] = true
		for h: Variant in _rings.keys():
			if not targeted.has(h):
				_hide_ring(h)
	if lead.get("bot_mode") and can_raid():
		var h := nearest_house(lead_position(), BOT_RAID_RANGE, true)
		if h:
			raid(h)


func _show_ring(h: House) -> void:
	if _rings.has(h):
		return
	var ring := Node3D.new()
	ring.name = "RaidRing"
	add_child(ring)
	ring.global_position = h.door_position
	props.part(ring, props.torus(0.85, 0.09), Props.INK, Vector3(0, 0.09, 0), Vector3.ZERO, Vector3(1, 0.3, 1))
	var inner := props.part(ring, props.torus(0.55, 0.05), Props.INK, Vector3(0, 0.09, 0), Vector3.ZERO, Vector3(1, 0.3, 1))
	ring.scale = Vector3(0.2, 1.0, 0.2)
	var tw := ring.create_tween()
	tw.tween_property(ring, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var pulse := inner.create_tween().set_loops()
	pulse.tween_property(inner, "scale", Vector3(0.6, 0.3, 0.6), 0.6).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(inner, "scale", Vector3(1.0, 0.3, 1.0), 0.6).set_trans(Tween.TRANS_SINE)
	_rings[h] = ring


func _hide_ring(h: Variant) -> void:
	var ring := _rings[h] as Node3D
	_rings.erase(h)
	if ring == null or not is_instance_valid(ring):
		return
	var tw := ring.create_tween()
	tw.tween_property(ring, "scale", Vector3(0.1, 1.0, 0.1), 0.2).set_ease(Tween.EASE_IN)
	tw.tween_callback(ring.queue_free)


func print_debug_state(msg: String) -> void:
	if debug_print:
		print("colony: ", msg)


func clear_line(a: Vector3, b: Vector3) -> bool:
	if nav != null and nav.w_cols > 0:
		return nav.clear_line_xy(Vector2(a.x, a.z), Vector2(b.x, b.z))
	var q := PhysicsRayQueryParameters3D.create(a + Vector3(0, 0.3, 0), b + Vector3(0, 0.3, 0), WORLD_MASK)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


# ---------------------------------------------------------------------- feeding
func find_corpse(p: Vector3, radius: float) -> Node3D:
	return _targets.find_corpse(get_tree(), p, radius)


static func meals_left(corpse: Node3D) -> int:
	if "meals_left" in corpse:
		return corpse.get("meals_left")
	return corpse.get_meta("meals_left", 3)


static func take_meal(corpse: Node3D) -> bool:
	if corpse == null or not is_instance_valid(corpse):
		return false
	if corpse.has_method("take_meal"):
		return corpse.take_meal()
	var m := meals_left(corpse)
	if m <= 0:
		return false
	corpse.set_meta("meals_left", m - 1)
	if m - 1 <= 0:
		corpse.remove_from_group("corpses")
	return true


static func _flat(p: Vector3) -> Vector3:
	return Vector3(p.x, 0.0, p.z)
