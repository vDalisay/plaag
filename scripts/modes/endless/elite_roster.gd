extends RefCounted

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Elite := preload("res://scripts/modes/endless/elites.gd")
var rites: Node
var elite_order: Array = []
var deck := RandomNumberGenerator.new()
var promoted := 0               # Elites made this Run, for the probe

func _init(owner: Node) -> void:
	rites = owner


## A Perk an Elite (or a Journeyman) may wear.
func wearable(perk: PerkDef) -> bool:
	return not perk.cursed and (not perk.rare or rites.scene.director.elapsed > 200.0) and perk.archetype != "General"


## The old clock's Elite: one already in the street, out of the picture, or one
## from a street end, wears something.
func promote() -> bool:
	if rites.scene.boss_fight_on():
		return false
	var options: Array = rites.scene.shuffled(wearable)
	if options.is_empty():
		return false
	var found: Person
	var score := INF
	for p: Person in rites.crowd.people:
		if p.band.host or p.held or p.infection.value > 0.0 or not p.state in [Person.MARCH, Person.MILL] or rites.crowd.in_sight(p.position, 3.0):
			continue
		var d := absf(p.position.distance_to(rites.lead.position) - 34.0)
		if d < score:
			score = d
			found = p
	var at := Vector3.INF
	if not found:
		for gate: Vector3 in rites.scene._spawner.gates():
			if not rites.crowd.in_sight(gate, 2.0) and gate.distance_to(rites.lead.position) < 66.0 and (not at.is_finite() or gate.distance_squared_to(rites.lead.position) < at.distance_squared_to(rites.lead.position)):
				at = gate
		if not at.is_finite() or rites.crowd.count() >= rites.crowd.CAP:
			return false
	var kind := _next_kind()
	wear(found, _perk_for(options, kind), kind, at)
	return true


## A scheduled Elite walks in from `at` (a Band's street end).
## `anointed`: it carries a second kind's attack too and takes three times the
## Infection. Returns its Trophy, or null during a boss fight or if no space can be freed.
func bring(at: Vector3, anointed := false) -> RefCounted:
	if rites.scene.boss_fight_on():
		return null
	var options: Array = rites.scene.shuffled(wearable)
	if options.is_empty():
		# A complete build still meets its Elite. A spent Trophy pays Bones.
		options.append([0.0, rites.scene.perks["reach"]])
	if rites.crowd.count() >= rites.crowd.CAP:
		for p: Person in rites.crowd.people:
			if p.band.host == null and not rites.crowd.in_sight(p.position) and not p.held:
				rites.crowd.leave(p)
				break
		if rites.crowd.count() >= rites.crowd.CAP:
			return null
	var kind := _next_kind()
	var t: RefCounted = wear(null, _perk_for(options, kind), kind, at)
	if anointed:
		var second := _next_kind()
		if second == kind:
			second = _next_kind()
		t.anointed = true
		t.fight.second = second
		t.person.infection.renew(t.person.infection.gain_multiplier / 3.0, t.person.infection.gain_cap / 3.0)
		if rites.crowd.elite_art:
			rites.crowd.elite_art.anoint(t.fight)
	return t


## The next of the shuffled deck of eight kinds.
func _next_kind() -> String:
	if elite_order.is_empty():
		if promoted == 0:
			deck.seed = hash([rites.scene.world_seed, "elite"])
		elite_order = Elite.KINDS.keys()
		for i in range(elite_order.size() - 1, 0, -1):
			var j: int = deck.randi_range(0, i)
			var swap: String = elite_order[i]
			elite_order[i] = elite_order[j]
			elite_order[j] = swap
	return elite_order.pop_back()


## The kind's own family's Perk when one is offered, else the first.
func _perk_for(options: Array, kind: String) -> PerkDef:
	var perk: PerkDef = options[0][1]
	for option: Array in options:
		if option[1].archetype == Elite.KINDS[kind][0]:
			perk = option[1]
			break
	return perk


func wear(found: Person, perk: PerkDef, kind := "", at := Vector3.ZERO) -> RefCounted:
	promoted += 1
	var t: RefCounted = rites.Trophy.new()
	t.perk = perk.id
	t.family = perk.archetype
	if kind == "":
		kind = "Butcher"
		for k: String in Elite.KINDS:
			if Elite.KINDS[k][0] == t.family:
				kind = k
				break
	t.kind = kind
	var spec: Array = Elite.KINDS[kind]
	t.at = found.position if found else at
	t.band = rites._band("elite", t, [spec[1]], 1.0)
	if found:
		found.band.living -= 1
		found.band = t.band
		t.band.living = 1
		t.band.total = 1
	else:
		t.band.waiting = 1
		found = rites.crowd.recruit(t.band, at, Vector2.ZERO)
	t.person = found
	t.fight = Elite.new(rites, found, kind)
	if found.infection.has_meta("plated"):
		found.infection.remove_meta("plated")
	# Even a full Colony must read one cast before a fresh wearer falls.
	found.infection.renew(0.10 / (1.0 + 0.32 * rites.scene.director.town_minutes()), 22.0)
	found.may_fight = true
	found.role = spec[1]
	found.size = spec[3]
	found.prop = spec[2]
	found.state = Person.POST
	found.task = Person.NOTHING
	found.spot = found.position
	found.cooldown = 0.5
	t.tall = 4.9
	if rites.crowd.elite_art:
		rites.crowd.elite_art.warm(t.fight)
	rites._board(t, 2.25)
	rites.trophies.append(t)
	return t
