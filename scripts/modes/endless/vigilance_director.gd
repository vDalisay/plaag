extends Node
## The purse lends heads to ordinary Bands. Named encounters are placed
## independently, even on an empty street, at the Area clock's appointments.
const Clock := preload("res://scripts/modes/endless/area_clock.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const Roster := preload("res://scripts/modes/endless/bosses/roster.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")

## Credits a second = BASE * (1 + K * Area minutes)^P.
const BASE := 0.7
const K := 0.25
const P := 2.8
const BANK_MOST := 1500.0
## Credits a head, by kind of Band.
const HEAD := {
	"market": 1.0, "pilgrims": 1.0, "flagellants": 1.0, "mob": 1.2, "guards": 1.3, "ratters": 1.2,
	"dockers": 1.0, "fishwives": 1.0, "sailors": 1.2, "harbour_watch": 1.35, "press_gang": 1.4, "harbour_pikemen": 1.5, "harbour_wardens": 1.65,
	"corpse_bearers": 1.0, "gravediggers": 1.2, "pit_watch": 1.35, "mattock_men": 1.4, "pyre_keepers": 1.5, "pit_wardens": 1.65,
	"peasants": 1.0, "shepherds": 1.15, "pitchfork_levy": 1.15, "reapers": 1.35, "flail_men": 1.4, "harvest_reapers": 1.55, "shire_muster": 1.65,
}
## A Band card: a dozen heads of a Market Day.
const BAND_CARD := 12.0
const ELITE := 6.0 * BAND_CARD
const ANOINTED := 36.0 * BAND_CARD
const JOURNEYMAN := 600.0
const COMPANY := 20.0
const PILGRIMAGE := 1.15
const JOURNEYMAN_SCALE := 0.8
## Only the four town Exterminators have Journeymen today; Pits Exterminators do not.
const JOURNEYMAN_KINDS := ["catcher", "doctor", "executioner", "piper"]
const FEAST_WAIT := 15.0

var game: Node
var on := false
var bank := 0.0                 # the purse
var earned := 0.0
var repaid := 0.0
var spent := {}                 # card -> credits; Bands as lent, before repayment
var bought := {}                # card -> how many
var skipped := 0                # plain Bands skipped as too cheap
var anointed := 0
var anointed_killed := 0
var elites_killed := 0
var journeymen := 0
var journeymen_killed := 0
var dismissed := 0              # Journeymen who gave way to a real Exterminator
var _curse := 1.0
var _dice := RandomNumberGenerator.new()
var _feast_waited := 0.0
var _feast_left := 0


func setup(owner_scene: Node) -> void:
	game = owner_scene
	name = "VigilanceDirector"
	on = not game.director.old_clocks
	_dice.seed = hash([int(game.world_seed), "vigil"])
	_curse = 1.0 + float(Nest.boost("curse"))
	if on:
		_pace()
		bank = 80.0


func _pressure_mult() -> float:
	if game == null:
		return 1.0
	var raw: Variant = game.get("area_pressure_mult")
	return float(raw) if (raw is float or raw is int) and float(raw) > 0.0 else 1.0


## Credits a second at Area minute `v`.
static func rate(v: float) -> float:
	return BASE * pow(1.0 + K * maxf(0.0, v), P)


func cost(card: String) -> float:
	match card:
		"elite":
			return ELITE
		"anointed":
			return ANOINTED
		"journeyman":
			return JOURNEYMAN
	return 0.0


func _physics_process(delta: float) -> void:
	if get_tree().paused or game.director.has_ended() or game.first_night != null:
		return
	if on:
		_pace()
	if Hourglass.held():
		return
	if (on or game.director.old_clocks) and not game.rites.paused and game.arrivals.ready("elite"):
		var at: Vector3 = game.church.entry(24.0)
		if not at.is_finite():
			at = game._rat.position + Vector3.RIGHT * 24.0
		if bring_elite(at, false, true) != null:
			game.arrivals.arrived("elite")
	if not on or game.crowd.abbey != null or game.boss_fight_on():
		return
	var gain := rate(game.director.town_minutes()) * _pressure_mult() * delta
	earned += gain
	bank = minf(BANK_MOST, bank + gain)
	_companies(game.director.area_elapsed())


## Vigilance climbs at the Nest's Curse times PILGRIMAGE for each pilgrimage.
## While the Archangel's ring stands (church/archangel.gd) the year stops.
func _pace() -> void:
	if get_tree().has_group("archangel_seal"):
		game.director.set_pace(0.01)
		return
	game.director.set_pace(_curse * pow(PILGRIMAGE, float(game.church.pilgrimages)))


# ------------------------------------------------------------------ Bands
## crowd.gd asks before a Band goes: [kind, heads] to send, or [] to wait.
func ask(kind: String, heads: int, least: int) -> Array:
	if Hourglass.held():
		return []
	var most := int(bank / _head_cost(kind))
	if most < mini(least, heads):
		return []
	return [kind, mini(heads, most)]


func _head_cost(kind: String) -> float:
	if game != null and game.crowd != null and game.crowd.pressure != null:
		return game.crowd.pressure.head_cost(kind, float(HEAD.get(kind, 1.0)))
	return float(HEAD.get(kind, 1.0))



## The Feast asks for `heads` of `kind` in one lump: what it may send, or -1 to
## wait a second for the money.
func feast(kind: String, heads: int) -> int:
	if Hourglass.held():
		return -1
	var afford := int(bank / _head_cost(kind))
	if afford < heads and _feast_waited < FEAST_WAIT:
		_feast_waited += 1.0
		return -1
	_feast_waited = 0.0
	_feast_left = 3
	return mini(heads, afford)


## crowd.gd send(): the Band's heads are lent now.
func charge(band: RefCounted) -> void:
	if not on:
		return
	band.price = _head_cost(band.kind)
	var lent: float = band.price * band.waiting
	bank -= lent
	var card: String = "feast" if _feast_left > 0 else band.kind
	_feast_left = maxi(0, _feast_left - 1)
	_book(card, lent)


## Someone lent came back, or never came (crowd.gd).
func repay(amount: float) -> void:
	bank = minf(BANK_MOST, bank + amount)
	repaid += amount


func _book(card: String, credits: float) -> void:
	spent[card] = float(spent.get(card, 0.0)) + credits
	bought[card] = int(bought.get(card, 0)) + 1


func bring_elite(at: Vector3, anoint: bool, free := false) -> RefCounted:
	var flat: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	var t: RefCounted = game.rites.roster.bring(Vector3(flat.x, 0.0, flat.y), anoint)
	if t == null:
		return null
	var card := "anointed" if anoint else "elite"
	_book(card, 0.0 if free else cost(card))
	if anoint:
		anointed += 1
	return t


func _elites_alive() -> int:
	var n := 0
	for t: RefCounted in game.rites.trophies:
		n += int(not t.of_boss and t.state == "worn")
	return n


## An Elite fell (rites.gd).
func fell(t: RefCounted) -> void:
	elites_killed += 1
	anointed_killed += int(t.anointed)


func _companies(v: float) -> void:
	if game.rites.paused:
		return
	var archers: Node = game.crowd.volleys.archers
	var k: int = archers.standing()
	if k >= Clock.COMPANIES.size() or v < Clock.COMPANIES[k] or not archers.ready_for_more():
		return
	var price: float = COMPANY * float(k + 1)
	if bank < price:
		return
	if archers.call_company():
		bank -= price
		_book("archers", price)


# ------------------------------------------------------------------ Journeymen
func _journeyman_pool() -> Array[String]:
	var out: Array[String] = []
	for k: String in game.hunters.pool():
		if k in JOURNEYMAN_KINDS:
			out.append(k)
	return out


func _journeymen_alive() -> Array[Node]:
	var out: Array[Node] = []
	for boss: Node in get_tree().get_nodes_in_group("exterminator"):
		if boss.has_meta("journeyman") and boss.get("is_beaten") != true:
			out.append(boss)
	return out


## A Journeyman of any Exterminator kind walks in from `at`; paid for unless `free`.
func bring_journeyman(at: Vector3, free := false, kind := "") -> Node3D:
	if not game.playground and game.boss_fight_on():
		return null
	if kind == "":
		var kinds: Array[String] = _journeyman_pool()
		if kinds.is_empty():
			return null
		kind = kinds[_dice.randi() % kinds.size()]
	var j := (Roster.SCENES[kind] as PackedScene).instantiate() as Node3D
	j.set_meta("journeyman", true)
	j.set("title", "Journeyman of the " + str(Roster.NAMES[kind]))
	j.set("wander_bounds", Rect2())
	var flat: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	j.position = Vector3(flat.x, 0.0, flat.y)
	var to: Vector3 = game._rat.position - j.position
	j.rotation.y = atan2(to.x, to.z)
	game.add_child(j)
	# Half the Infection to fill and no Ward (ward.gd).
	var raid: Node = j.get("raid")
	if raid and raid.get("meter"):
		raid.resistance *= 0.5
		raid.meter.ward_at.clear()
		raid.call("tune")
	var figure: Node = j.get("figure")
	if figure:
		figure.scale_by = JOURNEYMAN_SCALE
	j.set("crown", float(j.get("crown")) * JOURNEYMAN_SCALE)
	if not game.playground:
		game.rites.dress_journeyman(j)
	j.connect("beaten", _journeyman_beaten.bind(j), CONNECT_ONE_SHOT)
	_book("journeyman", 0.0 if free else JOURNEYMAN)
	journeymen += 1
	return j


## A Journeyman's fall: what an Elite leaves (Blight, one Find, his Trophy), no
## bounty and no rout; he is gone a second later, as an Exterminator is.
func _journeyman_beaten(j: Node3D) -> void:
	journeymen_killed += 1
	var at: Vector3 = j.global_position if is_instance_valid(j) and j.is_inside_tree() else game._rat.position
	if not game.playground:
		game.motes.drop(at, 4.0)
		game.finds.on_journeyman_beaten(at)
	get_tree().create_timer(1.0, false).timeout.connect(func() -> void:
		if is_instance_valid(j):
			j.queue_free())


## A real Exterminator needs his place (spawner.gd via round.gd): a Journeyman
## goes, in a puff of dust, the living first.
func dismiss_journeyman() -> void:
	var gone: Node3D
	for boss: Node in get_tree().get_nodes_in_group("exterminator"):
		if boss.has_meta("journeyman") and (gone == null or gone.get("is_beaten") == true):
			gone = boss as Node3D
	if gone == null:
		return
	gone.remove_from_group("exterminator")
	dismissed += 1
	if gone.get("is_beaten") != true:
		Vfx.play(get_tree(), &"ext_arrive", gone.global_position)
		gone.queue_free()


# ------------------------------------------------------------------ the probe
func summary() -> Dictionary:
	var out_spent := {}
	for card: String in spent:
		out_spent[card] = roundi(float(spent[card]))
	return {"on": on, "credits_earned": roundi(earned), "bank": roundi(bank), "repaid": roundi(repaid),
		"spent": out_spent, "bought": bought.duplicate(), "skipped": skipped,
		"anointed": {"spawned": anointed, "killed": anointed_killed}, "elites_killed": elites_killed,
		"journeymen": {"spawned": journeymen, "killed": journeymen_killed, "gave_way": dismissed}}
