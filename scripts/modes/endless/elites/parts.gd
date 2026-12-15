extends RefCounted
## What every Elite is put together from: a trunk round a bent back, legs that
## stand on the street, arms with hands at the end of them. The heads, cloth and
## tools are each one's own (*_meshes.gd). Right is -X, +Z is ahead, Y 0 the
## street; the knife is the Exterminators'.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const TRIM := Knife.TRIM
## Where the page looks from on a figure that is leaned back.
const EYE := Vector3(0, 0.59, 0.81)


## Hips, then a skin up the bent back to the neck. `b` is the build: hip height,
## lens of the back, sizes (hem, hip, ... neck), skirt length, folds.
static func trunk(k: Knife, p: Dictionary, b: Dictionary) -> Dictionary:
	var kneel: bool = p.get("kneel", false)
	var up: float = float(b.hip) * (0.52 if kneel else 1.0) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)) + float(p.get("air", 0.0))
	var hip := Vector3(float(p.get("slide", 0.0)), up, float(p.get("fore", 0.0)))
	var pts: Array = Knife.spine(hip, b.lens, p.bend, p.get("sway", []))
	var hem := hip + Vector3(float(p.get("hemx", 0.0)), -minf(float(b.skirt), hip.y - float(b.get("clear", 0.06))), float(p.get("hemz", -0.06)))
	var folds: float = b.get("folds", 0.0)
	var h := Knife.Hide.new([hem] + pts, b.sizes, deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			var low := clampf(1.3 - u, 0.0, 1.0) * folds
			return 1.0 + low * (0.12 * cos(a * 7.0 + 0.6) + 0.07 * cos(a * 4.0 + 2.0)) + 0.02 * cos(a * 3.0 + u * 2.0))
	if b.has("soak"):
		# Pale cloth, its folds black wedges that climb out of a soaked hem.
		var soak: float = b.soak
		k.skin(k.pale, h, int(b.get("sides", 18)), func(u: float, a: float) -> Color:
			return INK if u < soak * (0.45 + 0.42 * sin(a * 5.0 + 0.7) + 0.25 * sin(a * 9.0 + 2.0)) else LINEN)
	else:
		# The coat's front is what some of them keep from far off.
		var front: bool = b.has("front")
		k.skin(k.dark, h, int(b.get("sides", 18)), func(u: float, a: float) -> Color:
			return Knife.INK_FAR if front and u < 3.2 and cos(a) > 0.35 else INK)
	var body := {"h": h, "pts": pts, "hip": hip, "kneel": kneel}
	# Kept on the drawing, so that what is laid on any of them finds the body (anoint.gd).
	k.set_meta(&"body", body)
	return body


## Two legs with boots. `b.leg` is [half gap, thigh, knee, ankle, length].
static func legs(k: Knife, p: Dictionary, b: Dictionary, body: Dictionary) -> void:
	var hip: Vector3 = body["hip"]
	var l: Array = b.leg
	var step: float = p.get("step", 0.15)
	var wide: float = p.get("wide", 0.0)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * float(l[0]), -0.12, 0.0)
		if body["kneel"]:
			var knee := Vector3(hip.x + s * float(l[0]) * 1.5, 0.28, hip.z + (0.62 if s > 0.0 else 0.42))
			k.dark.tube([top, top.lerp(knee, 0.5) + Vector3(s * 0.08, 0.08, 0), knee, knee + Vector3(0, -0.12, 0.04)], [l[1], l[1], l[2], float(l[2]) * 0.8], INK, 8)
			k.dark.tube([knee + Vector3(0, -0.06, -0.08), Vector3(knee.x, 0.2, hip.z - 0.6), Vector3(knee.x, 0.15, hip.z - 0.95)], [l[2], l[3], float(l[3]) * 0.8], INK, 7)
			continue
		var foot := Vector3(hip.x * 0.6 + s * (float(l[0]) * 1.15 + wide), 0.15, hip.z * 0.5 + step * s * 0.95 + float(p.get("stance", 0.0)))
		if float(p.get("air", 0.0)) > 0.0:
			foot = Vector3(hip.x + s * float(l[0]) * 1.2, hip.y - float(l[4]) * 0.8 + (0.3 if s > 0.0 else 0.0), hip.z - 0.35 + 0.8 * s * step)
		var knee := Knife.joint(top, foot, float(l[4]) * 0.52, float(l[4]) * 0.52, Vector3(s * 0.28, 0, 1))
		k.dark.tube([top, top.lerp(knee, 0.5), knee, knee.lerp(foot, 0.4), foot], [l[1], float(l[1]) * 0.92, l[2], float(l[2]) * 1.04, l[3]], INK, 8)
		k.dark.tube([foot + Vector3(0, 0.02, -0.22), foot + Vector3(0, 0.03, 0.04), foot + Vector3(s * 0.06, 0.0, 0.36), foot + Vector3(s * 0.10, -0.05, 0.58)], [float(l[3]) * 0.8, float(l[3]) * 1.1, float(l[3]) * 0.92, 0.08], INK, 8)
		k.sliver(knee + Vector3(s * 0.10, 0.10, float(l[2]) * 0.85), foot + Vector3(s * 0.14, 0.22, float(l[3]) * 0.9), 0.055, Vector3(s * 0.4, 0.3, 0.85).normalized())


