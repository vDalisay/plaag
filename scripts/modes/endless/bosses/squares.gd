extends RefCounted
## A Square straddles the meeting of four streets. The outer rows of houses
## stay on the north and south sides. A reserved rite keeps its own street.
const Fallen := preload("res://scripts/modes/endless/fallen_house.gd")
const SIZE := Vector2(56, 40)
var parcels := {}
var waiting := Vector3.INF
var house_bodies: Array[RID] = []
var walls: Array[Dictionary] = []


func index(houses: Array) -> void:
	house_bodies.clear()
	walls.clear()
	for lot: Dictionary in houses:
		walls.append(lot)
		if lot.has("wing"):
			walls.append(lot.wing)


## Shared by movement and charge probes until the street index changes.
func exclusions(game: Node) -> Array[RID]:
	if house_bodies.is_empty():
		for lot: Dictionary in game._houses:
			house_bodies.append(lot.house.get_rid())
	return house_bodies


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


## Project the whole lot, including the ridge, rather than its door or the
## camera target. A following camera can be well behind the Lead Rat.
static func _seen(cam: Camera3D, centre: Vector2, half: Vector2, height: float) -> bool:
	var view := cam.get_viewport().get_visible_rect()
	var box := Rect2()
	for i in 8:
		var corner := centre + Vector2(half.x if i & 1 else -half.x, half.y if i & 2 else -half.y)
		var pixel := cam.unproject_position(Vector3(corner.x, height if i & 4 else 0.0, corner.y))
		box = box.expand(pixel) if i else Rect2(pixel, Vector2.ZERO)
	return view.intersects(box)


func _clear(game: Node, chunk: Node, rect: Rect2) -> void:
	var cam: Camera3D = game._camera
	for lot: Dictionary in chunk._houses:
		if lot.house.fallen or not rect.grow(2.0).has_point(lot.center):
			continue
		if _seen(cam, lot.center, _half(lot) + Vector2.ONE * 3.0, 15.0):
			continue
		if lot.has("wing") and _seen(cam, lot.wing.center, _half(lot.wing) + Vector2.ONE * 3.0, 6.0):
			continue
		Fallen.open_ground(game, lot.house, true)
		lot.root.hide()
	# Yard goods share a batch. Keep it and its collisions if any part is
	# visible. Individual house blockers belong to Fallen.open_ground.
	if chunk.has_meta("square_yard") or _seen(cam, chunk.bounds.get_center(), chunk.bounds.size * 0.5 + Vector2.ONE * 3.0, 6.0):
		return
	var yard := Node3D.new()
	chunk.add_child(yard)
	chunk.scenery.reparent(yard)
	var quay := chunk.get_node_or_null("Water_Quay")
	if quay:
		quay.reparent(yard)
	yard.hide()
	chunk.set_meta("square_yard", true)
	game.fit_canals(chunk.coordinate)
	var keep: Array[Dictionary] = []
	for b: Dictionary in chunk._blockers:
		var p: Vector3 = b.xf.origin
		if b.get("water", false) or not b.get("yard", false) and not rect.has_point(Vector2(p.x, p.z)):
			keep.append(b)
		else:
			for shape: Node3D in chunk._collision.get_children():
				if shape is CollisionShape3D and Vector2(shape.position.x - p.x, shape.position.z - p.z).length_squared() < 0.001:
					shape.set_deferred("disabled", true)
	if keep.size() != chunk._blockers.size():
		chunk._blockers.assign(keep)
		Fallen.rebake(game, chunk)


## Street lots face a cardinal direction. Use the original walls even
## while the camera has the roof cut away.
static func _half(lot: Dictionary) -> Vector2:
	var size: Vector2 = lot.size
	return (size if roundi(lot.yaw / 90.0) % 2 == 0 else Vector2(size.y, size.x)) * 0.5


## Feet, landings and round marks. Walking only checks the nearby streets.
static func crush(game: Node, at: Vector3, radius: float, inner := 0.0) -> void:
	var p := Vector2(at.x, at.z)
	var margin := radius + 6.0
	var first: Vector2i = game.coordinate_at(at - Vector3(margin, 0, margin))
	var last: Vector2i = game.coordinate_at(at + Vector3(margin, 0, margin))
	for z in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var chunk: Node = game.chunks.get(Vector2i(x, z))
			if not chunk:
				continue
			for lot: Dictionary in chunk._house_walls:
				var offset: Vector2 = (lot.center - p).abs()
				if offset.x > margin or offset.y > margin or lot.house.fallen:
					continue
				var half := _half(lot)
				if (offset - half).max(Vector2.ZERO).length_squared() <= radius * radius and (offset + half).length_squared() >= inner * inner:
					game.effects.arms.houses.fell(lot.house, &"town")


