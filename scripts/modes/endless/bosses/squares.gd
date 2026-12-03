extends RefCounted
## A Square straddles the meeting of four streets. The outer rows of houses
## stay on the north and south sides. A reserved rite keeps its own street.
const Fallen := preload("res://scripts/modes/endless/fallen_house.gd")
const SIZE := Vector2(56, 40)
var parcels := {}
var waiting := Vector3.INF


func prepare(game: Node) -> Vector3:
	if waiting.is_finite():
		return waiting
	var lead: Vector3 = game._rat.position
	var forward: Vector3 = game._colony.heading
	if forward.length_squared() < 0.1:
		forward = Vector3.FORWARD
	# Reserved rites occupy finitely many cells. Widen the search until the
	# town has room, even after several simultaneous sites and Pilgrimages.
	var turn := 0
	while true:
		var dir := forward.rotated(Vector3.UP, turn * 2.4)
		var ahead := lead + dir * (32.0 + 14.0 * floori(turn / 8.0))
		turn += 1
		var cell := Vector2i((Vector2(ahead.x, ahead.z) / 28.0).floor())
		var middle := Vector2(cell * 28) + Vector2(14, 14)
		if (middle - Vector2(lead.x, lead.z)).dot(Vector2(dir.x, dir.z)) < 12.0:
			continue
		var cells := [cell, cell + Vector2i.RIGHT, cell + Vector2i.DOWN, cell + Vector2i.ONE]
		if cells.any(func(c): return game.reservations.has(c)):
			continue
		var rect := Rect2(middle - SIZE * 0.5, SIZE)
		for c: Vector2i in cells:
			if not parcels.has(c):
				parcels[c] = []
			if not parcels[c].has(rect):
				parcels[c].append(rect)
			if game.chunks.has(c):
				open(game, c, game.chunks[c])
		waiting = Vector3(middle.x, 0, middle.y)
		return waiting
	return lead


func take(game: Node) -> Vector3:
	var at := prepare(game)
	waiting = Vector3.INF
	return at


func open(game: Node, cell: Vector2i, chunk: Node) -> void:
	if not parcels.has(cell):
		return
	for rect: Rect2 in parcels[cell]:
		_clear(game, chunk, rect)


func _clear(game: Node, chunk: Node, rect: Rect2) -> void:
	for lot: Dictionary in chunk._houses:
		var p: Vector3 = lot.root.global_position
		if rect.grow(2.0).has_point(Vector2(p.x, p.z)):
			Fallen.open_ground(game, lot.house)
			lot.root.hide()
	# Retain the paving and ground scatter. The batched yard furniture is
	# one unit, so its root stays under a hidden parent even at wide zoom.
	if not chunk.has_meta("square_yard"):
		var yard := Node3D.new()
		chunk.add_child(yard)
		chunk.scenery.reparent(yard)
		var quay := chunk.get_node_or_null("Water_Quay")
		if quay:
			quay.reparent(yard)
		yard.hide()
		chunk.set_meta("square_yard", true)
	var keep: Array[Dictionary] = []
	for b: Dictionary in chunk._blockers:
		var p: Vector3 = b.xf.origin
		if not b.get("yard", false) and not rect.has_point(Vector2(p.x, p.z)):
			keep.append(b)
		else:
			for shape: Node3D in chunk._collision.get_children():
				if shape is CollisionShape3D and Vector2(shape.position.x - p.x, shape.position.z - p.z).length_squared() < 0.001:
					shape.set_deferred("disabled", true)
	if keep.size() != chunk._blockers.size():
		chunk._blockers.assign(keep)
		chunk.region = NavField.new()
		chunk.region.bake(chunk.bounds, keep)
		game.dirty = true


static func fell(game: Node, inside: Callable) -> void:
	for lot: Dictionary in game._houses:
		var house: House = lot.house
		if not house.fallen and inside.call(lot.root.global_position):
			game.effects.arms.titan.fell(house)


## Existing street paper under the outer lots while the buildings stream in.
var paving_ahead := {}
func pave_ahead(game: Node) -> void:
	for c: Vector2i in paving_ahead.keys():
		if game.chunks.has(c) or (not game.pending.has(c) and (not game.active or game.active.coordinate != c)):
			paving_ahead[c].queue_free()
			paving_ahead.erase(c)
	for c: Vector2i in game.pending:
		if paving_ahead.has(c):
			continue
		var paper := Node3D.new()
		game.add_child(paper)
		paper.position.y = -0.035
		game.Chunk.StreetGround.lay(paper, "street", Vector3(c.x, 0, c.y) * game.Chunk.SIZE, 1, [], game.Chunk.SIZE)
		paving_ahead[c] = paper