## Two arms. `b.arm` is [upper, lower], `b.widths` five of them, `b.shoulder`
## [u, sink]. Where each hand is comes from the pose ("right", "left"); a grip
## closes it round `axis`. Gives back [right elbow, left elbow].
static func arms(k: Knife, p: Dictionary, b: Dictionary, body: Dictionary, cuff := true) -> Array:
	var h: Knife.Hide = body["h"]
	var u: float = b.shoulder[0]
	var f := h.turn(u)
	var out := []
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = p.right if s == 0 else p.left
		var from := h.at(u, side * PI * 0.5, -float(b.shoulder[1]))
		var bend := (f.x * side + Vector3.DOWN * 0.45 - f.z * 0.5).normalized()
		if to.y > from.y + 0.35:
			bend = (f.x * side * 1.2 + f.z * 0.25).normalized()
		if p.has("elbows"):
			bend = (f.x * side + (p.elbows as Vector3)).normalized()
		var lens := Vector2(b.arm[0], b.arm[1])
		var elbow := k.limb(k.dark, from, to, lens, bend, b.widths, INK, 9)
		out.append(elbow)
		var up := over(elbow - from)
		k.sliver(from.lerp(elbow, 0.10) + up * float(b.widths[0]) * 0.94, from.lerp(elbow, 1.0) + up * float(b.widths[2]) * 1.04, float(b.get("armcut", 0.075)), up, BONE, (elbow - to).normalized() * 0.04)
		var low := over(to - elbow)
		k.sliver(elbow.lerp(to, 0.2) + low * float(b.widths[3]) * 1.02, elbow.lerp(to, 0.84) + low * float(b.widths[4]) * 1.06, float(b.get("armcut", 0.075)) * 0.75, low)
		if cuff:
			k.pale.tube([elbow.lerp(to, 0.80), elbow.lerp(to, 0.94)], [float(b.widths[4]) * 1.22, float(b.widths[4]) * 1.22], LINEN, 9)
		var way := (to - elbow).normalized()
		var size: float = b.get("hand", 0.8)
		var axis: Vector3 = p.get("axis", Vector3.ZERO) if s == 0 else p.get("axis2", p.get("axis", Vector3.ZERO) if p.has("off") else Vector3.ZERO)
		if axis != Vector3.ZERO:
			var fingers := axis.normalized().cross(way).normalized()
			if fingers.length_squared() < 0.1:
				fingers = Vector3.RIGHT
			k.hand(k.dark, to - fingers * 0.14 * size + way * 0.08, fingers, way, size, 1.0, INK, 0.05, side)
		else:
			k.hand(k.dark, to, way, low, size * 1.08, float(p.get("open", 0.75) if s == 0 else p.get("open2", p.get("open", 0.75))), INK, 0.5, side)
	return out


## Straight up, square to `way`: where the light lies on a limb.
static func over(way: Vector3) -> Vector3:
	var d := way.normalized()
	var up := Vector3(0, 0.80, 0.60)
	return (up - d * up.dot(d)).normalized()


## The edge of a blade, turned so that its flat faces the page.
static func flat_to_page(axis: Vector3, edge: Vector3) -> Vector3:
	if absf(edge.normalized().y) > 0.85:
		return edge
	var flat := axis.normalized().cross(EYE).normalized()
	return flat * (1.0 if flat.dot(edge) >= 0.0 else -1.0)


## Where a head sits and how it looks: [middle, face, up, left], kept in the body
## as "head" too. The face is tipped to the page whatever the back does; `tip` 0
## leaves it to the neck.
static func head_at(body: Dictionary, reach: float, tip: float) -> Array:
	var h: Knife.Hide = body["h"]
	var pts: Array = body["pts"]
	var n := pts.size()
	var f := h.turn(float(n))
	var neck: Vector3 = pts[n - 1]
	var along := (neck - pts[n - 2] as Vector3).normalized()
	# Ahead of the neck, whichever way that points.
	var face := (f.z * 0.9 + along * 0.15 + Vector3.UP * tip).normalized()
	if along.y < 0.35:
		face = (along * 0.75 + Vector3.UP * (0.20 + tip)).normalized()
	var up := Vector3.UP * 0.75 + along * 0.6 - f.z * 0.15
	up = (up - face * up.dot(face)).normalized()
	var at := [neck + along * reach, face, up, up.cross(face)]
	body["head"] = at
	return at


## A torn hole in which nothing can be seen.
static func hole(k: Knife, at: Vector3, face: Vector3, up: Vector3, wide: float, tall: float, ink := INK) -> void:
	var left := up.cross(face)
	var last := Vector3.INF
	for i in 13:
		var a := TAU * i / 12.0
		var r: float = [1.0, 0.86, 1.08, 0.92, 1.02, 0.80, 1.05, 0.95, 1.1, 0.84, 1.0, 0.9, 1.0][i]
		var now := at + left * sin(a) * wide * r + up * cos(a) * tall * r
		if last != Vector3.INF:
			k.marks.tri(at, last, now, ink, at - face)
		last = now


