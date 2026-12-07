extends RefCounted
## The Wild Hunt. One street goes quiet, and two torn red edges are cut down the
## length of it, and hooves run between them with nothing on them. Then hounds, and riders after them, and the horned one, out of one wall and into
## the other, through whatever is there.

const Meshes := preload("res://scripts/modes/endless/calamity_meshes.gd")
const EVERY := 27.0
const WARN := 1.7
const SPEED := 27.0
const HALF := 2.9               # half the street it takes
const REACH := 24.0             # from the middle to where it comes out
## along behind the first, across, kind: what rides in it
const PACK := [[0.0, 0.6, "hound"], [1.6, -1.6, "hound"], [3.2, 1.9, "hound"], [4.8, 0.0, "hound"], [6.6, -2.1, "hound"], [7.6, 1.3, "hound"],
	[12.5, -1.5, "rider"], [17.0, 1.5, "rider"], [23.5, 0.2, "king"], [31.0, -1.5, "rider"], [35.0, 1.5, "rider"], [38.6, 0.2, "hound"], [40.4, -1.6, "hound"], [42.0, 1.7, "hound"]]
const LENGTH := 44.0


## A lane, and only the lane.
class Lane extends DangerZone:
	var half := 1.0
	var ahead := Vector3.RIGHT

	func danger_contains(p: Vector3) -> bool:
		var off := p - danger_center
		return absf(off.x * ahead.z - off.z * ahead.x) < half and absf(off.dot(ahead)) < danger_radius


var all: Node
var them: RefCounted
var left := 4.0
var hunts: Array[Dictionary] = []
var ridden := 0


func _init(owner: RefCounted) -> void:
	them = owner
	all = owner.arms


func cut(ink: Node) -> void:
	for k in 4:
		var hound_mesh: ArrayMesh = Meshes.cached("hound%d" % k, func() -> ArrayMesh: return Meshes.hound(ink, k))
		var rider_mesh: ArrayMesh = Meshes.cached("rider%d" % k, func() -> ArrayMesh: return Meshes.rider(ink, k, false))
		var king_mesh: ArrayMesh = Meshes.cached("king%d" % k, func() -> ArrayMesh: return Meshes.rider(ink, k, true))
		var row: Dictionary = {"hound": [hound_mesh, 24], "rider": [rider_mesh, 12], "king": [king_mesh, 4]}
		for key: String in row:
			var entry: Array = row[key]
			var base_mesh: ArrayMesh = entry[0] as ArrayMesh
			var slots: int = entry[1] as int
			them.figures.add("%s%d" % [key, k], base_mesh, slots)
			them.figures.add("%s%d" % [key, k + 4], Meshes.cached("%s%d" % [key, k + 4], func() -> ArrayMesh: return Meshes.mirrored(base_mesh)), slots)

	for k in 4:
		them.figures.add("lane%d" % k, Meshes.cached("lane%d" % k, func() -> ArrayMesh: return Meshes.lane_edge(k)), 40)
	for k in 2:
		them.figures.add("hoof%d" % k, Meshes.cached("hoof%d" % k, func() -> ArrayMesh: return Meshes.hoof(k)), 48)


func tick(delta: float, stacks: int) -> void:
	left -= delta
	if left <= 0.0:
		left = EVERY / (0.6 + 0.4 * stacks)
		_call()
	for i in range(hunts.size() - 1, -1, -1):
		var h := hunts[i]
		h.t += delta
		if h.zone:
			h.zone.danger_time_left = maxf(0.0, WARN - float(h.t))
			if h.t >= WARN:
				h.zone.retire()
				h.zone = null
				if them.figures:
					GameFeel.shake_camera(all.get_tree(), 0.35)
		if h.t >= WARN:
			_ride(h, delta, stacks)
		if float(h.t) > WARN + (REACH * 2.0 + LENGTH) / SPEED + 0.2:
			hunts.remove_at(i)
			continue
		if them.figures:
			if h.t >= WARN:
				_draw(h)
			else:
				_warn(h)


func _call() -> void:
	var way := 1.0 if randf() < 0.5 else -1.0
	var at: Vector3 = them.thick(11.0)
	# Down the open street: the row with the fewest walls near where the people are.
	var best := at.z
	var best_cost := INF
	for k in 9:
		var z := at.z + (k - 4) * 1.1
		var cost := absf(k - 4) * 0.7
		for j in 13:
			cost += float(all.scene._colony.nav.is_blocked_xy(at.x + (j - 6) * 3.0, z))
		if cost < best_cost:
			best_cost = cost
			best = z
	var middle := Vector3(all.lead.position.x, 0.0, best)
	var ahead := Vector3(way, 0, 0)
	var zone := Lane.new()
	zone.name = "HuntLane"
	zone.set_meta(&"own_mark", true)
	zone.half = HALF
	zone.ahead = ahead
	all.scene.crowd.add_child(zone)
	zone.global_transform = Transform3D(Basis(Vector3.UP, atan2(ahead.x, ahead.z)), middle)
	zone.set_circle(middle, REACH, WARN)
	zone.activate()
	hunts.append({"at": middle, "way": way, "t": 0.0, "zone": zone, "bitten": false, "seen": {}, "beat": 0.0})
	ridden += 1


