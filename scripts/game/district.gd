## The base of the Endless town (scripts/town/chunk_round.gd extends it, and
## scenes/modes/endless/round.tscn instances scenes/game/district.tscn). The
## name is the old one: the fixed Districts of the Candle game were removed when
## Plaag became one game (docs/adr/0007). What is left here is shared by every
## street the town streams in: the light, the bounds, the occlusion cutaway, the
## RoundDirector and HUD, residents, the Colony's base stats and the debug flags.
##
## When a house stands between the camera and the Lead Rat it is squashed down
## towards its footprint (the occlusion cutaway) and pops back up once clear.
##
## Debug flags (after `--`): --screenshot=<path> (saves a frame after ~3 s and
## quits; --screenshot-delay=<s> changes the wait), --bot (the Lead Rat steers
## itself), --set=<uniform>=<float> (sets a parchment shader value),
## --no-shadows, --start-colony=<n> (n Adult followers), --pups=<n> (n Pups),
## --god (the Lead Rat ignores hits), --lead-at=<x>,<z> (start the Lead Rat
## there), --no-cutaway, --dev (the HUD's R restart; prints the Spawner's counts
## and Colony events, as --bot does), --stage=<0..2> (the town's look stage),
## --perf (prints FPS, rat, townsfolk and resident counts every 2 s, vsync off).
## HUD flags (read by scripts/ui/hud.gd): --results-test=<reason> ends the
## Round after 6 s with that reason, --pause-test opens the pause menu after
## 2 s, --toast-test fires one of each toast. Settings flags (autoload):
## --reduce-motion, --no-numbers, --pad. --no-hud hides the HUD (clean frames).
## Run flags (read by the Run autoload): --fresh wipes the save.
##
## The Spawner child (scripts/game/spawner.gd) brings in new townsfolk during
## the Round. At Round start the Colony's base stats (Run.stat) set the Lead
## Rat's speed, every Adult's Bite, Feeding and Pup maturity; Endless then sets
## its own. With "unlock_fleas" (--dev) a Fleas node (scripts/game/fleas.gd)
## gives every Adult its flea aura (--flea-test: every Flea roll hits).
extends "res://scripts/town/kit_builder.gd"

const FleasScript := preload("res://scripts/game/fleas.gd")
## The town's one DistrictDef (the next hunter), which Endless copies per run.
const TOWN_DEF := "res://data/districts/slums.tres"
const TOWNSPERSON_SCENE := "res://scenes/game/townsperson.tscn"
const ROUND_DIRECTOR_SCRIPT := "res://scripts/game/round_director.gd"
const HUD_SCENE := "res://scenes/ui/hud.tscn"
## Cutaway: squashed height, tween times, how long a house must be clear
## before it stands up again, and the check rate.
const CUT_SCALE := 0.12
const CUT_DOWN_TIME := 0.2
const CUT_UP_TIME := 0.25
const CUT_RESTORE_DELAY := 0.5
const CUT_INTERVAL := 0.1
## Street bands (north, middle, south) of the old slums plan; the page's
## paving marks (vfx.gd) still read slum_paving().
const SLUM_STREETS: Array[Vector2] = [Vector2(-24.0, -14.0), Vector2(-5.5, 5.5), Vector2(14.0, 24.0)]

@export var layout_seed := 23
## Size of the patch each townsperson wanders in, around its spawn point.
@export var wander_size := 20.0

## The town's DistrictDef (Endless puts its own copy here).
var district_def: DistrictDef
@onready var _sun: DirectionalLight3D = $Sun
@onready var _camera: Camera3D = $Camera3D
@onready var _rat: Node3D = $LeadRat
@onready var _colony: Colony = $Colony
@onready var _spawner: Spawner = $Spawner

var _screenshot_delay := 3.0
var _cutaway := true
var _cut_left := 0.0
var _print_stats := false
var _perf := false
var _perf_census := true
var _perf_acc := Vector4.ZERO      # x physics ms, z process ms, summed over frames
var _perf_max_ph := 0.0
var _perf_frames := 0
var _perf_left := 2.0
var _spawn_log_left := 15.0
## Picks the types of residents (own RNG, never the town's), seeded from the
## common dice at the first resident: random in play, a pinned check's own seed.
var _def_rng := RandomNumberGenerator.new()
var _def_rng_seeded := false
var _fleas: Node3D

## Loads the town's DistrictDef (Endless swaps in its own copy).
func _apply_district_def() -> void:
	district_def = load(TOWN_DEF) as DistrictDef


