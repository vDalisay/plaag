extends "res://scripts/modes/endless/crowd_corpse.gd"
## A boss leaves the same meals as the Crowd, outside its rotating pool.
## The fight and its shared drawing slots may be reused while it lies here.
## At half the meals he is shown half eaten; at none he is gone.
const MEALS := 8
## The drawing of what is left of him (`half_eaten` in his *_meshes.gd).
const HALF := "half_eaten"
var _batches: Array[MultiMesh] = []
var _prints: Array[RID] = []
## What each kept batch becomes at half the meals, or null where nothing was cut.
var _halves: Array[Mesh] = []
## The hunter's figure (bosses/figure.gd), lying where he fell.
var body: Node3D
var halved := false


func leave(game: Node, at: Vector3) -> void:
	max_meals = MEALS
	meals_left = MEALS
	max_gorge = true
	game.add_child(self)
	global_position = Vector3(at.x, 0, at.z)
	add_to_group(&"boss_feast")
	add_to_group(&"corpses")


## His figure, handed over at the end of his fall: it stays where it is.
func lay(figure: Node3D) -> void:
	figure.reparent(self)
	body = figure


func take_meal() -> bool:
	if not super():
		return false
	if not halved and meals_left > 0 and meals_left * 2 <= max_meals:
		halve()
	return true


## Half of him is gone: his figure shows its `half_eaten` drawing where the death
## drawing lay, and each kept batch the drawing it was kept with (keep()'s `halves`).
func halve() -> void:
	halved = true
	if is_instance_valid(body):
		body.lie(HALF)
	for i in _batches.size():
		if _halves[i]:
			_batches[i].mesh = _halves[i]


## Keep just this fall's part of a shared batch, once. No process or
## per-piece nodes, and no slots taken from the next fight. `halves` names, for a
## key, what it becomes at half the meals: another key of `pools` or a Mesh.
func keep(pools: Dictionary, counts: Dictionary, before: Dictionary, frame := Transform3D.IDENTITY, halves := {}) -> void:
	for key: String in counts:
		var first: int = before.get(key, 0)
		var count: int = counts[key] - first
		if count > 0:
			var half: Variant = halves.get(key)
			if half is String:
				half = (pools[half] as MultiMesh).mesh if pools.has(half) else null
			keep_batch(pools[key], first, count, frame, half as Mesh)


func keep_batch(source: MultiMesh, first: int, count: int, frame := Transform3D.IDENTITY, half: Mesh = null) -> void:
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
	_halves.append(half)
	if halved and half:
		batch.mesh = half
	var instance := RenderingServer.instance_create2(batch.get_rid(), get_world_3d().scenario)
	RenderingServer.instance_set_transform(instance, frame)
	_prints.append(instance)


func _exit_tree() -> void:
	for instance in _prints:
		RenderingServer.free_rid(instance)
	_prints.clear()