## Separating axes of the two rectangles. Even a very short slice of
## a moving charge can cut a corner without crossing a house centre.
static func lane(game: Node, from: Vector3, to: Vector3, width: float) -> void:
	var axis := Vector2(to.x - from.x, to.z - from.z)
	var length := axis.length() * 0.5
	if length <= 0.0:
		return
	var mid := Vector2(from.x, from.z) + axis * 0.5
	axis = axis.normalized()
	var side := axis.orthogonal()
	var span := axis.abs() * length + side.abs() * width
	for lot: Dictionary in game.squares.walls:
		var d: Vector2 = lot.center - mid
		if absf(d.x) > span.x + 6.0 or absf(d.y) > span.y + 6.0 or lot.house.fallen:
			continue
		var h := _half(lot)
		if absf(d.x) <= span.x + h.x and absf(d.y) <= span.y + h.y and absf(axis.dot(d)) <= length + axis.abs().dot(h) and absf(side.dot(d)) <= width + side.abs().dot(h):
			game.effects.arms.houses.fell(lot.house, &"town")


## A sector touches a wall at its nearest point, at a corner or where
## one of its two radial edges enters the house. The caster's feet count
## even behind the swing, exactly as they do for a rat.
static func arc(game: Node, mark: DangerZone) -> void:
	var at := mark.danger_center
	var centre := Vector2(at.x, at.z)
	var left := at + mark.arc_dir.rotated(Vector3.UP, -mark.arc_half) * mark.danger_radius
	var right := at + mark.arc_dir.rotated(Vector3.UP, mark.arc_half) * mark.danger_radius
	for lot: Dictionary in game.squares.walls:
		var p: Vector2 = lot.center
		if lot.house.fallen or p.distance_squared_to(centre) > (mark.danger_radius + 9.0) ** 2:
			continue
		var h := _half(lot)
		var nearest := p + (centre - p).clamp(-h, h)
		if nearest.distance_squared_to(centre) > mark.danger_radius * mark.danger_radius:
			continue
		var walls := AABB(Vector3(p.x - h.x, -1, p.y - h.y), Vector3(2 * h.x, 2, 2 * h.y))
		if mark.danger_contains(Vector3(nearest.x, 0, nearest.y)) or walls.intersects_segment(at, left) != null or walls.intersects_segment(at, right) != null:
			game.effects.arms.houses.fell(lot.house, &"town")
			continue
		for i in 4:
			if mark.danger_contains(Vector3(p.x + (h.x if i & 1 else -h.x), 0, p.y + (h.y if i & 2 else -h.y))):
				game.effects.arms.houses.fell(lot.house, &"town")
				break


## For compound marks use their actual hit predicate. Test the closest
## point and the perimeter so a stroke need not reach the lot centre.
static func fell(game: Node, inside: Callable, at := Vector3.INF, reach := INF) -> void:
	for lot: Dictionary in game.squares.walls:
		if lot.house.fallen:
			continue
		var p: Vector2 = lot.center
		var d := Vector2(at.x, at.z) - p
		if absf(d.x) > reach + 6.0 or absf(d.y) > reach + 6.0:
			continue
		var h := _half(lot)
		var nearest := p + d.clamp(-h, h)
		if inside.call(Vector3(p.x, 0, p.y)) or inside.call(Vector3(nearest.x, 0, nearest.y)) or _crosses(inside, p, h):
			game.effects.arms.houses.fell(lot.house, &"town")


static func _crosses(inside: Callable, p: Vector2, h: Vector2) -> bool:
	var steps := ceili(maxf(h.x, h.y) * 4.0)
	for i in steps + 1:
		var t := 2.0 * i / steps - 1.0
		if inside.call(Vector3(p.x + h.x * t, 0, p.y - h.y)) or inside.call(Vector3(p.x + h.x * t, 0, p.y + h.y)):
			return true
		if inside.call(Vector3(p.x - h.x, 0, p.y + h.y * t)) or inside.call(Vector3(p.x + h.x, 0, p.y + h.y * t)):
			return true
	return false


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
