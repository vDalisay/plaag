extends Node3D
## The Crowd: the town coming out in numbers. A Market Day stands in a street and
## runs when the Colony reaches it; a Procession walks straight through; a Torch
## Mob beats at the rats; the Watch stands in a line and then closes on the Lead
## Rat. They come thicker with every minute and with every kill, so a strong build
## always has a town to break. What each of them decides is in crowd_minds.gd.
##
## Light people: a Node3D and an Infection each, stepped here and drawn in
## batches (crowd_figures.gd). Everything is pooled and capped.

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")
const HarbourFolk := preload("res://scripts/modes/endless/harbour_folk.gd")
const PitsFolk := preload("res://scripts/modes/endless/pits_folk.gd")
const FieldFolk := preload("res://scripts/modes/endless/field_folk.gd")
const AbbeyFolk := preload("res://scripts/modes/endless/abbey_folk.gd")
const PressureLadder := preload("res://scripts/modes/endless/pressure_ladder.gd")
const Corpse := preload("res://scripts/modes/endless/crowd_corpse.gd")
const Figures := preload("res://scripts/modes/endless/crowd_figures.gd")
const StandardFigures := preload("res://scripts/modes/endless/standard_figures.gd")
const Stains := preload("res://scripts/modes/endless/stains.gd")
const Bodies := preload("res://scripts/modes/endless/bodies.gd")
const Gnaws := preload("res://scripts/modes/endless/gnaws.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Impact := preload("res://scripts/game/impact.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const ElitePlay := preload("res://scripts/modes/endless/elites/play.gd")
## While the Hourglass holds the street nobody's turn to decide comes round.
const HELD_PERIOD := 1 << 30

const CAP := 440                # alive at once
const BORN_PER_FRAME := 5
const Armour := preload("res://scripts/modes/endless/street_armour.gd")
const MEALS := 144               # bodies the Colony can Feed on at once
const MEAL_TIME := 90.0
const FLUNG := 72               # bodies in the air or still falling
const THINK := 6                # physics frames between one person's decisions
const STRIKES := 6              # telegraphed blows at once; one more each late minute
const STRIKE_REACH := 4.2
const LATE := 4.0               # from this minute on they grow bolder
const STRIKE_TIME := 0.72
const STRIKE_RADIUS := 1.15
const STRIKE_DAMAGE := 2.0
const STRIKE_GAP := 0.15
const SWING_TIME := 0.42        # a fork, a torch or a boot comes down on followers
const SWING_REACH := 0.6
const CONTACT := 1.4            # metres round each fighter, as for the retinue
const CONTACT_CELL := 2.0 * CONTACT
const RATS_PER_RATE := 10.0
const RATE_SCALE := Vector2(0.3, 3.0)
const JAB_TIME := 0.34          # by touch: shorter than a strike, longer than a blink
const TOUCH := 2.0              # health
const JAB_REACH := 1.45
const JAB_AGAIN := 1.3
const RANK := 0.95              # the Lead Rat cannot come nearer to one of the Watch
const BODY := 0.55              # nor quite this near to anyone else who fights
const ESCAPE_REACH := 4.5
const SURGE_RADIUS := 3.2       # weight round the Lead Rat, not at a distant pointer
const BULK_BREAK := 2.1
const BULK_LAST_TIER := 3
const ROUT_FIRST_TIER := 3
const ROUT_MULT := 2.0
const ROUT_CONTACT := 1.5
const ROUT_RECALL := 2.0
const ROUT_DISTANCE := 12.0
## The rout's warning over the Adults about to scatter, as a radius in metres.
const ROUT_MARK_MIN := 1.4
const ROUT_MARK_MOST := 4.0
## How many running Adults carry the recall mark.
const ROUT_MARKS := 12
const THROES := Vector2(0.14, 0.26)  # everyone who falls shows the plague first
const ENTER_MIN := 22.0
const KEEP_AHEAD := 26.0        # metres out of the picture before someone is forgotten
const KEEP_BEHIND := 9.0        # the Lead Rat outruns them; they come round ahead of it again
const RETINUE := 8

## Alive wanted by minute, independent of the kill rate (stretched across the 15-minute Area).
const WANT := [14.0, 30.0, 64.0, 120.0, 180.0, 240.0, 290.0, 330.0, 360.0, 385.0, 400.0, 410.0, 420.0]
const Clock := preload("res://scripts/modes/endless/area_clock.gd")
## kind -> [from minute, weight, least, columns, speed, Infection gain, roles, prop]
## Hostile baseline rungs are synced from data/endless/pressure_ladder.tres in register_ladder().
const BASE_KINDS := {
	"market": [0.3, 1.0, 14, 0, 1.2, 1.0, ["baker", "water_carrier", "washerwoman", "market_seller", "sweeper", "carpenter"], ""],
	"pilgrims": [1.2, 0.8, 10, 3, 2.3, 0.9, ["pilgrim"], "cross"],
	"flagellants": [2.6, 0.7, 12, 4, 2.6, 0.8, ["flagellant"], ""],
	"mob": [1.6, 1.1, 8, 4, 3.2, 0.85, ["carpenter", "lantern_watchman", "sweeper", "carpenter"], "torch"],
	"guards": [3.0, 0.9, 10, 5, 2.8, 0.6, ["town_guard"], ""],
}
## The Harbour's passive Bands (the hostile rungs come from data/endless/harbour_pressure_ladder.tres).
## Stand-in figures: Dockers as market folk, Fishwives as washerwomen.
const HARBOUR_BASE_KINDS := {
	"dockers": [0.3, 1.15, 14, 0, 1.25, 1.0, ["baker", "water_carrier", "market_seller", "sweeper", "carpenter"], ""],
	"fishwives": [0.8, 0.9, 10, 3, 2.4, 0.95, ["washerwoman"], ""],
}
const HARBOUR_RETINUE_SPEC := [0.0, 0.0, 8, 0, 3.6, 0.22, ["town_guard", "lantern_watchman"], "hunter"]
const HARBOUR_ARRIVALS := {
	"dockers": "Dockers on the quay",
	"fishwives": "Fishwives at the stalls",
}
const HARBOUR_FEASTS := {
	"dockers": "A ship unloads",
	"fishwives": "The fish market breaks",
}
## The Plague Pits' passive Bands (hostile rungs come from data/endless/pits_pressure_ladder.tres).
## Stand-in figures: Corpse-bearers as market folk, Flagellants as the town's flagellant.
const PITS_BASE_KINDS := {
	"corpse_bearers": [0.3, 1.15, 14, 0, 1.2, 1.0, ["baker", "water_carrier", "market_seller", "washerwoman"], ""],
	"flagellants": [0.8, 0.9, 12, 4, 2.6, 0.8, ["flagellant"], ""],
}
const PITS_RETINUE_SPEC := [0.0, 0.0, 8, 0, 3.6, 0.22, ["lantern_watchman", "town_guard"], "torch"]
const PITS_ARRIVALS := {
	"corpse_bearers": "Corpse-bearers",
	"flagellants": "Flagellants",
}
const PITS_FEASTS := {
	"corpse_bearers": "Dead carts at the pits",
	"flagellants": "The flagellants walk",
}
## The Countryside's passive/patrol Bands (hostile rungs come from data/endless/countryside_pressure_ladder.tres).
## Stand-in figures: Peasants as market folk with forks, Pilgrims as the town's pilgrims, Shepherds as water carriers.
const COUNTRYSIDE_BASE_KINDS := {
	"peasants": [0.3, 1.15, 14, 0, 1.25, 1.0, ["baker", "water_carrier", "market_seller", "sweeper", "carpenter"], "fork"],
	"pilgrims": [0.8, 0.85, 10, 3, 2.3, 0.9, ["pilgrim"], "cross"],
	"shepherds": [1.4, 0.7, 4, 2, 2.2, 0.9, ["water_carrier"], "stick"],
}
const COUNTRYSIDE_RETINUE_SPEC := [0.0, 0.0, 8, 0, 3.6, 0.22, ["carpenter", "sweeper"], "fork"]
const COUNTRYSIDE_ARRIVALS := {
	"peasants": "Peasants",
	"pilgrims": "Pilgrims",
	"shepherds": "Shepherds",
}
const COUNTRYSIDE_FEASTS := {
	"peasants": "The fields empty",
	"pilgrims": "The abbey road",
	"shepherds": "Dogs in the fields",
}
## The kinds this Run: the base ones, plus the ladder's rungs (register_ladder).
var KINDS: Dictionary = BASE_KINDS.duplicate(true)
## Comes with an Exterminator, never by itself.
const RETINUE_SPEC := [0.0, 0.0, 8, 0, 3.6, 0.22, ["town_guard"], ""]
## What the HUD says the first time one comes, and when the whole town does.
var ARRIVALS := {"market": "Market day", "pilgrims": "Pilgrims on the road", "flagellants": "The flagellants walk", "mob": "A mob with torches", "guards": "The Watch turns out"}
var FEASTS := {"market": "The great fair", "pilgrims": "A holy procession", "flagellants": "The flagellants, hundreds of them", "mob": "The whole parish, with torches", "guards": "The garrison marches"}
var HOSTILE: Array[String] = ["mob", "guards", "ratters"]


class Band extends RefCounted:
	var kind := ""
	var patrol := false
	var tier := 0
	var break_line := 0.0
	var breakable := false     # the Standard reads the whole Colony, even outside a Surge
	var base_rate := 0.0
	var blows := 0.0
	var swing_losses := 0
	var strike_losses := 0
	var rats_on := 0
	var weight_on := 0.0
	var adults_on := PackedInt32Array()
	var rout_at := INF
	var rout_mark := Vector4.ZERO  # where its Adults stand to be routed: x, z, radius
	var reach_squared := 0.0
	var bearer: Node3D         # who carries its Standard, Tier 3 and up
	var style := ""
	var plated := false
	var ranked := false
	var body_scale := 1.0
	var hue_and_cry := false
	var cordon_active := false
	var roles: Array = []
	var prop := ""
	var anchor := Vector3.ZERO
	var heading := Vector3.RIGHT
	var route: Array[Vector3] = []
	var speed := 2.0
	var columns := 2
	var gain := 1.0
	var total := 0              # came out so far
	var struck_until := 0
	var bitten := 0             # of the living
	var share := 0.0            # how far gone the whole Band is, the dead included
	var dead := 0
	var held := 0.0             # seconds its line has stood before the Lead Rat
	var front := Vector3.ZERO   # from the Lead Rat to it
	var middle := Vector3.ZERO  # of the living
	var back := Vector3.ZERO    # the living one farthest from the camera: its bar goes over his head
	var boss: Node3D           # the Exterminator a retinue goes with
	var late := 0.0
	var waiting := 0            # still to come out of the street end
	var living := 0
	var rank := 0               # next place in the column
	var roused := false
	var gap := 0.0
	var home := Vector3.ZERO    # where a Market Day stands
	var host: Node              # that gives its people their places
	var company: RefCounted     # and what it calls them
	var price := 0.0            # credits a head the Vigilance director lent, paid back as each goes

	func refill(delta: float) -> void:
		var rate := base_rate * clampf(rats_on / RATS_PER_RATE, RATE_SCALE.x, RATE_SCALE.y)
		# Save at most a second's blows. Even a slow Band must be able to save one.
		blows = minf(maxf(1.0, rate), blows + rate * delta)

	func spend_blow() -> bool:
		if blows < 1.0:
			return false
		blows -= 1.0
		return true

	func breaks(bulk: float, surging: bool, weight: float) -> bool:
		return tier > 0 and ((tier <= BULK_LAST_TIER and bulk >= BULK_BREAK) or (surging and weight >= break_line))


var scene: Node
var effects: Node
var lead: Node3D
var colony: Colony
var figures: Figures
var standards: StandardFigures
var stains: Stains
var bodies: Bodies
var minds := preload("res://scripts/modes/endless/crowd_minds.gd").new()
var elite_art: Node3D            # the Elites' drawings (elites/stage.gd)
var volleys := preload("res://scripts/modes/endless/volleys.gd").new()
var siege := preload("res://scripts/modes/endless/siege_engine.gd").new()
var pressure := preload("res://scripts/modes/endless/pressure.gd").new()
var folk_set := "town"
var harbour: HarbourFolk
var pits: PitsFolk
var fields: FieldFolk
var abbey: AbbeyFolk
var people: Array[Person] = []  # alive in the street
var bands: Array[Band] = []
var rate := 0.0                 # kills per second, smoothed
var thickness := 1.0            # Perks that call more of them
## The Nest's Curse (nest_upgrades.gd): more of them, and each harder to infect.
var curse := 1.0
var arrivals := 0
var heads := 0                  # people asked for by every Band sent, for the probe
var _waited_for_exit := false
var _unpaid := ""               # the kind the Vigilance director could not pay for yet
var left_count := 0             # people who walked out of the street alive
var best_second := 0
var peak := 0
var _last_drawing := -1
var last_us := 0
var peak_us := 0
var total_us := 0
var ticks := 0
var seen := {}
var dice := RandomNumberGenerator.new()
var view := Rect2()             # the ground in the picture
var bosses: Array[Node3D] = []
var hostiles := 0
var flung := 0                  # people thrown by what came down beside them
var swings := 0                 # landed, for the probe
var touches := 0
var blocked := 0
var broken_ranks := 0

var _idle: Array[Person] = []
var _reserve: Array[Person] = []
var _made := 0
var _tick := 0
var _next_band := 4.0
var _opening := true
var _patrol_at := Clock.PATROL
var _last_kind := ""
var _last_dead := 0
var _rate_left := 0.5
var _half_before := 0
var _next_feast := 210.0
var _flung: Array[Dictionary] = []
var _meals: Array[Corpse] = []
var _meal_order: Array[int] = []
var _meal_tick := 1
var _strikes: Array[Dictionary] = []
var _free_zones: Array[DangerZone] = []
var _strike_gap := 0.0
var _touch_gap := 0.0
var _near: Array[Person] = []   # those who might stand in the Lead Rat's way
var _bitten: Dictionary[Person, bool] = {}
var _flashed: Dictionary[Person, bool] = {}   # struck lately: printed in paper while it lasts
var _look_left := 0.0
var colony_weight := 0.0
var surge_weight := 0.0
var _was_surging := false
var scattered: Dictionary[int, float] = {}  # stable Adult id -> last moment to call it back
var rout_losses := 0
var _clock := 0.0
var _draw_clock := 0.0          # runs on while the Hourglass stops _clock
var _calls := {}                # what the native step leaves to the scripts


func setup(owner_scene: Node) -> void:
	scene = owner_scene
	effects = scene.effects
	lead = scene._rat
	colony = scene._colony
	add_to_group("crowd_host")
	dice.seed = scene.world_seed + 77
	folk_set = _read_folk_set()
	if folk_set == "harbour":
		KINDS = HARBOUR_BASE_KINDS.duplicate(true)
		ARRIVALS = HARBOUR_ARRIVALS.duplicate()
		FEASTS = HARBOUR_FEASTS.duplicate()
		HOSTILE = []
		harbour = HarbourFolk.new()
		add_child(harbour)
		harbour.setup(self)
	elif folk_set == "pits":
		KINDS = PITS_BASE_KINDS.duplicate(true)
		ARRIVALS = PITS_ARRIVALS.duplicate()
		FEASTS = PITS_FEASTS.duplicate()
		HOSTILE = []
		pits = PitsFolk.new()
		add_child(pits)
		pits.setup(self)
	elif folk_set == "countryside":
		KINDS = COUNTRYSIDE_BASE_KINDS.duplicate(true)
		ARRIVALS = COUNTRYSIDE_ARRIVALS.duplicate()
		FEASTS = COUNTRYSIDE_FEASTS.duplicate()
		HOSTILE = []
		fields = FieldFolk.new()
		add_child(fields)
		fields.setup(self)
	elif folk_set == "abbey":
		KINDS = {"nuns": [0.0, 1.0, 2, 2, 3.75, 1.0, ["abbey_nun"], ""]}
		ARRIVALS = {}
		FEASTS = {}
		HOSTILE = []
		abbey = AbbeyFolk.new()
		add_child(abbey)
		abbey.setup(self)
	add_child(volleys)
	volleys.setup(self)
	add_child(siege)
	siege.setup(self)
	add_child(pressure)
	pressure.setup(self)
	minds.setup(self)
	scene._spawner.exterminator_arrived.connect(_guard)
	if DisplayServer.get_name() != "headless":
		figures = Figures.new()
		figures.abbey = abbey != null
		add_child(figures)
		standards = StandardFigures.new()
		add_child(standards)
		stains = Stains.new()
		add_child(stains)
		bodies = Bodies.new()
		add_child(bodies)
		bodies.setup(figures, stains, colony)
		elite_art = preload("res://scripts/modes/endless/elites/stage.gd").new()
		add_child(elite_art)
		elite_art.setup(self)
		minds.walk.set_batches(figures._buffers)
	if "--town-probe" in OS.get_cmdline_user_args():
		var town_probe := preload("res://scripts/modes/endless/town_probe.gd").new()
		add_child(town_probe)
		town_probe.setup(scene)
	_calls = {"act": minds.act, "leave": leave, "unwall": minds.unwall, "resolve": _resolve, "stuck": minds.stuck,
		"give_way": minds.give_way, "draw_held": _draw_held, "plate": _draw_plate}
	for i in MEALS:
		var corpse := Corpse.new()
		_meal_order.append(0)
		corpse.pool_order = _meal_order
		corpse.pool_slot = i
		add_child(corpse)
		_meals.append(corpse)


func _read_folk_set() -> String:
	if scene == null:
		return "town"
	var raw_id: Variant = scene.get("area_id")
	var aid: String = str(raw_id) if raw_id != null and str(raw_id) != "" else Areas.first_id()
	return str(Areas.of(aid).get("townsfolk", "town"))


func is_harbour() -> bool:
	return folk_set == "harbour"


func is_pits() -> bool:
	return folk_set == "pits"


func is_countryside() -> bool:
	return folk_set == "countryside"


func default_passive_kind() -> String:
	if abbey != null:
		return "nuns"
	if is_harbour():
		return "dockers"
	if is_pits():
		return "corpse_bearers"
	if is_countryside():
		return "peasants"
	return "market"


func default_hostile_kind() -> String:
	if abbey != null:
		return "monks"
	if is_harbour():
		return "sailors"
	if is_pits():
		return "gravediggers"
	if is_countryside():
		return "pitchfork_levy"
	return "mob"


func escort_band_kind(v: float) -> String:
	if abbey != null:
		return "lay_brothers"
	if is_harbour():
		return "fishwives" if v >= 2.2 else "dockers"
	if is_pits():
		return "flagellants" if v >= 2.2 else "corpse_bearers"
	if is_countryside():
		return "pilgrims" if v >= 2.2 else "peasants"
	return "pilgrims" if v >= 2.2 else "market"


func register_ladder(ladder: PressureLadder) -> void:
	for rung: Dictionary in ladder.rungs:
		var id := str(rung.get("id", ""))
		if id == "":
			continue
		var roles: Array = rung.get("roles", ["carpenter"])
		KINDS[id] = [
			maxf(0.0, float(rung.get("arrive", 1.0)) - 1.0),
			float(rung.get("weight", 1.0)),
			int(rung.get("least", 8)),
			int(rung.get("columns", 4)),
			float(rung.get("speed", 3.0)),
			float(rung.get("gain", 0.8)),
			roles,
			str(rung.get("prop", "")),
		]
		if not HOSTILE.has(id):
			HOSTILE.append(id)
		if rung.has("toast"):
			ARRIVALS[id] = str(rung["toast"])
		if rung.has("feast"):
			FEASTS[id] = str(rung["feast"])


func return_state(p: Person) -> int:
	if p.band != null:
		if p.band.kind == "retinue":
			return Person.ESCORT
		if p.band.cordon_active:
			return Person.POST
	return Person.CHARGE


func _exit_tree() -> void:
	minds.paths.finish()
	for person in _reserve:
		person.free()
	_reserve.clear()


func in_sight(p: Vector3, margin := 0.0) -> bool:
	return view.grow(margin).has_point(Vector2(p.x, p.z))


## [where, how far gone, for how long] of the bitten round the Lead Rat, and of
## those who are seizing up; the nearest `most`.
func bitten_near(radius: float, most: int) -> Array:
	var out := []
	var r2 := radius * radius
	var centre := lead.position
	for p: Person in _bitten:
		if p.band != null and p.band.kind == "elite":
			continue
		if p.infection.value > 0.0 and p.bitten_at >= 0.0 and p.position.distance_squared_to(centre) < r2:
			out.append([p.position, p.infection.value * 0.01, _clock - p.bitten_at, p.infection.struck_until])
	for f in _flung:
		if f.throe > 0.0 and out.size() < most * 2:
			out.append([f.pos, 1.0, 1.0, f.struck_until])
	if out.size() > most:
		for entry: Array in out:
			entry.append((entry[0] as Vector3).distance_squared_to(centre))
		out.sort_custom(func(a: Array, b: Array) -> bool: return a[4] < b[4])
		out.resize(most)
		for entry: Array in out:
			entry.resize(4)
	return out


## [above-head world pos, 0..1 Infection, alpha, struck_until, anointed] for
## every living Elite that has been bitten, always above its own leaned head.
func elite_bars() -> Array:
	var out := []
	if scene == null or scene.rites == null:
		return out
	var now := Run.now_ms()
	for t: RefCounted in scene.rites.trophies:
		if t.of_boss or t.state != "worn":
			continue
		var p := t.person as Person
		if p == null or not is_instance_valid(p) or p.state == Person.AWAY:
			continue
		if p.infection.value <= 0.0 and p.infection.struck_until <= now:
			continue
		var feet: Vector3 = p.held_xf.origin if p.held else p.position
		var head := ElitePlay.head_anchor(feet, str(t.kind), bool(t.anointed))
		var alpha := minf(1.0, (_clock - p.bitten_at) / 0.12) if p.bitten_at >= 0.0 else 1.0
		out.append([head, p.infection.value * 0.01, alpha, p.infection.struck_until, bool(t.anointed)])
	return out


## [where, stamp, whether it is about to strike] of what shoots from beyond the picture.
func edge_marks() -> Array:
	var out: Array = volleys.archers.unseen() + siege.unseen() + scene.church.unseen()
	if scene.get("hanged") != null:
		out.append_array(scene.hanged.unseen())
	return out


## Somewhere near `p` that a person can stand and walk away from.
func free_spot(p: Vector3) -> Vector3:
	for ring in range(1, 9):
		for k in 8:
			var at := p + Vector3(ring * 0.6, 0, 0).rotated(Vector3.UP, k * TAU / 8.0 + ring)
			if not colony.nav.is_blocked_xy(at.x, at.z) and minds.paths.steps_at(at) >= 0:
				return at
	return p


func _area_health_mult() -> float:
	if scene == null:
		return 1.0
	var raw: Variant = scene.get("area_health_mult")
	return float(raw) if (raw is float or raw is int) and float(raw) > 0.0 else 1.0


func _area_pressure_mult() -> float:
	if scene == null:
		return 1.0
	var raw: Variant = scene.get("area_pressure_mult")
	return float(raw) if (raw is float or raw is int) and float(raw) > 0.0 else 1.0


func hostile_cap() -> int:
	var raw_cap: int = int((16.0 + 11.0 * scene.director.town_minutes()) * _area_pressure_mult())
	return clampi(raw_cap, 16, 180)


## The town's minute less the first, which every Band reckons by.
func _minute() -> float:
	return maxf(0.0, scene.director.town_minutes() - 1.0)


## Everyone in the street, the Crowd first.
func count() -> int:
	return people.size()


# ------------------------------------------------------------------ who comes
func wanted() -> int:
	var minute := _minute()
	var i := mini(int(minute), WANT.size() - 2)
	var base := lerpf(WANT[i], WANT[i + 1], clampf(minute - i, 0.0, 1.0))
	return mini(CAP, int(base * thickness * curse * _area_pressure_mult()))


func _direct(delta: float) -> void:
	_rate_left -= delta
	if _rate_left <= 0.0:
		_rate_left = 0.5
		var dead: int = scene.director.dead_count
		rate = lerpf(rate, (dead - _last_dead) / 0.5, 0.18)
		best_second = maxi(best_second, dead - _last_dead + _half_before)
		_half_before = dead - _last_dead
		_last_dead = dead
	# Side rooms and the Church set the Abbey's population. No market days,
	# feasts or endlessly replenished street Bands in its quiet stretches.
	if abbey != null:
		return
	# The Archangel's seal (church/archangel.gd): nobody comes while its ring stands.
	if get_tree().has_group("archangel_seal"):
		_next_band = maxf(_next_band, 2.0)
		return
	if _opening:
		_opening = false
		for rung: Dictionary in pressure.ladder.rungs:
			if rung.arrive == 0.0:
				send(rung.id, rung.least)
		send(default_passive_kind(), 6)
	var now: float = scene.director.area_elapsed()
	if now >= _patrol_at and now < Clock.WATCH and people.size() < CAP - 2:
		if send("guards", dice.randi_range(1, 2)):
			var patrol: Band = bands.back()
			patrol.patrol = true
			patrol.columns = patrol.waiting
			patrol.ranked = false
			if patrol.tier == 0:
				patrol.tier = 1
				patrol.blows = 1.0
				patrol.base_rate = 1.0
			_patrol_at = now + Clock.PATROL_INTERVAL
	if now >= _next_feast:
		_feast()
	_next_band -= delta
	if _next_band > 0.0:
		return
	var minute := _minute()
	var coming := 0
	for band in bands:
		coming += band.waiting
	var room := wanted() - people.size() - coming
	if room < 6:
		_next_band = 0.5
		return
	# A Band the purse could not pay for yet is the one asked for again, so a dear
	# kind is only late, never passed over.
	if _unpaid != "" and pressure.selection_factor(_unpaid) <= 0.0:
		_unpaid = ""
	var kind := _unpaid if _unpaid != "" else _pick_kind(minute)
	_unpaid = ""
	var least: int = KINDS[kind][2]
	var size := clampi(int(room * dice.randf_range(0.45, 0.8)), mini(least, room), 66)
	var vigil: Node = scene.vigil
	if vigil and vigil.on:
		# The Vigilance director pays for it or it waits.
		var asked: Array = vigil.ask(kind, size, least)
		if asked.is_empty():
			_unpaid = kind
			_next_band = 0.5
			return
		kind = asked[0]
		size = asked[1]
	# Only ordinary hostile reinforcements yield. Reconsider one Band on the
	# next tick, without paying a head loan or keeping a stale entry point.
	var leave := _escape_lane() if kind in HOSTILE else Vector3.ZERO
	if not leave.is_finite() and not _waited_for_exit:
		_waited_for_exit = true
		_unpaid = kind
		_next_band = 0.6
		return
	_waited_for_exit = false
	if send(kind, size, leave if leave.is_finite() else Vector3.ZERO):
		_next_band = clampf(6.0 - minute * 0.9, 0.6, 6.0)
	else:
		_next_band = 0.6


## Once a minute the whole town comes out for something: three streets at once.
## The Vigilance director pays for it in one lump; it waits a little for the money.
func _feast() -> void:
	var vigil: Node = scene.vigil
	var paid: bool = vigil != null and vigil.on
	var now: float = scene.director.town_minutes() * 60.0
	if not paid:
		_next_feast = now + dice.randf_range(52.0, 68.0)
	var minute := _minute()
	var kind := _pick_kind(minute)
	var each := mini((CAP - people.size()) / 3, int(22 + 7 * minute))
	if paid:
		if each >= 8:
			var afford: int = vigil.feast(kind, each * 3)
			if afford < 0:
				_next_feast = now + 1.0
				return
			each = afford / 3
		_next_feast = now + dice.randf_range(52.0, 68.0)
	if each < 8:
		return
	var came := 0
	for k in 3:
		came += int(send(kind, each))
	if came:
		scene.get_node("HUD").toast(FEASTS[kind])
		_next_band = 5.0


func _pick_kind(minute: float) -> String:
	var total := 0.0
	var options := []
	for kind: String in KINDS:
		if kind == _last_kind and minute > 1.2:
			continue
		var hostile := kind in HOSTILE
		var weight := 0.0
		if hostile:
			if hostiles >= hostile_cap():
				continue
			var factor: float = pressure.selection_factor(kind)
			if factor <= 0.0:
				continue
			weight = float(KINDS[kind][1]) * factor * (0.75 + minute * 0.22)
		else:
			if minute < float(KINDS[kind][0]):
				continue
			# The first of a passive kind comes as soon as it can.
			weight = float(KINDS[kind][1]) * (1.0 if seen.has(kind) else 6.0)
		total += weight
		options.append([kind, total])
	var roll := dice.randf() * total
	for option: Array in options:
		if roll <= option[1]:
			return option[0]
	return default_passive_kind()


func _set_tier(band: Band, rung: Dictionary) -> void:
	band.tier = rung.tier
	band.break_line = rung.break_line
	band.breakable = colony_weight >= band.break_line
	band.base_rate = pressure.ladder.blow_rates[band.tier - 1]
	band.blows = 1.0  # one ready on arrival, including a Sailor's first boathook


func new_band(kind: String) -> Band:
	var spec: Array
	if KINDS.has(kind):
		spec = KINDS[kind]
	elif BASE_KINDS.has(kind):
		spec = BASE_KINDS[kind]
	else:
		spec = KINDS[default_hostile_kind()]
	var band := Band.new()
	band.kind = kind
	band.columns = spec[3]
	band.speed = spec[4]
	band.gain = spec[5] / (1.0 + 0.16 * _minute()) / curse / _area_health_mult()
	band.roles = spec[6]
	band.prop = spec[7]
	var rung: Dictionary = pressure.ladder.rung_of(kind)
	if not rung.is_empty():
		_set_tier(band, rung)
		band.style = str(rung.get("style", kind))
		band.plated = bool(rung.get("plated", false))
		band.ranked = bool(rung.get("ranked", false))
		band.body_scale = float(rung.get("scale", 1.0))
	elif kind == "nuns":
		band.style = "market"
		# Nuns never scale out of a lone Lead Rat's reach, even in the last Year.
		band.gain = 4.0
	elif kind == "dockers":
		band.style = "market"
		band.plated = false
		band.ranked = false
		band.body_scale = 1.0
	elif kind == "fishwives":
		band.style = "fishwives"
		band.plated = false
		band.ranked = false
		band.body_scale = 1.0
	elif kind == "corpse_bearers":
		band.style = "market"
		band.plated = false
		band.ranked = false
		band.body_scale = 1.0
	elif kind == "peasants":
		band.style = "market"
		band.plated = false
		band.ranked = false
		band.body_scale = 1.0
	elif kind == "shepherds":
		band.style = "shepherds"
		band.plated = false
		band.ranked = false
		band.body_scale = 1.0
	else:
		band.style = kind
		band.plated = kind in ["guards", "retinue"]
		band.ranked = kind in ["guards", "retinue"]
		band.body_scale = 1.06 if kind in ["guards", "retinue"] else 1.0
	return band


## Sample the next few steps when a warning cuts across the street. Spare
## a narrow exit, let a broad market fight play out, or wait once if boxed in.
func _escape_lane() -> Vector3:
	var origin := lead.position
	var nearby := []
	for zone in get_tree().get_nodes_in_group(DangerZone.GROUP):
		if zone.danger_time_left <= 1.25 and origin.distance_to(zone.danger_center) <= zone.danger_radius + ESCAPE_REACH:
			nearby.append(zone)
	if nearby.is_empty() and not pressure.cordon_active():
		return Vector3.ZERO
	# Cordon members leave physical gaps between them. Measure each gap
	# using the same clearance as the rank the Lead Rat runs into.
	var blockers: Array[Person] = []
	for p: Person in people:
		if p.position.distance_squared_to(origin) > 36.0 or p.state in [Person.AWAY, Person.REEL, Person.STEP] or not p.hostile():
			continue
		blockers.append(p)
	if nearby.is_empty() and blockers.is_empty():
		return Vector3.ZERO
	var exits := 0
	var lane := Vector3.ZERO
	for i in 12:
		var step := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 12.0)
		var end := origin + step * ESCAPE_REACH
		if colony.nav.is_blocked_xy(end.x, end.z) or not colony.clear_line(origin, end):
			continue
		var clear := true
		for p: Person in blockers:
			var offset := p.position - origin
			offset.y = 0.0
			var along := offset.dot(step)
			if along > 0.0 and (offset - step * minf(along, ESCAPE_REACH)).length() < _body_space(p):
				clear = false
				break
		if not clear:
			continue
		for distance in [1.5, 3.0, ESCAPE_REACH]:
			var sample: Vector3 = origin + step * distance
			for zone in nearby:
				if zone.danger_contains(sample) and (distance == ESCAPE_REACH or not zone.danger_contains(origin)):
					clear = false
					break
			if not clear:
				break
		if clear:
			exits += 1
			if exits >= 4:
				return Vector3.ZERO
			if exits == 1 or step.dot(colony.heading) > lane.dot(colony.heading):
				lane = step
	return lane if exits else Vector3.INF


