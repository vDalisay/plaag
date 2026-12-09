extends "res://scripts/modes/endless/colony.gd"
## The Colony on the Shire: Endless's own (its sim, its Follow, its looks), with
## nobody to hunt. While the Lead Rat gnaws a threshold the Surge has one target,
## the thing being gnawed (`gnaw_at`, a marker at its foot), so the rats break off
## and pack round it as they pack round a person; otherwise a Surge finds no one.

## The marker the Surge goes for, or null.
var gnaw_at: Node3D = null


func _refresh_surge_targets() -> void:
	if gnaw_at == null or not is_instance_valid(gnaw_at):
		surge_targets.clear()
		sim.refresh_surge_targets(PackedInt64Array())
		return
	surge_targets.clear()
	surge_targets.append(gnaw_at)
	sim.refresh_surge_targets(PackedInt64Array([gnaw_at.get_instance_id()]))
