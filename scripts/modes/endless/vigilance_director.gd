extends Node
## The Vigilance director (round.gd owns it): what the town sends against the
## Colony, bought out of one purse, after Risk of Rain's combat director. It earns
## credits faster as Vigilance climbs, BASE * (1 + K * Vigilance)^P a second, and
## spends them on cards:
##  - Bands: each head is lent at its kind's price (HEAD) as the Band is sent
##    (crowd.gd send) and paid back when that person dies or walks out of the
##    street, so the Crowd standing is what it costs and who never came costs
##    nothing. The Crowd still decides when there is room (its WANT table, read on
##    Vigilance); the purse decides whether it can pay.
##  - the Feast: three Bands of a kind about once a minute, lent in one lump; it
##    waits up to FEAST_WAIT for the money, then sends what it can.
##  - Elite: rides in with a Band, ELITE (6 Band cards). Living Elites at most 1,
##    2 from Vigilance 8, 3 from 12.5; never two within ELITE_FLOOR.
##  - Archer company: the k-th standing company from Vigilance COMPANY_FROM[k]
##    (the old minute table), at most 5, COMPANY * k credits.
##  - Anointed: from Vigilance 10.5, ANOINTED (36 Band cards): an Elite with two
##    Elites' attacks and three times the Infection, counted as an Elite.
##  - Journeyman: from Vigilance 9, JOURNEYMAN: a lesser Exterminator who walks in
##    with a Band (half the Infection, no Ward, a Trophy and one Find, no bounty),
##    one at a time, sharing the two-alive cap and giving way to a real one, never
##    when the real one is due (JOURNEYMAN_CLEAR).
## The two big cards are saved for: from CHEST_FROM a share of what comes in goes
## to the chest instead of the purse, the chest picks one of them to save for and
## buys it when it is paid for and may come; the purse buys everything else.
## Too cheap, skip: with more than SKIP banked, half the plain Bands are skipped
## and the money buys up instead: a card rides with the Band, or a hostile kind
## goes in its place, or nothing goes.
## Nothing is earned, spent or sent while the Hourglass holds the town, while a
## page is up or after the Run. The real Exterminator's timer, the Church's HOURS,
## Prey, Rites and the opening hands are not its to buy.
## It also sets Vigilance's pace (round_director.gd): the Nest's Curse, once,
## times PILGRIMAGE for each pilgrimage.
## --old-clocks: it stands aside (`on` is false) and the old clocks run.

const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const Roster := preload("res://scripts/modes/endless/bosses/roster.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")

## Credits a second = BASE * (1 + K * Vigilance)^P.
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
const SKIP := 6.0 * ELITE
const PILGRIMAGE := 1.15
const ELITE_FROM := 1.0
## The least time between two Elites: 45 s at the start, closing to 25 s by Vigilance 13,
## so Elites come oftener as the town hardens but never on each other's heels.
const ELITE_FLOOR := Vector2(45.0, 25.0)
const ANOINTED_FROM := 10.5
## The chance the chest's first pick from Vigilance 10.5 (with nothing bought before)
## is an Anointed rather than a Journeyman: from 0.25 at 10.5 to 0.75 at 15 and on.
const ANOINTED_SAVE := Vector2(0.25, 0.75)
## The Vigilance each standing archer company may come from: the first from 3.5,
## the fifth from 11.5.
const COMPANY_FROM := [3.5, 5.5, 7.5, 9.5, 11.5]
## The chest: CHEST_SHARE of what comes in from Vigilance CHEST_FROM, at most
## CHEST_MOST; what it cannot hold goes to the purse. A big card that is paid for
## but may not come for CHEST_WAIT seconds is given up for the other.
const CHEST_FROM := 7.0
const CHEST_SHARE := 0.3
const CHEST_MOST := 1200.0
const CHEST_WAIT := 30.0
const JOURNEYMAN_FROM := 9.0
const JOURNEYMAN_GAP := 50.0
const JOURNEYMAN_CLEAR := 30.0
const JOURNEYMAN_SCALE := 0.8
## Only the four town Exterminators have Journeymen today; Pits Exterminators do not.
const JOURNEYMAN_KINDS := ["catcher", "doctor", "executioner", "piper"]
const FEAST_WAIT := 15.0
## A card that is due and paid for waits so long for a Band to ride with, then
## brings the smallest Band of its own.
const ALONE := 6.0

