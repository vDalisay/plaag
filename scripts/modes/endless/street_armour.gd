extends RefCounted

const Vfx := preload("res://scripts/vfx/vfx.gd")
const SOFT := 90.0               # seconds before an ordinary armed resident is hardened
const CRACKS := 25.0            # from this much infection on the iron is split

## Five times the old resistance in plate, three times once the shield falls.
static func equip(infection: InfectionComponent, plated: bool) -> void:
	infection.gain_multiplier /= 5.0 if plated else 2.0
	if plated:
		infection.set_meta("plated", true)
		var host := infection.get_parent() as StreetWalker
		if host:
			host.plated = true


static func shed(value: float, person: Node3D, infection: InfectionComponent) -> bool:
	if not infection.has_meta("plated"):
		return false
	if value < CRACKS:
		# Healed under 25, the whole plate shows again, and can be knocked off again.
		if infection.has_meta(&"knocked"):
			infection.remove_meta(&"knocked")
		return false
	var knocked := infection.has_meta(&"knocked")
	if knocked and value < 50.0:
		return false
	var crowd := person.get_tree().get_first_node_in_group("crowd_host")
	var yaw: float = person.yaw if person.is_in_group("crowd") else person.global_rotation.y
	var size: float = person.get("size") if person.is_in_group("crowd") else 1.0
	# At 25 the hat, the shield and its pauldron fall once, as plate1 shows; in the Abbey
	# the shield's bitten corner (crowd.gd _shed_plate does the same for the Crowd's
	# Watch). shatter() below takes `first` 3 as "already knocked" in the Abbey too.
	if not knocked:
		infection.set_meta(&"knocked", true)
		if crowd and crowd.figures:
			crowd.elite_art.knock(person.global_position, yaw, size)
		if value < 50.0:
			return false
	infection.remove_meta("plated")
	if person is StreetWalker:
		person.plated = false
	infection.gain_multiplier *= 5.0 / 3.0
	if person.is_in_group("plated_residents"):
		person.remove_from_group("plated_residents")
	if crowd and crowd.figures:
		crowd.elite_art.shatter(person.global_position, yaw, size, 3)
	Vfx.play(person.get_tree(), &"club", person.global_position)
	return true


static func resident(person: Node3D, inf: InfectionComponent) -> void:
	if not person.always_fight and (not person.def.weapon or person.def.weapon.kind not in [&"torch", &"club", &"fork"]):
		return
	var director := person.get_tree().get_first_node_in_group("round_director") as RoundDirector
	if director and director.town_minutes() * 60.0 < SOFT and not person.always_fight:
		return  # A lone Lead Rat has to be able to win its first fights.
	if director:
		inf.gain_multiplier /= 1.0 + 0.16 * maxf(0.0, director.town_minutes() - 1.0)
	equip(inf, person.always_fight)
	if person.always_fight:
		person.add_to_group("plated_residents")


static func draw_resident_shields(crowd: Node) -> void:
	crowd.elite_art.draw_loose()
	var tree: SceneTree = crowd.get_tree()
	if not tree.has_group("plated_residents"):
		return
	var figs: Node = crowd.volleys.archers.figures
	for guard: Node3D in tree.get_nodes_in_group("plated_residents"):
		if guard.is_indoors or guard.is_dead() or not crowd.in_sight(guard.global_position, 2.0):
			continue
		figs.place("plate1" if guard._infection.value >= CRACKS else "plate0", Transform3D(guard.global_basis, guard.global_position))
