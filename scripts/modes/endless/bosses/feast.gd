extends "res://scripts/modes/endless/crowd_corpse.gd"
## A boss leaves the same meals as the Crowd, outside its rotating pool.
## The fight and its shared drawing slots may be reused while it lies here.
const MEALS := 8
var _batches: Array[MultiMesh] = []
var _prints: Array[RID] = []


func leave(game: Node, at: Vector3) -> void:
	max_meals = MEALS
	meals_left = MEALS
	max_gorge = true
	game.add_child(self)
	global_position = Vector3(at.x, 0, at.z)
	add_to_group(&"boss_feast")
	add_to_group(&"corpses")


## Keep just this fall's part of a shared batch, once. No process or
## per-piece nodes, and no slots taken from the next fight.
func keep(pools: Dictionary, counts: Dictionary, before: Dictionary, frame := Transform3D.IDENTITY) -> void:
	for key: String in counts:
		var first: int = before.get(key, 0)
		var count: int = counts[key] - first
		if count > 0:
			keep_batch(pools[key], first, count, frame)


func keep_batch(source: MultiMesh, first: int, count: int, frame := Transform3D.IDENTITY) -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = source.mesh
	batch.use_custom_data = source.use_custom_data
	batch.instance_count = count
	for i in count:
		batch.set_instance_transform(i, source.get_instance_transform(first + i))
		if batch.use_custom_data:
			batch.set_instance_custom_data(i, source.get_instance_custom_data(first + i))
	_batches.append(batch)
	var instance := RenderingServer.instance_create2(batch.get_rid(), get_world_3d().scenario)
	RenderingServer.instance_set_transform(instance, frame)
	_prints.append(instance)


func _exit_tree() -> void:
	for instance in _prints:
		RenderingServer.free_rid(instance)
	_prints.clear()
