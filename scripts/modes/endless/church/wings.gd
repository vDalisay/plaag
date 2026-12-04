extends RefCounted
## One wing, laid out along an arm of three bones, flat to the page: great scythes of
## unequal length with gaps between them, and over their roots three rows of bone
## feathers, each shorter and closer; eyes stand in the rows. Angles are degrees for
## the right wing, 0 to the right and 90 up the page; the left one is mirrored.

## bones of the arm, the way of the feathers at the shoulder and at the tip
const WIDE := {
	"fold": [82.0, -50.0, -84.0, -104.0, -92.0],
	"high": [32.0, 15.0, -4.0, -88.0, 17.0],
	"spread": [26.0, 5.0, -9.0, -100.0, -16.0],
	"half": [29.0, 12.0, -16.0, -88.0, -21.0],
	"low": [12.0, -24.0, -48.0, -122.0, -56.0],
	"ward": [28.0, -64.0, -128.0, -112.0, -146.0],
	"slack": [-12.0, -40.0, -30.0, -112.0, -50.0],
}
const UPPER := {
	"veil": [62.0, 112.0, 170.0, -66.0, -98.0],
	"open": [46.0, 30.0, 22.0, -24.0, 22.0],
	"slack": [40.0, 10.0, -20.0, -80.0, -34.0],
}
const LOWER := {
	"veil": [-45.0, -66.0, -85.0, -106.0, -103.0],
	"open": [-24.0, -42.0, -58.0, -92.0, -58.0],
	"slack": [-40.0, -70.0, -70.0, -100.0, -78.0],
}
## Where a great feather roots, how long it is, whether it has the cut.
const GREAT := [[0.10, 0.50, false], [0.25, 0.74, true], [0.40, 0.62, false], [0.55, 0.92, false], [0.70, 0.78, true], [0.85, 1.12, false], [0.985, 0.95, true]]
const GREAT_LEFT := [[0.07, 0.66, true], [0.22, 0.46, false], [0.36, 0.88, false], [0.50, 0.58, true], [0.62, 1.04, false], [0.80, 0.70, false], [0.91, 1.02, true], [0.99, 0.72, false]]
## The small wings: three blades.
const SMALL := [[0.30, 0.62, false], [0.66, 0.86, true], [0.98, 1.0, false]]
## The rows: which feather, how many, how long, how broad, how far turned, how far out.
const ROWS := [["feather4", 15, 0.400, 1.05, 2.0, 0.0], ["feather2", 14, 0.262, 1.12, 6.0, 0.15], ["feather2", 18, 0.150, 1.36, 11.0, 0.30]]
const SMALL_ROWS := [["feather4", 6, 0.48, 1.25, 4.0, 0.0], ["feather2", 5, 0.30, 1.45, 8.0, 0.15]]
## Where the eyes stand: along the arm, down the feathers (of the first row), size.
const EYES := [[0.09, 0.40, 0.80], [0.20, 0.74, 1.15], [0.29, 0.34, 0.74], [0.40, 0.66, 0.95], [0.53, 0.40, 1.40], [0.64, 0.80, 0.80], [0.76, 0.42, 1.0], [0.87, 0.74, 0.74], [0.96, 0.38, 0.66]]
const EYES_LEFT := [[0.12, 0.66, 1.05], [0.22, 0.34, 0.72], [0.33, 0.74, 0.86], [0.45, 0.40, 1.25], [0.56, 0.78, 0.78], [0.67, 0.36, 1.10], [0.81, 0.68, 0.88], [0.92, 0.40, 0.68]]


## Eases a pose on towards another, for one drawing.
static func towards(now: Array, to: Array, part: float) -> Array:
	var out := []
	for k in now.size():
		out.append(lerpf(now[k], to[k], part))
	return out


## The two wings are not one wing turned over: the left is held otherwise and is the
## shorter, and other feathers of it are cut.
static func sided(pose: Array, side: float) -> Array:
	if side > 0.0:
		return pose
	return [pose[0] + 9.0, pose[1] - 10.0, pose[2] + 4.0, pose[3] - 8.0, pose[4] - 15.0]


static func reach(long: float, side: float) -> float:
	return long * (1.02 if side > 0.0 else 0.95)


## Where the arm is at `u` along it, from the shoulder (right wing).
static func along(pose: Array, long: float, u: float) -> Vector2:
	var bones := [0.26, 0.34, 0.40]
	var at := Vector2.ZERO
	var rest := u
	for k in 3:
		var d := Vector2.from_angle(deg_to_rad(pose[k]))
		var part := minf(rest, bones[k])
		at += d * part * long
		rest -= part
		if rest <= 0.0:
			break
	return at


