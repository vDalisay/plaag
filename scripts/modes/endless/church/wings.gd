extends RefCounted
## One wing, laid out feather by feather along an arm of three bones, flat to the
## page. Angles are degrees for the right wing, 0 to the right and 90 up the page;
## the left one is the same thing mirrored.

const FLIGHT := 16
const COVERTS := 11
const SMALL := 7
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
	"veil": [58.0, 88.0, 112.0, 123.0, 125.0],
	"open": [70.0, 60.0, 64.0, 14.0, 64.0],
	"slack": [40.0, 10.0, -20.0, -80.0, -34.0],
}
const LOWER := {
	"veil": [-45.0, -66.0, -85.0, -106.0, -103.0],
	"open": [-24.0, -42.0, -58.0, -92.0, -58.0],
	"slack": [-40.0, -70.0, -70.0, -100.0, -78.0],
}


## Eases a pose on towards another, for one drawing.
static func towards(now: Array, to: Array, part: float) -> Array:
	var out := []
	for k in now.size():
		out.append(lerpf(now[k], to[k], part))
	return out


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
	# The broad leading edge carries the flight feathers through the elbow.
	# Its three overlapping pieces follow the same joints as the quills.
	for k in 3:
		if shed > 0.96 - k * 0.20:
			continue
		var start := along(pose, long, [0.0, 0.26, 0.60][k])
		var end := along(pose, long, [0.26, 0.60, 1.0][k])
		var d := end - start
		var angle := atan2(d.y, side * d.x)
		var basis := Basis(Vector3.BACK, angle) * Basis.from_scale(Vector3(d.length() * 1.13, long * [0.078, 0.080, 0.053][k], 1))
		cast.place("pinion", Transform3D(basis, Vector3(side * (shoulder.x + start.x), shoulder.y + start.y, z - 0.25)))
	for row in 3:
		var n: int = [FLIGHT, COVERTS, SMALL][row]
		var key: String = ["feather0", "feather1", "feather2"][row]
		for i in n:
			var u := (i + 0.5) / n
			if shed > 0.0:
				var nick := fposmod(sin(i * 37.0 + row * 91.0 + seed_value * 13.0) * 431.7, 1.0)
				if 0.74 * (1.0 - u) + 0.26 * nick < shed:
					continue
			var at := along(pose, long, u * (0.985 if row == 0 else 0.93 if row == 1 else 0.96))
			var way := lerpf(pose[3], pose[4], pow(u, 1.25 if row == 0 else 1.1))
			# The wind of it: never two drawings alike.
			way += 1.1 * sin(float(i) * 1.7 + float(tick) * 1.9 + seed_value) + (3.0 if row == 2 else 0.0)
			var size := long * feathers * lerpf(0.23, 0.43, pow(sin(PI * clampf(0.18 + u * 0.62, 0.0, 1.0)), 1.2))
			size *= [1.0, 0.52, 0.27][row]
			size *= 0.93 + 0.07 * sin(i * 2.3)
			var a := deg_to_rad(way)
			if side < 0.0:
				a = PI - a
				at.x = -at.x
			var thick: float = size * [1.48, 1.62, 1.65][row]
			cast.place(key, Transform3D(Basis(Vector3.BACK, a - PI * 0.5) * Basis.from_scale(Vector3(thick, size, 1.0)), Vector3(shoulder.x * side + at.x, shoulder.y + at.y, z + row * 0.30 + u * 0.22)))