## The town's look stage: --stage=<n>, else 0, the poor town a run begins in
## (streets vary their own, see chunk_round.gd).
func _read_stage() -> int:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--stage="):
			return clampi(int(arg.trim_prefix("--stage=")), 0, 2)
	return 0


func _setup_light() -> void:
	# One sun from the lower left of the screen: the ink material hatches the
	# shade side and casts hatched shadows up and to the right, as on the sheets.
	_sun.rotation_degrees = Vector3(-50.0, -45.0, 0.0)
	_sun.light_color = Color.WHITE
	_sun.light_energy = 1.0
	# A parallel projection has no near/far change of texel density.
	# Render the hatched shadow once instead of four overlapping cascades.
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 110.0
	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.rotation_degrees = Vector3(-16.0, 82.0, 0.0)
	fill.light_color = Color(0.68, 0.74, 0.86)
	fill.light_energy = 0.28
	fill.shadow_enabled = false
	# The ink look uses the sun alone; the fill stays for scripts that tween it.
	fill.visible = false
	add_child(fill)


# ---------------------------------------------------------------------- paving
## Slums paving rects (x -> X, y -> Z) for a visual stage on the 68x68 map.
static func slum_paving(stage: int) -> Array[Rect2]:
	var out: Array[Rect2] = []
	match stage:
		0:
			# Sparse broken cobble patches only around the well in early Slums â€” mostly mud & dirt!
			out = [Rect2(-5.5, -5.0, 11.0, 10.0), Rect2(14.0, -20.5, 9.0, 4.5)]
		1:
			out = [Rect2(-7.5, -6.5, 15.0, 13.0), Rect2(-22.0, -3.5, 13.0, 7.0),
				Rect2(9.0, -3.5, 13.0, 7.0), Rect2(-14.0, 16.0, 16.0, 5.0)]
		_:
			for band in SLUM_STREETS:
				out.append(Rect2(-34.0, band.x, 68.0, band.y - band.x))
			out.append(Rect2(-10.0, -14.0, 20.0, 28.0))
	return out


# ---------------------------------------------------------------------- collision
## Four walls just outside the town's rectangle.
func _add_bounds() -> void:
	var t := 1.0
	var h := 4.0
	var c := bounds.get_center()
	var s := bounds.size
	var walls := [
		[Vector3(c.x, 0, bounds.position.y - t * 0.5), Vector3(s.x + 2 * t, h, t)],
		[Vector3(c.x, 0, bounds.end.y + t * 0.5), Vector3(s.x + 2 * t, h, t)],
		[Vector3(bounds.position.x - t * 0.5, 0, c.y), Vector3(t, h, s.y)],
		[Vector3(bounds.end.x + t * 0.5, 0, c.y), Vector3(t, h, s.y)],
	]
	for w in walls:
		var shape := BoxShape3D.new()
		shape.size = w[1]
		var cs := CollisionShape3D.new()
		cs.shape = shape
		cs.position = w[0] + Vector3(0, h * 0.5, 0)
		_collision.add_child(cs)


# ---------------------------------------------------------------------- the picture
## The ground the camera shows or is about to show (it zooms out slowly), grown
## by `margin`. Roofs lean up the page, so the near edge reaches further.
func view_rect(margin := 0.0) -> Rect2:
	var shown := maxf(_camera.size, 2.0 * float(_camera.call("_target_distance")) * tan(deg_to_rad(_camera.get("fov_deg")) * 0.5))
	var seen := get_viewport().get_visible_rect().size
	var width := shown * maxf(16.0 / 9.0, seen.x / maxf(seen.y, 1.0))
	var depth := shown / sin(deg_to_rad(_camera.get("pitch_deg")))
	var middle: Vector3 = _camera.get("_focus")
	return Rect2(middle.x - width * 0.5, middle.z - depth * 0.5, width, depth + 3.0).grow(margin)


func in_view(p: Vector3, margin := 0.0) -> bool:
	return view_rect(margin).has_point(Vector2(p.x, p.z))


# ---------------------------------------------------------------------- cutaway
func _process(delta: float) -> void:
	_debug_tick(delta)
	if not _cutaway or _houses.is_empty():
		return
	_cut_left -= delta
	if _cut_left > 0.0:
		return
	var step := CUT_INTERVAL - _cut_left
	_cut_left = CUT_INTERVAL
	_update_cutaway(step)


## Whatever else the houses must not hide. Modes with more to show override it.
func _kept_in_view() -> Array[Vector3]:
	return []


