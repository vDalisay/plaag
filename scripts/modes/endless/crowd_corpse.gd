extends StreetMeal
## A meal left by one of the Crowd. The body itself stays in the street.
## Hot fields (max_meals, max_gorge, pool, pool_slot, meals_left, age, eaten,
## generation, in_corpses_group) live natively on StreetMeal (native/src/street_walk.h).


func take_meal() -> bool:
	if meals_left <= 0:
		return false
	meals_left -= 1
	if meals_left <= 0:
		eaten = true
		remove_from_group("corpses")
		in_corpses_group = false
	var colony := get_tree().get_first_node_in_group("colony")
	if colony:
		colony.on_corpse_consumed(global_position)
	return true
