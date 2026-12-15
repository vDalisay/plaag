extends RefCounted
## The Midwife: a bell of skirts under a coif like a gull, who rears up and rings
## for help. Its wings are wider than she is, and nobody else's.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.105
const SHOWN := ["hold0", "ring", "walk0", "call0"]
const BUILD := {"hip": 1.40, "lens": [0.56, 0.60, 0.50, 0.36], "skirt": 1.36, "sides": 22, "folds": 1.0,
	"sizes": [Vector2(1.50, 1.38), Vector2(0.96, 0.90), Vector2(0.66, 0.58), Vector2(0.92, 0.80), Vector2(0.74, 0.60), Vector2(0.26, 0.26)],
	"leg": [0.3, 0.3, 0.2, 0.16, 1.2], "arm": [0.92, 0.95], "widths": [0.40, 0.36, 0.27, 0.32, 0.18], "shoulder": [3.95, 0.28], "hand": 0.74, "armcut": 0.07}

## wings: how high the coif's two wings stand. bell: how the bell hangs.
const POSES := {
	"idle0": {"bend": [2, 6, 14, 24], "right": Vector3(-1.25, 1.75, 0.95), "left": Vector3(0.85, 1.55, 1.15), "wings": 0.10, "bell": Vector3(0, -1, 0.2)},
	"idle1": {"bend": [0, 4, 10, 20], "bob": 0.05, "right": Vector3(-1.25, 1.82, 0.95), "left": Vector3(0.85, 1.6, 1.15), "wings": 0.0, "bell": Vector3(0.2, -1, 0.2)},
	"walk0": {"bend": [8, 14, 20, 20], "sway": [-9, -5, 4, 0], "hemx": 0.16, "right": Vector3(-1.3, 1.6, 1.15), "left": Vector3(1.0, 1.5, 0.75), "wings": -0.10, "bell": Vector3(-0.4, -0.9, 0.2)},
	"walk1": {"bend": [4, 8, 14, 22], "bob": 0.12, "right": Vector3(-1.3, 1.8, 0.95), "left": Vector3(0.95, 1.6, 1.0), "wings": 0.28, "bell": Vector3(0, -1, 0.2)},
	"walk2": {"bend": [8, 14, 20, 20], "sway": [9, 5, -4, 0], "hemx": -0.16, "right": Vector3(-1.25, 1.6, 0.6), "left": Vector3(0.9, 1.5, 1.2), "wings": -0.10, "bell": Vector3(0.4, -0.9, 0.2)},
	"walk3": {"bend": [4, 8, 14, 22], "bob": 0.12, "right": Vector3(-1.3, 1.8, 0.8), "left": Vector3(0.95, 1.6, 1.0), "wings": 0.28, "bell": Vector3(0, -1, 0.2)},
	# She curls over the bell, then is all neck and arm.
	"gather": {"bend": [24, 40, 54, 40], "sink": 0.12, "twist": -14, "right": Vector3(-0.35, 1.45, 1.5), "left": Vector3(0.65, 1.5, 1.45), "wings": -0.45, "bell": Vector3(0.2, -0.9, 0.5)},
	"beckon": {"bend": [-2, 0, 8, 20], "twist": 14, "right": Vector3(-1.35, 2.6, 0.6), "left": Vector3(1.45, 2.3, 1.45), "open2": 0.2, "wings": 0.35, "bell": Vector3(-0.3, -0.9, 0.2)},
	"hold0": {"bend": [-14, -18, -10, 2], "sway": [8, 10, 8, 4], "bob": 0.14, "twist": 10, "right": Vector3(-1.05, 4.0, 0.35), "left": Vector3(1.75, 2.5, 1.0), "open2": 0.1, "wings": 0.75, "bell": Vector3(-0.75, 0.65, -0.1), "cry": 0.5, "big": 1.25},
	"hold1": {"bend": [-18, -22, -14, 0], "sway": [8, 10, 8, 4], "bob": 0.18, "twist": 12, "right": Vector3(-1.1, 4.1, 0.3), "left": Vector3(1.8, 2.7, 0.9), "open2": 0.0, "wings": 0.85, "bell": Vector3(-0.9, 0.4, -0.1), "cry": 0.8, "big": 1.45},
	# The stroke: bell from over her head to her knee, wings flung down.
	"ring": {"bend": [30, 44, 56, 10], "sway": [-10, -14, -8, 0], "twist": -30, "sink": 0.18, "fore": 0.15, "right": Vector3(-1.5, 1.0, 2.0), "left": Vector3(1.55, 2.9, -0.5), "open2": 0.1, "wings": -0.75, "bell": Vector3(-0.35, -0.55, 0.75), "cry": 1.3, "toll": 1.5, "big": 1.8, "peal": 1.0},
	"call0": {"bend": [6, 2, -2, -4], "twist": -10, "right": Vector3(-1.75, 2.0, 1.1), "left": Vector3(1.75, 3.0, 0.8), "open2": 0.0, "wings": 0.55, "bell": Vector3(-0.8, -0.4, 0.2), "cry": 1.4, "toll": 0.8, "big": 1.4, "peal": 0.7},
	"call1": {"bend": [2, -4, -8, -8], "twist": 8, "right": Vector3(-1.6, 1.8, 1.3), "left": Vector3(1.85, 2.7, 1.0), "open2": 0.0, "wings": 0.35, "bell": Vector3(0.5, -0.8, 0.2), "cry": 1.0, "big": 1.2, "peal": 0.45},
	"lower": {"bend": [8, 14, 24, 28], "right": Vector3(-1.35, 1.4, 1.1), "left": Vector3(1.3, 1.6, 1.2), "open2": 0.4, "wings": -0.15, "bell": Vector3(0.2, -1, 0.2)},
# The cup, for a Lead Rat that comes near: the bell up in both hands, its mouth
	# turned on it and growing; clapped down over it; lifted off.
	"cup_lift": {"bend": [-4, -6, 0, 14], "twist": -8, "bob": 0.06, "right": Vector3(-0.55, 3.2, 0.6), "left": Vector3(0.35, 3.3, 0.55), "open2": 0.2, "wings": 0.3, "bell": Vector3(0.0, -1.0, 0.25), "big": 1.4, "cry": 0.4},
	"cup_hold0": {"bend": [-14, -18, -12, 4], "bob": 0.16, "right": Vector3(-0.35, 4.5, 0.35), "left": Vector3(0.3, 4.4, 0.4), "open2": 0.1, "wings": 0.8, "bell": Vector3(0.0, -0.5, 0.87), "big": 1.6, "cry": 0.7},
	"cup_hold1": {"bend": [-18, -22, -15, 2], "bob": 0.2, "right": Vector3(-0.35, 4.7, 0.15), "left": Vector3(0.3, 4.6, 0.2), "open2": 0.0, "wings": 0.95, "bell": Vector3(0.0, -0.42, 0.9), "big": 1.9, "cry": 0.9},
	"cup": {"bend": [40, 56, 64, 26], "sink": 0.28, "fore": 0.3, "right": Vector3(-0.2, 2.4, 1.6), "left": Vector3(0.3, 2.5, 1.5), "open2": 0.1, "wings": -0.7, "bell": Vector3(0.0, -0.95, 0.3), "big": 2.4, "cry": 1.2, "toll": 0.7, "peal": 0.55},
	"cup_after": {"bend": [18, 28, 38, 28], "sink": 0.1, "right": Vector3(-0.3, 3.1, 1.15), "left": Vector3(0.35, 3.15, 1.1), "open2": 0.3, "wings": 0.1, "bell": Vector3(0.0, -0.9, 0.42), "big": 1.8, "cry": 0.4, "peal": 0.3},
	"flinch": {"bend": [-14, -20, -10, 6], "twist": 22, "right": Vector3(-1.7, 2.5, 0.5), "left": Vector3(1.6, 2.7, 0.2), "open2": 0.2, "wings": 0.6, "bell": Vector3(-0.6, -0.6, 0.2), "cry": 0.6},
	"fall0": {"bend": [-22, -30, -20, -4], "twist": 14, "right": Vector3(-1.6, 3.0, -0.1), "left": Vector3(1.7, 3.2, 0.0), "open": 0.1, "wings": 0.95, "dropped": Vector3(-2.1, 1.9, 0.6), "cry": 1.2},
	"fall1": {"bend": [20, 44, 66, 60], "sink": 0.5, "right": Vector3(-1.3, 0.9, 1.2), "left": Vector3(1.3, 0.9, 1.1), "open": 0.3, "wings": 0.2, "dropped": Vector3(-2.2, 0.6, 0.9)},
	"fall2": {"bend": [72, 96, 100, 92], "sink": 0.85, "right": Vector3(-1.3, 0.2, 1.9), "left": Vector3(1.2, 0.2, 2.0), "open": 0.1, "wings": -0.35, "dropped": Vector3(-2.3, 0.3, 1.0)},
	"fall3": {"bend": [84, 98, 100, 96], "sink": 0.98, "right": Vector3(-1.35, 0.15, 2.0), "left": Vector3(1.25, 0.15, 2.1), "open": 0.0, "wings": -0.6, "dropped": Vector3(-2.35, 0.3, 1.05)},
}


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var body: Dictionary = Parts.trunk(k, p, BUILD)
	var h: Knife.Hide = body["h"]
	k.rags(k.dark, h, 0.03, [[0.5, 0.3, 0.14], [1.5, 0.3, 0.2], [2.6, 0.3, 0.12], [3.6, 0.3, 0.22], [4.7, 0.3, 0.13], [5.8, 0.3, 0.18]], INK, 0.8)
	# The skirts: wedges up from the hem, no two as tall.
	for c: Array in [[0.04, 0.62, 1.25, 0.50, 0.17], [0.04, 5.55, 1.5, 5.75, 0.15], [0.04, 1.55, 0.9, 1.45, 0.16], [0.04, 4.75, 1.15, 4.85, 0.13], [0.04, 2.5, 1.2, 2.4, 0.13], [0.04, 3.8, 0.9, 3.75, 0.15], [0.06, 1.1, 0.55, 1.05, 0.07], [0.06, 5.1, 0.6, 5.15, 0.07]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	for c: Array in [[3.6, 2.3, 2.3, 2.1, 0.09], [3.6, 4.0, 2.4, 4.2, 0.10]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_apron(k, h, body)
	_children(k, h)
	_coif(k, body, p)
	Parts.arms(k, p, BUILD, body)
	if p.has("dropped"):
		_bell(k, p.dropped, Vector3(-0.5, -0.5, 0.4) if (p.dropped as Vector3).y > 0.5 else Vector3(-0.95, 0.05, 0.3), 0.0)
	else:
		_bell(k, (p.right as Vector3) + (p.bell as Vector3).normalized() * 0.15, p.bell, float(p.get("toll", 0.0)), float(p.get("big", 1.0)))
	if p.has("peal"):
		_peal(k, float(p.peal))
	return k


## What the bell says, laid on the street out to where the help will come: three
## broken rings, no two alike, the farthest the widest.
static func _peal(k: Knife, size: float) -> void:
	for c: Array in [[1.3, -0.55, 0.15, 0.16], [1.3, 0.35, 0.8, 0.12], [2.15, -0.9, -0.1, 0.22], [2.15, 0.25, 0.95, 0.18], [3.6, -0.75, 0.3, 0.30], [3.6, 0.55, 1.05, 0.24]]:
		var r: float = float(c[0]) * (0.55 + 0.45 * size)
		var path := []
		for i in 6:
			var a := lerpf(float(c[1]), float(c[2]), i / 5.0)
			path.append(Vector3(sin(a) * r, 0, 0.6 + cos(a) * r))
		Parts.smear(k, path, float(c[3]) * size, 0.6)


static func _apron(k: Knife, h: Knife.Hide, body: Dictionary) -> void:
	var ahead := h.turn(1.2).z
	var left := h.turn(1.2).x
	var low := h.at(0.28, 0.0, 0.09)
	k.strap(k.pale, [h.at(2.0, 0.0, 0.06), h.at(1.4, 0.0, 0.08), h.at(0.8, 0.0, 0.08), low], [0.22, 0.28, 0.36, 0.46], 0.06, ahead, LINEN)
	for c: Array in [[-0.32, 0.6, 0.13], [-0.04, 1.05, 0.13], [0.28, 0.5, 0.14]]:
		var foot := low + left * float(c[0]) + ahead * 0.06
		k.marks.tri(foot - left * float(c[2]), foot + left * float(c[2]), foot + (h.at(1.2, 0.0, 0.1) - low) * float(c[1]) + ahead * 0.05, INK, foot - ahead)
	# A hand wiped itself here.
	var spot := h.at(1.25, 0.12, 0.16)
	k.marks.tri(spot + left * 0.12, spot - left * 0.12 + Vector3(0, 0.05, 0), spot - left * 0.02 + Vector3(0, -0.42, 0.05), RED, spot - ahead)


## Three bundles at her belt, swaddled like loaves.
static func _children(k: Knife, h: Knife.Hide) -> void:
	for c: Array in [[1.35, 1.35, 0.80, 0.25], [1.2, 5.15, 0.66, -0.2], [1.3, 3.3, 0.74, 0.3]]:
		var root := h.at(c[0], c[1], 0.1)
		var out := h.out(c[0], c[1])
		var side := out.cross(Vector3.UP).normalized()
		var top := root + out * 0.18 + Vector3.UP * 0.16
		var end := top + Vector3.DOWN * float(c[2]) + side * float(c[3]) + out * 0.12
		k.pale.tube([top + Vector3.UP * 0.06, top, top.lerp(end, 0.35), top.lerp(end, 0.75), end], [0.10, 0.21, 0.24, 0.18, 0.05], LINEN, 8)
		for j in 2:
			var u := top.lerp(end, 0.30 + 0.28 * j)
			k.sliver(u + side * 0.2 + out * 0.2, u - side * 0.2 + out * 0.2 + Vector3.DOWN * 0.12, 0.035, out, INK)
		Parts.hole(k, top + out * 0.21, (out + Vector3.UP * 0.4).normalized(), Vector3.UP, 0.11, 0.09)


## The coif: two starched wings, and a black hole under them.
static func _coif(k: Knife, body: Dictionary, p: Dictionary) -> void:
	var at: Array = Parts.head_at(body, 0.22, 0.45)
	var mid: Vector3 = at[0]
	var face: Vector3 = at[1]
	var up: Vector3 = at[2]
	var left: Vector3 = at[3]
	var cry: float = p.get("cry", 0.0)
	k.dark.tube([mid - up * 0.34, mid - up * 0.1 + face * 0.05, mid + up * 0.16, mid + up * 0.40], [0.30, 0.40, 0.42, 0.26], INK, 10)
	# The band over the brow and under the chin.
	var ring := []
	for i in 13:
		var a := TAU * i / 12.0
		ring.append(mid + face * 0.28 + left * sin(a) * 0.40 + up * (cos(a) * 0.44 + 0.04))
	k.pale.tube(ring, Knife.taper(0.14, 0.14, 13), BONE, 5)
	Parts.hole(k, mid + face * 0.34, face, up, 0.36, 0.40)
	k.slits(mid + face * 0.40 + up * 0.12, face, left, 0.09, 0.22)
	if cry > 0.0:
		# Teeth, as far apart as the cry is loud.
		for q: float in [1.0, -1.0]:
			var row := mid + face * 0.42 - up * (0.10 + 0.05 * cry) + up * q * (0.05 + 0.10 * cry)
			k.sliver(row - left * 0.15 * q, row + left * 0.14 * q + up * 0.02, 0.045, face)
	# The wings.
	var lift: float = p.wings
	for s: float in [-1.0, 1.0]:
		var rise := lift * (1.0 if s > 0.0 else 0.82)
		var root := mid + up * 0.40 + left * s * 0.14
		var elbow := root + left * s * 0.80 + up * (0.42 + 0.35 * rise) - face * 0.04
		var tip := root + left * s * (1.62 - 0.35 * absf(rise)) + up * (0.12 + 1.15 * rise) + face * 0.18
		var curl := tip + left * s * 0.14 + up * 0.26
		var front := (face * 0.75 + up * 0.65).normalized()
		k.strap(k.dark, [root - left * s * 0.16, root.lerp(elbow, 0.55) + up * 0.08, elbow, elbow.lerp(tip, 0.6) + up * 0.04, tip, curl], [0.42, 0.52, 0.50, 0.38, 0.22, 0.04], 0.10, front, Knife.INK_FAR)
		var over := front * 0.08
		k.sliver(root + over + up * 0.22, tip + over + up * 0.06, 0.10, front, BONE, up * 0.20)
		k.sliver(elbow + over - up * 0.05 - left * s * 0.4, tip + over - up * 0.10, 0.07, front)
		k.sliver(root.lerp(elbow, 0.4) + over - up * 0.28, elbow.lerp(tip, 0.3) + over - up * 0.24, 0.10, front, TRIM)
	k.dark.tube([mid + up * 0.30 - face * 0.12, mid + up * 0.52 - face * 0.10, mid + up * 0.60 - face * 0.1], [0.40, 0.30, 0.05], INK, 9)


## A hand bell the size of a head. Its lip is the enemy's.
static func _bell(k: Knife, hand: Vector3, way: Vector3, toll: float, big := 1.0) -> void:
	var d := way.normalized() * big
	k.dark.tube([hand - d * 0.34, hand + d * 0.10], [0.09, 0.08], INK, 6)
	k.dark.tube([hand + d * 0.06, hand + d * 0.22, hand + d * 0.52, hand + d * 0.80, hand + d * 0.94], [0.08 * big, 0.27 * big, 0.34 * big, 0.50 * big, 0.58 * big], Knife.INK_FAR, 11)
	# Its lip, a band and no more: the mouth inside it stays black.
	var lip := d.normalized().cross(Vector3(0.3, 0.59, 0.81)).normalized()
	var lip2 := d.normalized().cross(lip)
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		var ra := 0.6 * big * (1.0 + 0.04 * sin(a * 3.0))
		var rb := 0.6 * big * (1.0 + 0.04 * sin(b * 3.0))
		var oa := lip * cos(a) + lip2 * sin(a)
		var ob := lip * cos(b) + lip2 * sin(b)
		k.marks.quad(hand + d * 0.80 + oa * ra * 0.9, hand + d * 0.80 + ob * rb * 0.9, hand + d * 0.965 + ob * rb, hand + d * 0.965 + oa * ra, TRIM, hand + d * 0.88)
	var up := Parts.over(d)
	k.sliver(hand + d * 0.26 + up * 0.30 * big - d.cross(up) * 0.06, hand + d * 0.70 + up * 0.43 * big - d.cross(up) * 0.1, 0.07 * big, up)
	k.dark.tube([hand + d * 0.8, hand + d * 1.16, hand + d * 1.24], [0.06 * big, 0.15 * big, 0.08 * big], INK, 6)
	if toll > 0.0:
		# What it said, in three cuts a side.
		var side := d.cross(Vector3(0, 0.59, 0.81)).normalized()
		for s: float in [-1.0, 1.0]:
			for c: Array in [[0.95, 0.5, 0.85, 0.08], [1.25, 0.25, 0.6, 0.06], [0.7, 0.85, 0.7, 0.07]]:
				var from := hand + d * float(c[0]) + side * s * (0.75 + 0.2 * toll)
				k.sliver(from, from + (side * s * float(c[2]) + d * float(c[1])) * toll, float(c[3]) * 1.3, Vector3(0, 0.59, 0.81), INK)
