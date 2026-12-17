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
## Drawn as woodcuts lying in the street (find_meshes.gd), pooled: each kind
## lying, and lifted a hand's breadth for its nod; taken, a flash of four
## drawings goes up where it lay.

const NEST_PATH := "res://scripts/modes/endless/nest_upgrades.gd"
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const Arsenal := preload("res://scripts/modes/endless/arsenal.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const Chunk := preload("res://scripts/town/chunk.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const FindMeshes := preload("res://scripts/modes/endless/find_meshes.gd")
const CutFigures := preload("res://scripts/modes/endless/cut_figures.gd")
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")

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
## Gather (Nest): pull speed (m/s), acceleration, cap, and settle time before flying.
const PULL_SPEED := 7.0
const PULL_ACCEL := 26.0
const PULL_MAX := 24.0
const PULL_SETTLE := 0.25
## Metres the drawings are brought towards the page (ink_titan `lift`): over the
## rats milling on them in the open, over the house between them and the page.
const OVER_RATS := 1.5
const OVER_HOUSE := 11.0
## The flash that takes a Find: its four drawings at so many a second.
const FLASH_RATE := 12.0

const CENSER := 45.0
const CENSER_STRONG := 10.0
const TITHE := 25.0
const TITHE_PER_MINUTE := 4.0
const CART_PUPS := 8
const CANDLE_SECONDS := 20.0
const BELL_SECONDS := 8.0

const KINDS: Array[String] = ["knell", "censer", "hourglass", "rind", "tithe_purse", "plague_cart", "black_candle", "rat_bell"]
## kind -> [weight, the one word the page shows].
const SPECS := {
	"knell": [3, "Knell"],
	"censer": [1, "Censer"],
	"hourglass": [1, "Hourglass"],
	"rind": [3, "Rind"],
	"tithe_purse": [2, "Tithe"],
	"plague_cart": [2, "Cart"],
	"black_candle": [2, "Candle"],
	"rat_bell": [2, "Bell"],
}
const NOWHERE := Vector2i(2147483647, 2147483647)


class Find extends RefCounted:
	var kind := ""
	var pos := Vector3.ZERO
	var cell := Vector2i.ZERO
	var source := ""
	var age := 0.0
	var phase := 0.0
	## Films only: -1 nods, 0 is held lying, 1 held lifted.
	var held := -1
	## A house stands between it and the page (drawn over the roofs), and
	## whether that has been looked at yet.
	var over := false
	var looked := false
	## Gather (Nest): flying towards the Lead Rat.
	var pulling := false
	var speed := 0.0


## The flash going up where a Find was taken.
class Flash extends RefCounted:
	var pos := Vector3.ZERO
	var age := 0.0
	var over := false
	var yaw := 0.0


var game: Node
var colony: Colony
var lead: LeadRat

var candle_left := 0.0
var grace := GRACE:              # no Find before this; --director-film opens it at once
	set(v):
		grace = v
		if death_queue:
			sync_death_queue()
var dropped := {}               # kind -> count
var taken := {}
var sources := {}               # death / elite / exterminator / street / film -> count
var last_effect := {}           # what the last Find taken did (probes, films)

static var _nest_boost := -1    # does the Nest have boost()? -1 not looked yet
## The drawings, cut and prepared on a worker, kept for the next Run.
static var _knives := {}
static var _knives_lock := Mutex.new()

var _finds: Array[Find] = []
var _rolled := {}
var _dice := RandomNumberGenerator.new()
var _weights := 0
var _clock := 0.0
var _drawn := false             # headless nothing is cut or drawn
var _figures: CutFigures
var _names: Array[String] = []
var _pooled := 0                # drawings put into the pools so far
var _inks := {}                 # lift (negative for flashes) -> [body, pale, marks]
var _task := -1
var _flashes: Array[Flash] = []
var _look := 0
var _luck := 0.0
var death_queue: StreetDeathQueue


func sync_death_queue() -> void:
	if death_queue == null:
		return
	var pts := PackedVector2Array()
	pts.resize(_finds.size())
	for i in _finds.size():
		var p: Vector3 = _finds[i].pos
		pts[i] = Vector2(p.x, p.z)
	death_queue.set_finds_state(grace, _luck, pts)


func _drop_death_hit(at: Vector3) -> void:
	drop(_pick(), at, "death")


func setup(owner_scene: Node) -> void:
	game = owner_scene
	colony = game._colony
	lead = game._rat
	_luck = luck()
	_dice.seed = hash([int(game.world_seed), "finds"])
	for kind in KINDS:
		dropped[kind] = 0
		taken[kind] = 0
		_weights += int(SPECS[kind][0])
	Hourglass.stop()
	game.chunk_loaded.connect(_street)
	game.chunk_unloading.connect(_street_gone)
	_drawn = DisplayServer.get_name() != "headless"
	if _drawn:
		_figures = CutFigures.new()
		add_child(_figures)
		_names = FindMeshes.names()
		_task = WorkerThreadPool.add_task(_cut_all, false, "Finds")


func _exit_tree() -> void:
	Hourglass.stop()
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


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
	var minutes := float(game.director.elapsed) / 60.0
	var odds := minf(DEATH_MOST, DEATH_ODDS * (1.0 + DEATH_PER_MINUTE * minutes) * (1.0 + _luck))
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
	return Nest.boost("luck")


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
	sync_death_queue()
	return f


func clear() -> void:
	_finds.clear()
	sync_death_queue()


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
	var changed := false
	for i in range(_finds.size() - 1, -1, -1):
		if _finds[i].cell == cell and not _finds[i].pulling:
			_finds.remove_at(i)
			changed = true
	if changed:
		sync_death_queue()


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
	var pull_reach := Nest.boost("fetch")
	var got: Array[Find] = []
	var moved := false
	for i in range(_finds.size() - 1, -1, -1):
		var f := _finds[i]
		f.age += delta
		if can_take:
			var delta_xz := Vector2(at.x - f.pos.x, at.z - f.pos.z)
			var d2 := delta_xz.length_squared()
			if pull_reach > 0.0 and not f.pulling and f.age >= PULL_SETTLE and d2 <= pull_reach * pull_reach:
				f.pulling = true
				f.speed = PULL_SPEED
			if f.pulling and d2 > 0.0001:
				f.speed = minf(PULL_MAX, f.speed + PULL_ACCEL * delta)
				var d := sqrt(d2)
				var step := minf(f.speed * delta, d)
				var dir := delta_xz / d
				f.pos.x += dir.x * step
				f.pos.z += dir.y * step
				moved = true
				d -= step
				d2 = d * d
			if d2 <= TAKE * TAKE:
				_finds.remove_at(i)
				got.append(f)
		elif f.pulling:
			f.pulling = false
			f.speed = 0.0
	# What a Find does can kill, and a death can drop another: take them after.
	if moved or not got.is_empty():
		sync_death_queue()
	for f in got:
		_take(f)
	if _drawn:
		for fl in _flashes:
			fl.age += delta
		_draw()


func _take(f: Find) -> void:
	taken[f.kind] = int(taken[f.kind]) + 1
	last_effect = apply(f.kind, f.pos)
	last_effect.kind = f.kind
	if _drawn:
		var fl := Flash.new()
		fl.pos = f.pos
		fl.over = f.over
		fl.yaw = f.phase
		_flashes.append(fl)
	game.get_node("HUD").show_find_drop(f.kind)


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
		# Keep one hit per meter, located on the bearer the Censer reached.
		inf.apply_direct(CENSER_STRONG if big else CENSER)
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
	var total := 0
	var open_kinds: Array[String] = []
	for kind in KINDS:
		if Arsenal.open(kind):
			open_kinds.append(kind)
			total += int(SPECS[kind][0])
	if open_kinds.is_empty():
		return KINDS[0]
	var roll := _dice.randi_range(1, total)
	for kind in open_kinds:
		roll -= int(SPECS[kind][0])
		if roll <= 0:
			return kind
	return open_kinds[0]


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


# ------------------------------------------------------------------ drawing
## Cuts every drawing on a worker (find_meshes.gd); kept for the next Run.
static func _cut_all() -> void:
	for drawing: String in FindMeshes.names():
		_knives_lock.lock()
		var done := _knives.has(drawing)
		_knives_lock.unlock()
		if done:
			continue
		var k: RefCounted = FindMeshes.cut(drawing)
		k.call("prepare")
		_knives_lock.lock()
		_knives[drawing] = k
		_knives_lock.unlock()


## Puts at most one more drawing into the pools, twice: drawn over the rats and
## drawn over the houses. True once they are all in.
func _fill() -> bool:
	if _pooled >= _names.size():
		return true
	var drawing := _names[_pooled]
	_knives_lock.lock()
	var k: RefCounted = _knives.get(drawing)
	_knives_lock.unlock()
	if k == null:
		return false
	var flash := drawing.begins_with("flash")
	var near: float = Layers.OVER_CROWD if flash else OVER_RATS
	var slots := 4 if flash else CAP
	_figures.pool(drawing, k.call("commit", _ink(near, flash)), slots, not flash)
	_figures.pool(drawing + "^", k.call("commit", _ink(OVER_HOUSE, flash)), slots, false)
	_pooled += 1
	return _pooled >= _names.size()


## The three inks of a drawing, brought `lift` metres towards the page.
func _ink(lift: float, flash: bool) -> Array:
	var key := -lift if flash else lift
	if not _inks.has(key):
		var body := _figures.ink(Color.WHITE, CutFigures.BONE, FindMeshes.RIM)
		var pale := _figures.ink(Color.WHITE, CutFigures.INK, FindMeshes.RIM * 0.5)
		var marks := ShaderMaterial.new()
		marks.shader = FLAT
		marks.set_shader_parameter("tint", Color.WHITE)
		for m: ShaderMaterial in [body, body.next_pass, pale, pale.next_pass, marks]:
			m.set_shader_parameter("lift", lift)
			m.set_shader_parameter("window_radius", 0.0)
		if not flash:
			body.next_pass = Scrap.yellow_edge(lift)
			pale.next_pass = body.next_pass
		_inks[key] = [body, pale, marks]
	return _inks[key]


## Is there a house between a Find and the page? One Find a step, a new one first.
func _look_out(cam: Camera3D) -> void:
	if _finds.is_empty():
		return
	var f: Find = null
	for each in _finds:
		if not each.looked:
			f = each
			break
	if f == null:
		_look = (_look + 1) % _finds.size()
		f = _finds[_look]
	f.looked = true
	var space := get_world_3d().direct_space_state
	var under := false
	for side: float in [-0.45, 0.45]:
		var from := f.pos + cam.global_basis.x * side + Vector3.UP * 0.4
		var query := PhysicsRayQueryParameters3D.create(from, from + cam.global_basis.z * 13.0, 1)
		under = under or not space.intersect_ray(query).is_empty()
	f.over = under


func _draw() -> void:
	if not _fill():
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	_look_out(cam)
	var calm := UiKit.reduce_motion()
	_figures.begin()
	for f in _finds:
		# The nod: lifted on half the beats of a slow sway at 6 a second, as the
		# board it stands for bobbed; a pop in three steps as it lands.
		var beat := floorf(_clock * 6.0 + f.phase)
		var up := not calm and sin(beat * 0.9) > 0.0
		if f.held >= 0:
			up = f.held == 1
		var grow := 1.0 if f.age >= 0.25 or calm else lerpf(0.4, 1.0, floorf(f.age * 12.0) / 3.0)
		var turn := Basis(Vector3.UP, 0.35 * sin(f.phase * 3.0)).scaled(Vector3.ONE * grow)
		_figures.place(f.kind + ("/lift" if up else "/lie") + ("^" if f.over else ""), Transform3D(turn, f.pos))
	for i in range(_flashes.size() - 1, -1, -1):
		var fl := _flashes[i]
		var n := int(fl.age * FLASH_RATE)
		if n >= FindMeshes.FLASH:
			_flashes.remove_at(i)
			continue
		_figures.place("flash/%d" % n + ("^" if fl.over else ""), Transform3D(Basis(Vector3.UP, fl.yaw), fl.pos))
	_figures.finish()