## Everything between the first hound and the last, as the pack goes by.
func _ride(h: Dictionary, delta: float, stacks: int) -> void:
	var run: float = (float(h.t) - WARN) * SPEED - REACH
	var way: float = h.way
	var lead_off: Vector3 = all.lead.position - h.at
	if not h.bitten and absf(lead_off.z) < HALF * 0.85:
		var along := lead_off.x * way
		for row: Array in PACK:
			if absf(run - float(row[0]) - along) < 1.2 and absf(lead_off.z - float(row[1])) < 1.5:
				h.bitten = true
				all.lead.hit(1.0, h.at, "Wild Hunt")
				break
	h.beat -= delta
	if h.beat > 0.0:
		return
	h.beat = 0.07
	var power: float = (70.0 + 45.0 * stacks) * all.scale_damage()
	for back: float in [0.0, 6.0, 12.0, 18.0, 24.0, 31.0, 38.0]:
		var x := run - back
		if absf(x) < REACH:
			var at: Vector3 = h.at + Vector3(x * way, 0, 0)
			# They are thrown on ahead of it, off both sides.
			all._sweep(at, (HALF + 0.3) * all.reach(), power, "hunt", 0, 15.0)
	if absf(run - 2.0) < REACH:
		for row: Array in them.houses(h.at + Vector3((run - 2.0) * way, 0, 0), 4.2):
			var house: Node3D = row[1]
			if absf((row[0].root as Node3D).global_position.z - float(h.at.z)) < HALF + 1.6:
				them.crush(house)


## Two edges run down the street from where they come, and are cut anew as they
## wait. Between them go the hooves: two horses abreast, four and four.
func _warn(h: Dictionary) -> void:
	var now := int(float(h.t) * 12.0)
	var way: float = h.way
	var out := clampf((now + 1.0) / 5.0, 0.0, 1.0)
	for k in 15:
		var u := (k + 0.5) / 15.0
		if u > out:
			break
		for side: float in [-1.0, 1.0]:
			var cut := posmod(k * 7 + (2 if side > 0.0 else 0) + now / 3, 4)
			var slip := 0.35 * sin(k * 2.4 + side)
			var basis := Basis.from_scale(Vector3(way, 1, -side))
			them.figures.place("lane%d" % cut, Transform3D(basis, h.at + Vector3((lerpf(-REACH, REACH, u) + slip) * way, 0.2, side * HALF)))
	var front := REACH * 2.0 * float(now) / (WARN * 12.0)
	for k in 46:
		var far := k * 1.15
		if far > front or far < front - 15.0:
			continue
		var pair := k % 4
		var track := (-1.15 if k % 8 < 4 else 1.15) + (0.34 if pair % 2 else -0.34)
		# The last of them are filling in again.
		var size := clampf((15.0 - front + far) / 4.0, 0.25, 1.0) * 1.5
		them.figures.place("hoof%d" % (k % 2), Transform3D(Basis(Vector3.UP, 0.25 * sin(k * 3.1)) * Basis.from_scale(Vector3(size * way, 1, size)), h.at + Vector3((far - REACH) * way, 0.2, track)))


func _draw(h: Dictionary) -> void:
	var t := floorf((float(h.t) - WARN) * 24.0) / 24.0
	var run := t * SPEED - REACH
	var way: float = h.way
	var drawing := int(t * 12.0)
	for k in PACK.size():
		var row: Array = PACK[k]
		var x := run - float(row[0])
		# Out of the wall, and into the other: they tear up out of the ground and back.
		var u := clampf((REACH - absf(x)) / 2.5, 0.0, 1.0)
		if u <= 0.0:
			continue
		var pose := posmod(drawing + k, 4)
		var hop: float = [0.10, 0.0, 0.45, 0.28][pose]
		var place: Vector3 = h.at + Vector3(x * way, 0.2 + hop, float(row[1]))
		var size: float = {"hound": 1.25, "rider": 1.15, "king": 1.6}[row[2]] * (0.7 + 0.3 * u)
		# Held up to the page, though not so far back that they lie down.
		them.figures.place("%s%d" % [row[2], pose + (0 if way > 0.0 else 4)], Transform3D((Basis(Vector3.RIGHT, 0.35) * Meshes.facing()).scaled_local(Vector3.ONE * size), place))
