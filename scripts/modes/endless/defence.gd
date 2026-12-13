extends RefCounted
## Only the aim changes. Each attack keeps its own lock, warning and hit test.
const OUT_OF_REACH := 4.0
const KNOT_RADIUS := 2.6
const NEAR := 6.0

var away := 0.0
var knot := Vector3.INF
var _sample_in := 0.0


func step(delta: float, colony: Node, at: Vector3, lead: Vector3, reach: float) -> void:
	if at.distance_squared_to(lead) <= reach * reach:
		away = 0.0
		_sample_in = 0.0
		knot = Vector3.INF
		return
	away += delta
	_sample_in -= delta
	if away >= OUT_OF_REACH and _sample_in <= 0.0:
		_sample_in = 0.15
		knot = densest(colony, at, minf(reach, NEAR), 2)


func target(otherwise: Vector3) -> Vector3:
	return knot if knot.is_finite() else otherwise


## The Net-Caster's bounded search. Only outdoor Adults can draw a blow.
static func densest(colony: Node, at: Vector3, reach: float, least := 1) -> Vector3:
	if not colony or not colony.sim or colony.sim.adult_count() < least:
		return Vector3.INF
	var samples: PackedVector3Array = colony.sim.sample_adult_positions(24)
	var best := Vector3.INF
	var most := least - 1
	for rat in samples:
		if rat.distance_squared_to(at) > reach * reach:
			continue
		var hits := 0
		for other in samples:
			if rat.distance_squared_to(other) <= KNOT_RADIUS * KNOT_RADIUS:
				hits += 1
		if hits > most:
			most = hits
			best = rat
	return best