## Brings a Band of `size` in from a street out of the picture.
func send(kind: String, size: int, leave := Vector3.ZERO) -> bool:
	var p := lead.position
	var ahead: Vector3 = p + colony.heading * 30.0
	var best := Vector3.INF
	var best_score := INF
	var ends: Array[Vector3] = scene._spawner.gates().duplicate()
	for cell: Vector2i in scene.chunks:
		ends.append(Vector3(cell.x, 0, cell.y) * 28.0)
	var shown := view.grow(3.5)
	var kept := view.grow(KEEP_AHEAD - 5.0)
	for end in ends:
		var flat := Vector2(end.x, end.z)
		if end.distance_to(p) < ENTER_MIN or shown.has_point(flat) or not kept.has_point(flat):
			continue
		# If all entries face the last exit, retry through _direct before
		# borrowing any heads. Timed arrivals do not pass an escape lane.
		if leave != Vector3.ZERO and leave.dot(p.direction_to(end)) > 0.5:
			continue
		# Before the Lead Rat, so it runs into them, but never always the same way.
		var score := end.distance_to(ahead) + dice.randf() * 12.0
		if score < best_score:
			best_score = score
			best = end
	if not best.is_finite():
		return false
	var band := new_band(kind)
	band.waiting = size
	band.anchor = best
	band.home = best
	var cell: Vector2i = scene.coordinate_at(best)
	var here: Vector2i = scene.coordinate_at(p)
	if band.style != "market":
		band.route = _route(cell, here)
		if kind in ["pilgrims", "flagellants", "fishwives", "shepherds"]:
			# Straight on past the Lead Rat and out on the other side.
			var on := here - cell
			band.route.append_array(_route(here, here + Vector2i(clampi(on.x, -1, 1), clampi(on.y, -1, 1))))
		if band.route.size():
			band.heading = (band.route[0] - best).normalized()
	bands.append(band)
	if scene.vigil and abbey == null:
		scene.vigil.charge(band)
	arrivals += 1
	heads += size
	_last_kind = kind
	if not seen.has(kind) and ARRIVALS.has(kind) and (kind != "guards" or scene.director.area_elapsed() >= Clock.WATCH):
		seen[kind] = scene.director.elapsed
		scene.get_node("HUD").toast(ARRIVALS[kind])
	return true


