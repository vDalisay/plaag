extends RefCounted
## Boots and coat blocks of the Pits and Countryside. The back bows from the
## hips, the skirts stay at the knee. Forward +Z. One unit on the hide between
## each of hem, hip, waist, chest, shoulder and nape.
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const BONE := Knife.BONE


## pose = height of the hips, bow in degrees, step in metres. A backward
## step plants the other foot. Skirts are gathered by hand for the Mother.
static func coat(k: Knife, pose: Vector3, build: Vector3, hem: float, twist: float) -> Knife.Hide:
	var hip := Vector3(0, pose.x, -0.16 * sin(deg_to_rad(pose.y)))
	var bow := deg_to_rad(pose.y)
	var spine := Vector3(0, cos(bow), sin(bow)) * build.y
	var foot := Vector3(pose.z * 0.08, minf(hem, pose.x * 0.59), hip.z - 0.32 * absf(pose.z))
	var h := Knife.Hide.new([foot, hip, hip + spine * 0.24, hip + spine * 0.65, hip + spine * 0.89, hip + spine + Vector3.BACK * 0.17],
		[Vector2(build.x * 1.15, build.z * 1.26), Vector2(build.x * 0.86, build.z), Vector2(build.x * 0.78, build.z * 0.89),
		Vector2(build.x, build.z), Vector2(build.x * 1.12, build.z * 0.95), Vector2(build.x * 0.50, build.z * 0.60)], twist, 3)
	k.skin(k.dark, h, 14, INK)
	for c: Array in [[0, 0.55, 1.9, 0.16, 0.095], [0.12, 0.78, 1.06, 0.61, 0.043],
			[0.02, 4.86, 1.46, 5.31, 0.075], [3.99, 1.37, 2.26, 0.56, 0.11],
			[3.95, 4.67, 3.13, 5.35, 0.063], [4.08, 3.94, 2.39, 3.58, 0.086]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.10)
	return h


static func boots(k: Knife, h: Knife.Hide, step: float, lift: float, wide: float) -> void:
	for s: float in [-1.0, 1.0]:
		var hip := h.middle(1.0) + Vector3.RIGHT * s * wide * 0.72
		var foot := Vector3(s * wide, 0.16 + maxf(0.0, s * lift), s * step)
		if hip.y < 0.56:
			foot = Vector3(s * (0.50 + wide), 0.18, -1.32 + s * 0.32)
		var ankle := foot + Vector3.UP * 0.22
		var high := 0.92 if hip.y > 1.1 else 0.69
		var knee := k.limb(k.dark, hip, ankle, Vector2(high, high), Vector3(s * 0.61, 0.2, 1), [0.32, 0.29, 0.21, 0.26, 0.17])
		var out := Vector3(0.26 * s, 0, 0.95).normalized()
		k.dark.tube([foot - out * 0.18, foot, foot + out * 0.29, foot + out * 0.56], [0.16, 0.23, 0.21, 0.12], INK, 8)
		k.sliver(foot + out * 0.03 + Vector3.UP * 0.24, foot + out * 0.54 + Vector3.UP * 0.13, 0.078, Vector3.UP)
		var cuff := knee.lerp(ankle, 0.37)
		k.pale.tube([cuff, cuff.lerp(ankle, 0.16)], [0.28, 0.26], Knife.LINEN, 8)


