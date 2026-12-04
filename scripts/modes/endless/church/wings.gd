extends RefCounted
## One wing, laid out along an arm of three bones, flat to the page: seven great
## scythes of feathers of unequal length with gaps between them, three short ones
## over their roots, and only three of the ten are cut. Angles are degrees for the
## right wing, 0 to the right and 90 up the page; the left one is mirrored.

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
const SHORT := [[0.18, 0.42], [0.46, 0.50], [0.74, 0.40]]
## The small wings: three blades.
const SMALL := [[0.30, 0.62, false], [0.66, 0.86, true], [0.98, 1.0, false]]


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
	for k in 3:
		if shed > 0.96 - k * 0.20:
			continue
		var start := along(pose, long, [0.0, 0.26, 0.60][k])
		var end := along(pose, long, [0.26, 0.60, 1.0][k])
		var d := end - start
		var angle := atan2(d.y, side * d.x)
		var basis := Basis(Vector3.BACK, angle) * Basis.from_scale(Vector3(d.length() * 1.04, long * ([0.052, 0.046, 0.030][k] if not small else 0.07), 1))
		cast.place("pinion" if side > 0.0 else "pinionm", Transform3D(basis, Vector3(side * (shoulder.x + start.x), shoulder.y + start.y, z + 0.10)))
	var suffix := "" if side > 0.0 else "m"
	var rows: Array = SMALL if small else (GREAT if side > 0.0 else GREAT_LEFT)
	for i in rows.size():
		var u: float = rows[i][0]
		if _gone(u, i, shed, seed_value):
			continue
		var size: float = long * feathers * float(rows[i][1]) * (0.43 if not small else 0.72)
		_feather(cast, "feather3" if rows[i][2] else "feather0", suffix, shoulder, side, along(pose, long, u * 0.985), _way(pose, u, i, tick, seed_value), size, 1.05, z - 0.5 + 0.06 * i)
	if small:
		return
	for i in SHORT.size():
		var u: float = SHORT[i][0]
		if _gone(u, i + 9, shed, seed_value):
			continue
		_feather(cast, "feather2", suffix, shoulder, side, along(pose, long, u), _way(pose, u, i + 5, tick, seed_value) + 5.0, long * feathers * float(SHORT[i][1]) * 0.43, 1.2, z - 0.1)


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
