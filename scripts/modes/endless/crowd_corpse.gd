extends Node3D
## A meal left by one of the Crowd. The body itself stays in the street.

var max_meals := 1
var max_gorge := false
var pool: StreetFalls
var pool_slot := -1
var meals_left := 0:
	set(value):
		meals_left = value
		if value == 0 and is_in_group(&"boss_feast"):
			queue_free()
		if value == 0 and pool_slot >= 0:
			pool.release_meal(pool_slot)
var age := 0.0
var eaten := false
var generation := 0


func take_meal() -> bool:
	if meals_left <= 0:
		return false
	meals_left -= 1
	if meals_left <= 0:
		eaten = true
		remove_from_group("corpses")
	var colony := get_tree().get_first_node_in_group("colony")
	if colony:
		colony.on_corpse_consumed(global_position)
	return true