var game: Node
var on := false
var bank := 0.0                 # the purse
var chest := 0.0                # saved for the big cards
var target := ""                # the big card the chest saves for: "journeyman", "anointed" or ""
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
var _reserved := ""  # Paid rider waiting for the next legal Band.
var _last_elite := -INF
var _last_journeyman := -INF
var _since_band := 0.0
var _feast_waited := 0.0
var _feast_left := 0
var _target_wait := 0.0         # how long the paid-for target has not been let come


func setup(owner_scene: Node) -> void:
	game = owner_scene
	name = "VigilanceDirector"
	on = not game.director.old_clocks
	_dice.seed = hash([int(game.world_seed), "vigil"])
	_curse = 1.0 + float(Nest.boost("curse"))
	if on:
		_pace()
		# --vigilance=N: a minute's income at N to start with, to try late cards early.
		var v: float = game.director.vigilance
		if v > 0.0:
			var p_mult: float = _pressure_mult()
			bank = minf(BANK_MOST, 60.0 * rate(v) * p_mult)
			chest = minf(CHEST_MOST, 60.0 * rate(v) * p_mult) if v >= CHEST_FROM else 0.0


func _pressure_mult() -> float:
	if game == null:
		return 1.0
	var raw: Variant = game.get("area_pressure_mult")
	return float(raw) if (raw is float or raw is int) and float(raw) > 0.0 else 1.0


## Credits a second at Vigilance `v`.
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
	if not on or get_tree().paused or game.director.has_ended():
		return
	_pace()
	# The Abbey keeps the same Year, but the Church supplies its own escorts.
	if game.crowd.abbey != null or Hourglass.held():
		return
	var v: float = game.director.vigilance
	var gain := 0.0 if game.boss_fight_on() else rate(v) * _pressure_mult() * delta
	earned += gain
	if v >= CHEST_FROM:
		var saved := minf(gain * CHEST_SHARE, CHEST_MOST - chest)
		chest += saved
		gain -= saved
	bank = minf(BANK_MOST, bank + gain)
	_since_band += delta
	_keep_target(v, delta)
	_companies(v)
	if _since_band > ALONE and not get_tree().has_group("archangel_seal"):
		var card := _due(v)
		if card != "" and bank >= BAND_CARD and _paid(card):
			# Nothing has gone out for a while: the card brings a Band of its own.
			var kind: String = game.crowd.escort_band_kind(v)
			if game.crowd.send(kind, int(game.crowd.KINDS[kind][2])):
				rides(game.crowd.bands.back())
			else:
				_since_band = 0.0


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
	if not kind in game.crowd.HOSTILE and bank > SKIP and _dice.randf() < 0.5:
		# Too cheap: skip it and buy up. A card that is due rides with it (rides()),
		# else a harder kind goes in its place; with neither, the plain Band goes.
		if _due(game.director.vigilance) != "":
			skipped += 1
		else:
			var harder := _harder()
			if harder != "":
				skipped += 1
				kind = harder
				least = int(game.crowd.KINDS[kind][2])
	var most := int(bank / _head_cost(kind))
	if most < mini(least, heads):
		return []
	return [kind, mini(heads, most)]


func _head_cost(kind: String) -> float:
	if game != null and game.crowd != null and game.crowd.pressure != null:
		return game.crowd.pressure.head_cost(kind, float(HEAD.get(kind, 1.0)))
	return float(HEAD.get(kind, 1.0))