## A Band of `size` set down at `at` by the First Night (docs/adr/0013): it comes out
## there as a Band sent from out of the picture would, and keeps to it.
func place_band(kind: String, at: Vector3, size: int, heading := Vector3.RIGHT) -> Band:
	var band := new_band(kind)
	band.waiting = size
	band.anchor = at
	band.home = at
	band.heading = heading
	bands.append(band)
	heads += size
	return band


func _route(from: Vector2i, to: Vector2i) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var at := from
	while at != to:
		if absi(to.x - at.x) >= absi(to.y - at.y):
			at.x += signi(to.x - at.x)
		else:
			at.y += signi(to.y - at.y)
		out.append(Vector3(at.x, 0, at.y) * 28.0)
	return out


func _fill(delta: float) -> void:
	var made := 0
	for i in range(bands.size() - 1, -1, -1):
		var band := bands[i]
		if band.waiting <= 0 and band.living <= 0:
			bands.remove_at(i)
			continue
		band.gap -= delta
		while band.waiting > 0 and made < BORN_PER_FRAME and people.size() < CAP and (band.gap <= 0.0 or band.style == "market"):
			if not _enter(band):
				band.gap = 0.3
				band.late += 0.3
				break
			made += 1
			if band.style != "market":
				if band.rank % band.columns == 0:
					band.gap = 1.25 / band.speed
					break
		if band.waiting > 0 and (band.late > 6.0 or not in_sight(band.home, KEEP_AHEAD + 8.0)):
			_repay(band, band.waiting)  # who never came costs nothing
			band.waiting = 0