## Squashes every house that hides the Lead Rat from the camera (tested on a
## few points of the rat against each house's occluder box), and stands a
## house back up once it has been clear for CUT_RESTORE_DELAY.
func _update_cutaway(step: float) -> void:
	if not is_instance_valid(_rat):
		return
	var eye := _camera.global_position
	var r := _rat.global_position
	var points: Array[Vector3] = [r + Vector3(0, 0.3, 0), r + Vector3(0.3, 0.15, 0),
		r + Vector3(-0.3, 0.15, 0)]
	# Nor may a roof hide an Exterminator who towers over the Crowd.
	var towers: Array[Vector3] = []
	if get_tree().has_group("exterminator"):
		for node: Node in get_tree().get_nodes_in_group("exterminator"):
			if node.get("is_beaten") == false and node.get("crown") is float and node.crown > 4.0:
				for side: float in [-1.8, 0.0, 1.8]:
					towers.append((node as Node3D).global_position + Vector3(side, 1.2, 0.6))
	var kept := _kept_in_view()
	points.append_array(kept)
	var protected := towers + kept
	var rat_xz := Vector2(r.x, r.z)
	for h in _houses:
		var middle: Vector2 = h["center"]
		var by_tower := false
		for t: Vector3 in protected:
			if middle.distance_squared_to(Vector2(t.x, t.z)) < 196.0:
				by_tower = true
				break
		if not h["cut"] and not by_tower and middle.distance_squared_to(rat_xz) > 900.0:
			continue
		var inv: Transform3D = h["inv"]
		var a := inv * eye
		var hides := false
		if by_tower:
			for t in towers:
				for box: Array in h["boxes"]:
					hides = hides or _segment_hits_box(inv * (t + _camera.global_basis.z * 50.0), inv * t, box[0], box[1])
		for p in points:
			if hides:
				break
			var lp := inv * p
			for box: Array in h["boxes"]:
				if _segment_hits_box(a, lp, box[0], box[1]):
					hides = true
					break
			if hides:
				break
		if hides:
			h["clear"] = 0.0
			if not h["cut"]:
				h["cut"] = true
				_tween_house(h, CUT_SCALE, CUT_DOWN_TIME)
		elif h["cut"]:
			h["clear"] += step
			if h["clear"] >= CUT_RESTORE_DELAY:
				h["cut"] = false
				_tween_house(h, 1.0, CUT_UP_TIME)


func _tween_house(h: Dictionary, scale_y: float, time: float) -> void:
	var old: Tween = h["tween"]
	if old and old.is_valid():
		old.kill()
	var root: Node3D = h["root"]
	var tw := root.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(root, "scale:y", scale_y, time)
	h["tween"] = tw


## Slab test: does the segment a-b pass through the box centre +- half?
static func _segment_hits_box(a: Vector3, b: Vector3, centre: Vector3, half: Vector3) -> bool:
	var d := b - a
	var t0 := 0.0
	var t1 := 1.0
	for i in 3:
		var lo := centre[i] - half[i]
		var hi := centre[i] + half[i]
		if absf(d[i]) < 0.000001:
			if a[i] < lo or a[i] > hi:
				return false
			continue
		var ta := (lo - a[i]) / d[i]
		var tb := (hi - a[i]) / d[i]
		if ta > tb:
			var tmp := ta
			ta = tb
			tb = tmp
		t0 = maxf(t0, ta)
		t1 = minf(t1, tb)
		if t0 > t1:
			return false
	return true


# ---------------------------------------------------------------------- actors
func _add_round_director() -> void:
	if not ResourceLoader.exists(ROUND_DIRECTOR_SCRIPT):
		push_warning("District: %s missing, no RoundDirector" % ROUND_DIRECTOR_SCRIPT)
		return
	var director := Node.new()
	director.set_script(load(ROUND_DIRECTOR_SCRIPT))
	director.name = "RoundDirector"
	add_child(director)


func _add_hud() -> void:
	if not ResourceLoader.exists(HUD_SCENE):
		push_warning("District: %s missing, no HUD" % HUD_SCENE)
		return
	var hud := (load(HUD_SCENE) as PackedScene).instantiate()
	hud.name = "HUD"
	add_child(hud)
	if "--no-hud" in OS.get_cmdline_user_args():
		hud.visible = false