## A bent sleeve and glove. The outside of the thumb is always above the grip.
static func arm(k: Knife, h: Knife.Hide, side: float, grip: Vector3, thick: float, curl := 0.88) -> void:
	var shoulder := h.at(3.83, side * 1.57, -0.17)
	var bend := Vector3(side, -0.85, -0.66).normalized()
	var elbow := k.limb(k.dark, shoulder, grip, Vector2(0.94, 0.92), bend, [thick * 1.28, thick * 1.24, thick, thick * 1.15, thick * 0.74])
	var way := (grip - elbow).normalized()
	var face := (Vector3.UP - way * way.y).normalized()
	if absf(way.y) > 0.87:
		face = (Vector3.BACK - way * way.z).normalized()
	var cuff := elbow.lerp(grip, 0.68)
	k.pale.tube([cuff - way * 0.065, cuff + way * 0.068], [thick * 1.09, thick * 1.02], Knife.LINEN, 8)
	k.sliver(elbow + face * thick, cuff + face * thick * 1.11, 0.065, face, BONE, face * 0.04)
	k.hand(k.dark, grip - way * 0.20, way, face, 0.94, curl, INK, 0.23, side)
	k.sliver(grip + face * 0.14 - way * 0.12, grip + face * 0.14 + way * 0.29, 0.069, face)


## A slit under a brow. The face is thrown up to the reader even as the back
## stoops and the shoulder rises over the head.
static func face(k: Knife, at: Vector3, b: Basis, size: float) -> void:
	var up := b.y * size
	var front := b.z * size
	k.dark.tube([at - up * 0.48, at - up * 0.20 + front * 0.07, at + up * 0.14, at + up * 0.40], [0.20 * size, 0.39 * size, 0.44 * size, 0.31 * size], INK, 10)
	k.slits(at + front * 0.46, b.z, b.x, 0.10 * size, 0.22 * size)
	k.sliver(at - up * 0.12 + front * 0.47, at - up * 0.41 + front * 0.28 - b.x * 0.12, 0.07, b.z)


static func walk(clock: float, stride: float) -> Array:
	var i := posmod(floori(clock * 6.0), 4) if stride > 0.1 else posmod(floori(clock * 2.0), 2) * 2
	return ["walk%d" % i, 0.0, 0.90]


static func rest(action: String, t: float, clock: float, stride: float) -> Array:
	match action:
		"walk", "walk_in", "return_pyre":
			return walk(clock, stride)
		"exhausted":
			return ["spent%d" % posmod(floori(clock * 3.0), 2), 0.0, 0.4]
		"ward":
			return ["ward%d" % posmod(floori(clock * 4.0), 2), 0.0, 0.66]
		"death":
			return ["flinch" if t < 0.14 else "kneel" if t < 0.36 else "collapse" if t < 0.57 else "fallen", 0.0, 0.43]
		"entrance", "rage", "taunt":
			return ["walk0" if t < 0.12 else "ward0" if t < 0.44 else "ward1" if t < 0.78 else "walk2", 0.0, 0.45]
	return walk(clock, stride)

## The two burners. A ragged mass, split by a black cut and a small lifted
## heart. On the torch it streams sideways, on the pyre bone it climbs.
static func fire(k: Knife, at: Vector3, wind: float, boil: float, size: float) -> void:
	var side := Vector3.RIGHT * size
	var up := Vector3.UP * size
	var back := Vector3.FORWARD * size
	var lean := side * wind
	for c: Array in [[0, 0.34, 1.48, 0.24], [-0.27, 0.19, 0.86, 0.50], [0.22, 0.21, 1.23, -0.41]]:
		var toe := at + side * float(c[0])
		var w := size * float(c[1])
		var tip := toe + (up + lean + back * 0.32) * float(c[2])
		var bow := (side - up * wind).normalized() * size * (float(c[3]) + boil * float(c[1]))
		k.pale.tube([toe, toe.lerp(tip, 0.22) + bow * 0.40, toe.lerp(tip, 0.52) - bow * 0.13, toe.lerp(tip, 0.74) - bow * 0.37, tip + bow * 0.60],
			[w * 0.41, w, w * 0.79, w * 0.49, 0.01], Knife.TRIM, 7)
	var front := -back * 0.35
	k.sliver(at + front * 0.43, at + front + (up + lean) * 0.86, 0.135 * size, Vector3.BACK, INK, front * 0.39)
	k.sliver(at + front * 0.54, at + front * 1.06 + (up + lean) * 0.56, 0.078 * size, Vector3.BACK, BONE, front * 0.33)
