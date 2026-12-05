extends Node3D
## Finds: rare objects lying in an Endless street or dropped by the dead. Only the
## Lead Rat takes one, by walking over it, as it takes a Scrap; Magnet never pulls
## them. Where they come from:
##  - deaths: about 1 in 500, a little more each minute of the Run and with the
##    Nest's Luck, never within DEATH_SPACING of another Find;
##  - every Elite drops one and every Exterminator two; an Anointed Elite two, a
##    Journeyman one (vigilance_director.gd);
##  - streets: about one in STREET_ODDS newly built streets has one, on open ground;
##  - none before GRACE seconds; at most CAP lie at once (an Elite's or an
##    Exterminator's push the oldest street Find off), and one goes with its street.
## Drawn as pooled boards facing the page, each kind a picker emblem standing in
## for its own drawing (see the handover's Art needed).

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const NEST_PATH := "res://scripts/modes/endless/nest_upgrades.gd"
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const Chunk := preload("res://scripts/town/chunk.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const SHADER := preload("res://shaders/ink/rite_sign.gdshader")

const CAP := 12
const GRACE := 45.0
## A death drops a Find at DEATH_ODDS, times (1 + DEATH_PER_MINUTE a minute of the
## Run) and (1 + the Nest's Luck, luck()), never above DEATH_MOST.
const DEATH_ODDS := 1.0 / 500.0
const DEATH_PER_MINUTE := 0.08
const DEATH_MOST := 0.015
## Luck a rank where the Nest has no boost() yet: what NEST STATS' boost gives.
const LUCK_PER_RANK := 0.10
const DEATH_SPACING := 6.0
const STREET_ODDS := 6
## Walked over within this (m), from the Lead Rat's middle.
const TAKE := 1.15
## The board's width (m): the emblem in it is about a metre across.
const SIZE := 1.5
const LIFT := 0.7

const CENSER := 45.0
const CENSER_STRONG := 10.0
const TITHE := 25.0
const TITHE_PER_MINUTE := 4.0
const CART_PUPS := 8
const CANDLE_SECONDS := 20.0
const BELL_SECONDS := 8.0

const KINDS: Array[String] = ["knell", "censer", "hourglass", "rind", "tithe_purse", "plague_cart", "black_candle", "rat_bell"]
## kind -> [weight, the one word the page shows, the picker motif standing in for it].
const SPECS := {
	"knell": [3, "Knell", "bell"],
	"censer": [1, "Censer", "cloud"],
	"hourglass": [1, "Hourglass", "moon"],
	"rind": [3, "Rind", "heart"],
	"tithe_purse": [2, "Tithe", "tithe"],
	"plague_cart": [2, "Cart", "cart"],
	"black_candle": [2, "Candle", "candle"],
	"rat_bell": [2, "Bell", "rat_face"],
}
const NOWHERE := Vector2i(2147483647, 2147483647)


class Find extends RefCounted:
	var kind := ""
	var pos := Vector3.ZERO
	var cell := Vector2i.ZERO
	var source := ""
	var age := 0.0
	var phase := 0.0


var game: Node
var colony: Colony
var lead: LeadRat

var candle_left := 0.0
var grace := GRACE              # no Find before this; --director-film opens it at once
var dropped := {}               # kind -> count
var taken := {}
var sources := {}               # death / elite / exterminator / street / film -> count
var last_effect := {}           # what the last Find taken did (probes, films)

static var _nest_boost := -1    # does the Nest have boost()? -1 not looked yet

var _finds: Array[Find] = []
var _rolled := {}
var _dice := RandomNumberGenerator.new()
var _quad: QuadMesh
var _materials := {}
var _pool: Array[MeshInstance3D] = []
var _weights := 0
var _clock := 0.0


func setup(owner_scene: Node) -> void:
	game = owner_scene
	colony = game._colony
	lead = game._rat
	_dice.seed = hash([int(game.world_seed), "finds"])
	for kind in KINDS:
		dropped[kind] = 0
		taken[kind] = 0
		_weights += int(SPECS[kind][0])
	Hourglass.stop()
	game.chunk_loaded.connect(_street)
	game.chunk_unloading.connect(_street_gone)


func _exit_tree() -> void:
	Hourglass.stop()


func count() -> int:
	return _finds.size()


func all() -> Array[Find]:
	return _finds


## The Black Candle doubles the Blight picked up (round.gd add_blight).
func blight_mult() -> float:
	return 2.0 if candle_left > 0.0 else 1.0


## For ENDLESS_SAMPLE.
func summary() -> Dictionary:
	var down := 0
	var up := 0
	for kind in KINDS:
		down += int(dropped[kind])
		up += int(taken[kind])
	return {"dropped": down, "taken": up, "lying": _finds.size(), "dropped_by_kind": dropped.duplicate(),
		"taken_by_kind": taken.duplicate(), "by_source": sources.duplicate()}


## Deaths paid out at `at` (effects.gd _payout): each may drop a Find.
func on_death(at: Vector3, deaths := 1) -> void:
	if deaths <= 0 or not _open() or _finds.size() >= CAP or not at.is_finite() or _near(at, DEATH_SPACING):
		return
	var odds := death_odds()
	for _i in deaths:
		if _dice.randf() < odds:
			drop(_pick(), at, "death")
			return


## An Elite fell (rites.gd).
func on_elite_death(at: Vector3) -> void:
	if _open() and at.is_finite():
		drop(_pick(), at, "elite", true)


## An Anointed Elite fell (rites.gd): beside the Find every Elite leaves, its
## second Trophy's worth.
func on_anointed_death(at: Vector3) -> void:
	if _open() and at.is_finite():
		drop(_pick(), at + Vector3(1.2, 0.0, 0.5), "anointed", true)


## A Journeyman is beaten (vigilance_director.gd): one Find, as an Elite leaves.
func on_journeyman_beaten(at: Vector3) -> void:
	if _open() and at.is_finite():
		drop(_pick(), at, "journeyman", true)


## An Exterminator is beaten (round.gd _victory): two Finds either side of him.
func on_exterminator_beaten(at: Vector3) -> void:
	if not _open() or not at.is_finite():
		return
	var a := _dice.randf() * TAU
	for side: float in [-1.0, 1.0]:
		drop(_pick(), at + Vector3(cos(a), 0.0, sin(a)) * 1.3 * side, "exterminator", true)


func death_odds() -> float:
	var minutes := float(game.director.elapsed) / 60.0
	return minf(DEATH_MOST, DEATH_ODDS * (1.0 + DEATH_PER_MINUTE * minutes) * (1.0 + luck()))


## The Nest's Luck as the fraction it shows (+10 % a rank): `boost("luck")` where
## the Nest has it (NEST STATS), else the same from the old Nest's Charms rank.
## Looked up by name, so this file parses with either Nest.
static func luck() -> float:
	var nest := load(NEST_PATH) as Script
	if _nest_boost < 0:
		_nest_boost = 0
		for m: Dictionary in nest.get_script_method_list():
			if m.name == "boost":
				_nest_boost = 1
				break
	if _nest_boost == 1:
		var v: Variant = nest.call("boost", "luck")
		return float(v) if v is float or v is int else 0.0
	return LUCK_PER_RANK * float(Nest.rank("luck")) if Nest.UPGRADES.has("luck") else 0.0


## Lays a Find of `kind` near `at` on open ground. `force` pushes the oldest
## street Find (or the oldest) off when CAP lie already.
func drop(kind: String, at: Vector3, source: String, force := false, cell := NOWHERE) -> Find:
	if not SPECS.has(kind) or not at.is_finite():
		return null
	if _finds.size() >= CAP:
		if not force:
			return null
		_evict()
	var f := Find.new()
	f.kind = kind
	f.pos = _clear_of_walls(Vector3(at.x, 0.0, at.z))
	f.cell = cell if cell != NOWHERE else game.coordinate_at(f.pos)
	f.source = source
	f.phase = _dice.randf() * TAU
	_finds.append(f)
	dropped[kind] = int(dropped[kind]) + 1
	sources[source] = int(sources.get(source, 0)) + 1
	return f


func clear() -> void:
	_finds.clear()


func _street(cell: Vector2i, chunk: Node3D) -> void:
	if _rolled.has(cell):
		return
	_rolled[cell] = true
	if not _open() or _finds.size() >= CAP or _dice.randi() % STREET_ODDS != 0:
		return
	var at := _open_in(chunk as Chunk)
	if at.is_finite():
		drop(_pick(), at, "street", false, cell)


func _street_gone(cell: Vector2i, _chunk: Node3D) -> void:
	for i in range(_finds.size() - 1, -1, -1):
		if _finds[i].cell == cell:
			_finds.remove_at(i)


func _physics_process(delta: float) -> void:
	if game == null or get_tree().paused:
		return
	if game.director.has_ended():
		Hourglass.stop()
		candle_left = 0.0
		return
	_clock += delta
	Hourglass.step(delta)
	candle_left = maxf(0.0, candle_left - delta)
	var can_take := is_instance_valid(lead) and not lead.is_dead and not lead.is_hidden
	var at := lead.global_position if can_take else Vector3.INF
	var got: Array[Find] = []
	for i in range(_finds.size() - 1, -1, -1):
		var f := _finds[i]
		f.age += delta
		if can_take and Vector2(at.x - f.pos.x, at.z - f.pos.z).length_squared() <= TAKE * TAKE:
			_finds.remove_at(i)
			got.append(f)
	# What a Find does can kill, and a death can drop another: take them after.
	for f in got:
		_take(f)
	if DisplayServer.get_name() != "headless":
		_draw()


func _take(f: Find) -> void:
	taken[f.kind] = int(taken[f.kind]) + 1
	last_effect = apply(f.kind, f.pos)
	last_effect.kind = f.kind
	Vfx.play(get_tree(), &"pickup", f.pos, Vector3.ZERO, 1.6)
	game.get_node("HUD").toast(String(SPECS[f.kind][1]))


## What a Find does when it is taken at `at`. Returns what it did, for probes.
func apply(kind: String, at: Vector3) -> Dictionary:
	match kind:
		"knell":
			var motes: int = game.motes.active_count()
			game.motes.pull_all()
			Vfx.play(get_tree(), &"endless_wave", lead.position, Vector3.ZERO, 6.0)
			return {"motes": motes}
		"censer":
			return _censer()
		"hourglass":
			Hourglass.start()
			Vfx.play(get_tree(), &"endless_wave", lead.position, Vector3.ZERO, 12.0)
			return {"seconds": Hourglass.SECONDS}
		"rind":
			var before: float = lead.health
			lead.health = minf(lead.max_health, lead.health + (2.0 if lead.health <= 1.0 else 1.0))
			Vfx.play(get_tree(), &"heal", lead.position)
			return {"before": before, "after": lead.health}
		"tithe_purse":
			var bones := roundi(TITHE + TITHE_PER_MINUTE * float(game.director.elapsed) / 60.0)
			game.director.bones += bones
			game.director.stats_changed.emit()
			game.director.payout.emit("bones", bones, at)
			return {"bones": bones}
		"plague_cart":
			var before := colony.sim.rat_count()
			game.effects.birth(CART_PUPS, lead.position)
			Vfx.play(get_tree(), &"endless_litter", lead.position)
			return {"pups": colony.sim.rat_count() - before}
		"black_candle":
			candle_left = CANDLE_SECONDS
			Vfx.play(get_tree(), &"cleanse_pulse", lead.position, Vector3.ZERO, 3.0)
			return {"seconds": CANDLE_SECONDS}
		"rat_bell":
			colony.ring_bell(BELL_SECONDS)
			return {"seconds": BELL_SECONDS}
	return {}


## Everyone in the picture sickens: the ordinary by CENSER, Elites and bosses by
## CENSER_STRONG. One shared meter is struck once; a Ward lets nothing in.
func _censer() -> Dictionary:
	var met := {}
	var common := 0
	var strong := 0
	for node: Node in get_tree().get_nodes_in_group("townsfolk"):
		var body := node as Node3D
		if body == null or body.is_in_group("prey") or not game.crowd.in_sight(body.global_position):
			continue
		var inf := body.get_node_or_null("Infection") as InfectionComponent
		if inf == null:
			continue
		var meter: InfectionComponent = inf.shared_meter if inf.shared_meter != null else inf
		if met.has(meter) or meter.is_dead() or meter.ward_left > 0.0:
			continue
		met[meter] = true
		var big := _strong(body, inf)
		meter.apply_direct(CENSER_STRONG if big else CENSER)
		strong += int(big)
		common += int(not big)
	Vfx.play(get_tree(), &"endless_wave", lead.position, Vector3.ZERO, 14.0)
	return {"common": common, "strong": strong}


func _strong(body: Node3D, inf: InfectionComponent) -> bool:
	return inf.shared_meter != null or body.is_in_group("exterminator") or body.is_in_group("archangel") \
		or body.get("raid") != null or body.get("kind") == "elite"


func _open() -> bool:
	return game != null and not game.director.has_ended() and float(game.director.elapsed) >= grace


func _pick() -> String:
	var roll := _dice.randi_range(1, _weights)
	for kind in KINDS:
		roll -= int(SPECS[kind][0])
		if roll <= 0:
			return kind
	return KINDS[0]


func _near(at: Vector3, reach: float) -> bool:
	for f in _finds:
		if Vector2(f.pos.x - at.x, f.pos.z - at.z).length_squared() < reach * reach:
			return true
	return false


func _evict() -> void:
	var worst := 0
	for i in _finds.size():
		var f := _finds[i]
		var w := _finds[worst]
		if (f.source == "street") != (w.source == "street"):
			if f.source == "street":
				worst = i
		elif f.age > w.age:
			worst = i
	_finds.remove_at(worst)


func _clear_of_walls(at: Vector3) -> Vector3:
	var nav := colony.nav
	if nav == null or not nav.is_blocked_xy(at.x, at.z):
		return at
	for reach: float in [1.0, 2.0, 3.0, 4.5]:
		for i in 8:
			var a := TAU * i / 8.0
			if not nav.is_blocked_xy(at.x + cos(a) * reach, at.z + sin(a) * reach):
				return at + Vector3(cos(a), 0.0, sin(a)) * reach
	var flat := nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(flat.x, 0.0, flat.y)


## A spot in a street just built, clear of walls on every side, from its own
## field (the Colony's has not taken the street in yet).
func _open_in(chunk: Chunk) -> Vector3:
	if chunk == null:
		return Vector3.INF
	var field: NavField = chunk.region
	for _attempt in 16:
		var at := chunk.origin + Vector3(_dice.randf_range(-11.0, 11.0), 0.0, _dice.randf_range(-11.0, 11.0))
		if field.is_blocked_xy(at.x, at.z) or _near(at, DEATH_SPACING):
			continue
		var clear := true
		for i in 6:
			var a := TAU * i / 6.0
			if field.is_blocked_xy(at.x + cos(a) * 1.2, at.z + sin(a) * 1.2):
				clear = false
				break
		if clear:
			return at
	return Vector3.INF


func _material(kind: String) -> ShaderMaterial:
	if not _materials.has(kind):
		var m := ShaderMaterial.new()
		m.shader = SHADER
		m.render_priority = Layers.SIGN
		m.set_shader_parameter("board", Emblems.stamp(String(SPECS[kind][2]), 1.4))
		m.set_shader_parameter("red", Color(Emblems.RED))
		_materials[kind] = m
	return _materials[kind]


func _draw() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	if _quad == null:
		_quad = QuadMesh.new()
	while _pool.size() < _finds.size():
		var m := MeshInstance3D.new()
		m.mesh = _quad
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.ignore_occlusion_culling = true
		m.top_level = true
		add_child(m)
		_pool.append(m)
	var facing := cam.global_basis.orthonormalized()
	var calm := UiKit.reduce_motion()
	for i in _pool.size():
		var m := _pool[i]
		m.visible = i < _finds.size()
		if not m.visible:
			continue
		var f := _finds[i]
		m.material_override = _material(f.kind)
		# A slow nod in drawings, and a pop as it lands.
		var beat := 0.0 if calm else floorf(_clock * 6.0 + f.phase)
		var lift := LIFT + (0.0 if calm else 0.08 * sin(beat * 0.9))
		var turn := 0.0 if calm else 0.07 * sin(beat * 0.6 + f.phase)
		var wide := SIZE * (1.0 if f.age >= 0.25 or calm else lerpf(0.4, 1.0, floorf(f.age * 12.0) / 3.0))
		m.global_transform = Transform3D(facing * Basis(Vector3.BACK, turn) * Basis.from_scale(Vector3(wide, wide, 1.0)), f.pos + Vector3.UP * lift)