## A resident of `house`, spawned already inside it.
func _spawn_resident(scene: PackedScene, container: Node3D, house: House, seed_value: int, region := Rect2()) -> void:
	if region.size == Vector2.ZERO:
		region = bounds
	var person := scene.instantiate() as Node3D
	var p := house.door_position + house.door_normal * 0.8
	var half := wander_size * 0.5
	person.set("wander_bounds", Rect2(p.x - half, p.z - half, wander_size, wander_size).intersection(region.grow(-1.0)))
	person.set("rng_seed", seed_value)
	person.set("home", house)
	person.position = p
	if not _def_rng_seeded:
		_def_rng_seeded = true
		_def_rng.seed = randi()
	_spawner.apply_def(person, _spawner.resident_def(_def_rng))
	container.add_child(person)
	house.add_resident(person)
	if person.has_method("start_indoors"):
		person.call("start_indoors", house)


## The house whose door is nearest to `p`, or null (the Spawner uses it too).
func nearest_house(p: Vector3) -> House:
	return _nearest_house(p)


func _nearest_house(p: Vector3) -> House:
	var best: House = null
	var best_d := INF
	for h in _houses:
		var house: House = h["house"]
		var d := p.distance_squared_to(house.door_position)
		if d < best_d:
			best_d = d
			best = house
	return best


# ---------------------------------------------------------------------- perf
## Visible mesh instances per top-level child (--perf, once).
func _print_mesh_census() -> void:
	var out: Array[String] = []
	for c: Node in get_children():
		var n := 0
		for m: Node in c.find_children("*", "GeometryInstance3D", true, false):
			if (m as Node3D).is_visible_in_tree():
				n += 1
		if n > 0:
			out.append("%s=%d" % [c.name, n])
	print("perf: meshes ", " ".join(out))