## False where they could not come out unseen.
func _enter(band: Band) -> bool:
	var place := band.home
	var slot := Vector2.ZERO
	if band.style == "market":
		# A long press of people along the street, thickest in the middle.
		var spread := sqrt(dice.randf()) * (4.0 + 0.14 * band.living)
		place += Vector3(dice.randf_range(-1.0, 1.0) * spread * 1.6, 0, dice.randf_range(-1.0, 1.0) * minf(spread, 3.6))
	elif band.kind != "retinue":
		slot = Vector2(band.rank % band.columns - (band.columns - 1) * 0.5, floorf(band.rank / float(band.columns)))
		place += Vector3(-band.heading.z, 0, band.heading.x) * slot.x * 1.15
		# The picture has caught up with the end of the street: they come from further back.
		for back in 12:
			if not in_sight(place, 1.5):
				break
			place -= band.heading
	else:
		if not is_instance_valid(band.boss):
			return false
		slot = Vector2(band.rank / float(RETINUE), 0)
		place = band.boss.position + Vector3(2.0, 0, 0).rotated(Vector3.UP, TAU * slot.x)
	var flat := colony.nav.resolve_xy(Vector2(place.x, place.z))
	place = Vector3(flat.x, 0, flat.y)
	if in_sight(place, 1.2) or not colony.nav.bounds.grow(-1.0).has_point(flat) or colony.nav.is_blocked_xy(flat.x, flat.y):
		return false
	recruit(band, place, slot)
	return true


## Somebody new for a Band, standing at `place`.
func recruit(band: Band, place: Vector3, slot: Vector2) -> Person:
	var p: Person = _idle.pop_back() if _idle.size() else _new_person()
	band.waiting -= 1
	band.living += 1
	band.total += 1
	p.band = band
	p.role = band.roles[dice.randi() % band.roles.size()]
	p.prop = ""
	p.task = Person.NOTHING
	p.slot = slot
	p.state = Person.MARCH
	if band.hue_and_cry:
		p.state = Person.CHARGE
		p.task = Person.LEAD
		match band.kind:
			"abbey_guard":
				pass  # the Guard carry their own gear
			"ratters":
				p.prop = "stick"
			"mob":
				p.prop = "hunter" if band.rank % 4 == 0 else "torch" if dice.randf() < 0.55 else "fork"
			"pikemen":
				p.prop = "hunter"
			"firewatch":
				p.prop = "hunter" if band.rank % 4 == 0 else "torch"
			"men_at_arms":
				p.prop = "standard" if band.rank % 5 == 0 else "hunter"
			"sailors", "press_gang":
				p.prop = "fork"
			"harbour_watch", "harbour_pikemen", "harbour_wardens":
				p.prop = "standard" if band.kind == "harbour_wardens" and band.rank % 5 == 0 else "torch" if p.role == "lantern_watchman" else "hunter"
			"gravediggers", "mattock_men":
				p.prop = "fork"
			"pit_watch", "pyre_keepers", "pit_wardens":
				p.prop = "standard" if band.kind == "pit_wardens" and band.rank % 5 == 0 else "torch"
			"pitchfork_levy", "flail_men", "shire_muster":
				p.prop = "standard" if band.kind == "shire_muster" and band.rank % 5 == 0 else "fork"
			"reapers", "harvest_reapers":
				p.prop = "fork"
			_:
				p.prop = "hunter" if band.rank % 5 == 0 else band.prop
	else:
		match band.style if band.style != "" else band.kind:
			"monks":
				p.task = Person.RATS
			"lay_brothers", "abbey_guard":
				p.task = Person.LINE
			"pilgrims":
				if band.rank % 7 == 0:
					p.prop = "cross"
			"fishwives":
				p.prop = ""
			"sailors":
				p.task = Person.LEAD if band.rank % 5 == 2 else Person.RATS
				p.prop = "fork"
			"harbour_watch":
				p.task = Person.LEAD if band.rank % 9 == 3 else Person.FLANK if absf(slot.x) > 1.9 else Person.LINE
				p.prop = "standard" if band.kind == "harbour_wardens" and band.rank % 5 == 0 else "torch" if p.role == "lantern_watchman" else "hunter"
			"gravediggers":
				p.task = Person.LEAD if band.rank % 5 == 2 else Person.RATS
				p.prop = "fork"
			"pit_watch":
				p.task = Person.LEAD if band.rank % 9 == 3 else Person.FLANK if absf(slot.x) > 1.9 else Person.LINE
				p.prop = "standard" if band.kind == "pit_wardens" and band.rank % 5 == 0 else "torch"
			"peasant_levy":
				p.task = Person.LEAD if band.rank % 7 == 2 else Person.RATS
				p.prop = "standard" if band.kind == "shire_muster" and band.rank % 5 == 0 else "fork"
			"reapers":
				p.task = Person.LEAD if band.rank % 4 == 1 else Person.RATS
				p.prop = "fork"
			"shepherds":
				p.task = Person.NOTHING
				p.prop = "stick"
			"ratters":
				p.task = Person.LEAD if band.rank % 3 == 0 else Person.RATS
				p.prop = "stick"
			"mob":
				# Most beat at the rats; every seventh is after the Lead Rat itself.
				p.task = Person.LEAD if band.rank % 7 == 2 else Person.RATS
				if band.kind == "firewatch":
					p.prop = "hunter" if p.task == Person.LEAD else "torch"
				else:
					p.prop = "hunter" if p.task == Person.LEAD else "torch" if dice.randf() < 0.4 else "fork" if dice.randf() < 0.75 else ""
			"guards":
				p.task = Person.LEAD if band.rank % 9 == 3 else Person.FLANK if absf(slot.x) > 1.9 else Person.LINE
				if band.kind == "pikemen":
					p.prop = "hunter"
				elif band.kind == "men_at_arms":
					p.prop = "standard" if band.rank % 5 == 0 else "hunter"
				else:
					p.prop = "hunter" if p.task == Person.LEAD else ""
			"retinue":
				p.task = Person.RATS
				if is_harbour():
					p.prop = "standard" if band.rank % 4 == 0 else ("torch" if p.role == "lantern_watchman" else "hunter")
				elif is_pits():
					p.prop = "standard" if band.rank % 4 == 0 else "torch"
				elif is_countryside():
					p.prop = "standard" if band.rank % 4 == 0 else "fork"
				else:
					p.prop = "standard" if band.rank % 4 == 0 else ""
				p.state = Person.ESCORT
			"market":
				p.state = Person.MILL
				p.spot = place
				if is_countryside() and band.kind == "peasants" and band.rank % 2 == 0:
					p.prop = "fork"
	# Origin takes precedence over props and shared figure roles. A patrol
	# uses the Watch's figures but has no line or Rout.
	# A rite's keepers, like an Elite, are an encounter the player walks into, not the
	# ordinary town of T2: without leave they would flee the swarm and the rite would fail.
	p.may_fight = band.patrol or band.kind in ["elite", "keepers", "retinue", "archers", "crew"] or (
		(band.kind in HOSTILE or band.kind == "peasants" or (band.kind == "flagellants" and pits != null)) and band.kind not in ["ratters", "mob"]
		and scene.director.area_elapsed() >= Clock.WATCH
		and (p.role not in Person.FLEEING_ROLES or band.kind in Person.NON_FLEEING_KINDS))
	if band.patrol:
		p.task = Person.LEAD
	elif not p.may_fight and band.kind in HOSTILE:
		p.task = Person.NOTHING
		p.state = Person.MARCH
	band.rank += 1
	p.seed_value = dice.randf() * 10.0
	p.size = dice.randf_range(0.94, 1.08) * band.body_scale
	p.cooldown = dice.randf_range(0.3, 1.4)
	p.touch_left = 0.0
	p.wait = dice.randf_range(0.0, 2.0)
	p.flee_wait = 0.0
	if p.state == Person.MILL and p.fleeing_role():
		p.flee_wait = p.wait
		p.wait = 0.05
	p.velocity = Vector3.ZERO
	p.position = place
	p.mark = place
	p.still = 0.0
	p.tries = 0
	p.detour_left = 0.0
	p.field_left = 0.0
	p.warned = 0.0
	p.bitten_at = -1.0
	p.door = null
	p.blind_left = 0.0
	p.dropped_prop = ""
	p.side = 1.0 if dice.randf() < 0.5 else -1.0
	p.yaw = atan2(band.heading.x, band.heading.z)
	if p.infection.has_meta("plated"):
		p.infection.remove_meta("plated")
	p.infection.renew(band.gain)
	p.fallen = false
	p.add_to_group("townsfolk")
	people.append(p)
	peak = maxi(peak, people.size())
	p.perch = Vector3.ZERO
	if band.host:
		band.host.enlist(p)
	if band.plated or band.kind in ["guards", "retinue"]:
		Armour.equip(p.infection, true)
	elif p.prop in ["fork", "torch"] and band.kind != "peasants":
		Armour.equip(p.infection, false)
	if harbour != null:
		harbour.on_recruit(p)
	if pits != null:
		pits.on_recruit(p)
	if fields != null:
		fields.on_recruit(p)
	return p


## An Exterminator brings a few of the Watch round him and two standards.
func _guard(boss: Node3D) -> void:
	if not boss.is_in_group("exterminator"):
		return
	var rspec: Array = HARBOUR_RETINUE_SPEC if is_harbour() else (PITS_RETINUE_SPEC if is_pits() else (COUNTRYSIDE_RETINUE_SPEC if is_countryside() else RETINUE_SPEC))
	var band := Band.new()
	var escort := "guards"
	if harbour:
		escort = "harbour_watch"
	elif pits:
		escort = "pit_watch"
	elif fields:
		escort = "flail_men"
	elif abbey:
		escort = "abbey_guard"
	_set_tier(band, pressure.ladder.rung_of(escort))
	band.kind = "retinue"
	band.style = "retinue"
	band.plated = true
	band.ranked = true
	band.body_scale = 1.06
	band.columns = 1
	band.speed = float(rspec[4])
	band.gain = float(rspec[5]) / (1.0 + 0.16 * _minute()) / curse / _area_health_mult()
	band.roles = rspec[6]
	band.prop = str(rspec[7])
	band.boss = boss
	band.waiting = RETINUE
	band.roused = true
	band.anchor = boss.position
	band.home = boss.position
	bands.append(band)
	if boss.has_method("admit_patients"):
		boss.admit_patients(self,band)


