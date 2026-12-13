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
		if game.has_method("square_cell"):
			cell = game.square_cell(cell, ahead)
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
		# A canal next door no longer runs on into this street: it ends.
		game.fit_canals(chunk.coordinate)
	var keep: Array[Dictionary] = []
	for b: Dictionary in chunk._blockers:
		var p: Vector3 = b.xf.origin
		# The Harbour's open water stays a wall (harbour_chunk.gd).
		if b.get("water", false) or not b.get("yard", false) and not rect.has_point(Vector2(p.x, p.z)):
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
			game.effects.arms.houses.fell(house, &"town")


## Existing street paper under the outer lots while the buildings stream in.
var paving_ahead := {}
var last_camera := Vector3.INF
var last_span := -1.0
var last_viewport := Vector2.ZERO
var on_screen := Rect2i()


func cover_camera(game: Node, scheduled := false) -> void:
	var cam: Camera3D = game._camera
	var pixels := cam.get_viewport().get_visible_rect().size
	if not scheduled and cam.global_position.distance_squared_to(last_camera) < 9.0 and absf(cam.size - last_span) < 1.0 and pixels == last_viewport:
		return
	last_camera = cam.global_position
	last_span = cam.size
	last_viewport = pixels
	var ground := Plane(Vector3.UP, 0)
	var seen := Rect2()
	for uv: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
		var corner: Variant = ground.intersects_ray(cam.project_ray_origin(uv * pixels), cam.project_ray_normal(uv * pixels))
		if corner == null:
			return
		var at := Vector2(corner.x, corner.z)
		seen = Rect2(at, Vector2.ZERO) if uv == Vector2.ZERO else seen.expand(at)
	seen = seen.grow(8.0)
	var first: Vector2i = game.coordinate_at(Vector3(seen.position.x, 0, seen.position.y))
	var last: Vector2i = game.coordinate_at(Vector3(seen.end.x, 0, seen.end.y))
	on_screen = Rect2i(first, last - first + Vector2i.ONE)
	for z in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var cell := Vector2i(x, z)
			if not game.chunks.has(cell):
				_pave(game, cell)
				# Leave paper past the edge of the tutorial, never a playable street.
				if game.first_night != null and not game.first_night.on_road(cell):
					continue
				if not game.pending.has(cell) and (not game.active or game.active.coordinate != cell):
					game.pending.append(cell)


func pave_ahead(game: Node) -> void:
	cover_camera(game, true)
	# Keep the existing near-first order within each band. A visible
	# corner gets its houses before a nearer street behind the camera.
	var later: Array[Vector2i] = []
	var first: Array[Vector2i] = []
	for c: Vector2i in game.pending:
		if on_screen.has_point(c):
			first.append(c)
		else:
			later.append(c)
	first.append_array(later)
	game.pending.assign(first)
	for c: Vector2i in paving_ahead.keys():
		if game.chunks.has(c) or (not on_screen.has_point(c) and not game.pending.has(c) and (not game.active or game.active.coordinate != c)):
			paving_ahead[c].queue_free()
			paving_ahead.erase(c)
	for c: Vector2i in game.pending:
		_pave(game, c)


func _pave(game: Node, cell: Vector2i) -> void:
	if paving_ahead.has(cell):
		return
	var plans: Dictionary = game.Chunk.StreetGround._surfaces
	if plans.is_empty():
		return
	var plan := "square" if plans.has("square") else String(plans.keys()[0])
	var paper := Node3D.new()
	game.add_child(paper)
	paper.position = Vector3(cell.x, 0, cell.y) * game.Chunk.SIZE - Vector3.UP * 0.025
	# Lap the existing paper beneath the next lot, including the small
	# parallax at the boundary between temporary and finished ground.
	paper.scale = Vector3(1.006, 1, 1.006)
	game.Chunk.StreetGround.lay(paper, plan, Vector3.ZERO, 1, [], game.Chunk.SIZE)
	paving_ahead[cell] = paper
