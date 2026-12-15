extends RefCounted
## The Bone-Burner, cut as his intro page's portrait: a great black hump of a hood bent
## over like a kiln, and for a face the kiln's barred grate; three bones racked across his
## shoulders; long arms and bare bone hands, and in the right a thighbone burning at its
## knuckle with black fire, the enemy's ink up its tongues and a bone heart. He plucks the
## burning bones out of his pyre and hurls them. Right is -X. Vectors are metres from
## his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const TRIM := Knife.TRIM
const RIM := 0.10
## Strokes that go where their mark is; all are cut again for each quarter, his hood turned
## over his shoulder to the page that sees him (the owner's eye, 2026-12-15: seen from
## behind, the page saw only the black dome of his hump and never his grate).
const AIMED := {"lift": true, "cock": true, "cock1": true, "hurl": true, "follow": true}
const SHOWN := ["walk0", "cock", "hurl", "walk2", "spent0", "ward1", "rake", "follow"]
## Timed from their own start (figure.gd), so the bone leaves his hand on the drawing it
## is thrown; the new moves (pits.md) too.
const BLOWS := ["draw_bone", "hurl_bone", "recover", "ward_hurl", "club", "club_rest", "skull", "skull_rest"]
## Each step of a held wind-up lands with a jolt, and the last is held shaking (as the
## Executioner's dash: executioner_meshes.gd).
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
const HIP := 1.7
## His Ward's volleys are thrown on `ward_hurl` (bone_burner.gd): so far into it.
const WARD_THROW := 0.9 / 1.4
## The Barrage's ring of fire lands 1.35 s in, its heart at the end (2.5 s).
const RING_LANDS := 1.35
## Where the page sees him from, in his own frame before he is turned (figure.gd LEAN).
const EYE := Vector3(0, 0.583, 0.812)