func _new_person() -> Person:
	var p := Person.new() if _reserve.is_empty() else _reserve.pop_back() as Person
	p.order = _made
	_made += 1
	p.add_to_group("crowd")
	p.add_to_group("townsfolk")  # the director registers whoever enters in this group
	add_child(p)
	p.infection.died.connect(_fall.bind(p))
	p.infection.struck.connect(_band_struck.bind(p))
	p.infection.value_changed.connect(_wounded.bind(p))
	return p


func _band_struck(until: int, p: Person) -> void:
	_flashed[p] = true
	if p.band:
		_bitten[p] = true
		p.band.struck_until = until
		if p.bitten_at < 0.0:
			p.bitten_at = _clock


func _wounded(value: float, p: Person) -> void:
	if value > 0 and p.is_in_group("townsfolk"):
		_bitten[p] = true
		if p.bitten_at < 0:
			p.bitten_at = _clock
	else:
		_bitten.erase(p)
	if Armour.shed(value, p, p.infection) and p.role != "abbey_guard":
		p.role = "unplated"


func leave(p: Person) -> void:
	if p.state == Person.AWAY:
		return
	if p.infection.is_infected():
		scene.director.infected_count = maxi(0, scene.director.infected_count - 1)
	left_count += 1
	_send_off(p)


## What the Vigilance director lent for `n` of `band` comes back to it.
func _repay(band: RefCounted, n: int) -> void:
	var price: float = band.price
	if price > 0.0 and n > 0 and scene.vigil:
		scene.vigil.repay(price * n)


func _send_off(p: Person) -> void:
	if abbey != null:
		abbey.on_remove(p)
	if harbour != null:
		harbour.on_remove(p)
	if pits != null:
		pits.on_remove(p)
	if fields != null:
		fields.on_remove(p)
	p.state = Person.AWAY
	# A blow begun before it was sent off never lands: its leave goes with it.
	p.may_fight = false
	p.velocity = Vector3.ZERO
	p.blind_left = 0.0
	p.dropped_prop = ""
	p.band.living -= 1
	_repay(p.band, 1)
	p.remove_from_group("townsfolk")
	_bitten.erase(p)
	_flashed.erase(p)
	p.infection.set_physics_process(false)
	people.erase(p)
	_idle.append(p)


## Indoors: out of the street and out of reach, still of their Band.
func tuck_away(p: Person) -> void:
	p.velocity = Vector3.ZERO
	p.remove_from_group("townsfolk")
	_bitten.erase(p)
	_flashed.erase(p)
	p.infection.set_physics_process(false)
	people.erase(p)


func bring_back(p: Person) -> void:
	p.add_to_group("townsfolk")
	if p.infection.value > 0.0:
		_bitten[p] = true
	if p.infection.slow_rate > 0.0:
		p.infection.set_physics_process(true)
	people.append(p)


func forget_hidden(p: Person) -> void:
	if harbour != null:
		harbour.on_remove(p)
	if pits != null:
		pits.on_remove(p)
	if fields != null:
		fields.on_remove(p)
	if p.infection.is_infected():
		scene.director.infected_count = maxi(0, scene.director.infected_count - 1)
	p.band.living -= 1
	_repay(p.band, 1)
	_idle.append(p)


# ------------------------------------------------------------------ what they do
func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	if scene.director.has_ended():
		_clock += delta
		if figures:
			_cheer()
		return
	var started := Time.get_ticks_usec()
	InfectionComponent.calm = Settings.reduce_motion
	# The Hourglass: nobody walks, decides, strikes or looses; arrows hang where
	# they are. The dead still fall and the picture is still drawn.
	var held := Hourglass.held()
	_draw_clock += delta
	view = scene.view_rect()
	if not held:
		_tick += 1
		_clock += delta
	# Releasing Surge recalls even during the Hourglass. Its time doesn't run down.
	_step_rout()
	if not held:
		_look(delta)
		# The First Night (docs/adr/0013) sends its few people itself (place_band()).
		if scene.first_night == null:
			_direct(delta)
		_fill(delta)
		# Prepare one detached pair between recruitment waves. Registration and order belong to entry.
		if _idle.is_empty() and _reserve.size() < 16:
			_reserve.append(Person.new())
		for band in bands:
			_march(band, delta)
			if band.tier > 0:
				band.refill(delta)
		_strike_gap = maxf(0.0, _strike_gap - delta)
		_touch_gap = maxf(0.0, _touch_gap - delta)
		_step_strikes(delta)
		if scene.first_night == null:
			if abbey == null:
				volleys.step(delta)
				siege.step(delta)
			else:
				abbey.step(delta)
			pressure.step(delta)
		if harbour != null:
			harbour.step(delta)
		if pits != null:
			pits.step(delta)
		if fields != null:
			fields.step(delta)
		minds.tick(delta)
	# At ward scale submit the twelve authored poses. Closer views also
	# show travel between poses. Steering, wounds and projectiles keep ticking.
	var drawing := floori(_draw_clock * (12.0 if scene._camera.size >= 55.0 else 24.0))
	var redraw: bool = figures != null and (scene._camera.size < 36.0 or drawing != _last_drawing)
	_last_drawing = drawing
	if redraw:
		figures.begin()
		volleys.archers.figures.begin()
	if figures:
		siege.figures.begin()
	var pose_clock := floori(_clock * 12.0)
	var kept := view.grow(KEEP_AHEAD)
	var behind := view.grow(KEEP_BEHIND)
	var drawn_view := view.grow(4.0)
	minds.prepare_room(delta)
	# Decisions may withdraw or recruit a person. Keep this tick's original order.
	_calls.make_room = minds.make_room.bind(delta)
	_calls.draw = _draw_person.bind(pose_clock)
	var far := minds.walk.advance(people.duplicate(), {"delta": 0.0 if held else delta, "tick": 1 if held else _tick,
		"period": HELD_PERIOD if held else THINK, "lead": lead,
		"heading": colony.heading, "clock": _clock, "pose_clock": pose_clock, "touch_gap": _touch_gap,
		"invulnerable": lead._invulnerable_left, "behind": behind, "kept": kept, "view": drawn_view, "redraw": redraw,
		"rooms": minds.any_room(), "calm": Settings.reduce_motion, "bosses": not held and not bosses.is_empty()}, _calls)
	if not held:
		_stand_in_the_way(delta)
	for p: Person in far:
		if p.band != null and p.band.hue_and_cry and p.position.distance_squared_to(lead.position) < 58.0 * 58.0:
			continue
		leave(p)
	_step_flung(delta, redraw)
	for corpse in _meals:
		if corpse.meals_left > 0:
			corpse.age += delta
			if corpse.age > MEAL_TIME:
				corpse.meals_left = 0
				corpse.remove_from_group("corpses")
	_meal_tick += 1
	if redraw:
		volleys.draw()
		Armour.draw_resident_shields(self)
		volleys.archers.draw(pose_clock)
		volleys.archers.figures.finish()
		_draw_standards(pose_clock)
		if scene.wide_street:
			scene.wide_street.draw_residents(figures, pose_clock)
		_flash_struck(pose_clock, drawn_view)
		figures.finish()
	if figures:
		siege.draw()
		siege.figures.finish()
	_hold_rout()
	last_us = Time.get_ticks_usec() - started
	peak_us = maxi(peak_us, last_us)
	total_us += last_us
	ticks += 1


func _draw_held(p: Person) -> void:
	if p.band.kind == "elite":
		elite_art.held(p)
	elif p.held_pose >= 0:
		figures.draw(p.role, p.held_xf, p.held_pose, 0.35, p.seed_value)


func _draw_plate(cracked: int, xf: Transform3D) -> void:
	volleys.archers.figures.place("plate%d" % cracked, xf)


## The Lead Rat is dead: everyone left in the street holds up what they have.
func _cheer() -> void:
	figures.begin()
	var beat := floori(_clock * 12.0)
	for p in people:
		if not in_sight(p.position, 4.0):
			continue
		var to := lead.position - p.position
		p.yaw = lerp_angle(p.yaw, atan2(to.x, to.z), 0.1)
		if p.band.kind == "elite":
			elite_art.gloat(p)
			continue
		var up := (beat / 3 + p.order) % 4
		var xf := Transform3D(Basis(Vector3.UP, p.yaw).scaled(Vector3.ONE * p.size), p.position + Vector3.UP * (0.35 if up == 1 and not Settings.reduce_motion else 0.0))
		figures.draw(p.role, xf, Figures.ATTACK + mini(up, 1) if p.position.distance_squared_to(lead.position) < 900.0 else Figures.IDLE, 0.0, p.seed_value)
		if p.prop != "":
			figures.draw_prop(p.prop, xf)
	if scene.wide_street:
		scene.wide_street.draw_residents(figures, beat)
	figures.finish()


func _march(band: Band, delta: float) -> void:
	if band.style == "market" or band.roused:
		return
	if band.route.is_empty():
		if (band.patrol or band.kind in HOSTILE) and not pressure.is_retired(band.kind):
			band.route = _route(scene.coordinate_at(band.anchor), scene.coordinate_at(lead.position))
			if band.route.is_empty():
				band.route.append(lead.position)
		else:
			band.route.append(band.anchor + band.heading * 28.0)
	var to := band.route[0] - band.anchor
	to.y = 0.0
	if to.length() < 0.6:
		band.route.pop_front()
		return
	band.heading = to.normalized()
	var march_speed: float = band.speed
	if pits != null and band.kind == "flagellants" and pits.band_has_frenzy(band):
		march_speed *= 1.35
	band.anchor += band.heading * march_speed * delta
	if (band.patrol or band.kind in HOSTILE) and band.anchor.distance_squared_to(lead.position) < 15.0 * 15.0:
		band.roused = true


## Five times a second: who fights, where each Band is, what stands near.
func _look(delta: float) -> void:
	_look_left -= delta
	if _look_left > 0.0:
		return
	_look_left = 0.2
	colony_weight = effects.breeds.colony_weight()
	var contacts := {}
	bosses.clear()
	if not get_tree().has_group("archangel"):
		for node: Node in get_tree().get_nodes_in_group("exterminator"):
			if node.get("is_beaten") != true:
				bosses.append(node as Node3D)
	for band in bands:
		band.breakable = band.tier > 0 and colony_weight >= band.break_line
		band.rats_on = 0
		band.weight_on = 0.0
		band.adults_on.clear()
		band.middle = Vector3.ZERO
		band.bitten = 0
		band.share = 100.0 * band.dead
	var alive := {}
	var far := {}
	var cam := get_viewport().get_camera_3d()
	var away := Vector3.FORWARD
	if cam != null:
		away = -cam.global_basis.z
		away.y = 0.0
		away = away.normalized() if away.length_squared() > 0.0001 else Vector3.FORWARD
	hostiles = 0
	_near.clear()
	for p in people:
		alive[p.band] = int(alive.get(p.band, 0)) + 1
		p.band.middle += p.position
		var depth := p.position.dot(away)
		if depth > float(far.get(p.band, -INF)):
			far[p.band] = depth
			p.band.back = p.position
		if p.infection.value > 0.0:
			p.band.bitten += 1
			p.band.share += p.infection.value
		if p.hostile():
			hostiles += 1
			if p.band.tier > 0 and not p.held and p.state not in [Person.STEP, Person.REEL]:
				_mark_contact(contacts, p)
			if p.position.distance_squared_to(lead.position) < 20.0:
				_near.append(p)
	_weigh_contacts(contacts)
	for band in bands:
		if not alive.has(band):
			band.rout_at = INF
			continue
		band.middle /= float(alive[band])
		if band.ranked and band.tier >= ROUT_FIRST_TIER:
			_check_rout(band)
		band.share /= 100.0 * maxi(1, band.total)
		var out: Vector3 = band.middle - lead.position
		out.y = 0.0
		var gap := out.length()
		if not band.ranked or not band.roused or gap < 0.5:
			continue
		if band.front == Vector3.ZERO or band.front.dot(out) < -0.9 * gap:
			band.front = out / gap
		band.front = band.front.lerp(out / gap, 0.06).normalized()
		band.held = band.held + 0.2 if gap < 13.0 else maxf(0.0, band.held - 0.1)


