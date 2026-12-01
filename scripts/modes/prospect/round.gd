extends "res://scripts/town/chunk_round.gd"

const Wisp := preload("res://scripts/modes/prospect/wisp.gd")
const Zone := preload("res://scripts/modes/prospect/zone.gd")
var zone: Zone
var zone_number := 1
var year_profile := YearEntry.new()
var rng := RandomNumberGenerator.new()
var director: RoundDirector
var stacks := 0
var bonus := 0.0
var premium := {"bones": 0.0, "pestilence": 0.0}
var wisp_clock := 5.0
var scout_clock := 6.0
var scout_value := 0
var rest_bones := 0
var count_label: Label
var auto_radius := 0.0
var auto_clock := 0.0
var auto_active := false

func _enter_tree() -> void:
	Run.select_mode("prospect")
	if OS.get_cmdline_user_args().has("--prospect-balance"):
		seed(23 + Run.rounds_played)
	zone_number = clampi(int(Run.mode_progress.get("selected", 1)), 1, mini(6, 1 + int(Run.mode_progress.get("cleared", 0))))
	zone = load("res://data/prospect/zone_%d.tres" % zone_number)
	round_title = zone.title
	Run.config.outcry_deaths = zone.outcry_deaths
	Run.config.minute_intervals = PackedFloat32Array([zone.interval])
	rng.seed = zone.town_seed + Run.rounds_played * 3137
	year_profile.hygiene = zone.hygiene
	for id in zone.types:
		year_profile.types.append(load("res://data/townsfolk/%s.tres" % id))
	get_tree().node_added.connect(_set_townsperson)

func _set_townsperson(node: Node) -> void:
	if node is Townsperson and is_ancestor_of(node):
		node.setup(year_profile.types[rng.randi_range(0, year_profile.types.size()-1)], year_profile)

func configure_town() -> void:
	district_def = zone
	bounded_build(zone.town_seed, Vector2i(3, 3), zone.themes)

func _add_hud() -> void:
	var hud := CanvasLayer.new()
	hud.set_script(preload("res://scripts/modes/prospect/hud.gd"))
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	hud.name = "HUD"
	add_child(hud)

func _ready() -> void:
	super()
	director = $RoundDirector
	scout_value = int(Run.stat("scouts"))
	auto_radius = Run.stat("auto_reach")
	_colony.surge_radius = maxf(_colony.surge_radius, auto_radius)
	_colony.surge_speed_mult += Run.stat("surge_speed")
	if zone_number >= 5:
		_spawner.exterminator_arrived.connect(_tint_variant)
	director.payout.connect(_on_payout)
	var now := Time.get_unix_time_from_system()
	var rest := clampf(now - float(Run.mode_progress.get("rest_start", now)), 0, 300 + Run.stat("idle_cap"))
	rest_bones = floori(rest * Run.stat("idle") / 10.0)
	var plate := PanelContainer.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_theme_stylebox_override("panel", UiKit.panel_box(Color(UiKit.PARCHMENT, 0.88), 1, 5, 2))
	count_label = UiKit.label("", UiKit.SIZE_SMALL, UiKit.INK)
	plate.add_child(count_label)
	$HUD.add_mode_control(plate)
	plate.position = Vector2(18, 190)
	_refresh_counter()

func _refresh_counter() -> void:
	count_label.text = "Wisps  %d    +%d%% Bite rate and loot" % [stacks, roundi(bonus * 100)]

func _process(delta: float) -> void:
	super(delta)
	if not director or director.has_ended():
		return
	wisp_clock -= delta
	if wisp_clock <= 0:
		wisp_clock = rng.randf_range(4, 6) - Run.stat("wisp_freq")
		_spawn_wisp()
	scout_clock -= delta
	if scout_value > 0 and scout_clock <= 0:
		scout_clock += 6
		director.add_scrap(scout_value, 0, _rat.global_position)
	if auto_radius > 0:
		auto_clock -= delta
		if auto_clock <= 0:
			auto_clock = 0.2
			auto_active = false
			for prey: Node3D in get_tree().get_nodes_in_group("townsfolk"):
				if not prey.is_visible_in_tree() or prey.global_position.distance_squared_to(_rat.global_position) > auto_radius * auto_radius:
					continue
				var infection := prey.get_node_or_null("Infection") as InfectionComponent
				if infection and not infection.is_dead():
					auto_active = true
					break

func _spawn_wisp() -> void:
	for attempt in 30:
		var point := _rat.global_position + Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU) * rng.randf_range(10, 16)
		point.y = 0
		if not bounds.grow(-2).has_point(Vector2(point.x, point.z)) or not is_free(point, 1.3):
			continue
		var w := Wisp.new()
		w.position = point
		w.lead = _rat
		w.life += Run.stat("wisp_life")
		w.magnet = Run.stat("magnet")
		w.taken.connect(_take_wisp)
		chunk_at(point).add_child(w)
		return

func _take_wisp() -> void:
	stacks += 1
	bonus = stacks * (0.12 + Run.stat("wisp_stack"))
	_colony.set_bite_stats(_colony.bite_range, Run.stat("bite_cooldown") / (1.0 + bonus), _colony.bite_chunk, _colony.bite_rate_bonus)
	if stacks % (4 if Run.stat("fourth") > 0 else 5) == 0:
		_colony.frenzy_left = maxf(_colony.frenzy_left, 3.0)
	_refresh_counter()

func _on_payout(kind: String, amount: int, _pos: Vector3) -> void:
	premium[kind] += amount * ((1.0 + zone.premium) * (1.0 + bonus) - 1.0)

func configure_results(result: Dictionary, info: Dictionary) -> void:
	var progress := Run.mode_progress
	var before: Array[String] = []
	for n in Run.all_nodes():
		if not n.call("task_met"):
			before.append(n.id)
	var stats: Dictionary = result.stats
	for key in ["pups_born", "dead", "infected", "scraps"]:
		progress[key] = int(progress.get(key, 0)) + int(stats[key])
	progress.wisps = int(progress.get("wisps", 0)) + stacks
	progress.rounds = Run.rounds_played + 1
	progress.peak = maxi(int(progress.get("peak", 0)), stats.peak_colony)
	if stats.exterminator_beaten:
		progress.cleared = maxi(zone_number, int(progress.get("cleared", 0)))
	progress.rest_start = Time.get_unix_time_from_system()
	for key: String in premium:
		result[key] += floori(premium[key] + stats["scrap_" + key] * Run.stat("scrap_value"))
	result.bones += rest_bones
	stats.wisps = stacks
	stats.peak_wisp_stack = stacks
	info.district_title = zone.title
	info.next_note = ""
	info.rows = [{"label":"Wisps taken", "value": stacks}, {"label":"Peak Wisp stack", "value": stacks}]
	for id in before:
		var n := Run.find_node_def(id)
		if n.call("task_met"):
			info.rows.append({"label": n.get("task_text"), "value":"Done"})
	if OS.get_cmdline_user_args().has("--prospect-balance") and _rat.get("bot_mode"):
		preload("res://scripts/modes/prospect/balance.gd").advance.call_deferred(self, result, zone_number)

func _tint_variant(boss: Node3D) -> void:
	var shade := Color("#75816c") if zone_number == 5 else Color("#94644b")
	for mesh: MeshInstance3D in boss.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for surface in mesh.mesh.get_surface_count():
			var mat := mesh.get_surface_override_material(surface) as ShaderMaterial
			if mat:
				mat.set_shader_parameter("albedo_color", shade)