## bend: loin, chest, shoulders, neck, degrees forward; twist: the shoulders turned to his
## left. rf, lf: his ankles. right, left: his hands; open: how open the left. bone: the
## burning bone in his right fist, its way up from the fist; size: its length; fire: its
## flame (none: out). lie: [where, way, fire] a bone lying loose. chin: the grate bowed so
## many degrees; look: turned (more than nought is to his left).
const POSES := {
	# A heavy shuffle, bowed under his hump, the bone carried burning at his side.
	"walk0": {"bend": [14, 26, 36, 40], "twist": -8, "rf": Vector3(-0.34, 0.20, 0.50), "lf": Vector3(0.34, 0.30, -0.40), "right": Vector3(-1.05, 2.05, 1.00), "bone": Vector3(-0.15, 0.95, 0.20), "size": 1.0, "fire": 0.8, "left": Vector3(1.00, 1.70, -0.20), "open": 0.6, "chin": 0},
	"walk1": {"bend": [16, 28, 38, 42], "twist": -2, "bob": 0.08, "rf": Vector3(-0.34, 0.20, 0.06), "lf": Vector3(0.34, 0.50, 0.06), "right": Vector3(-1.05, 2.12, 0.85), "bone": Vector3(-0.12, 0.97, 0.12), "size": 1.0, "fire": 0.85, "left": Vector3(1.02, 1.75, 0.15), "open": 0.6, "chin": 4},
	"walk2": {"bend": [14, 26, 36, 40], "twist": 8, "rf": Vector3(-0.34, 0.30, -0.40), "lf": Vector3(0.34, 0.20, 0.50), "right": Vector3(-1.02, 2.00, 0.55), "bone": Vector3(-0.15, 0.95, 0.05), "size": 1.0, "fire": 0.8, "left": Vector3(0.95, 1.80, 0.65), "open": 0.6, "chin": 0},
	"walk3": {"bend": [16, 28, 38, 42], "twist": 2, "bob": 0.08, "rf": Vector3(-0.34, 0.50, 0.06), "lf": Vector3(0.34, 0.20, 0.06), "right": Vector3(-1.05, 2.12, 0.80), "bone": Vector3(-0.12, 0.97, 0.12), "size": 1.0, "fire": 0.9, "left": Vector3(1.02, 1.75, 0.15), "open": 0.6, "chin": 4},
	"stand": {"bend": [10, 22, 32, 36], "rf": Vector3(-0.40, 0.20, 0.15), "lf": Vector3(0.40, 0.20, -0.10), "right": Vector3(-1.00, 2.30, 1.05), "bone": Vector3(-0.1, 0.98, 0.1), "size": 1.0, "fire": 0.85, "left": Vector3(1.00, 1.80, 0.30), "open": 0.5, "chin": 0},
	# Coming in, and his taunt: the bone held up over his grate, blazing, the other hand
	# clawed out at the swarm.
	"raise0": {"bend": [0, 8, 16, 18], "rf": Vector3(-0.44, 0.20, 0.25), "lf": Vector3(0.44, 0.20, -0.15), "right": Vector3(-0.70, 4.20, 1.10), "bone": Vector3(0.05, 1.0, 0.1), "size": 1.15, "fire": 1.25, "left": Vector3(1.35, 2.90, 1.10), "open": 0.95, "chin": -12},
	"raise1": {"bend": [-2, 6, 12, 14], "bob": 0.05, "rf": Vector3(-0.44, 0.20, 0.25), "lf": Vector3(0.44, 0.20, -0.15), "right": Vector3(-0.62, 4.35, 1.05), "bone": Vector3(0.1, 1.0, 0.05), "size": 1.15, "fire": 1.45, "left": Vector3(1.45, 2.80, 1.20), "open": 1.0, "chin": -16},
	# The throw: down to the pyre at his right foot, the bone plucked out of it...
	"rake": {"bend": [34, 50, 58, 52], "twist": -16, "sink": 0.30, "rf": Vector3(-0.50, 0.20, 0.55), "lf": Vector3(0.44, 0.20, -0.45), "right": Vector3(-1.45, 0.55, 1.35), "bone": Vector3(-0.2, 0.9, 0.35), "size": 1.0, "fire": 0.55, "left": Vector3(0.75, 1.55, 0.95), "open": 0.4, "chin": 20},
	# ...up out of it, the fire caught...
	"lift": {"bend": [12, 22, 30, 30], "twist": -20, "rf": Vector3(-0.46, 0.20, 0.40), "lf": Vector3(0.44, 0.20, -0.40), "right": Vector3(-1.35, 3.10, 1.05), "bone": Vector3(-0.25, 0.9, 0.35), "size": 1.15, "fire": 1.05, "left": Vector3(1.05, 2.40, 1.20), "open": 0.8, "chin": 0},
	# ...wound back high over his right shoulder, his back turned into it, the bone longer
	# and the fire bigger; then further, held shaking, the free hand marking where it goes.
	"cock": {"bend": [-6, -2, 8, 14], "twist": -42, "bob": 0.06, "rf": Vector3(-0.50, 0.20, -0.20), "lf": Vector3(0.48, 0.24, 0.60), "right": Vector3(-1.30, 4.20, -1.05), "bone": Vector3(-0.3, 0.85, -0.45), "size": 1.4, "fire": 1.4, "left": Vector3(1.05, 3.20, 1.45), "open": 0.9, "chin": -10, "look": 18},
	"cock1": {"bend": [-12, -8, 4, 12], "twist": -50, "bob": 0.12, "rf": Vector3(-0.52, 0.20, -0.25), "lf": Vector3(0.50, 0.30, 0.65), "right": Vector3(-1.20, 4.45, -1.40), "bone": Vector3(-0.35, 0.8, -0.5), "size": 1.55, "fire": 1.6, "left": Vector3(1.05, 3.35, 1.55), "open": 1.0, "chin": -14, "look": 24},
	# Hurled: the arm whipped over and out at the mark, the hand empty and spread, the whole
	# hump thrown after it; past it, over to his left.
	"hurl": {"bend": [24, 36, 44, 36], "twist": 30, "sink": 0.10, "rf": Vector3(-0.50, 0.30, -0.45), "lf": Vector3(0.50, 0.20, 0.75), "right": Vector3(-0.55, 2.45, 3.05), "left": Vector3(1.30, 2.40, -0.85), "open": 0.7, "spread": 1.0, "chin": 6, "sparks": Vector3(0.0, 0.3, 1.0)},
	"follow": {"bend": [38, 50, 54, 44], "twist": 44, "sink": 0.24, "rf": Vector3(-0.50, 0.35, -0.55), "lf": Vector3(0.50, 0.20, 0.80), "right": Vector3(0.55, 1.35, 2.00), "left": Vector3(1.30, 2.20, -1.00), "open": 0.6, "spread": 0.8, "chin": 18},
	"back": {"bend": [18, 30, 38, 40], "twist": 10, "rf": Vector3(-0.42, 0.20, 0.10), "lf": Vector3(0.42, 0.20, 0.20), "right": Vector3(-0.85, 1.80, 1.00), "left": Vector3(1.00, 1.75, 0.10), "open": 0.5, "spread": 0.5, "chin": 8},
	# The cost: bent over with his hands hung down, heaving.
	"stoop0": {"bend": [34, 48, 56, 56], "sink": 0.22, "rf": Vector3(-0.44, 0.20, 0.30), "lf": Vector3(0.44, 0.20, -0.10), "right": Vector3(-0.80, 0.95, 1.30), "left": Vector3(0.80, 1.05, 1.20), "open": 0.4, "spread": 0.5, "chin": 24},
	"stoop1": {"bend": [38, 52, 60, 62], "sink": 0.28, "rf": Vector3(-0.44, 0.20, 0.30), "lf": Vector3(0.44, 0.20, -0.10), "right": Vector3(-0.78, 0.80, 1.35), "left": Vector3(0.78, 0.92, 1.25), "open": 0.3, "spread": 0.5, "chin": 30},
	# The Barrage: both arms flung up, the bones gone up into the sky to fall burning.
	"sky0": {"bend": [-12, -16, -8, -4], "bob": 0.10, "rf": Vector3(-0.50, 0.24, 0.20), "lf": Vector3(0.50, 0.24, -0.10), "right": Vector3(-1.75, 4.95, 0.45), "left": Vector3(1.75, 4.95, 0.45), "open": 1.0, "spread": 1.0, "chin": -28},
	"sky1": {"bend": [-14, -20, -12, -8], "bob": 0.14, "rf": Vector3(-0.50, 0.24, 0.20), "lf": Vector3(0.50, 0.24, -0.10), "right": Vector3(-1.95, 4.80, 0.35), "left": Vector3(1.95, 4.80, 0.35), "open": 1.0, "spread": 1.0, "chin": -32},
	# His Ward: tall over his pyres, the bone held up burning, the free hand calling.
	"ward0": {"bend": [2, 10, 18, 20], "twist": 8, "rf": Vector3(-0.46, 0.20, 0.20), "lf": Vector3(0.46, 0.20, -0.10), "right": Vector3(-0.85, 4.05, 0.85), "bone": Vector3(0.0, 1.0, 0.1), "size": 1.15, "fire": 1.3, "left": Vector3(1.40, 2.60, 0.90), "open": 0.9, "chin": -10, "look": 8},
	"ward1": {"bend": [0, 8, 14, 16], "twist": 14, "bob": 0.05, "rf": Vector3(-0.46, 0.20, 0.20), "lf": Vector3(0.46, 0.20, -0.10), "right": Vector3(-0.80, 4.20, 0.80), "bone": Vector3(0.05, 1.0, 0.05), "size": 1.15, "fire": 1.5, "left": Vector3(1.55, 2.45, 1.00), "open": 1.0, "chin": -14, "look": 14},
	# Spent: down on his knees, the bone dropped smouldering before him.
	"spent0": {"kneel": true, "bend": [26, 42, 54, 60], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-0.75, 0.30, 1.10), "left": Vector3(0.75, 0.32, 1.05), "open": 0.5, "spread": 0.6, "chin": 34, "lie": [Vector3(-0.30, 0.12, 1.70), Vector3(1.0, 0.05, 0.3), 0.45]},
	"spent1": {"kneel": true, "bend": [30, 46, 58, 66], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-0.75, 0.28, 1.12), "left": Vector3(0.75, 0.30, 1.08), "open": 0.5, "spread": 0.6, "chin": 40, "lie": [Vector3(-0.30, 0.12, 1.70), Vector3(1.0, 0.05, 0.3), 0.6]},
	"flinch": {"bend": [-12, -6, 4, 6], "twist": 20, "rf": Vector3(-0.42, 0.20, 0.40), "lf": Vector3(0.42, 0.30, -0.30), "right": Vector3(-1.40, 3.30, 0.30), "bone": Vector3(-0.4, 0.85, -0.2), "size": 1.0, "fire": 0.7, "left": Vector3(1.40, 3.20, 0.40), "open": 0.9, "chin": -24},
	# He is struck back and the bone goes; to his knees; over on his face, the hump flat.
	"fall0": {"bend": [-18, -12, -2, 0], "twist": 16, "rf": Vector3(-0.42, 0.20, 0.50), "lf": Vector3(0.42, 0.40, 0.20), "right": Vector3(-1.50, 3.60, 0.00), "left": Vector3(1.50, 3.50, 0.10), "open": 0.9, "spread": 1.0, "chin": -28, "lie": [Vector3(-2.20, 3.30, -0.60), Vector3(-0.5, 0.6, -0.6), 0.8]},
	"kneel": {"kneel": true, "bend": [8, 18, 28, 34], "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-1.10, 1.30, 0.60), "left": Vector3(1.10, 1.40, 0.50), "open": 0.6, "spread": 0.7, "chin": 20, "lie": [Vector3(-2.40, 0.12, 0.60), Vector3(1.0, 0.0, 0.5), 0.5]},
	"collapse": {"kneel": true, "bend": [54, 68, 76, 80], "sink": 0.30, "rf": Vector3(-0.36, 0.12, -0.85), "lf": Vector3(0.40, 0.12, -0.80), "right": Vector3(-1.10, 0.25, 1.80), "left": Vector3(1.05, 0.25, 1.90), "open": 0.5, "spread": 0.7, "chin": 30, "lie": [Vector3(-2.40, 0.12, 0.60), Vector3(1.0, 0.0, 0.5), 0.4]},
	"fallen": {"kneel": true, "bend": [80, 88, 90, 92], "sink": 0.58, "rf": Vector3(-0.36, 0.12, -0.90), "lf": Vector3(0.40, 0.12, -0.85), "right": Vector3(-1.25, 0.20, 2.10), "left": Vector3(1.20, 0.20, 2.20), "open": 0.3, "spread": 0.8, "chin": 12, "lie": [Vector3(-2.40, 0.12, 0.60), Vector3(1.0, 0.0, 0.5), 0.3]},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var n := floori(since * 12.0)
	match action:
		"walk", "walk_in", "return_pyre":
			# Three drawings a step, the heel down with a bump; standing, the passing one.
			var i := posmod(beat / 3, 4) if stride > 0.12 else 1
			return ["walk%d" % i, 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.96, 1.03) if beat % 3 == 0 and i % 2 == 0 and stride > 0.12 else Vector3.ONE]
		"entrance":
			# He plucks a burning bone out of the grate and holds it up to the street.
			if t < 0.12:
				return ["stand", 0.0, 0.6]
			if t < 0.3:
				return ["rake", 0.0, 0.6]
			if t < 0.36:
				return ["lift", 0.0, 0.6, 0.0, 0.0, JOLT]
			if t < 0.9:
				return ["raise0" if beat % 6 < 3 else "raise1", 0.0, 0.5]
			return ["stand", 0.0, 0.5]
		"taunt":
			return ["raise0" if beat % 4 < 2 else "raise1", 0.0, 0.7, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
		"rage":
			if t < 0.25:
				return ["cock", 0.0, 0.8, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
			return ["cock1", 0.0, 0.8, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
		"draw_bone", "club":
			return _draw(t, since)
		"skull":
			return _throw(t, since, 0.55)
		"ward_hurl":
			return _throw(t, since, WARD_THROW)
		"hurl_bone":
			if since + _left(t, since) > 1.5 and n > 0:
				return _sky(t, since, beat)
			return _hurled(t, since)
		"recover", "club_rest", "skull_rest":
			# The cost, open: past the throw, then bent over heaving; up again at the last.
			if n < 1:
				return ["follow", 0.0, 0.8, 0.0, 0.0, Vector3(1.05, 0.92, 1.05)]
			var left := _left(t, since)
			if n < 3 or left < 0.17:
				return ["back", 0.0, 0.6]
			return ["stoop%d" % posmod((n - 3) / 5, 2), 0.0, 0.5, 0.0, 0.0, Vector3(1.04, 0.94, 1.04) if n == 3 else Vector3.ONE]
		"ward":
			return ["ward%d" % posmod(beat / 5, 2), 0.0, 0.5]
		"exhausted":
			if since < 1.0 / 12.0:
				return ["spent1", 0.0, 0.35, 0.0, 0.0, Vector3(1.07, 0.88, 1.07)]
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			if t < 0.2:
				return ["fall0", 0.0, 0.45]
			if t < 0.42:
				return ["kneel", 0.0, 0.45, 0.0, 0.0, Vector3(1.07, 0.86, 1.07) if t < 0.27 else Vector3.ONE]
			if t < 0.6:
				return ["collapse", 0.0, 0.45]
			return ["fallen", 0.0, 0.45, 0.0, 0.0, Vector3(1.08, 0.84, 1.08) if t < 0.66 else Vector3.ONE]
	return ["walk%d" % posmod(beat / 3, 4), 0.0, 1.0]


## What is left of a blow (BLOWS: `t` is the exact phase where the drawing starts, and
## `since` the drawing's middle, from the blow's start), read back from the two.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## Drawing the bone (bone_burner.gd: `draw_bone`, 0.78 s; the bone is hurled as
## `hurl_bone` begins): down into the pyre, up out of it, wound back in two steps that
## each land with a jolt, the last held shaking. "The Thighbone" is drawn on it until its
## own drawings are cut, its blow on its last drawing.
static func _draw(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		# `_left` cannot be read on the first drawing (its phase is next to nothing).
		return ["rake", 0.0, 1.0, 0.0, 0.0, JOLT]
	var left := _left(t, since)
	if left < 0.042:
		return ["hurl", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.9, 1.08)] if since + left > 1.2 else ["cock1", 0.0, 1.0, 0.0, 0.0, SHAKE]
	return _wind(n, left)


## The wind-up's steps, by what is left of it.
static func _wind(n: int, left: float) -> Array:
	if left < 0.34:
		var first := left > 0.25
		return ["cock1", 0.0, 1.0, 0.0, 0.0, JOLT if first else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	if left < 0.5:
		return ["cock", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.42 else Vector3.ONE]
	if left < 0.62:
		return ["lift", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.54 else Vector3.ONE]
	return ["rake", 0.0, 1.0]


## A whole throw on one blow (his Ward's volleys on `ward_hurl`; "Bowl the Skull" until
## its own drawings are cut): plucked, wound back, hurled on the drawing it leaves his
## hand (`at` of the blow), past, back.
static func _throw(t: float, since: float, at: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["lift", 0.0, 1.0, 0.0, 0.0, JOLT]
	var length := since + _left(t, since)
	var to := length * at - since
	if to > 0.042:
		return _wind(n, to)
	var past := -to
	if past < 0.125:
		return ["hurl", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.9, 1.08) if past < 0.042 else Vector3.ONE]
	if past < 0.3:
		return ["follow", 0.0, 1.0]
	return ["back", 0.0, 0.8]


## The bone hurled (bone_burner.gd: `hurl_bone`, 0.65 s, the bones away as it begins):
## whipped over on the first drawing, past it, and back.
static func _hurled(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["hurl", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.9, 1.08) if n == 0 else Vector3.ONE]
	if n < 5:
		return ["follow", 0.0, 1.0]
	return ["back", 0.0, 0.8]


## The Barrage (`hurl_bone` over 2.5 s): hurled up on the first drawing, then both arms
## flung up as the fire comes down, a heave as the ring lands and as its heart does.
static func _sky(t: float, since: float, beat: int) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["hurl", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.9, 1.08) if n == 0 else Vector3.ONE]
	if n < 4:
		return ["follow", 0.0, 1.0]
	var left := _left(t, since)
	var ring := absf(since - RING_LANDS) < 1.0 / 24.0
	var heart := left < 0.042
	return ["sky%d" % posmod(beat / 4, 2), 0.0, 0.8, 0.0, 0.0, JOLT if n == 4 or ring or heart else Vector3.ONE]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (0.95 if kneel else HIP) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.55, 0.62, 0.52, 0.30], p.bend)
	_legs(k, p, hip, kneel)
	var foot := Vector3(0, 0.12 if kneel else 0.26, -0.08)
	var h := Knife.Hide.new([foot, foot.lerp(hip, 0.5)] + pts,
		[Vector2(1.05, 0.95), Vector2(0.90, 0.80), Vector2(0.86, 0.74), Vector2(0.98, 0.82), Vector2(1.12, 0.92), Vector2(1.16, 0.96), Vector2(0.60, 0.56)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float: return 1.0 + clampf(1.0 - u / 1.6, 0.0, 1.0) * (0.09 * cos(a * 6.0 + 0.4) + 0.05 * cos(a * 4.0 + u * 2.0)) + 0.22 * smoothstep(3.4, 4.6, u) * (1.0 - smoothstep(5.4, 6.0, u)) * maxf(0.0, -cos(a)))
	k.skin(k.dark, h, 18, INK)
	if not kneel:
		k.rags(k.dark, h, 0.05, [[0.2, 0.30, 0.12], [-0.6, 0.26, 0.18], [1.1, 0.34, 0.30], [-1.4, 0.30, 0.24], [2.2, 0.32, 0.40], [3.0, 0.26, 0.30], [3.7, 0.30, 0.44], [4.6, 0.34, 0.26], [5.4, 0.28, 0.36]], INK, 0.35)
	# The light: down his lit side, along the hump, behind; a burn down the front.
	for c: Array in [[3.9, 1.05, 1.1, 0.75, 0.11], [5.2, 0.7, 3.9, 1.5, 0.08], [3.5, -1.15, 1.4, -0.9, 0.07], [4.6, PI - 0.3, 2.6, PI - 0.1, 0.09], [1.8, 0.35, 0.2, 0.42, 0.06]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_apron(k, h)
	_rack(k, h)
	_hood(k, h, pts, p, quarter)
	_arms(k, h, p, quarter)
	if p.has("sparks"):
		# Sparks off the thrown bone, flying on after it out of his hand.
		var way: Vector3 = p.sparks
		var hand: Vector3 = p.right
		for c: Array in [[0.5, 0.2, 0.09], [0.95, -0.25, 0.07], [1.45, 0.1, 0.05]]:
			var at := hand + way.normalized() * float(c[0]) + Vector3.RIGHT * float(c[1])
			k.sliver(at - way.normalized() * 0.28, at, float(c[2]), Vector3.UP, TRIM)
	if p.has("lie"):
		var lie: Array = p.lie
		var way: Vector3 = lie[1]
		bone(k, lie[0], way.normalized(), 1.0)
		if float(lie[2]) > 0.0:
			flame(k, lie[0] + way.normalized() * 0.9, float(lie[2]), Vector3.ZERO, 0.0)
	return k


## Boots wrapped in rags under the robe; a kneeling one has its shin flat behind him.
static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = p.get("rf" if s == 0 else "lf", Vector3(side * 0.36, 0.2, 0.0))
		var hj := hip + Vector3(side * 0.30, -0.08, 0.0)
		var bend := Vector3(0, (0.6 if kneel else -0.12), 1.0)
		var knee := k.limb(k.dark, hj, ankle, Vector2(0.92, 0.9), bend, [0.28, 0.25, 0.22, 0.2, 0.2], INK, 6)
		var fwd := Vector3(side * 0.1, 0.0, 1.0).normalized()
		var toe: Vector3
		if kneel and ankle.z < 0.0:
			toe = ankle + Vector3(0, -0.06, -0.34)
		elif ankle.y > 0.28:
			toe = ankle + fwd * 0.30 + Vector3.DOWN * minf(0.24, ankle.y - 0.06)
		else:
			toe = Vector3(ankle.x, 0.08, ankle.z) + fwd * 0.44
		k.dark.tube([ankle - fwd * 0.12 + Vector3.DOWN * 0.08, ankle + fwd * 0.08, toe], [0.16, 0.18, 0.11], INK, 6)
		# The wrappings, lit.
		k.sliver(knee.lerp(ankle, 0.55) + fwd * 0.2 + Vector3.LEFT * side * 0.05, knee.lerp(ankle, 0.75) + fwd * 0.2 + Vector3.RIGHT * side * 0.05, 0.05, fwd, BONE)


## The burner's leather apron down his front, scorched through.
static func _apron(k: Knife, h: Knife.Hide) -> void:
	var linen := [h.at(4.2, 0.05, 0.06), h.at(3.3, 0.0, 0.08), h.at(2.3, 0.0, 0.10), h.at(1.2, 0.02, 0.12), h.at(0.35, 0.04, 0.14)]
	k.strap(k.pale, linen, [0.28, 0.34, 0.38, 0.42, 0.40], 0.08, Vector3.BACK, LINEN)
	for c: Array in [[3.0, 0.12, 0.42], [2.0, -0.18, 0.34], [1.1, 0.16, 0.5]]:
		var from := h.at(float(c[0]), float(c[1]), 0.2)
		k.sliver(from, from + Vector3(0.1, -float(c[2]), 0.04), 0.09, Vector3.BACK, INK)


## Three bones racked upright across his shoulders on a strap.
static func _rack(k: Knife, h: Knife.Hide) -> void:
	var strap := []
	for i in 7:
		strap.append(h.at(4.95, lerpf(-1.25, 1.25, i / 6.0), 0.05))
	k.strap(k.pale, strap, Knife.taper(0.08, 0.1, 7), 0.05, Vector3.UP, LINEN)
	for c: Array in [[-0.85, 0.46, -0.2], [0.0, 0.52, 0.05], [0.85, 0.44, 0.25]]:
		var at := h.at(5.0, float(c[0]), 0.1)
		var way := (h.turn(5.0).y + h.out(5.0, float(c[0])) * 0.25 + Vector3.RIGHT * float(c[2])).normalized()
		bone(k, at + way * 0.2, way, float(c[1]))


## The hood: a great hump rising off his back and bent over like a kiln's dome, its lip
## low over the grate; the grate his face, four staves across two bent rails, the dark
## behind them, the light along the hump's crown. Cut for a quarter (AIMED), the hood is
## turned over his shoulder to the page that sees him, as far as a neck goes, so that the
## grate shows past the hump.
static func _hood(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary, quarter := 0) -> void:
	var f := h.turn(5.8)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3(f.y.x, 0.0, f.y.z) * signf(f.y.z + 0.01)
	flat = flat.normalized().rotated(Vector3.UP, deg_to_rad(float(p.get("look", 0.0))))
	var body := flat
	# Seen from behind, the head is put out past the hump and up over it.
	var past := 0.0
	if quarter != 0:
		var e := _eye(quarter)
		var page := Vector3(e.x, 0.0, e.z).normalized()
		var turn := atan2(body.cross(page).y, body.dot(page))
		if absf(turn) > 2.6:
			# Seen from behind: over his left shoulder, his lit side.
			turn = absf(turn)
		flat = body.rotated(Vector3.UP, clampf(turn * 0.85, -2.5, 2.5))
		past = clampf(-body.dot(page), 0.0, 1.0)
	var left := Vector3.UP.cross(flat)
	var side := Vector3.UP.cross(body)
	var lean := f.y
	var back := h.middle(4.6) - body * 0.55
	var crown := neck + Vector3.UP * 0.66 + (body + flat).normalized() * 0.05 + lean * 0.12
	var brow := neck + Vector3.UP * (0.55 + 0.6 * past) + flat * (0.72 + 0.8 * past)
	k.dark.tube([back, back.lerp(crown, 0.55) - body * 0.25 + Vector3.UP * 0.15, crown, crown.lerp(brow, 0.6) + Vector3.UP * 0.12, brow, brow + flat * 0.12 - Vector3.UP * 0.35],
		[0.98, 1.05, 0.95, 0.74, 0.52, 0.22], INK, 12)
	# The light along the crown of the hump on his lit side, two cuts, not alike.
	k.sliver(back.lerp(crown, 0.35) + side * 0.62 + Vector3.UP * 0.86, crown + side * 0.42 + Vector3.UP * 0.92 + body * 0.15, 0.13, Vector3.UP, BONE, Vector3.UP * 0.1)
	k.sliver(crown + left * 0.3 + Vector3.UP * 0.9 + flat * 0.4, brow + left * 0.22 + Vector3.UP * 0.5 + flat * 0.1, 0.075, Vector3.UP, BONE, Vector3.UP * 0.06)
	k.sliver(back.lerp(crown, 0.3) - side * 0.75 + Vector3.UP * 0.75, back.lerp(crown, 0.7) - side * 0.6 + Vector3.UP * 0.86, 0.05, Vector3.UP, BONE)
	# The grate, looking up the page.
	var tip := deg_to_rad(38.0 + 25.0 * past - float(p.get("chin", 0.0)))
	var face := flat * cos(tip) + Vector3.UP * sin(tip)
	var up := left.cross(face).normalized() * -1.0
	var mid := neck + flat * (0.70 + 0.8 * past) + Vector3.UP * (0.12 + 0.6 * past)
	k.dark.tube([mid - face * 0.35, mid + face * 0.05], [0.74, 0.70], INK, 10)
	var front := mid + face * 0.12
	for c: Array in [[-0.52, 0.48], [-0.17, 0.64], [0.17, 0.62], [0.52, 0.46]]:
		var x := float(c[0])
		var y := float(c[1])
		var at := front + left * x - face * x * x * 0.5
		k.pale.tube([at - up * y + face * 0.02, at, at + up * y * 0.95 - face * 0.03], [0.055, 0.075, 0.05], LINEN, 5)
	for y: float in [-0.3, 0.24]:
		var rail := front + up * y + face * 0.04
		k.pale.tube([rail - left * 0.7 - face * 0.24, rail - left * 0.3, rail + left * 0.3, rail + left * 0.7 - face * 0.24], [0.05, 0.07, 0.07, 0.05], BONE, 5)
	# The hood's seams down over the hump, cut by hand.
	for c: Array in [[0.55, 0.06], [-0.35, 0.045]]:
		var s := float(c[0])
		var path := [brow + left * s * 0.55 + Vector3.UP * 0.55, crown + side * s * 0.75 + Vector3.UP * 0.88, back.lerp(crown, 0.5) + side * s * 0.9 + Vector3.UP * 0.82 - body * 0.3, back + side * s * 0.85 + Vector3.UP * 0.55 - body * 0.5]
		k.strap(k.marks, path, [0.005, float(c[1]), float(c[1]) * 0.8, 0.005], 0.02, Vector3.UP, BONE)
	# A glow down in the kiln, in the enemy's ink, between the staves.
	k.marks.gem(front - face * 0.02 - up * 0.36, face, 0.13, TRIM)


## Long arms in ragged black sleeves and bare bone hands; the bone in the right fist.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, quarter := 0) -> void:
	var f := h.turn(4.6)
	var eye := _eye(quarter)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = p.right if s == 0 else p.left
		var from := h.at(5.0, side * PI * 0.5, -0.16)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
		if to.y > from.y + 0.3:
			bend = (f.x * side * 1.2 + f.z * 0.2).normalized()
		var elbow := k.limb(k.dark, from, to, Vector2(0.98, 0.94), bend, [0.27, 0.24, 0.21, 0.19, 0.20], INK, 7)
		var way := (to - elbow).normalized()
		var lit := Vector3.UP - way * way.y
		lit = lit.normalized() if lit.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.2) + lit * 0.22, elbow + lit * 0.2, 0.06, lit)
		# The sleeve's ragged end.
		var cuff := elbow.lerp(to, 0.78)
		k.dark.tube([cuff - way * 0.05, cuff + way * 0.08], [0.25, 0.27], INK, 6)
		var holding := s == 0 and p.has("bone")
		if holding:
			var axis := (p.bone as Vector3).normalized()
			k.hand(k.pale, to + way * 0.06, way, lit, 0.9, 0.9, BONE, 0.1, side)
			var size: float = p.get("size", 1.0)
			bone(k, to + axis * (0.1 + 0.45 * size), axis, size)
			if float(p.get("fire", 0.0)) > 0.0:
				flame(k, to + axis * (0.1 + 0.95 * size), float(p.fire), axis * 0.25, size, eye)
		else:
			k.hand(k.pale, to + way * 0.06, way, lit, 1.0, 1.0 - float(p.get("open", 0.6)), BONE, float(p.get("spread", 0.35)), side)


## A thighbone: a shaft and a knuckle at either end, its length `size`, up `dir`.
static func bone(k: Knife, at: Vector3, dir: Vector3, size: float) -> void:
	var along := dir * size
	var side := dir.cross(Vector3.BACK if absf(dir.z) < 0.9 else Vector3.UP).normalized()
	k.pale.tube([at - along * 0.48, at - along * 0.1, at + along * 0.22, at + along * 0.48], [0.11 * size, 0.08 * size, 0.08 * size, 0.12 * size], BONE, 6)
	for s: float in [-1.0, 1.0]:
		var end := at + along * (0.5 * s)
		k.pale.tube([end - side * 0.12 * size, end + along * 0.04 * s, end + side * 0.12 * size], [0.1 * size, 0.12 * size, 0.1 * size], BONE, 6)


## Black fire with the enemy's ink up the middle of its tongues and a bone heart at its
## root; never red. `wind` leans it; `size` scales it; the ink and the heart are cut on
## the side the page sees (`eye`).
static func flame(k: Knife, at: Vector3, size: float, wind: Vector3, flick: float, eye := Vector3(0, 0.59, 0.81)) -> void:
	var up := (Vector3.UP + wind).normalized()
	var side := up.cross(Vector3(eye.x, 0.0, eye.z).normalized()).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	for c: Array in [[0.0, 1.45, 0.24, 0.3], [-0.32, 0.95, 0.17, -0.6], [0.3, 1.12, 0.19, 0.9], [-0.1, 0.62, 0.14, 2.0]]:
		var toe := at + side * float(c[0]) * 0.5 * size
		var tip := toe + (up * float(c[1]) + side * float(c[0]) * 0.7) * size
		var bow := side * sin(float(c[3]) + flick * 3.0) * 0.16 * size
		var w := float(c[2]) * size
		k.dark.tube([toe, toe.lerp(tip, 0.3) + bow, toe.lerp(tip, 0.65) - bow * 0.6, tip + bow * 0.8], [w * 0.75, w, w * 0.6, 0.01], INK, 6)
		var lift := eye * w * 0.85
		k.marks.tube([toe + lift, toe.lerp(tip, 0.3) + bow + lift, toe.lerp(tip, 0.62) - bow * 0.6 + lift * 0.7, toe.lerp(tip, 0.86) + bow * 0.5 + lift * 0.4], [w * 0.16, w * 0.3, w * 0.16, 0.01], TRIM, 5)
	k.marks.gem(at + up * 0.12 * size + eye * 0.24 * size, eye, 0.12 * size, BONE)


## Where the page sees him from, for a drawing cut for the quarter `q` (AIMED).
static func _eye(q: int) -> Vector3:
	return EYE.rotated(Vector3.UP, -PI * 0.5 * q)