func _contact_reach(p: Person) -> float:
	if harbour:
		if HarbourFolk.is_sailor(p):
			return HarbourFolk.BOATHOOK_HOOK_REACH
		if HarbourFolk.is_watch(p):
			return HarbourFolk.PIKE_SWING_REACH
	return CONTACT


## The native follower hash cheaply rejects empty stretches of street. Mark the
## cells each fighter reaches so even a wide Cordon counts at its edge, not its middle.
func _mark_contact(cells: Dictionary, p: Person) -> void:
	var reach := _contact_reach(p)
	var at := p.position
	if effects.arms.giants.beasts.is_empty() and not colony.sim.nearest_follower(at, reach).is_finite():
		return
	# All fighters of a Band have the same reach. Keep their positions together
	# so a rat in overlapping ranks needs only the nearest fighter of each Band.
	var band: Band = p.band
	band.reach_squared = reach * reach
	for x in range(floori((at.x - reach) / CONTACT_CELL), floori((at.x + reach) / CONTACT_CELL) + 1):
		for z in range(floori((at.z - reach) / CONTACT_CELL), floori((at.z + reach) / CONTACT_CELL) + 1):
			var cell := Vector2i(x, z)
			var ranks: Dictionary = cells.get_or_add(cell, {})
			var points: PackedVector3Array = ranks.get_or_add(band, PackedVector3Array())
			points.append(at)


## One pass over stable ids for all Bands and the Lead Rat. Pups count for
## blows only. A scattered Adult cannot help break a line on its way out.
func _weigh_contacts(cells: Dictionary) -> void:
	surge_weight = 0.0
	if cells.is_empty() and not colony.surging:
		return
	var sim := colony.sim
	var weights: Array = effects.breeds.WEIGHT
	var check_state := sim.outdoor_count() != sim.rat_count()
	var surging := colony.surging
	var center := lead.position
	var giants: Node = effects.arms.giants
	var ids := sim.rat_ids()
	# Negative IDs mark Giants. They add weight without counting towards blows.
	for i in giants.weight_count():
		ids.append(-1 - i)
	var empty := {}
	for id in ids:
		var at: Vector3
		if id >= 0:
			at = sim.rat_position(id)
		else:
			at = giants.king_at if giants.king else giants.beasts[-1 - id].pos
		var near_lead := surging and at.distance_squared_to(center) <= SURGE_RADIUS * SURGE_RADIUS
		var cell := Vector2i(floori(at.x / CONTACT_CELL), floori(at.z / CONTACT_CELL))
		var ranks: Dictionary = cells.get(cell, empty)
		if not near_lead and ranks.is_empty():
			continue
		var weight := 0.0
		if id < 0:
			weight = effects.breeds.GIANT_WEIGHT
		elif check_state and sim.rat_state(id) >= ColonySim.STATE_FUNNEL_IN:
			continue
		elif not sim.rat_is_pup(id) and not scattered.has(id):
			weight = weights[sim.rat_breed(id)]
		if near_lead:
			surge_weight += weight
		if not ranks.is_empty():
			_count_contact(ranks, at, id, weight)


func _count_contact(ranks: Dictionary, at: Vector3, id: int, weight: float) -> void:
	for band: Band in ranks:
		var points: PackedVector3Array = ranks[band]
		var nearest := TownTargets.nearest_slot(points, at)
		if at.distance_squared_to(points[nearest]) > band.reach_squared:
			continue
		band.weight_on += weight
		if id >= 0:
			band.rats_on += 1
			if weight > 0.0 and band.ranked and band.tier >= ROUT_FIRST_TIER:
				band.adults_on.append(id)


func _check_rout(band: Band) -> void:
	if not colony.surging or band.adults_on.is_empty() or band.break_line <= ROUT_MULT * band.weight_on:
		band.rout_at = INF
		return
	if _clock < band.rout_at:
		if is_inf(band.rout_at):
			band.rout_at = _clock + ROUT_CONTACT
		_look_left = minf(_look_left, band.rout_at - _clock)
		band.rout_mark = _gather(band.adults_on, ROUT_MARK_MIN, ROUT_MARK_MOST)
		return
	band.rout_at = INF
	var sim := colony.sim
	for id in band.adults_on:
		# A point lure claims only the Adult standing here. The native sim
		# keeps it from Biting or Feeding and leaves existing lures alone.
		var at := sim.rat_position(id)
		var caught := sim.lure_adults(at, at, 0.0, 1)
		if caught.is_empty():
			continue
		var away := at - band.middle
		if away.is_zero_approx():
			away = Vector3.RIGHT.rotated(Vector3.UP, id * 2.4)
		sim.lure_goal(caught[0], at + away.normalized() * ROUT_DISTANCE)
		scattered[caught[0]] = _clock + ROUT_RECALL


## The rout's two warnings, printed as the telegraphs are. While a Band's contact
## runs down, its mark fills over the Adults about to scatter in the enemy's ink.
## Once they run, a small mark of ours fills on each of them for the two seconds
## left to call them back, and goes when they are called back or lost.
func _hold_rout() -> void:
	var vfx: Node = InkEffects.get_vfx(get_tree())
	if vfx == null or vfx.areas == null:
		return
	var telegraph: int = vfx.Areas.Kind.TELEGRAPH
	for band in bands:
		if is_finite(band.rout_at) and band.rout_mark.z > 0.0:
			var t := _stepped(band.rout_at - _clock, ROUT_CONTACT)
			vfx.areas.hold(telegraph, Vector3(band.rout_mark.x, 0.0, band.rout_mark.y), band.rout_mark.z, EnemyInk.mark_or(vfx.Areas.RED), t, 0, true)
	if scattered.is_empty():
		return
	# Each Adult that ran carries a small mark of ours filling until it is lost.
	var view: float = scene._camera.size if scene._camera else 34.0
	var radius := clampf(view * 0.017, 0.35, 1.2)
	var sim := colony.sim
	var shown := 0
	for id: int in scattered:
		if shown >= ROUT_MARKS:
			break
		if sim.has_rat(id):
			vfx.areas.hold(telegraph, sim.rat_position(id), radius, vfx.Areas.RED, _stepped(scattered[id] - _clock, ROUT_RECALL), 0, true)
			shown += 1


## The middle of these Adults and how far they stand from it, kept between `least` and `most`.
func _gather(ids: PackedInt32Array, least: float, most: float) -> Vector4:
	var sim := colony.sim
	var sum := Vector3.ZERO
	var at := PackedVector3Array()
	for id in ids:
		if sim.has_rat(id):
			at.append(sim.rat_position(id))
			sum += at[-1]
	if at.is_empty():
		return Vector4.ZERO
	var middle := sum / at.size()
	var far := 0.0
	for p in at:
		far = maxf(far, Vector2(p.x - middle.x, p.z - middle.z).length())
	return Vector4(middle.x, middle.z, clampf(far + 0.5, least, most), 0.0)


## How far a mark of `whole` seconds has filled with `left` to go, in whole
## drawings, twelve a second, as every telegraph steps.
func _stepped(left: float, whole: float) -> float:
	return clampf(floorf((whole - left) * 12.0) / (whole * 12.0), 0.0, 1.0)


func _step_rout() -> void:
	if colony.surging != _was_surging:
		_was_surging = colony.surging
		_look_left = 0.0
		for band in bands:
			band.rout_at = INF
	if scattered.is_empty():
		return
	var sim := colony.sim
	var lost := 0
	for id: int in scattered.keys():
		if not sim.has_rat(id):
			scattered.erase(id)
		elif not colony.surging:
			sim.release_lure(id)
			scattered.erase(id)
		elif _clock >= scattered[id]:
			sim.kill_rat(id)
			scattered.erase(id)
			lost += 1
	if lost:
		rout_losses += lost
		colony.settle()


## Asked by the native step when its time has come: a swing or a jab comes down; who stood idle with a task takes it up again.
func _resolve(p: Person) -> void:
	if not p.may_fight:
		return
	match p.state:
		Person.STRIKE:
			var to := lead.position - p.position
			p.yaw = atan2(to.x, to.z)
			if p.wait <= 0.0:
				p.state = return_state(p)
		Person.SWING:
			if p.wait <= 0.0:
				p.state = return_state(p)
				var swing_r: float = SWING_REACH
				var swing_most: int = 2
				if harbour != null:
					if HarbourFolk.is_watch(p):
						swing_r = SWING_REACH * 1.35
						swing_most = 3
					elif HarbourFolk.is_sailor(p):
						swing_r = SWING_REACH * 1.25
						swing_most = 3 if harbour.in_active_knot(p) else 2
				# At close quarters the first street fighters leave an arm in
				# reach. Count a counterbite only on a real hit to an Adult.
				var reply := _counterbite(p, swing_r)
				if reply > 0.0:
					swing_most = 1
				var lost := Impact.boom(colony, p.aim, swing_r, swing_r * 2.0, 1.4, 0.0, swing_most)
				swings += lost
				p.band.swing_losses += lost
				if reply > 0.0 and p.state != Person.AWAY:
					p.infection.bite(reply, 0.0)
					if p.state == Person.AWAY:
						return
		Person.JAB:
			if p.wait <= 0.0:
				p.state = return_state(p)
				var jab_r: float = HarbourFolk.PIKE_JAB_REACH if harbour != null and HarbourFolk.is_watch(p) else JAB_REACH
				if p.position.distance_squared_to(lead.damage_point(p.position)) < jab_r * jab_r:
					touch(p)
		Person.MILL:
			if p.hostile():
				p.state = Person.CHARGE
		Person.CHARGE, Person.ESCORT:
			var jab_trig_sq: float = 4.0 if harbour != null and HarbourFolk.is_watch(p) else 1.35
			if not p.fleeing_role() and p.touch_left <= 0.0 and _touch_gap <= 0.0 and p.position.distance_squared_to(lead.damage_point(p.position)) < jab_trig_sq and lead._invulnerable_left <= 0.15:
				_touch_gap = 0.25
				p.state = Person.JAB
				p.wait = JAB_TIME
				p.touch_left = JAB_AGAIN
				p.aim = lead.position
				p.velocity = Vector3.ZERO
				p.yaw = atan2(lead.position.x - p.position.x, lead.position.z - p.position.z)


func touch(p: Person) -> void:
	if not p.may_fight:
		return
	var from := p.position
	if lead._invulnerable_left > 0.0 or lead.is_dead or lead.movement.untouchable():
		return
	touches += 1
	lead.hit(TOUCH, from, "armed jab", p)
	lead.knockback(from, 1.5)
	InkEffects.play(get_tree(), &"stomp", lead.position)


func _body_space(p: Person) -> float:
	if harbour != null and HarbourFolk.is_watch(p):
		return HarbourFolk.PIKE_RANK
	return RANK if p.band.ranked or p.band.kind in ["guards", "retinue"] else BODY


## The Lead Rat cannot walk through a rank; a Surge with its rats behind it can.
func _stand_in_the_way(delta: float) -> void:
	if lead.is_dead or lead.is_hidden or lead.movement.left > 0.0:
		return
	var at := lead.position
	var push := Vector3.ZERO
	for p in _near:
		if p.state == Person.AWAY or p.state == Person.REEL or p.state == Person.STEP or not p.hostile() or p.band.tier == 0 or p.band.patrol:
			continue
		var keep := _body_space(p)
		var off := at - p.position
		off.y = 0.0
		var d := off.length()
		if d >= keep:
			continue
		if p.band.breaks(lead.bulk, colony.surging, surge_weight):
			p.state = Person.REEL
			p.wait = 0.9
			p.cooldown = maxf(p.cooldown, 1.2)
			p.touch_left = 1.4
			var away := -off / maxf(d, 0.1)
			p.velocity = (away + colony.heading * 0.6).normalized() * 7.0
			broken_ranks += 1
			InkEffects.play(get_tree(), &"stomp", p.position)
			continue
		push += off / maxf(d, 0.05) * (keep - d)
	if push == Vector3.ZERO:
		return
	blocked += 1
	push = push.limit_length(maxf(6.5, (lead.velocity as Vector3).length()) * delta)
	var flat := colony.nav.resolve_xy(Vector2(at.x + push.x, at.z + push.z))
	lead.position.x = flat.x
	lead.position.z = flat.y