## `shed` 0..1 of its feathers are gone. `feathers` scales how long they are.
static func lay(cast: Node, shoulder: Vector2, side: float, long: float, pose: Array, z: float, feathers: float, tick: int, shed := 0.0, seed_value := 0) -> void:
	var small := feathers > 0.8
	pose = sided(pose, side)
	long = reach(long, side)
	var suffix := "" if side > 0.0 else "m"
	for k in 3:
		if shed > 0.96 - k * 0.20:
			continue
		var start := along(pose, long, [0.0, 0.26, 0.60][k])
		var end := along(pose, long, [0.26, 0.60, 1.0][k])
		var d := end - start
		var angle := atan2(d.y, side * d.x)
		var basis := Basis(Vector3.BACK, angle) * Basis.from_scale(Vector3(d.length() * 1.04, long * ([0.026, 0.022, 0.016][k] if not small else 0.04), 1))
		cast.place("pinion" + suffix, Transform3D(basis, Vector3(side * (shoulder.x + start.x), shoulder.y + start.y, z + 0.10)))
	var rows: Array = SMALL if small else (GREAT if side > 0.0 else GREAT_LEFT)
	for i in rows.size():
		var u: float = rows[i][0]
		if _gone(u, i, shed, seed_value):
			continue
		var size: float = long * feathers * float(rows[i][1]) * (0.60 if not small else 0.72)
		_feather(cast, "feather3" if rows[i][2] else "feather0", suffix, shoulder, side, along(pose, long, u * 0.985), _way(pose, u, i, tick, seed_value), size, 0.95, z - 0.4 + 0.03 * i)
	var kinds: Array = SMALL_ROWS if small else ROWS
	for r in kinds.size():
		var row: Array = kinds[r]
		var n: int = row[1]
		for i in n:
			var u := (i + (0.62 if side > 0.0 else 0.42)) / n
			if _gone(u, i + 9 * (r + 1), shed, seed_value):
				continue
			# Longest towards the wrist, and none as long as its neighbour.
			var size: float = long * feathers * float(row[2]) * (0.74 + 0.30 * sin(PI * clampf(0.15 + u * 0.70, 0.0, 1.0))) * (0.94 + 0.08 * sin(i * 2.3 + r + side))
			_feather(cast, row[0], suffix, shoulder, side, along(pose, long, u), _way(pose, u, i + r * 5, tick, seed_value) + float(row[4]), size, float(row[3]), z + float(row[5]) + 0.008 * i)


## The pair behind: black scythes, held higher.
static func shadow(cast: Node, shoulder: Vector2, side: float, long: float, pose: Array, z: float, tick: int, shed: float, seed_value: int) -> void:
	pose = sided(pose, side)
	pose = [pose[0] + 26.0, pose[1] + 24.0, pose[2] + 20.0, pose[3] + 34.0, pose[4] + 34.0]
	long = reach(long, side) * 0.62
	for k in 3:
		# What carries them.
		if shed > 0.96 - k * 0.20:
			continue
		var start := along(pose, long, [0.0, 0.26, 0.60][k])
		var d := along(pose, long, [0.26, 0.60, 1.0][k]) - start
		cast.place("pinion" if side > 0.0 else "pinionm", Transform3D(Basis(Vector3.BACK, atan2(d.y, side * d.x)) * Basis.from_scale(Vector3(d.length() * 1.06, long * [0.052, 0.044, 0.032][k], 1)), Vector3(side * (shoulder.x + start.x), shoulder.y + start.y, z + 0.3)))
	var rows: Array = GREAT_LEFT if side > 0.0 else GREAT
	for i in rows.size():
		var u: float = rows[i][0]
		if _gone(u, i + 40, shed, seed_value):
			continue
		_feather(cast, "feather5", "" if side > 0.0 else "m", shoulder, side, along(pose, long, u * 0.985), _way(pose, u, i, tick, seed_value), long * float(rows[i][1]) * 0.50, 0.72, z + 0.03 * i)


## Where the eyes stand: [middle, radius, how it is turned], for the side it is on.
static func eyes(shoulder: Vector2, side: float, long: float, pose: Array, feathers: float, tick: int, seed_value: int) -> Array:
	var small := feathers > 0.8
	pose = sided(pose, side)
	long = reach(long, side)
	var out := []
	var spots: Array = [[0.62, 0.42, 0.52]] if small else (EYES if side > 0.0 else EYES_LEFT)
	for i in spots.size():
		var u: float = spots[i][0]
		var way := deg_to_rad(_way(pose, u, 3, tick, seed_value))
		var at := along(pose, long, u) + Vector2.from_angle(way) * long * feathers * (0.48 if small else 0.40) * float(spots[i][1])
		var turn := wrapf(way + PI * 0.5, -PI * 0.5, PI * 0.5) * 0.6
		out.append([Vector2((shoulder.x + at.x) * side, shoulder.y + at.y), float(spots[i][2]), turn * side])
	return out


static func _gone(u: float, i: int, shed: float, seed_value: int) -> bool:
	var nick := fposmod(sin(i * 37.0 + seed_value * 13.0) * 431.7, 1.0)
	return shed > 0.0 and 0.74 * (1.0 - u) + 0.26 * nick < shed


## The wind of it: never two drawings alike.
static func _way(pose: Array, u: float, i: int, tick: int, seed_value: int) -> float:
	return lerpf(pose[3], pose[4], pow(u, 1.2)) + 1.2 * sin(i * 1.7 + float(tick) * 1.9 + seed_value) + 4.0 * sin(i * 2.9)


static func _feather(cast: Node, key: String, suffix: String, shoulder: Vector2, side: float, at: Vector2, way: float, size: float, thick: float, z: float) -> void:
	var a := deg_to_rad(way)
	if side < 0.0:
		a = PI - a
		at.x = -at.x
	cast.place(key + suffix, Transform3D(Basis(Vector3.BACK, a - PI * 0.5) * Basis.from_scale(Vector3(size * thick, size, 1.0)), Vector3(shoulder.x * side + at.x, shoulder.y + at.y, z)))
