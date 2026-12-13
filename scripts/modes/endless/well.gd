extends RefCounted
## The first two stacks need water. The third may open the paving close in.

const EVERY := 2.3
const WATER_REACH := 8.0
const FULL_REACH := 10.0
const WATERS := {
	"well": [Vector2(3.8, 3.6), Vector2(4.9, 4.95)],
	"market": [Vector2(7.5, 9.7)], "square": [Vector2(-4.5, -4.4)],
	"riverside": [Vector2(-12, 6.2), Vector2(-8, 6.2), Vector2(-4, 6.2), Vector2(0, 6.2), Vector2(4, 6.2), Vector2(8, 6.2), Vector2(12, 6.2)],
	"alley": [Vector2(7.4, 2.5)],
}

var arms: Node
var left := 0.6
var after: Array[Dictionary] = []    # open holes that still want somebody


func _init(owner: Node) -> void:
	arms = owner


func power() -> float:
	return 19.5 * arms.effects.amount("deep") * arms.scale_damage()


func girth() -> float:
	return 0.48 + 0.04 * arms.effects.amount("deep") + (0.06 if arms.effects.amount("deep_evolved") else 0.0) + 0.012 * arms.tier()


func tick(delta: float) -> void:
	left -= delta
	if left <= 0.0:
		left = EVERY * arms.haste()
		for k in 1 + int(arms.effects.amount("deep") >= 3.0) + arms.tier() / 2 + arms.more():
			_take(arms.lead.position, reach(), 2 if arms.effects.amount("deep_evolved") else 0)
	for i in range(after.size() - 1, -1, -1):
		var hole := after[i]
		hole.t -= delta
		if hole.t <= 0.0:
			after.remove_at(i)
			_take(hole.at, 6.5, int(hole.more) - 1, hole.at, hole.wet)


func reach() -> float:
	return FULL_REACH if arms.forms.has("drowned") or arms.effects.amount("deep") >= 4 else WATER_REACH


## Open holes keep their original root and obey the same limits if the Lead Rat runs on.
func _take(near: Vector3, span: float, more: int, out_of := Vector3.INF, was_wet := false) -> void:
	var waters := PackedVector3Array([out_of]) if out_of.is_finite() else _sources(near)
	var street: float = FULL_REACH if arms.forms.has("drowned") or arms.effects.amount("deep") >= 4 else 6.0 if arms.effects.amount("deep") >= 3 else 0.0
	if waters.is_empty() and street == 0.0:
		return
	var lead: Vector3 = arms.lead.position
	var options: Array = arms.around(near, span)
	if options.is_empty():
		return
	var start := randi() % options.size()
	for i in options.size():
		# Checked before it is typed: one freed since the weapons' cells were filled
		# cannot be assigned to a Node3D.
		var found: Variant = options[(start + i) % options.size()]
		if not is_instance_valid(found):
			continue
		var who: Node3D = found
		if not who.is_in_group("townsfolk") or who.get_node("Infection").is_dead():
			continue
		var at := who.global_position
		var gap := lead.distance_to(at)
		if gap < arms.grabs.CLEAR or gap > reach() or near.distance_to(at) > span:
			continue
		var root := _nearest(waters, at)
		var wet := (not out_of.is_finite() or was_wet) and root.is_finite() and root.distance_to(at) <= WATER_REACH and root.distance_to(lead) <= reach()
		if not wet:
			if gap > street or (out_of.is_finite() and (was_wet or out_of.distance_to(lead) > street)):
				continue
			if not out_of.is_finite():
				root = at.move_toward(lead, 1.3)
			if root.distance_to(at) > WATER_REACH:
				continue
		if arms.grabs.reach_for(who, root, power(), girth(), "deep", wet):
			if more > 0 and after.size() < 8:
				after.append({"t": 0.75, "at": root, "more": more, "wet": wet})
			return


func source(at: Vector3) -> Vector3:
	return _nearest(_sources(at), at)


static func _nearest(waters: PackedVector3Array, at: Vector3) -> Vector3:
	var best := Vector3.INF
	var least := INF
	for water in waters:
		var gap := water.distance_squared_to(at)
		if gap < least:
			best = water
			least = gap
	return best


func _sources(at: Vector3) -> PackedVector3Array:
	var waters := PackedVector3Array()
	var cell: Vector2i = arms.scene.coordinate_at(at)
	for x in range(-1, 2):
		for z in range(-1, 2):
			var chunk: Variant = arms.scene.chunks.get(cell + Vector2i(x, z))
			if chunk == null or (chunk.kind == "alley" and chunk.visual_stage >= 2):
				continue
			for spot: Vector2 in WATERS.get(chunk.kind, []):
				var place: Vector3 = chunk._spot(spot.x, spot.y)
				if place.distance_to(arms.lead.position) <= reach():
					waters.append(place)
	return waters