## A hostile kind the street may have now, or "".
func _harder() -> String:
	var crowd: Node = game.crowd
	if crowd.hostiles >= crowd.hostile_cap():
		return ""
	if crowd.pressure != null:
		return crowd.pressure.pick_hostile_kind(_dice)
	var minute: float = crowd._minute()
	var options: Array[String] = []
	for kind: String in ["mob", "guards"]:
		if minute >= float(crowd.KINDS[kind][0]):
			options.append(kind)
	return "" if options.is_empty() else options[_dice.randi() % options.size()]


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
	_since_band = 0.0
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


# ------------------------------------------------------------------ the cards
## What should come next: the chest's card when it is paid for and may come, else
## an Elite when a place is open ("journeyman", "anointed", "elite" or "").
func _due(v: float) -> String:
	if game.rites.paused or game.boss_fight_on():
		return ""
	if _reserved != "":
		return _reserved if game.arrivals.ready(_reserved) else ""
	if target != "" and chest >= cost(target) and _may(target, v):
		return target
	return "elite" if _may("elite", v) else ""


## Whether `card` may come now, paid for or not.
func _may(card: String, v: float) -> bool:
	if game.boss_fight_on():
		return false
	var now: float = game.director.elapsed
	match card:
		"journeyman":
			return v >= JOURNEYMAN_FROM and _journeyman_may(now)
		"anointed":
			return v >= ANOINTED_FROM and _anointed_alive() == 0 and _may("elite", v)
		"elite":
			return v >= ELITE_FROM and now - _last_elite >= elite_floor(v) and _elites_alive() < elite_cap(v)
	return false


## Seconds that must pass between two Elites at Vigilance `v`.
func elite_floor(v: float) -> float:
	return lerpf(ELITE_FLOOR.x, ELITE_FLOOR.y, clampf(v / 13.0, 0.0, 1.0))


## Whether the purse (or for a big card, the chest) holds `card`.
func _paid(card: String) -> bool:
	return card == _reserved or (chest >= cost(card) if card == target else bank >= cost(card))


static func elite_cap(v: float) -> int:
	return 1 if v < 8.0 else 2 if v < 12.5 else 3


## The chest picks what to save for: a Journeyman from Vigilance 9; from 10.5 the
## other of the two from the one it bought last (the first pick at 10.5 or later is
## an Anointed by ANOINTED_SAVE). A target that is paid for but kept out for
## CHEST_WAIT (an Exterminator due, the Elites' places full) gives way to the
## other.
func _keep_target(v: float, delta: float) -> void:
	if target == "" and v >= JOURNEYMAN_FROM:
		target = _pick_target(v, "")
	if game.boss_fight_on():
		return
	if target == "" or chest < cost(target) or _may(target, v):
		_target_wait = 0.0
		return
	_target_wait += delta
	if _target_wait > CHEST_WAIT:
		_target_wait = 0.0
		target = _pick_target(v, target)


## The big card to save for next; `not_this` is the one just bought or given up.
func _pick_target(v: float, not_this: String) -> String:
	var has_hunters: bool = not _journeyman_pool().is_empty()
	if not has_hunters:
		return "anointed" if v >= ANOINTED_FROM else ""
	if v < ANOINTED_FROM:
		return "journeyman"
	if not_this != "":
		return "anointed" if not_this == "journeyman" else "journeyman"
	var save := lerpf(ANOINTED_SAVE.x, ANOINTED_SAVE.y, clampf((v - ANOINTED_FROM) / 4.5, 0.0, 1.0))
	return "anointed" if _dice.randf() < save else "journeyman"


## Pays for `card` out of the chest when it is the chest's, else the purse; the
## chest then saves for the other.
func _pay(card: String) -> void:
	if card == target:
		chest -= cost(card)
		target = _pick_target(game.director.vigilance, card)
		_target_wait = 0.0
	else:
		bank -= cost(card)