## Everyone near enough to have seen it runs.
func rout(radius: float) -> void:
	for p in people:
		if p.position.distance_squared_to(lead.position) < radius * radius and not p.state in [Person.STRIKE, Person.STEP, Person.SHELTER]:
			minds._run(p)
			var hold := dice.randf_range(2.0, 3.5)
			if p.fleeing_role():
				p.flee_wait = hold
				p.wait = 0.0
			else:
				p.wait = hold


## Pecked by crows: drops a hostile weapon for a while, cancels any wind-up and stumbles.
func blind(p: Person, duration: float) -> bool:
	if p == null or p.state == Person.AWAY or p.held or p.infection.is_dead():
		return false
	if p.band == null or p.band.kind == "elite" or p.is_in_group("exterminator"):
		return false
	var dur := duration * (0.65 if p.band.ranked or p.band.kind in ["guards", "retinue"] else 1.0)
	if dur <= 0.0:
		return false
	var fresh := p.blind_left <= 0.0
	p.blind_left = maxf(p.blind_left, dur)
	p.cooldown = maxf(p.cooldown, p.blind_left + 0.35)
	p.touch_left = maxf(p.touch_left, p.blind_left + 0.35)
	if p.prop in ["torch", "fork", "stick", "hunter"] and p.dropped_prop == "":
		p.dropped_prop = p.prop
		p.prop = ""
	if p.state in [Person.STRIKE, Person.SWING, Person.JAB, Person.ARM, Person.ALARM, Person.SHELTER, Person.CHARGE, Person.ESCORT, Person.MARCH, Person.MILL]:
		p.state = Person.PANIC
		p.wait = 0.0
	elif p.state == Person.PANIC:
		p.wait = 0.0
	return fresh


# Two connected blows and a normal Bite trade a fresh Adult for a Ratter.
# The opening pressure fades out as ranked fighters arrive. No automatic
# kill or remote retaliation on a miss, an armoured rank or a fleeing target.
func _counterbite(p: Person, radius: float) -> float:
	if p.band.ranked or p.band.plated or p.band.kind not in ["ratters", "mob", "sailors", "gravediggers", "pitchfork_levy", "peasant_levy"]:
		return 0.0
	var opening := 1.0 - smoothstep(2.6, 4.0, scene.director.town_minutes())
	if opening <= 0.0 or p.position.distance_squared_to(p.aim) > 2.25:
		return 0.0
	var sim := colony.sim
	if int(sim.query_crowd(p.aim, radius + 0.2)["count"]) == 0:
		return 0.0
	var nearest := radius * radius
	var adult := false
	for id in sim.rat_ids():
		var d2 := p.aim.distance_squared_to(sim.rat_position(id))
		if d2 <= nearest and sim.rat_state(id) < ColonySim.STATE_FUNNEL_IN:
			nearest = d2
			adult = not sim.rat_is_pup(id)
	if not adult:
		return 0.0
	# A counter catches the arm past a raised fork or torch.
	var guard := 2.0 if p.prop in ["fork", "torch"] else 1.0
	var gain := maxf(0.1, p.band.gain * curse * _area_health_mult())
	return opening * guard * (47.5 + 0.25 * colony.synced_chunk) / gain


## A swing spends one blow from this person's Band, even if it misses.
func begin_swing(p: Person, at: Vector3) -> bool:
	if not p.may_fight or not p.band.spend_blow():
		return false
	p.state = Person.SWING
	p.wait = SWING_TIME
	var cd: float = dice.randf_range(0.85, 1.55)
	if harbour != null and harbour.in_active_knot(p):
		cd *= HarbourFolk.KNOT_CD_MULT
	p.cooldown = cd
	p.velocity = Vector3.ZERO
	p.aim = Vector3(at.x, 0, at.z)
	p.yaw = atan2(at.x - p.position.x, at.z - p.position.z)
	return true


func late() -> float:
	return clampf((scene.director.town_minutes() - LATE) * (8.0 / 11.0), 0.0, 8.0)


func begin_strike(p: Person) -> void:
	if not p.may_fight or _strike_gap > 0.0 or _strikes.size() >= STRIKES + int(late()):
		return
	var zone: DangerZone = _free_zones.pop_back() if _free_zones.size() else new_zone(STRIKE_RADIUS)
	var reach: float = STRIKE_REACH
	var dmg_bonus := 0.0
	var cd_mult := 1.0
	if harbour != null:
		if HarbourFolk.is_watch(p):
			reach = HarbourFolk.PIKE_STRIKE_REACH
		elif HarbourFolk.is_sailor(p):
			reach = HarbourFolk.BOATHOOK_STRIKE_REACH
			if harbour.in_active_knot(p):
				dmg_bonus = 1.0
				cd_mult = HarbourFolk.KNOT_CD_MULT
	# Some aim at where the Lead Rat is, some at where it is going.
	var at: Vector3 = lead.position + (lead.velocity as Vector3) * STRIKE_TIME * dice.randf_range(0.15, 0.95)
	at = p.position + (at - p.position).limit_length(reach)
	at.y = 0.0
	zone.set_circle(at, STRIKE_RADIUS, STRIKE_TIME)
	zone.position = at
	zone.show()
	zone.activate()
	_strikes.append({"zone": zone, "left": STRIKE_TIME, "person": p, "dmg_bonus": dmg_bonus})
	_strike_gap = STRIKE_GAP / (1.0 + 0.2 * late())
	p.state = Person.STRIKE
	p.wait = STRIKE_TIME + 0.2
	p.cooldown = dice.randf_range(1.4, 2.3) * cd_mult
	p.velocity = Vector3.ZERO


func _step_strikes(delta: float) -> void:
	for i in range(_strikes.size() - 1, -1, -1):
		var s := _strikes[i]
		var zone: DangerZone = s.zone
		s.left -= delta
		zone.danger_time_left = s.left
		var p: Person = s.person
		var alive: bool = p.may_fight and p.state == Person.STRIKE
		if alive and s.left > 0.0:
			var t := 1.0 - float(s.left) / STRIKE_TIME
			var grow := lerpf(0.08, 1.0, t * t)
			zone.get_child(1).scale = Vector3(grow, 1.0, grow)
			continue
		if alive:
			p.band.strike_losses += Impact.boom(colony, zone.danger_center, STRIKE_RADIUS, STRIKE_RADIUS * 2.0, 3.2, STRIKE_DAMAGE + float(s.get("dmg_bonus", 0.0)) + floorf(late() / 2.5), -1, false, "strike", p)
		zone.remove_from_group(DangerZone.GROUP)
		zone.hide()
		_free_zones.append(zone)
		_strikes.remove_at(i)


## Its ring stands above the backs of the rats, so a full street cannot hide it.
func new_zone(radius: float) -> DangerZone:
	var zone := DangerZone.new()
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = radius - 0.1
	torus.outer_radius = radius + 0.1
	torus.rings = 48
	torus.ring_segments = 5
	ring.mesh = torus
	ring.material_override = Ink.material(Ink.INK, &"Ink")
	ring.position.y = 0.85
	ring.scale.y = 0.4
	zone.add_child(ring)
	var edge := MeshInstance3D.new()
	var rim := TorusMesh.new()
	rim.inner_radius = radius - 0.22
	rim.outer_radius = radius - 0.07
	rim.rings = 48
	rim.ring_segments = 5
	edge.mesh = rim
	edge.material_override = Ink.material(Color("f4e6c3"), &"Ink")
	ring.add_child(edge)
	var fill := Node3D.new()
	fill.position.y = 0.11
	zone.add_child(fill)
	var disc := MeshInstance3D.new()
	var plate := CylinderMesh.new()
	plate.top_radius = radius
	plate.bottom_radius = radius
	plate.height = 0.02
	plate.radial_segments = 48
	disc.mesh = plate
	disc.material_override = Ink.material(EnemyInk.solid(), &"Ink")
	fill.add_child(disc)
	add_child(zone)
	return zone


## Whoever stands round where something heavy came down goes head over heels, and
## gets up where they land.
func fling(at: Vector3, radius: float, strength: float) -> void:
	for p in people:
		if p.state in [Person.AWAY, Person.STEP] or p.held or p.perch.y > 0.0:
			continue
		var off: Vector3 = p.position - at
		off.y = 0.0
		var far := off.length()
		if far > radius:
			continue
		var part := (1.0 - 0.7 * far / radius) * dice.randf_range(0.75, 1.1)
		knock_down(p, off / maxf(far, 0.1), strength * part)


## One person knocked down: thrown `metres` along `way` (flat, about a unit long),
## head over heels, to get up where they land. False for someone who cannot be
## (away, in a doorway, held, on a roof).
func knock_down(p: Person, way: Vector3, metres: float) -> bool:
	if p.state in [Person.AWAY, Person.STEP] or p.held or p.perch.y > 0.0:
		return false
	way.y = 0.0
	p.state = Person.REEL
	p.flight = 0.35 + 0.05 * metres
	p.flown = _clock
	p.velocity = way * metres / p.flight
	p.wait = p.flight + dice.randf_range(0.5, 0.9)
	p.cooldown = maxf(p.cooldown, p.wait + 0.4)
	p.touch_left = maxf(p.touch_left, p.wait + 0.4)
	p.yaw = atan2(-way.x, -way.z)
	flung += 1
	return true


## Keep the old scan's first unused slot, then the oldest meal, breaking
## ties by slot number. Avoid reading 144 Nodes for each fall in a chain.
func _next_meal() -> Corpse:
	var i := _meal_order.find(0)
	if i < 0:
		i = _meal_order.find(_meal_order.min())
	_meal_order[i] = _meal_tick
	return _meals[i]


## Leaves a dropped corpse (e.g. from a fleeing Pits Corpse-bearer) in the
## existing _meals / "corpses" pool and Bodies batch so the Colony Feeds on it
## identically to a fallen townsperson.
func drop_corpse(at: Vector3, role := "baker", yaw := 0.0, size := 1.0, seed_value := 0.0, anchor := Vector3.ZERO) -> Corpse:
	var meal := _next_meal()
	var flat_at := Vector3(at.x, 0.0, at.z)
	meal.generation += 1
	meal.max_meals = 1
	meal.max_gorge = false
	meal.meals_left = 1
	meal.eaten = false
	meal.age = 0.0
	meal.position = flat_at
	if not meal.is_in_group("corpses"):
		meal.add_to_group("corpses")
	if bodies != null:
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), flat_at)
		bodies.lay(role, xf.translated_local(-anchor), seed_value, meal)
		InkEffects.play(get_tree(), &"topple", flat_at, Vector3.ZERO, 0.7)
	return meal


