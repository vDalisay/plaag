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


## Peek without consuming a kind or advancing the deck, even on a
## reshuffle or when a developer wears a specific kind before the deal.
func warm_next(world_seed: int) -> void:
	const Foundry := preload("res://scripts/modes/endless/elites/foundry.gd")
	if elite_order.is_empty():
		var preview := RandomNumberGenerator.new()
		preview.state = deck.state
		Foundry.warm(_shuffle(preview, world_seed).back())
	else:
		Foundry.warm(elite_order.back())


func _shuffle(rng: RandomNumberGenerator, world_seed: int) -> Array:
	if promoted == 0:
		rng.seed = hash([world_seed, "elite"])
	var order := Elite.KINDS.keys()
	for i in range(order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap: String = order[i]
		order[i] = order[j]
		order[j] = swap
	return order


func _next_kind() -> String:
	if elite_order.is_empty():
		elite_order = _shuffle(deck, rites.scene.world_seed)
	var kind: String = elite_order.pop_back()
	if rites.crowd.elite_art:
		warm_next(rites.scene.world_seed)
	return kind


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


## These outlive the wearer. One budget for the street, including Anointed casts.
const Charge := preload("res://scripts/modes/endless/bosses/charge_lane.gd")
const CALTROP := 0.9
const ROLL := 0.45
const LENGTH := 5.0
const ROLL_METRES := 3.0
const BURN := 8.0

class Ground:
	var zone: DangerZone
	var left: float
	var wearer: String
	var brand: Node3D
	var inside := false

	func _init(mark: DangerZone, seconds: float, source: String) -> void:
		zone = mark
		zone.danger_time_left = -1.0
		left = seconds
		wearer = source

var patches: Array[Ground] = []
var lines: Array[Ground] = []
var _centres := PackedVector3Array()


func stick(circle: DangerZone, wearer: String) -> void:
	if patches.size() == 10:
		patches.pop_front().zone.retire()
		_centres.remove_at(0)
	patches.append(Ground.new(circle, 10.0, wearer))
	_centres.append(circle.danger_center)


func safe_line(lane: Charge) -> bool:
	var nav: NavField = rites.colony.nav
	if not nav:
		return true
	var blocks: Array[Dictionary] = []
	for fire in lines:
		blocks.append(_block(fire.zone))
	blocks.append(_block(lane))
	var at: Vector3 = rites.lead.position
	return not nav.would_seal_pocket(Vector2(at.x, at.z), blocks)


func _block(lane: Charge) -> Dictionary:
	var axis := lane.direction
	# Reserve even the part the brand has yet to reach.
	var xf := Transform3D(Basis(axis, Vector3.UP, axis.cross(Vector3.UP)), lane.start + axis * (LENGTH * 0.5))
	return {"xf": xf, "half": Vector2(LENGTH * 0.5, lane.lane_half_width)}


func ignite(lane: Charge, wearer: String, brand: Node3D, hit: bool) -> void:
	# The Lead Rat and other throwers can move during the warning.
	if not safe_line(lane):
		lane.retire()
		if brand:
			brand.queue_free()
		return
	if lines.size() == 3:
		lines.pop_front().zone.retire()
	var fire := Ground.new(lane, BURN, wearer)
	fire.inside = hit
	if brand:
		if wearer == "Houndmaster":
			# The warning printer hid the lane. Its child carries the rolling hellfire.
			lane.show()
			brand.reparent(lane)
			fire.brand = brand
		else:
			brand.queue_free()  # The stage takes over with the rolling brand.
	lines.append(fire)
	_roll(fire, lane)


func _roll(fire: Ground, lane: Charge) -> void:
	var u := clampf((BURN - fire.left) / ROLL, 0.0, 1.0)
	var length := LENGTH - ROLL_METRES * (1.0 - u)
	lane.finish = lane.start + lane.direction * length
	lane.set_circle(lane.start.lerp(lane.finish, 0.5), length * 0.5, -1.0)
	if fire.brand:
		fire.brand.global_position = lane.finish + Vector3.UP * 0.35
		fire.brand.global_basis = Basis(Vector3.UP.cross(lane.direction), TAU * u)
		if u >= 1.0:
			fire.brand.queue_free()
			fire.brand = null


func step_ground(delta: float) -> void:
	if patches.is_empty() and lines.is_empty():
		return
	var colony: Colony = rites.colony
	var lead: Node3D = rites.lead
	for i in range(patches.size() - 1, -1, -1):
		var patch := patches[i]
		patch.left -= delta
		if patch.left <= 0.000001:
			patch.zone.retire()
			patches.remove_at(i)
			_centres.remove_at(i)
		elif lead.can_take_hit() and patch.zone.danger_contains(lead.damage_point(_centres[i])):
			lead.hit(1.0, _centres[i], "manticore_spines", patch.wearer)
	if not patches.is_empty() and colony.sim.rat_count():
		colony.kill_followers_in_circles(_centres, CALTROP)
	for i in range(lines.size() - 1, -1, -1):
		var fire := lines[i]
		var lane := fire.zone as Charge
		fire.left -= delta
		if fire.left <= 0.000001:
			lane.retire()
			lines.remove_at(i)
			continue
		if fire.left + delta >= BURN - ROLL:
			_roll(fire, lane)
		if colony.sim.rat_count():
			colony.kill_followers_in_lane(lane.start, lane.finish, lane.lane_half_width)
		if not lane.danger_contains(lane.nearest(lead)):
			fire.inside = false
		elif not fire.inside and lead.can_take_hit():
			lead.hit(1.0, lane.danger_center, "torchbearer_hurl", fire.wearer)
			fire.inside = true
