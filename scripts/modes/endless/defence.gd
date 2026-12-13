extends RefCounted
## Only the aim changes. Each attack keeps its own lock, warning and hit test.
const OUT_OF_REACH := 4.0
const KNOT_RADIUS := 2.6
const NEAR := 6.0
const FINE := 0.65
const FINE_SIZE := 9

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
		knot = knot_on(colony, at, minf(reach, NEAR), 2)


func target(otherwise: Vector3) -> Vector3:
	return knot if knot.is_finite() else otherwise


## The densest knot of rats on the boss (feedback_beta B3): a coarse count of
## every outdoor rat around it, one native pass, so none is left out of the look
## however the Colony is ordered (a sample of 24 saw the same 24 below 48 rats).
static func knot_on(colony: Node, at: Vector3, reach: float, least := 2) -> Vector3:
	if not colony or not colony.sim:
		return Vector3.INF
	var size := clampi(ceili(2.0 * reach / KNOT_RADIUS) + 1, 1, 15)
	var grid: PackedByteArray = colony.sim.rat_density(at, KNOT_RADIUS, size)
	var half := 0.5 * size
	var far := (reach + 0.5 * KNOT_RADIUS) * (reach + 0.5 * KNOT_RADIUS)
	var best := Vector3.INF
	var most := least - 1
	for z in size:
		for x in size:
			var n := grid[z * size + x]
			if n <= most:
				continue
			var c := Vector3(at.x + (x + 0.5 - half) * KNOT_RADIUS, 0.0, at.z + (z + 0.5 - half) * KNOT_RADIUS)
			if Vector3(at.x, 0.0, at.z).distance_squared_to(c) > far:
				continue
			most = n
			best = c
	# A cell's edge can cut a knot in two: settle on the rats around it, twice,
	# by a finer count (the crowd query's hash is the last step's).
	for i in 2:
		if not best.is_finite():
			break
		var fine: PackedByteArray = colony.sim.rat_density(best, FINE, FINE_SIZE)
		var sum := Vector3.ZERO
		var count := 0
		for z in FINE_SIZE:
			for x in FINE_SIZE:
				var n := fine[z * FINE_SIZE + x]
				var off := Vector3((x + 0.5 - 0.5 * FINE_SIZE) * FINE, 0.0, (z + 0.5 - 0.5 * FINE_SIZE) * FINE)
				if n and off.length() <= KNOT_RADIUS:
					sum += off * n
					count += n
		if count < least:
			break
		best += sum / count
	return best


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
