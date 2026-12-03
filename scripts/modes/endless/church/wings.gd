extends RefCounted
## One wing, laid out feather by feather along an arm of three bones, flat to the
## page. Angles are degrees for the right wing, 0 to the right and 90 up the page;
## the left one is the same thing mirrored.

const FLIGHT := 25
const COVERTS := 20
const SMALL := 16
## bones of the arm, the way of the feathers at the shoulder and at the tip
const WIDE := {
	"fold": [82.0, -50.0, -84.0, -104.0, -92.0],
	"high": [56.0, 66.0, 40.0, -18.0, 62.0],
	"spread": [40.0, 8.0, -6.0, -92.0, -10.0],
	"half": [48.0, 34.0, 10.0, -66.0, 18.0],
	"low": [12.0, -24.0, -48.0, -122.0, -56.0],
	"ward": [28.0, -64.0, -128.0, -112.0, -146.0],
	"slack": [-12.0, -40.0, -30.0, -112.0, -50.0],
}
const UPPER := {
	"veil": [74.0, 112.0, 150.0, 128.0, 164.0],
	"open": [70.0, 60.0, 64.0, 14.0, 64.0],
	"slack": [40.0, 10.0, -20.0, -80.0, -34.0],
}
const LOWER := {
	"veil": [-62.0, -92.0, -108.0, -74.0, -114.0],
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
	for row in 3:
		var n: int = [FLIGHT, COVERTS, SMALL][row]
		var key: String = ["feather0", "feather1", "feather2"][row]
		for i in n:
			if shed > 0.0 and fposmod(sin(float(i * 37 + row * 91 + seed_value * 13)) * 431.7, 1.0) < shed:
				continue
			var u := (i + 0.5) / n
			var at := along(pose, long, u * (0.985 if row == 0 else 0.93 if row == 1 else 0.96))
			var way := lerpf(pose[3], pose[4], pow(u, 1.25 if row == 0 else 1.1))
			# The wind of it: never two drawings alike.
			way += 2.2 * sin(float(i) * 1.7 + float(tick) * 1.9 + seed_value) + (3.0 if row == 2 else 0.0)
			var size := long * feathers * lerpf(0.23, 0.43, pow(sin(PI * clampf(0.18 + u * 0.62, 0.0, 1.0)), 1.2))
			size *= [1.0, 0.52, 0.27][row]
			size *= 0.93 + 0.07 * sin(i * 2.3)
			var a := deg_to_rad(way)
			if side < 0.0:
				a = PI - a
				at.x = -at.x
			var thick: float = size * [1.0, 1.25, 1.5][row]
			cast.place(key, Transform3D(Basis(Vector3.BACK, a - PI * 0.5) * Basis.from_scale(Vector3(thick, size, 1.0)), Vector3(shoulder.x * side + at.x, shoulder.y + at.y, z + row * 0.30 + u * 0.22)))
