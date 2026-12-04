extends RefCounted

const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Elite := preload("res://scripts/modes/endless/elites.gd")
var rites: Node
var elite_order: Array = []

func _init(owner: Node) -> void:
	rites = owner

func promote() -> void:
	var options: Array = rites.scene.shuffled(func(perk: PerkDef) -> bool:
		return not perk.cursed and (not perk.rare or rites.scene.director.elapsed > 200.0) and perk.archetype != "General")
	if options.is_empty():
		return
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
			return
	if elite_order.is_empty():
		elite_order = Elite.KINDS.keys()
		for i in range(elite_order.size() - 1, 0, -1):
			var j: int = rites.dice.randi_range(0, i)
			var swap: String = elite_order[i]
			elite_order[i] = elite_order[j]
			elite_order[j] = swap
	var kind: String = elite_order.pop_back()
	var perk: PerkDef = options[0][1]
	for option: Array in options:
		if option[1].archetype == Elite.KINDS[kind][0]:
			perk = option[1]
			break
	wear(found, perk, kind, at)


func wear(found: Person, perk: PerkDef, kind := "", at := Vector3.ZERO) -> RefCounted:
	rites._next_elite = rites.scene.director.elapsed + rites.dice.randf_range(rites.ELITE_GAP.x, rites.ELITE_GAP.y)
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
	found.infection.renew(0.12 / (1.0 + 0.30 * rites.scene.director.elapsed / 60.0), 26.0)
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