## A Band was just sent (crowd.gd): the card that is due rides in with it from
## its street end, if it is paid for.
func rides(band: RefCounted) -> void:
	if not on:
		return
	var card := _due(game.director.vigilance)
	if card == "" or not _paid(card):
		return
	if _reserved == "":
		# Reserve the fare once so ordinary Bands cannot spend it while
		# another clock has the street. Use a fresh Band when the wait ends.
		_pay(card)
		_reserved = card
	if not game.arrivals.ready(card):
		return
	if card == "journeyman":
		if not bring_journeyman(band.home):
			return
	elif not bring_elite(band.home, card == "anointed"):
		# A full street can clear. An exhausted Perk pool cannot hold up
		# every other clock until the end of the Area.
		if game.crowd.count() < game.crowd.CAP:
			game.arrivals.waiting.erase(card)
			_reserved = ""
			if card == "anointed":
				chest = minf(CHEST_MOST, chest + cost(card))
			else:
				bank = minf(BANK_MOST, bank + cost(card))
		return
	game.arrivals.arrived(card)
	_reserved = ""


## An Elite (an Anointed with `anoint`) from `at`; paid for unless `free`.
func bring_elite(at: Vector3, anoint: bool, free := false) -> RefCounted:
	var flat: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	var t: RefCounted = game.rites.roster.bring(Vector3(flat.x, 0.0, flat.y), anoint)
	if t == null:
		return null
	var card := "anointed" if anoint else "elite"
	if not free and card != _reserved:
		_pay(card)
	_book(card, 0.0 if free else cost(card))
	_last_elite = game.director.elapsed
	if anoint:
		anointed += 1
	return t


func _elites_alive() -> int:
	var n := 0
	for t: RefCounted in game.rites.trophies:
		n += int(not t.of_boss and t.state == "worn")
	return n


func _anointed_alive() -> int:
	var n := 0
	for t: RefCounted in game.rites.trophies:
		n += int(t.anointed and t.state == "worn")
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
	if k >= COMPANY_FROM.size() or v < float(COMPANY_FROM[k]) or not archers.ready_for_more():
		return
	var price: float = COMPANY * float(k + 1)
	# An Elite that is due out of the purse is bought first.
	var due := _due(v)
	if bank < price + (cost(due) if due != "" and due != target and due != _reserved else 0.0):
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


func _journeyman_may(now: float) -> bool:
	if _journeyman_pool().is_empty():
		return false
	if game.boss_fight_on() or now - _last_journeyman < JOURNEYMAN_GAP or not _journeymen_alive().is_empty():
		return false
	if get_tree().get_node_count_in_group("exterminator") >= 2:
		return false
	var spawner: Node = game._spawner
	return spawner._next_hunt - spawner._elapsed > JOURNEYMAN_CLEAR


func _journeymen_alive() -> Array[Node]:
	var out: Array[Node] = []
	for boss: Node in get_tree().get_nodes_in_group("exterminator"):
		if boss.has_meta("journeyman") and boss.get("is_beaten") != true:
			out.append(boss)
	return out


## A Journeyman of any Exterminator kind walks in from `at`; paid for unless `free`.
func bring_journeyman(at: Vector3, free := false, kind := "") -> Node3D:
	if game.boss_fight_on():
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
	game.rites.dress_journeyman(j)
	j.connect("beaten", _journeyman_beaten.bind(j), CONNECT_ONE_SHOT)
	if not free and _reserved != "journeyman":
		_pay("journeyman")
	_book("journeyman", 0.0 if free else JOURNEYMAN)
	journeymen += 1
	_last_journeyman = game.director.elapsed
	return j


## A Journeyman's fall: what an Elite leaves (Blight, one Find, his Trophy), no
## bounty and no rout; he is gone a second later, as an Exterminator is.
func _journeyman_beaten(j: Node3D) -> void:
	journeymen_killed += 1
	var at: Vector3 = j.global_position if is_instance_valid(j) and j.is_inside_tree() else game._rat.position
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
	return {"on": on, "credits_earned": roundi(earned), "bank": roundi(bank), "chest": roundi(chest), "target": target, "repaid": roundi(repaid),
		"spent": out_spent, "bought": bought.duplicate(), "skipped": skipped,
		"anointed": {"spawned": anointed, "killed": anointed_killed}, "elites_killed": elites_killed,
		"journeymen": {"spawned": journeymen, "killed": journeymen_killed, "gave_way": dismissed}}
