extends RefCounted
## What Is in the Well: limbs come up out of the town's water and take people.
## Out of a well, a drain, a trough or the canal when there is one near whoever
## it wants, and up through the paving when there is none. Its Evolution leaves
## the hole open: whoever runs in after them is next.

const EVERY := 2.3
const SPAN := 13.0
const WATER_REACH := 8.0
## Where a street's water stands, by the chunk's own plan.
const WATERS := {
	"well": [Vector2(3.8, 3.6), Vector2(6.8, 3.7), Vector2(5.4, 2.3)], "market": [Vector2(7.5, 9.7), Vector2(5.6, 10.35)], "square": [Vector2(-4.5, -4.4), Vector2(-6.7, -4.5)],
	"riverside": [Vector2(-11.0, 6.2), Vector2(-7.0, 6.2), Vector2(-3.5, 6.2), Vector2(3.5, 6.2), Vector2(7.0, 6.2), Vector2(11.0, 6.2)], "alley": [Vector2(-7.0, 1.8), Vector2(7.4, 2.5)],
	"granary": [Vector2(6.5, 6.6)], "churchyard": [Vector2(-2.8, 6.8)], "chapel": [Vector2(-1.78, -6.15)], "merchant_row": [Vector2(-6.3, 3.0)],
}

var arms: Node
var left := 0.6
var after: Array[Dictionary] = []    # open holes that still want somebody


func _init(owner: Node) -> void:
	arms = owner


func power() -> float:
	return 30.0 * arms.effects.amount("deep") * arms.scale_damage()


func girth() -> float:
	return 0.48 + 0.04 * arms.effects.amount("deep") + (0.06 if arms.effects.amount("deep_evolved") else 0.0) + 0.012 * arms.tier()


func tick(delta: float) -> void:
	left -= delta
	if left <= 0.0:
		left = EVERY * arms.haste()
		for k in 1 + int(arms.effects.amount("deep") >= 3.0) + arms.tier() / 2:
			_take(arms.lead.position, SPAN, 2 if arms.effects.amount("deep_evolved") else 0)
	for i in range(after.size() - 1, -1, -1):
		var hole := after[i]
		hole.t -= delta
		if hole.t <= 0.0:
			after.remove_at(i)
			_take(hole.at, 6.5, int(hole.more) - 1, hole.at)


## `more` others follow the one it takes.
func _take(near: Vector3, span: float, more: int, out_of := Vector3.INF) -> void:
	var who := _whom(near, span)
	if who == null:
		return
	var at := who.global_position
	var root := out_of if out_of.is_finite() else source(at)
	var wet := root.distance_to(at) > 2.6 and not out_of.is_finite()
	if arms.grabs.reach_for(who, root, power(), girth(), "deep", wet) and more > 0 and after.size() < 8:
		after.append({"t": 0.75, "at": root, "more": more})


func _whom(near: Vector3, span: float) -> Node3D:
	for attempt in 5:
		var p: Node3D = arms.any(near, span)
		if p == null or not is_instance_valid(p):
			return null
		if not (p.is_in_group("crowd") and p.held) and arms.lead.position.distance_to(p.global_position) > 2.4:
			return p
	return null


## The nearest water to a place, or the paving beside it.
func source(at: Vector3) -> Vector3:
	var best := Vector3.INF
	var cell: Vector2i = arms.scene.coordinate_at(at)
	for x in range(-1, 2):
		for z in range(-1, 2):
			var chunk: Variant = arms.scene.chunks.get(cell + Vector2i(x, z))
			if chunk == null:
				continue
			for spot: Vector2 in WATERS.get(chunk.kind, []):
				var place: Vector3 = chunk._spot(spot.x, spot.y)
				if place.distance_to(at) < WATER_REACH and place.distance_squared_to(at) < best.distance_squared_to(at):
					best = place
	if best.is_finite():
		return best
	return at + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * 1.3