# ------------------------------------------------------------------ how they fall
func _fall(p: Person) -> void:
	p.fallen = true
	var arms: Node = effects.arms
	var toss := Vector3.ZERO
	if arms.blast_force > 0.0:
		var out: Vector3 = p.position - arms.blast_at
		out.y = 0.0
		out = out.normalized() if out.length_squared() > 0.01 else Vector3.RIGHT.rotated(Vector3.UP, dice.randf() * TAU)
		toss = out * arms.blast_force * dice.randf_range(0.6, 1.25) + Vector3.UP * arms.blast_force * dice.randf_range(0.7, 1.15)
	var at := p.position
	# The Swollen Dead: a Bloater's burst throws its dead, to burst where they land,
	# and for a breath after, those who die where it struck.
	var swollen: bool = toss != Vector3.ZERO and effects.breeds.thrown_from(at, toss)
	if toss == Vector3.ZERO:
		toss = effects.breeds.thrown_near(at)
		swollen = toss != Vector3.ZERO
	p.band.dead += 1
	if p.band.cordon_active and pressure:
		pressure.on_cordon_person_died(p)
	minds.doors.inside.erase(p)
	p.door = null
	_send_off(p)
	if p.held:
		# Whatever has them keeps the body.
		p.held = false
		return
	# Reuse a finished meal first. In a full street the freshest dead still feed.
	var meal := _next_meal()
	var meals := 1
	if p.band.kind == "elite":
		meals = 5 if p.band.company != null and bool(p.band.company.get("anointed")) else 4
	meal.generation += 1
	meal.max_meals = meals
	meal.max_gorge = p.band.kind == "elite"
	meal.meals_left = meals
	meal.eaten = false
	meal.age = 0.0
	meal.position = at
	if not meal.is_in_group("corpses"):
		meal.add_to_group("corpses")
	if not figures:
		# Without a rendered fall the spill and shake happen here.
		var elite: bool = p.band.kind == "elite"
		Gnaws.pile(get_tree(), at, Gnaws.LESSER if elite else Gnaws.LEAST, (0.62 if elite else 0.42) * p.size, 0.12)
		return
	if p.band.kind == "elite":
		elite_art.fall(p, p.band.company.kind, meal)
		return
	if _flung.size() >= FLUNG:
		_rest(p.role, Transform3D(Basis(Vector3.UP, p.yaw).scaled(Vector3.ONE * p.size), at), p.seed_value, meal, true)
		return
	_flung.append({"role": p.role, "pos": at, "vel": toss, "yaw": p.yaw, "t": 0.0, "throe": dice.randf_range(THROES.x, THROES.y) if toss == Vector3.ZERO else 0.0, "size": p.size, "seed": p.seed_value,
		"spin": dice.randf_range(-9.0, 9.0) if toss != Vector3.ZERO else 0.0, "turn": 0.0, "meal": meal, "generation": meal.generation, "struck_until": p.infection.struck_until, "flash_from": p.infection.flash_from,
		"swollen": swollen, "gnaw": true})


func _step_flung(delta: float, redraw: bool) -> void:
	var now := Run.now_ms()
	for i in range(_flung.size() - 1, -1, -1):
		var f := _flung[i]
		# The blow that killed them flashes like any other.
		var white := InfectionComponent.lit(int(f.flash_from), now)
		if f.throe > 0.0:
			# Seized, black with it, before they go down.
			f.throe -= delta
			if redraw:
				var beat := int(f.throe * 12.0) % 2
				var seized := Basis.from_euler(Vector3(-0.16 + 0.3 * beat, f.yaw, 0.14 - 0.28 * beat)).scaled(Vector3(1.06, 0.95, 1.06) * f.size)
				figures.draw(f.role, Transform3D(seized, f.pos), Figures.DEATH, 1.0, f.seed, white)
				figures.draw_prop("buboes", Transform3D(seized.scaled_local(Vector3.ONE * 1.3), f.pos))
			continue
		f.t += delta
		var airborne: bool = f.vel != Vector3.ZERO
		if airborne:
			f.vel.y -= 26.0 * delta
			f.pos += f.vel * delta
			f.turn += f.spin * delta
			if f.pos.y <= 0.0 and f.vel.y < 0.0:
				f.pos.y = 0.0
				f.vel = Vector3.ZERO
				f.t = 0.30
				if effects.amount("flung"):
					effects.flung(f.pos)
				elif i % 3 == 0:
					InkEffects.play(get_tree(), &"topple", f.pos)
		var step := 0.0 if Settings.reduce_motion else floorf(f.turn * 3.0) / 3.0
		var basis := Basis.from_euler(Vector3(step if airborne else 0.0, f.yaw, 0.0)).scaled(Vector3.ONE * f.size)
		var xf := Transform3D(basis, f.pos)
		if airborne:
			xf.origin += Vector3.UP * 1.1 - basis.y * 1.1
			if Settings.reduce_motion:
				xf.origin.y = 0.0
			if redraw:
				figures.draw(f.role, xf, Figures.DEATH + 1, 0.4, f.seed, white)
				if f.get("swollen", false):
					# The Swollen Dead fly swollen with it, the buboes ripe to burst.
					figures.draw_prop("buboes", Transform3D(xf.basis.scaled_local(Vector3.ONE * 1.3), xf.origin))
		elif f.t < 0.36:
			if redraw:
				figures.draw(f.role, xf, Figures.DEATH + mini(3, int(f.t / 0.09)), 0.4, f.seed, white)
		else:
			_flung.remove_at(i)
			_rest(f.role, xf, f.seed, f.meal if f.generation == f.meal.generation else null, bool(f.get("gnaw", false)))


func _rest(role: String, xf: Transform3D, seed_value: float, meal: Corpse = null, gnaw := false) -> void:
	bodies.lay(role, xf, seed_value, meal)
	if gnaw and bodies._middle.has(role):
		# The spill and shake follow the body to its landing spot.
		var halves: Array = bodies._middle[role]
		var head: Vector3 = xf * (halves[0] as Vector3)
		var feet: Vector3 = xf * (halves[1] as Vector3)
		Gnaws.pile(get_tree(), (head + feet) * 0.5, Gnaws.LEAST, 0.32 * xf.basis.get_scale().x, 0.0, -1, feet - head)


## The Standards (ADR 0017). One living member of each Band of the Watch and
## above carries it; when he falls or leaves another takes it up. It is torn
## while the Colony weighs enough to break that Band's line.
func _draw_standards(beat: int) -> void:
	standards.begin()
	var wanted := false
	for band in bands:
		if band.tier < StandardFigures.Meshes.FIRST_TIER:
			continue
		if not _may_bear(band.bearer, band):
			band.bearer = null
			wanted = true
	if wanted:
		for p: Person in people:
			if p.band != null and p.band.bearer == null and p.band.tier >= StandardFigures.Meshes.FIRST_TIER and _may_bear(p, p.band):
				p.band.bearer = p
	for band in bands:
		var p := band.bearer as Person
		if p == null or band.tier < StandardFigures.Meshes.FIRST_TIER:
			continue
		var hand := p.position + Vector3(0.3, 1.15, 0.0) * p.size
		standards.standard(hand, band.tier, band.breakable, beat, clampf(p.velocity.x / 3.0, -1.0, 1.0))
	standards.finish()


## Untyped: a bearer may have been freed with the street.
func _may_bear(p: Variant, band: Band) -> bool:
	return is_instance_valid(p) and p.band == band and p.state != Person.AWAY and p.hostile() and p.role != "archer" and not p.fleeing_role()


## Whoever a hit has just landed on is printed once more over themselves, in paper and
## a little towards the page, while the flash lasts (InfectionComponent.flashing): the
## native step has drawn them already and knows nothing of it. Archers and Elites flash
## in their own figures.
func _flash_struck(pose_clock: int, drawn_view: Rect2) -> void:
	if _flashed.is_empty():
		return
	var now := Run.now_ms()
	var cam := get_viewport().get_camera_3d()
	var toward := cam.global_basis.z * 0.12 if cam else Vector3.UP * 0.12
	for p: Person in _flashed.keys():
		if p.state == Person.AWAY or p.infection.is_dead() or not p.infection.flashing(now):
			_flashed.erase(p)
		elif not p.held and p.role != "archer" and p.band and p.band.kind != "elite" and drawn_view.has_point(Vector2(p.position.x, p.position.z)):
			_draw_person(p, pose_clock, toward)


## The native step draws most of them the same way (street_walk.cpp, draw_person).
## `white`: only the paper copy of a struck body, this far towards the page.
func _draw_person(p: Person, pose_clock: int, white := Vector3.ZERO) -> void:
	var copy := white != Vector3.ZERO
	var pose := Figures.IDLE
	var moving := p.velocity.length_squared()
	var lean := 0.0
	var lift := 0.0
	match p.state:
		Person.STRIKE:
			pose = Figures.ATTACK + clampi(int((1.0 - (p.wait - 0.2) / STRIKE_TIME) * 4.0), 0, 3)
		Person.SWING:
			pose = Figures.ATTACK + clampi(int((1.0 - p.wait / SWING_TIME) * 4.0), 0, 3)
			lean = -0.22 if p.wait > 0.18 else 0.3
		Person.JAB:
			pose = Figures.ATTACK + clampi(int((1.0 - p.wait / JAB_TIME) * 4.0), 0, 3)
			lean = -0.4 if p.wait > 0.14 else 0.5
		Person.REEL:
			pose = Figures.DEATH
			lean = -0.5
			if p.flight > 0.0 and not Settings.reduce_motion:
				# Over on their back in the air, then on the ground.
				var u := clampf((_clock - p.flown) / p.flight, 0.0, 1.0)
				pose = Figures.DEATH + (1 if u < 1.0 else 3 if p.wait > 0.25 else 0)
				lean = -TAU * floorf(u * p.flight * 12.0) / 12.0 / p.flight if u < 1.0 else 0.0
				lift = 4.0 * p.flight * 1.9 * u * (1.0 - u)
		Person.PANIC, Person.SHELTER:
			pose = Figures.RUN + (pose_clock + p.order) % 6
		Person.ARM:
			pose = Figures.ATTACK
		Person.POST when p.band.kind == "crew" and moving <= 0.06:
			pose = siege.at_work(p, pose_clock)
		Person.STEP:
			pose = (Figures.RUN if p.inward else Figures.WALK) + (pose_clock + p.order) % 6
			if not p.inward and p.wait > 0.5:
				pose = Figures.IDLE
				lean = 0.25
		_:
			if moving > 4.8:
				pose = Figures.RUN + (pose_clock + p.order) % 6
			elif moving > 0.04:
				pose = Figures.WALK + (pose_clock * 2 / 3 + p.order) % 6
	if p.role == "archer" and not copy:
		volleys.archers.draw_person(p, pose_clock)
	elif moving > 0.04 and p.state != Person.REEL and not copy:
		p.yaw = lerp_angle(p.yaw, atan2(p.velocity.x, p.velocity.z), 0.2)
	if p.band.kind == "elite":
		if not copy:
			elite_art.draw(p)
		return
	var basis := Basis(Vector3.UP, p.yaw)
	if p.band.kind == "flagellants":
		lean += 0.12 + 0.26 * float((pose_clock / 3 + p.order) % 3)
	var sick := p.infection.value
	var plague := 0.0
	if sick > 0.0:
		if p.bitten_at < 0.0:
			_bitten[p] = true
			p.bitten_at = _clock
		# The Bite shows at once and black, then settles to how far gone they are.
		plague = maxf(0.42 + sick * 0.0055, 0.95 - (_clock - p.bitten_at) * 2.0)
		lean += 0.07 * sin(pose_clock * 1.3 + p.seed_value) * sick * 0.02
	if lean != 0.0:
		basis = basis * Basis(Vector3.RIGHT, lean)
	var xf := Transform3D(basis.scaled(Vector3.ONE * p.size), p.position + Vector3.UP * lift)
	if lift > 0.0:
		xf.origin += Vector3.UP * 1.1 - basis.y * 1.1
	if copy:
		if p.role != "archer":
			figures.draw(p.role, xf.translated(white), pose, plague, p.seed_value, true)
		return
	if p.role != "archer":
		figures.draw(p.role, xf, pose, plague, p.seed_value)
	if sick > 0.0:
		# Cut a little larger with every Bite, in steps.
		figures.draw_prop("buboes", xf.scaled_local(Vector3(1, 1, 1) * (0.85 + 0.15 * ceilf(sick / 34.0))))
	if p.infection.has_meta("plated"):
		volleys.archers.figures.place("plate%d" % int(sick >= Armour.CRACKS), xf)
	if p.prop != "":
		figures.draw_prop(p.prop, xf)
	if p.warned > 0.0:
		figures.draw_prop("shout", Transform3D(Basis.from_scale(Vector3.ONE * (1.25 if pose_clock % 4 < 2 else 1.0)), p.position))