## The setts heaved up round the foot of what came down on them (`rx` across,
## `rz` along), and cracks running out from it, each with a kink. `size` scales
## the setts.
static func heave(k: Knife, at: Vector3, rx: float, rz: float, size := 1.0) -> void:
	for c: Array in [[0.2, 1.0, 0.46, 0.34], [0.9, 1.12, 0.36, 0.22], [1.6, 0.94, 0.52, 0.40], [2.4, 1.06, 0.32, 0.28], [3.1, 0.98, 0.44, 0.20], [3.8, 1.10, 0.38, 0.36], [4.6, 0.96, 0.50, 0.24], [5.4, 1.04, 0.40, 0.30]]:
		var o := Vector3(sin(c[0]), 0.0, cos(c[0]))
		var sett := at + Vector3(o.x * rx, 0.0, o.z * rz) * float(c[1]) * 1.08
		var w := o.cross(Vector3.UP) * float(c[2]) * 0.8 * size
		k.dark.tri(sett - w, sett + w + Vector3.UP * float(c[3]) * 1.4 * size, sett + o * float(c[2]) * 1.8 * size + Vector3.UP * float(c[3]) * 0.8 * size, INK, sett - o)
	for c: Array in [[0.6, 1.3, 0.22], [1.9, 0.9, -0.18], [2.8, 1.5, 0.16], [4.1, 1.0, -0.24], [5.0, 1.2, 0.2], [5.8, 0.8, -0.14]]:
		var o := Vector3(sin(c[0]), 0.0, cos(c[0]))
		var edge := at + Vector3(o.x * rx, 0.04, o.z * rz)
		var m := edge + o * float(c[1]) * 0.8 * size + o.cross(Vector3.UP) * float(c[2])
		k.sliver(edge + o * 0.2, m, 0.06, Vector3.UP)
		k.sliver(m, m + (o * 0.9 - o.cross(Vector3.UP) * float(c[2]) * 1.6).normalized() * float(c[1]) * 0.6 * size, 0.04, Vector3.UP)


## A print cut into the street along `path` (points on it): a black stroke that
## is nothing at its start and fattens to `wide` where the thing went fastest,
## torn along both edges by a few bone slivers. `kinks` jitter it so no two lie
## the same. A narrow one is printed flat, with no rim: the bone rim would be all
## there was of it.
static func smear(k: Knife, path: Array, wide: float, kinks := 1.0) -> void:
	var n := path.size()
	var widths := []
	var jog := [0.0, 0.08, -0.05, 0.1, -0.02, 0.06, -0.08, 0.04, 0.0, 0.05, -0.06]
	var at := []
	for i in n:
		var u := i / float(n - 1)
		var p: Vector3 = path[i]
		var side := Vector3.ZERO
		if i > 0 and i < n - 1:
			side = ((path[i + 1] as Vector3) - (path[i - 1] as Vector3)).normalized().cross(Vector3.UP) * float(jog[i % jog.size()]) * kinks
		at.append(Vector3(p.x, 0.08 + 0.02 * u, p.z) + side)
		widths.append(0.02 + wide * pow(sin(minf(u * 1.25, 1.0) * PI * 0.5), 1.4) * (1.0 - 0.18 * float(i % 2)))
	k.strap(k.dark if wide >= 0.4 else k.marks, at, widths, 0.06, Vector3.UP, INK)
	for c: Array in [[0.22, 0.34, 0.05], [0.5, -0.4, 0.08], [0.74, 0.22, 0.05]]:
		var i := clampi(int(float(c[0]) * (n - 1)), 1, n - 3)
		var along: Vector3 = ((at[i + 1] as Vector3) - (at[i - 1] as Vector3)).normalized()
		var across := along.cross(Vector3.UP).normalized()
		var from: Vector3 = at[i] + Vector3.UP * 0.07 + across * float(widths[i]) * float(c[1])
		var to: Vector3 = at[i + 2] + Vector3.UP * 0.07 + across * float(widths[i + 2]) * float(c[1])
		k.sliver(from - along * 0.2, to, float(c[2]), Vector3.UP)


## Stone and dirt thrown up where something struck, at `at` on the street.
static func thrown(k: Knife, at: Vector3, size: float, rise: float, list: Array) -> void:
	for c: Array in list:
		var dir := Vector3(cos(c[0]), 0, sin(c[0]))
		var across := Vector3(-dir.z, 0, dir.x) * float(c[2]) * size
		var root := at + dir * 0.2 * size + Vector3.UP * 0.05
		k.marks.tri(root - across, root + across, at + dir * (0.4 + float(c[1])) * size + Vector3.UP * (0.06 + rise * float(c[1])), INK, at + Vector3.DOWN)