## --perf every 2 s; the Spawner's counts every 15 s with --dev / --bot.
func _debug_tick(delta: float) -> void:
	if _perf:
		var ph := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		var pr := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		_perf_acc += Vector4(ph, 0.0, pr, 0.0)
		_perf_max_ph = maxf(_perf_max_ph, ph)
		_perf_frames += 1
		_perf_left -= delta
		if _perf_left <= 0.0:
			if _perf_census:
				_perf_census = false
				_print_mesh_census()
			_perf_left += 2.0
			var frames := maxf(1.0, _perf_frames)
			print("perf: fps=%d frame=%.1fms process_avg=%.1fms physics_avg=%.1fms physics_max=%.1fms rats=%d townsfolk=%d indoors=%d corpses=%d draw_calls=%d objects=%d" % [
				Engine.get_frames_per_second(),
				1000.0 / maxf(1.0, Engine.get_frames_per_second()),
				_perf_acc.z / frames, _perf_acc.x / frames, _perf_max_ph,
				_colony.adult_count + _colony.pup_count,
				get_tree().get_nodes_in_group("townsfolk").size(),
				get_tree().get_nodes_in_group("indoors").size(),
				get_tree().get_nodes_in_group("corpses").size(),
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
			_perf_acc = Vector4.ZERO
			_perf_max_ph = 0.0
			_perf_frames = 0
	if _print_stats:
		_spawn_log_left -= delta
		if _spawn_log_left <= 0.0:
			_spawn_log_left += 15.0
			print(_spawner.counts_text())


# ---------------------------------------------------------------------- run stats
## Reads the Colony's base stats from the Run before anything else spawns.
## Debug flags parsed afterwards (--start-colony, --pups, --god) win.
func _apply_run_stats() -> void:
	_rat.set("max_speed", Run.stat("rat_speed"))
	_rat.set("max_health", Run.stat("lead_health"))
	_rat.set("health", Run.stat("lead_health"))
	_colony.rat_health = Run.stat("rat_health")
	_colony.pup_health = Run.stat("pup_health")
	_colony.feed_time = maxf(0.25, Run.stat("feed_time"))
	_colony.colony_feed = Run.is_unlocked("unlock_colony_feed")
	_rat.set("miasma_unlocked", Run.is_unlocked("unlock_miasma"))
	_rat.set("miasma_radius", Run.stat("miasma_radius"))
	_rat.set("miasma_strength", Run.stat("miasma_strength"))
	_rat.set("miasma_interval", Run.stat("miasma_interval"))
	_rat.set("feed_on_touch", Run.is_unlocked("unlock_feed_touch"))
	_colony.pup_maturity = maxf(1.5, Run.stat("pup_maturity"))
	_colony.extra_pups_per_feed = maxi(0, int(round(Run.stat("extra_pups_per_feed"))))
	_colony.surge_radius = maxf(1.0, Run.stat("surge_radius"))
	_colony.pup_shelter = Run.stat("pup_shelter") >= 1.0
	# Followers spawn deferred, so this lands before the Colony's start spawn.
	_colony.start_adults = Run.start_colony_size()
	_colony.set_bite_stats(Run.stat("bite_range"), maxf(0.3, Run.stat("bite_cooldown")),
		Run.stat("bite_chunk"), Run.stat("bite_rate_bonus"))
	_colony.hide_unlocked = Run.is_unlocked("unlock_hide")
	_colony.raid_unlocked = Run.is_unlocked("unlock_raid")
	_colony.hide_duration = Run.stat("hide_duration")
	_colony.hide_cooldown = Run.stat("hide_cooldown")
	_colony.raid_size = int(round(Run.stat("raid_size")))
	_colony.raid_duration = Run.stat("raid_duration")
	_colony.raid_cooldown = Run.stat("raid_cooldown")
	if Run.is_unlocked("unlock_fleas"):
		_fleas = FleasScript.new()
		_fleas.set("colony", _colony)
		_fleas.set("radius", Run.stat("flea_radius"))
		_fleas.set("chance", minf(1.0, Run.stat("flea_chance")))
		_fleas.set("interval", Run.stat("flea_interval"))
		if OS.get_cmdline_user_args().has("--flea-test"):
			_fleas.set("chance", 1.0)   # every roll hits, 4x a second: specks for screenshots
			_fleas.set("interval", 0.25)
		add_child(_fleas)


# ---------------------------------------------------------------------- the door button
## One door button: Raid the nearest occupied house while Surging, else Hide.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("door") and not event.is_echo() and _colony.door():
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------------- debug
func _parse_debug_args() -> void:
	var overlay := _camera.get_node("ParchmentOverlay") as MeshInstance3D
	var overlay_material := overlay.material_override as ShaderMaterial
	var shot_path := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--set="):
			var kv := arg.trim_prefix("--set=").split("=")
			if kv.size() == 2:
				overlay_material.set_shader_parameter(kv[0], float(kv[1]))
		elif arg == "--bot":
			_rat.set("bot_mode", true)
			_print_stats = true
			_colony.debug_print = true
		elif arg == "--dev":
			_print_stats = true
			_colony.debug_print = true
		elif arg == "--perf":
			_perf = true
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		elif arg == "--god":
			_rat.set("god_mode", true)
		elif arg == "--no-cutaway":
			_cutaway = false
		elif arg.begins_with("--start-colony="):
			_colony.start_adults = int(arg.trim_prefix("--start-colony="))
		elif arg.begins_with("--pups="):
			_colony.start_pups = int(arg.trim_prefix("--pups="))
		elif arg.begins_with("--lead-at="):
			var xz := arg.trim_prefix("--lead-at=").split(",")
			if xz.size() == 2:
				_rat.global_position = Vector3(float(xz[0]), 0.0, float(xz[1]))
				_camera.call("snap")
		elif arg == "--no-shadows":
			_sun.shadow_enabled = false
		elif arg.begins_with("--screenshot-delay="):
			_screenshot_delay = float(arg.trim_prefix("--screenshot-delay="))
		elif arg.begins_with("--screenshot="):
			shot_path = arg.trim_prefix("--screenshot=")
	if not shot_path.is_empty():
		_screenshot(shot_path)


func _screenshot(path: String) -> void:
	await get_tree().create_timer(_screenshot_delay, true).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("screenshot saved to ", path)
	print("colony: adults=%d (incl. Lead Rat) pups=%d births=%d matured=%d deaths=%d lead_health=%s surge_time=%.1f surges=%d miasma_pulses=%s miasma_hits=%s" % [
		_colony.adult_count, _colony.pup_count, _colony.births, _colony.maturings, _colony.deaths,
		_rat.get("health"), _colony.surge_time, _colony.surges, _rat.get("miasma_pulses"), _rat.get("miasma_hits")])
	_print_house_state()
	print(_spawner.counts_text())
	get_tree().quit()


## Hide / Raid / house counts (screenshots, --dev).
func _print_house_state() -> void:
	var dead := 0
	var inside := 0
	for h in _houses:
		var house: House = h["house"]
		if house.is_dead_house():
			dead += 1
		inside += house.occupants.size()
	if _fleas:
		print("fleas: hits=%d" % int(_fleas.get("hits")))
	print("houses: dead=%d occupants_total=%d | colony hidden=%s time_left=%.1f hides=%d raids=%d raiders_inside=%d raid_cooldown=%.1f hidden_rats=%d rats=%d" % [
		dead, inside, _colony.is_hidden, _colony.hidden_time_left, _colony.hides, _colony.raids,
		_colony.raiders_inside, _colony.raid_cooldown_left,
		get_tree().get_nodes_in_group("hidden_rats").size(), get_tree().get_nodes_in_group("rats").size()])
