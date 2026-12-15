extends RefCounted
## The Rat-catcher: a man bowed under a crooked hood, stooped beneath a cage that
## is fuller than he is, who walks with his nose to the ground as his dogs do.
## Right is -X. Vectors are metres from his feet, +Z ahead.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.12
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"gather": false, "gather1": false, "wind0": false, "wind0b": false, "wind1": false, "wind1b": false, "unwind": false, "slam": false, "slam1": false, "tug0": false, "tug1": false, "cock0": false, "cock1": false, "lob": false, "lobbed": false}
const SHOWN := ["taunt0", "walk0", "wind1", "slam", "walk2", "spent0", "ward0", "whistle1", "cock0", "lob"]
## Actions whose first drawing is a contact: shown on the frame they start, t not
## stepped (figure.gd, once the Town's behaviour reads it). And those a bite
## cannot shake, for he is fighting his own gear.
const BLOWS := ["rage", "rage_rest", "fling", "fling_rest", "drop", "drop_rest", "snare", "snare_rest"]
const BRACED := ["rage_rest", "fling_rest", "drop", "drop_rest", "snare", "snare_rest"]

## bend: loin, chest, neck. right and left: his hands. pole: where it runs from
## the right hand (out to the jaws); off: the left hand holds it too. hat: how far
## it is thrown back. flare: how far its ragged ties fly. lag: degrees the cage is
## tipped forward on his back, as it swings behind his step. blow: the jaws grown
## (the wood stays, but for `long`); bite: the jaws are shut in the stones; smear:
## the print the sweep leaves, [from, to] in degrees round him (0 ahead, + his left).
const POSES := {
	# His walk: the heel goes down with his weight and the cage comes after it.
	"walk0": {"bend": [38, 68, 102], "step": 0.55, "bob": -0.06, "right": Vector3(-1.25, 1.30, 0.90), "pole": Vector3(-0.37, 0.86, 0.24), "left": Vector3(1.05, 0.70, 0.8), "twist": -10, "lag": -9, "flare": 0.1},
	"walk1": {"bend": [24, 48, 86], "step": 0.10, "bob": 0.15, "right": Vector3(-1.30, 1.55, 0.70), "pole": Vector3(-0.45, 0.87, 0.02), "left": Vector3(1.10, 0.90, 0.35), "twist": -2, "flare": 0.45, "lag": 7},
	"walk2": {"bend": [40, 70, 104], "step": -0.55, "bob": -0.06, "right": Vector3(-1.20, 1.25, 1.00), "pole": Vector3(-0.37, 0.86, 0.24), "left": Vector3(1.10, 0.80, -0.05), "twist": 10, "lag": -9, "flare": 0.1},
	"walk3": {"bend": [24, 48, 86], "step": -0.10, "bob": 0.15, "right": Vector3(-1.30, 1.55, 0.70), "pole": Vector3(-0.45, 0.87, 0.02), "left": Vector3(1.10, 0.90, 0.35), "twist": 2, "flare": 0.45, "lag": 7},
	# Stood: leaning on the pole, his nose goes down to the stones, and the cage
	# is hitched up again.
	"stand0": {"bend": [32, 58, 94], "step": 0.12, "wide": 0.1, "right": Vector3(-1.35, 1.70, 0.60), "pole": Vector3(-0.22, 1, 0.12), "left": Vector3(1.05, 0.80, 0.55), "twist": -4},
	"stand1": {"bend": [42, 74, 118], "step": 0.12, "wide": 0.1, "sink": 0.06, "right": Vector3(-1.35, 1.55, 0.70), "pole": Vector3(-0.22, 1, 0.16), "left": Vector3(1.00, 0.60, 0.80), "twist": 6, "hat": -0.15, "lag": 5},
	"stand2": {"bend": [20, 42, 80], "step": 0.12, "wide": 0.1, "bob": 0.10, "right": Vector3(-1.35, 1.80, 0.55), "pole": Vector3(-0.22, 1, 0.10), "left": Vector3(0.80, 2.30, 0.40), "twist": -8, "lag": -14, "flare": 0.5, "open": 0.9},
	# The hat goes up, and there is somebody under it.
	"lift0": {"bend": [40, 72, 104], "step": 0.15, "right": Vector3(-1.2, 1.5, 0.8), "pole": Vector3(0.05, 1, 0.1), "left": Vector3(0.75, 2.05, 1.35), "hat": -0.25},
	"lift1": {"bend": [4, 10, 24], "step": 0.2, "wide": 0.15, "right": Vector3(-1.75, 2.1, 0.5), "pole": Vector3(-0.35, 1, 0.1), "left": Vector3(0.95, 3.2, 0.75), "hat": 0.55, "flare": 0.7, "jaw": true},
	# The whistle: a breath with two fingers at his mouth, two blasts, and the dogs sent.
	"breath": {"bend": [40, 66, 98], "step": 0.2, "sink": 0.14, "right": Vector3(-1.5, 1.6, 0.4), "pole": Vector3(-0.35, 0.92, 0.05), "left": Vector3(0.28, 2.05, 1.25), "hat": -0.1, "lag": 8},
	"whistle0": {"bend": [-12, -8, 6], "step": 0.3, "right": Vector3(-2.0, 2.6, -0.1), "pole": Vector3(-0.55, 0.85, -0.2), "left": Vector3(0.22, 2.62, 1.0), "hat": 0.5, "flare": 0.55},
	"whistle1": {"bend": [-18, -16, -4], "step": 0.3, "bob": 0.06, "right": Vector3(-2.1, 2.9, -0.2), "pole": Vector3(-0.7, 0.75, -0.2), "left": Vector3(0.22, 2.66, 0.85), "hat": 0.7, "flare": 1.0, "lag": -10},
	"point": {"bend": [22, 40, 66], "step": 0.6, "fore": 0.15, "right": Vector3(-1.6, 1.9, -0.3), "pole": Vector3(-0.5, 0.8, -0.3), "left": Vector3(1.0, 2.4, 2.85), "open": 0.0, "hat": 0.3, "flare": 0.9, "twist": 14, "jaw": true},
	# The bait thrown: fished out of his coat, cocked back over his shoulder
	# (a trap half again its size), lobbed, and his arm after it.
	"fish": {"bend": [44, 74, 104], "step": 0.2, "sink": 0.12, "twist": 22, "right": Vector3(-1.45, 1.45, 0.4), "pole": Vector3(-0.35, 0.92, 0.0), "left": Vector3(0.45, 1.10, 0.85), "open": 0.9, "lag": 6},
	"cock0": {"bend": [-4, 2, 18], "step": -0.45, "twist": -32, "right": Vector3(-1.6, 1.9, 0.6), "pole": Vector3(-0.30, 0.94, 0.15), "left": Vector3(2.0, 3.0, -0.3), "hat": 0.35, "flare": 0.45, "trap": 1.8, "lag": -6},
	"cock1": {"bend": [-10, -4, 12], "step": -0.5, "twist": -38, "bob": 0.04, "right": Vector3(-1.6, 1.95, 0.6), "pole": Vector3(-0.30, 0.94, 0.15), "left": Vector3(2.2, 3.3, -0.6), "hat": 0.45, "flare": 0.65, "trap": 1.8, "lag": -8},
	"lob": {"bend": [42, 64, 92], "step": 0.7, "fore": 0.2, "twist": 34, "right": Vector3(-1.4, 1.5, -0.4), "pole": Vector3(-0.45, 0.8, -0.4), "left": Vector3(1.0, 2.3, 2.75), "open": 0.05, "flare": 1.0, "lag": 12},
	"lobbed": {"bend": [54, 82, 106], "step": 0.75, "sink": 0.2, "fore": 0.25, "twist": 44, "right": Vector3(-1.4, 1.4, -0.4), "pole": Vector3(-0.45, 0.8, -0.4), "left": Vector3(0.55, 0.85, 2.45), "open": 0.2, "flare": 0.7, "lag": 10},
	# One of yours, by the tail, swung like a censer.
	"taunt0": {"bend": [-10, -10, 4], "step": 0.3, "wide": 0.15, "right": Vector3(-1.5, 1.7, 0.4), "pole": Vector3(-0.2, 1, -0.15), "left": Vector3(1.65, 3.55, 0.75), "hat": 0.5, "flare": 0.5, "catch": 0.25, "jaw": true},
	"taunt1": {"bend": [2, 6, 18], "step": 0.3, "wide": 0.15, "bob": -0.08, "right": Vector3(-1.5, 1.6, 0.5), "pole": Vector3(-0.2, 1, -0.10), "left": Vector3(1.85, 3.25, 0.95), "hat": 0.35, "flare": 0.2, "catch": -0.35, "jaw": true},
	"taunt2": {"bend": [-16, -14, 0], "step": 0.3, "wide": 0.15, "bob": 0.04, "right": Vector3(-1.5, 1.75, 0.35), "pole": Vector3(-0.2, 1, -0.18), "left": Vector3(1.40, 3.70, 0.55), "hat": 0.65, "flare": 0.8, "catch": 0.7, "jaw": true, "twist": -6},
	"taunt3": {"bend": [8, 14, 30], "step": 0.3, "wide": 0.15, "bob": -0.12, "right": Vector3(-1.5, 1.55, 0.55), "pole": Vector3(-0.2, 1, -0.08), "left": Vector3(2.05, 3.05, 1.10), "hat": 0.2, "flare": 0.35, "catch": -0.75, "jaw": true, "twist": 8},
	# The sweep. He goes down and round away from it; the pole goes up behind him,
	# and at each step of the tell it is further back and its jaws bigger and wider,
	# until they could reach the edge of their mark; the hips go first; one drawing
	# of the jaws past the far end, shut on the stones; then he fights them loose.
	"gather": {"bend": [20, 34, 60], "step": -0.55, "sink": 0.15, "twist": -48, "right": Vector3(-1.5, 2.0, -0.8), "pole": Vector3(-0.75, 0.35, -0.75), "off": -0.75, "blow": 1.1},
	"gather1": {"bend": [32, 50, 78], "step": -0.7, "sink": 0.34, "wide": 0.15, "twist": -62, "right": Vector3(-1.65, 1.55, -1.05), "pole": Vector3(-0.80, 0.12, -0.60), "off": -0.75, "blow": 1.2, "lag": 12, "flare": 0.3},
	"wind0": {"bend": [-16, -18, 4], "step": -0.6, "twist": -58, "right": Vector3(-1.25, 2.9, -1.0), "pole": Vector3(-0.72, 0.60, -0.62), "off": -0.7, "hat": 0.35, "flare": 0.6, "blow": 1.35, "open_jaws": 1.2},
	"wind0b": {"bend": [-20, -22, 0], "step": -0.6, "twist": -61, "right": Vector3(-1.20, 3.0, -1.1), "pole": Vector3(-0.68, 0.66, -0.64), "off": -0.7, "hat": 0.45, "flare": 0.8, "blow": 1.4, "open_jaws": 1.3},
	"wind1": {"bend": [-26, -30, -8], "step": -0.75, "sink": 0.08, "wide": 0.1, "twist": -72, "right": Vector3(-1.0, 3.2, -1.3), "pole": Vector3(-0.60, 0.64, -0.78), "off": -0.7, "hat": 0.5, "flare": 0.9, "blow": 1.7, "open_jaws": 1.4, "lag": -10},
	"wind1b": {"bend": [-30, -34, -10], "step": -0.75, "sink": 0.1, "wide": 0.1, "twist": -75, "right": Vector3(-0.95, 3.25, -1.35), "pole": Vector3(-0.56, 0.68, -0.79), "off": -0.7, "hat": 0.55, "flare": 1.0, "blow": 1.75, "open_jaws": 1.5, "lag": -12},
	"unwind": {"bend": [28, 40, 70], "step": 0.6, "sink": 0.3, "wide": 0.25, "twist": -14, "right": Vector3(-0.9, 1.5, 1.1), "pole": Vector3(-0.86, -0.02, 0.50), "jaws": Vector3(-3.62, 0.35, 1.92), "off": -0.8, "flare": 1.0, "blow": 1.85, "open_jaws": 1.4, "smear": [-150.0, -68.0], "lag": 14},
	"slam": {"bend": [56, 80, 100], "step": 0.8, "sink": 0.42, "fore": 0.3, "wide": 0.3, "twist": 50, "right": Vector3(0.6, 1.05, 1.2), "pole": Vector3(0.90, -0.22, 0.38), "jaws": Vector3(3.8, 0.1, 2.0), "off": -0.8, "flare": 1.0, "shut": true, "blow": 2.0, "bite": true, "smear": [-64.0, 62.0], "hat": 0.1, "lag": 18},
	"slam1": {"bend": [48, 72, 98], "step": 0.75, "sink": 0.32, "fore": 0.15, "wide": 0.3, "twist": 64, "right": Vector3(0.8, 1.1, 0.95), "pole": Vector3(0.95, -0.22, 0.20), "jaws": Vector3(3.95, 0.08, 1.65), "off": -0.8, "flare": 0.6, "shut": true, "blow": 1.85, "bite": true, "lag": 8},
	# The jaws have bitten the stones and keep them: he hauls back on the pole.
	"tug0": {"bend": [-12, -16, 0], "step": 0.6, "fore": -0.4, "sink": 0.2, "wide": 0.35, "twist": 34, "right": Vector3(0.95, 1.5, 0.85), "pole": Vector3(0.95, -0.28, 0.14), "jaws": Vector3(3.95, 0.08, 1.65), "off": -0.75, "shut": true, "blow": 1.6, "bite": true, "hat": 0.4, "flare": 0.5, "lag": -10},
	"tug1": {"bend": [-22, -26, -8], "step": 0.6, "fore": -0.58, "sink": 0.28, "wide": 0.4, "twist": 30, "right": Vector3(0.9, 1.55, 0.8), "pole": Vector3(0.95, -0.30, 0.10), "jaws": Vector3(3.95, 0.08, 1.65), "off": -0.75, "shut": true, "blow": 1.5, "bite": true, "hat": 0.55, "flare": 0.8, "lag": -14},
	# Wards: the pole planted with a lantern on it, the lantern swinging.
	"wset": {"bend": [30, 54, 84], "step": 0.3, "wide": 0.3, "sink": 0.28, "right": Vector3(-1.9, 2.1, 0.75), "pole": Vector3(-0.26, 1, 0.02), "lantern": true, "left": Vector3(1.6, 1.4, 1.0), "hat": 0.0, "flare": 0.4, "open": 0.4, "lag": 12},
	"ward0": {"bend": [4, 10, 30], "step": 0.1, "wide": 0.3, "sink": 0.1, "right": Vector3(-2.0, 2.7, 0.75), "pole": Vector3(-0.26, 1, 0.02), "lantern": true, "left": Vector3(2.1, 2.5, 0.8), "hat": 0.25, "flare": 0.8, "open": 0.1},
	"ward1": {"bend": [0, 4, 22], "step": 0.1, "wide": 0.3, "right": Vector3(-2.0, 2.9, 0.70), "pole": Vector3(-0.34, 1, 0.02), "lantern": true, "left": Vector3(2.0, 2.9, 0.6), "hat": 0.35, "flare": 1.1, "open": 0.1, "swing": 0.3},
	"ward2": {"bend": [8, 16, 38], "step": 0.1, "wide": 0.3, "sink": 0.06, "right": Vector3(-2.0, 2.8, 0.75), "pole": Vector3(-0.22, 1, 0.04), "lantern": true, "left": Vector3(1.8, 2.2, 1.1), "hat": 0.15, "flare": 0.5, "open": 0.6, "swing": -0.35, "lag": 6},
	# Spent: down, the hat off a bald skull, the cage gaping over him.
	"spent0": {"bend": [38, 66, 104], "kneel": true, "right": Vector3(-1.15, 0.22, 1.35), "left": Vector3(1.15, 0.22, 1.25), "bare": true, "gape": 0.9, "open": 0.15, "dropped": true},
	"spent1": {"bend": [46, 74, 112], "kneel": true, "right": Vector3(-1.20, 0.22, 1.35), "left": Vector3(1.20, 0.22, 1.25), "bare": true, "gape": 0.7, "open": 0.1, "dropped": true},
	"spent2": {"bend": [54, 84, 128], "kneel": true, "sink": 0.05, "right": Vector3(-1.25, 0.22, 1.30), "left": Vector3(1.10, 0.22, 1.40), "bare": true, "gape": 1.1, "open": 0.1, "dropped": true},
	"flinch": {"bend": [-14, -24, -10], "step": -0.45, "fore": -0.2, "twist": 22, "right": Vector3(-1.9, 2.3, 0.3), "pole": Vector3(-0.6, 0.6, 0.2), "left": Vector3(1.7, 2.6, 0.3), "hat": 0.7, "flare": 1.0, "open": 0.1},
	# The cage has him in the end.
	"fall0": {"bend": [-22, -30, -20], "step": -0.3, "right": Vector3(-1.9, 2.9, -0.2), "left": Vector3(1.9, 2.9, -0.1), "bare": true, "flyhat": Vector3(0.5, 4.3, -0.6), "open": 0.1, "gape": 0.4, "flare": 1.0},
	"fall1": {"bend": [-58, -74, -70], "kneel": true, "sink": -0.1, "right": Vector3(-1.9, 1.3, -0.4), "left": Vector3(1.9, 1.5, -0.2), "bare": true, "flyhat": Vector3(1.4, 3.4, 0.6), "open": 0.1, "gape": 1.3, "flare": 0.6},
	"fall2": {"bend": [-84, -88, -84], "kneel": true, "sink": 0.35, "right": Vector3(-1.9, 0.22, 0.1), "left": Vector3(2.0, 0.25, -0.1), "bare": true, "flyhat": Vector3(1.9, 1.1, 1.4), "open": 0.0, "burst": true, "loose": 0.5},
	"fall3": {"bend": [-86, -90, -86], "kneel": true, "sink": 0.42, "right": Vector3(-1.9, 0.18, 0.1), "left": Vector3(2.0, 0.18, -0.1), "bare": true, "flyhat": Vector3(1.7, 0.10, 1.7), "open": 0.0, "burst": true, "loose": 1.0},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var two := posmod(beat / 2, 2)
	match action:
		"walk", "walk_in":
			if stride <= 0.12:
				return [_stood(beat), 0.0, 1.0]
			return ["walk%d" % posmod(beat / 2, 4), 0.0, 1.0]
		"entrance":
			return ["walk1" if t < 0.12 else "lift0" if t < 0.36 else "lift1" if t < 0.72 else _swung(beat), 0.0, 0.55 if t > 0.12 else 1.0]
		"whistle":
			# A breath, two blasts of different sizes, and the dogs sent.
			return ["breath" if t < 0.18 else "whistle1" if t < 0.42 else "whistle0" if t < 0.62 else "point", 0.0, 0.8]
		"bait", "fling":
			# Fished out, cocked back and held, lobbed, and the arm after it.
			if t < 0.28:
				return ["fish", 0.0, 1.0]
			if t < 0.70:
				return ["cock%d" % two, 0.0, 1.0]
			return ["lob" if t < 0.80 else "lobbed", 0.0, 1.0]
		"taunt", "fling_rest":
			return [_swung(beat), 0.0, 0.55]
		"rage":
			# Down and round away from it; wound up in two steps, the jaws bigger
			# at each; the hips go; the strike on its last frames.
			if t < 0.30:
				return ["gather" if t < 0.14 else "gather1", 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.95, 1.03) if t >= 0.14 else Vector3.ONE]
			if t < 0.78:
				return [("wind0" if t < 0.55 else "wind1") + ("b" if two else ""), 0.0, 1.0, 0.0, 0.0, Vector3(0.98, 1.04, 0.98) if t >= 0.55 else Vector3.ONE]
			return ["unwind" if t < 0.90 else "slam", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.94, 1.05) if t >= 0.90 else Vector3.ONE]
		"rage_rest":
			# The strike held, one overshoot, the jaws stuck in the stones and
			# wrenched loose in two pulls, and the cage hitched up.
			if t < 0.12:
				return ["slam", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.94, 1.05)]
			if t < 0.26:
				return ["slam1", 0.0, 1.0]
			if t < 0.78:
				return ["tug0" if t < 0.44 or (t >= 0.62) else "tug1", 0.0, 1.0]
			return ["stand2", 0.0, 0.6]
		"shrug":
			return ["spent2" if t < 0.3 else "flinch" if t < 0.6 else "stand2", 0.0, 0.35]
		"ward":
			if since < 0.5:
				return ["wset", 0.0, 0.35]
			return [["ward0", "ward1", "ward0", "ward2"][posmod(beat / 3, 4)], 0.0, 0.35]
		"exhausted":
			return ["spent%d" % [0, 1, 2, 1][posmod(beat / 5, 4)], 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.22 else "fall1" if t < 0.42 else "fall2" if t < 0.68 else "fall3", 0.0, 0.4]
	return [_stood(beat), 0.0, 1.0]


## Stood: leaning on the pole, now and then his nose to the stones, now and then
## the cage hitched up on his back.
static func _stood(beat: int) -> String:
	var b := posmod(beat, 30)
	return "stand1" if b >= 14 and b < 22 else "stand2" if b >= 26 else "stand0"


## The rat on its tail, swung like a censer, back and forth.
static func _swung(beat: int) -> String:
	return ["taunt2", "taunt0", "taunt1", "taunt3", "taunt1", "taunt0"][posmod(beat / 2, 6)]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (0.72 if kneel else 1.28) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), float(p.get("fore", 0.0)))
	var pts: Array = Knife.spine(hip, [0.72, 0.74, 0.46], p.bend)
	var hem := hip + Vector3(0, -minf(0.82 if kneel else 0.62, hip.y - 0.06), -0.12)
	var h := Knife.Hide.new([hem] + pts, [Vector2(1.10, 1.0), Vector2(0.74, 0.70), Vector2(1.06, 0.88), Vector2(1.02, 0.80), Vector2(0.36, 0.34)], deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			var low := clampf(1.4 - u, 0.0, 1.0)
			return 1.0 + low * (0.12 * cos(a * 6.0 + 0.3) + 0.07 * cos(a * 9.0 + 1.0)) + 0.03 * cos(a * 3.0 + u * 2.0))
	k.skin(k.dark, h, 20, INK)
	var down := Vector3.DOWN if not kneel else Vector3(0, -0.2, 0)
	k.rags(k.dark, h, 0.06, [[0.35, 0.2, 0.28], [0.9, 0.18, 0.50], [1.45, 0.22, 0.20], [2.05, 0.2, 0.44], [2.65, 0.2, 0.62], [3.2, 0.2, 0.30], [3.85, 0.2, 0.52], [4.4, 0.22, 0.24], [5.0, 0.2, 0.46], [5.6, 0.2, 0.30]], INK, 0.3, down)
	# Pelts of the catch, hung by the tail along the hem.
	for c: Array in [[5.35, 0.95, 0.80]]:
		_pelt(k, h, c[0], c[1], c[2])
	for c: Array in [[0.12, 1.1, 1.25, 1.2, 0.16], [0.10, 4.75, 1.1, 4.85, 0.17], [2.6, 0.45, 1.3, 0.28, 0.13]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	k.rags(k.dark, h, 2.95, [[0.5, 0.26, 0.40], [1.1, 0.3, 0.62], [1.75, 0.32, 0.5], [2.4, 0.3, 0.7], [3.9, 0.3, 0.66], [4.5, 0.32, 0.5], [5.2, 0.3, 0.6], [5.8, 0.26, 0.42]], INK, 0.75)
	# A rope for a belt, knotted; the iron he sets hung on it.
	var rope := []
	for i in 13:
		rope.append(h.at(1.02 + 0.05 * sin(i * 1.7), -2.2 + 4.4 * i / 12.0, 0.06))
	k.pale.tube(rope, Knife.taper(0.10, 0.10, 13, 0.03), BONE, 5)
	k.whip(k.pale, [h.at(1.0, 0.3, 0.12), h.at(0.6, 0.36, 0.22), h.at(0.2, 0.28, 0.26)], 0.11, 0.06, TRIM, 4)
	_legs(k, p, hip, kneel)
	_cage(k, h, p)
	_head(k, h, pts, p)
	_arms(k, h, p)
	if p.has("smear"):
		_smear(k, p.smear)
	return k


## The sweep's path cut into the stones round him, behind the jaws: a curved
## stroke that fattens where they went fastest and thins to nothing at its start.
static func _smear(k: Knife, span: Array) -> void:
	var path := []
	var widths := []
	for i in 9:
		var u := i / 8.0
		var a := deg_to_rad(lerpf(float(span[0]), float(span[1]), u))
		var r := 3.55 + 0.35 * sin(u * 2.6) + float([0.0, 0.08, -0.05, 0.1, -0.02, 0.06, -0.08, 0.04, 0.0][i])
		path.append(Vector3(sin(a) * r, 0.08 + 0.03 * u, cos(a) * r))
		widths.append(0.02 + 0.58 * pow(u, 1.3) * (1.0 - 0.15 * float(i % 2)))
	k.strap(k.dark, path, widths, 0.06, Vector3.UP, INK)
	for c: Array in [[2, 0.32, 0.06], [4, -0.36, 0.09], [6, 0.2, 0.05]]:
		var i: int = c[0]
		var along: Vector3 = (path[i + 1] - path[i - 1]).normalized()
		var across := along.cross(Vector3.UP).normalized()
		var at: Vector3 = path[i] + Vector3.UP * 0.07 + across * float(widths[i]) * float(c[1])
		var end: Vector3 = path[i + 2] + Vector3.UP * 0.07 + across * float(widths[i + 2]) * float(c[1])
		k.sliver(at - along * 0.25, end, float(c[2]), Vector3.UP)


static func _pelt(k: Knife, h: Knife.Hide, a: float, u: float, long: float) -> void:
	var top := h.at(u, a, 0.06)
	var out := h.out(u, a)
	var low := top + Vector3.DOWN * long + out * 0.16
	var across := out.cross(Vector3.UP).normalized()
	k.pale.tube([top, top + Vector3.DOWN * 0.22 + out * 0.08], [0.03, 0.03], LINEN, 4)
	var at := top + Vector3.DOWN * 0.2 + out * 0.10
	k.strap(k.dark, [at, at.lerp(low, 0.35), at.lerp(low, 0.75), low], [0.08, 0.27, 0.22, 0.04], 0.12, out, INK)
	for s: float in [-1.0, 1.0]:
		k.dark.tube([at.lerp(low, 0.3) + across * s * 0.14, at.lerp(low, 0.3) + across * s * 0.34 + Vector3.DOWN * 0.10], [0.05, 0.02], INK, 4)
	k.sliver(at.lerp(low, 0.15) + out * 0.08 - across * 0.06, at.lerp(low, 0.85) + out * 0.08 - across * 0.02, 0.085, out)


static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool) -> void:
	var step: float = p.get("step", 0.15)
	var wide: float = p.get("wide", 0.0)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.40, -0.25, 0.0)
		if kneel:
			var knee := Vector3(s * 0.62, 0.26, hip.z + 0.55)
			k.dark.tube([top, knee, knee + Vector3(0, -0.06, -0.3), Vector3(s * 0.66, 0.16, hip.z - 0.75)], [0.34, 0.30, 0.24, 0.15], INK, 7)
			continue
		var foot := Vector3(s * (0.48 + wide), 0.13, hip.z * 0.5 + step * s * 0.95)
		var knee := Knife.joint(top, foot, 0.62, 0.62, Vector3(s * 0.4, 0, 1))
		k.dark.tube([top, knee, knee.lerp(foot, 0.5), foot], [0.34, 0.25, 0.24, 0.17], INK, 7)
		# Boots too large for him, the toes turned up.
		k.dark.tube([foot + Vector3(0, 0.0, -0.22), foot + Vector3(0, 0.03, 0.05), foot + Vector3(s * 0.10, 0.0, 0.40), foot + Vector3(s * 0.14, 0.14, 0.62)], [0.16, 0.22, 0.19, 0.05], INK, 7)
		k.sliver(foot + Vector3(s * 0.05, 0.22, 0.0), foot + Vector3(s * 0.12, 0.20, 0.48), 0.05, Vector3.UP)


## The cage on his back: bars of bone on the dark, and what looks out of it is
## still yours.
static func _cage(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(2.4)
	var mid := h.at(2.5, PI, 0.0) - f.z * 0.49 + f.y * 0.52 - f.x * 0.29
	# It swings a beat behind his step: tipped back as his heel lands, over him as he rises.
	var lag := deg_to_rad(float(p.get("lag", 0.0)))
	mid += f.y * absf(lag) * 0.35 + f.z * lag * 0.45
	var b := Basis(f.x, f.y, f.z) * Basis(Vector3.BACK, -0.31) * Basis(Vector3.RIGHT, -0.10 + lag)
	if p.get("burst", false):
		# Laid open under him.
		mid = Vector3(0.1, 0.45, -1.55)
		b = Basis(Vector3.UP, 0.2) * Basis(Vector3.RIGHT, -1.45)
	var half := Vector3(1.00, 1.09, 0.70)
	k.dark.box(mid, half * 1.86, b, INK)
	# Posts and rails, not one of them square.
	var corner := func(x: float, y: float, z: float) -> Vector3: return mid + b * (Vector3(x, y, z) * half + Vector3(0.05 * y, 0.04 * z, 0.05 * x))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.dark.tube([corner.call(x, -1.1, z), corner.call(x, 1.16 + 0.1 * x * z, z)], [0.11, 0.10], INK, 5)
		for y: float in [-1.0, 1.0]:
			k.dark.tube([corner.call(x, y, -1.08), corner.call(x, y, 1.08)], [0.10, 0.10], INK, 5)
	for z: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			k.dark.tube([corner.call(-1.08, y, z), corner.call(1.08, y, z)], [0.11, 0.10], INK, 5)
	# The bars: four a side, one bent, one gone. Only the trap carries the enemy ink.
	var rows := [-0.64, -0.20, 0.22, 0.66]
	for face: Array in [[Vector3(0, 1.04, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)], [Vector3(0, 0, -1.04), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(1.04, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], [Vector3(-1.04, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], [Vector3(0, 0, 1.04), Vector3(1, 0, 0), Vector3(0, 1, 0)]]:
		for i in 4:
			if (face[0] as Vector3).y > 0.5 and i == 2 or (face[0] as Vector3).x < -0.5 and i == 1:
				continue
			var o: Vector3 = face[0] + face[1] * rows[i]
			var up: Vector3 = face[2]
			var wob: Vector3 = face[1] * [0.0, 0.05, -0.04, 0.09][i] + face[0] * 0.06
			k.pale.tube([mid + b * ((o - up * 0.94) * half), mid + b * ((o + wob) * half), mid + b * ((o + up * 0.94) * half)], [0.115, 0.125, 0.11], BONE, 5)
	# Eyes between them, where you would look in.
	for e: Array in [[-0.50, 1.02, 0.35], [0.18, 1.02, -0.28], [0.52, 1.02, 0.42], [-0.16, -0.2, -1.02]]:
		var at := mid + b * (Vector3(e[0], e[1], e[2]) * half)
		var out: Vector3 = (b.y if absf(e[1]) > 1.0 else -b.z)
		for s: float in [-0.10, 0.10]:
			k.marks.gem(at + b.x * s + out * 0.02, (out + Vector3.UP * 0.2).normalized(), 0.055, RED)
	# Tails hang through the floor of it.
	for c: Array in [[0.1, 1.35, -0.25]]:
		k.tail(k.pale, mid + b * (Vector3(c[0], -1.0, -0.7) * half), (-b.z * 0.6 + Vector3.DOWN * 0.8).normalized(), c[1], c[2], LINEN, 0.07, 0.4)
	var gape: float = p.get("gape", 0.0) + (1.6 if p.get("burst", false) else 0.0)
	if gape > 0.0:
		# The lid, hanging open.
		var hinge := mid + b * (Vector3(0, 1.0, -1.0) * half)
		var lid := b * Basis(Vector3.RIGHT, gape)
		for i in 4:
			k.pale.tube([hinge + lid * Vector3(rows[i] * half.x, 0, 0), hinge + lid * Vector3(rows[i] * half.x, 0, half.z * 2.0)], [0.11, 0.10], BONE, 5)
		for z: float in [0.0, 1.0]:
			k.dark.tube([hinge + lid * Vector3(-half.x, 0, z * half.z * 2.0), hinge + lid * Vector3(half.x, 0, z * half.z * 2.0)], [0.09, 0.09], INK, 5)
	# The straps that bend him.
	if not p.get("burst", false):
		for s: float in [-1.0, 1.0]:
			k.whip(k.pale, [mid + b * (Vector3(s * 0.6, 0.7, 1.0) * half), h.at(3.0, s * 0.75, 0.10), h.at(2.2, s * 0.62, 0.10), h.at(1.5, s * 0.95, 0.06)], 0.105, 0.08, BONE, 4)
	if p.has("loose"):
		# They are out.
		var far: float = p.loose
		for c: Array in [[2.4, 1.4, 0.5], [3.5, 1.9, 0.46], [0.7, 1.7, 0.42], [5.2, 1.3, 0.5]]:
			var out := Vector3(cos(c[0]), 0.0, sin(c[0]))
			var at := mid * Vector3(1, 0, 1) + out * float(c[1]) * (0.6 + far) + Vector3.UP * 0.22
			k.rat(k.dark, at, out, c[2])
			k.tail(k.pale, at - out * 0.4, -out, 0.6, 0.4, LINEN, 0.05, 0.2)


## A slouched hat pulled into a hood, its hem hanging over his eyes. Two cuts for
## eyes, or a skull when it is gone.
static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var f := h.turn(4.0)
	var neck: Vector3 = pts[3]
	var bare: bool = p.get("bare", false)
	# Whatever the neck does the face is tipped a third of the way to the page.
	var face := (f.z * 0.75 + f.y * 0.5 + Vector3.UP * 0.15).normalized()
	if f.y.y > 0.8:
		face = (f.z + Vector3.UP * 0.25).normalized()
	var up := (f.y * 0.9 + Vector3.UP * 0.5 - f.z * 0.2)
	if f.y.y < 0.3 and f.y.z > 0.0:
		up = (Vector3.UP * 0.9 + f.y * 0.25)
		face = (f.y * 0.8 + Vector3.DOWN * 0.15 + Vector3.UP * 0.2).normalized()
	up = (up - face * up.dot(face)).normalized()
	var left := up.cross(face)
	var mid := neck + up * 0.26 + face * 0.10
	k.dark.tube([neck - up * 0.12, mid - up * 0.10, mid + up * 0.16, mid + up * 0.38, mid + up * 0.46], [0.26, 0.36, 0.40, 0.28, 0.08], INK, 10)
	# A long nose, the one pale thing, and a jaw of stubs.
	k.pale.tube([mid + face * 0.28 + up * 0.10, mid + face * 0.52 - up * 0.02, mid + face * 0.74 - up * 0.16], [0.13, 0.12, 0.03], BONE, 6)
	k.slits(mid + face * 0.42 + up * 0.18, (face + up * 0.4).normalized(), left, 0.10, 0.36)
	if p.get("jaw", false):
		for i in 5:
			var x := (i - 2) * 0.09
			k.pale.tube([mid + face * 0.34 - up * 0.16 + left * x, mid + face * (0.42 - absf(x) * 0.5) - up * (0.22 + [0.08, 0.16, 0.05, 0.13, 0.07][i]) + left * x], [0.045, 0.015], BONE, 4)
	if bare:
		# Bald as bone, with the ring the hat left.
		k.pale.tube([mid + up * 0.12 - face * 0.05, mid + up * 0.30 - face * 0.05, mid + up * 0.46 - face * 0.06, mid + up * 0.52 - face * 0.06], [0.40, 0.38, 0.22, 0.03], BONE, 10)
		for c: Array in [[-0.22, 0.42, 0.1, 0.48], [0.10, 0.36, 0.30, 0.30]]:
			k.sliver(mid + left * float(c[0]) + up * float(c[1]) + face * 0.26, mid + left * float(c[2]) + up * float(c[3]) - face * 0.1, 0.045, (up + face * 0.5).normalized(), INK)
	var tip: float = p.get("hat", 0.0)
	var hat_at := mid + up * 0.30 - face * 0.55 * maxf(0.0, tip)
	tip *= 1.35
	var b := Basis(left, up, face) * Basis(Vector3.RIGHT, -tip)
	if bare:
		if p.has("flyhat"):
			hat_at = p.flyhat
			b = Basis(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, 0.9 - 0.8 * float(hat_at.y < 0.5)) * Basis(Vector3.BACK, 0.5 if hat_at.y > 0.5 else 0.0)
		else:
			hat_at = Vector3(1.55, 0.14, 0.75)
			b = Basis(Vector3.UP, 0.5)
	_hat(k, hat_at, b, float(p.get("flare", 0.0)))


static func _hat(k: Knife, at: Vector3, b: Basis, flare: float) -> void:
	# Ruined hood of felt. A projecting, uneven brow and the point folded
	# back against the cage. A few hanging ties whip up when his head turns.
	var hood := Knife.Hide.new([at - b.y * 0.18, at + b.y * 0.04, at + b * Vector3(-0.02, 0.38, -0.07),
		at + b * Vector3(0.13, 0.75, -0.27), at + b * Vector3(0.29, 0.67, -0.74)],
		[Vector2(0.91, 0.80), Vector2(0.85, 0.81), Vector2(0.69, 0.58), Vector2(0.39, 0.31), Vector2(0.06, 0.09)], 0.16, 3, Callable(), b.z)
	k.skin(k.dark, hood, 12, INK)
	k.gouge(hood, Vector2(0.09, -1.74), Vector2(0.82, 0.60), 0.083, BONE, -0.09)
	k.gouge(hood, Vector2(1.37, -1.58), Vector2(3.13, -0.16), 0.095, BONE, 0.30)
	k.gouge(hood, Vector2(1.56, -1.67), Vector2(2.40, -1.25), 0.034)
	k.gouge(hood, Vector2(2.81, 0.17), Vector2(1.06, 1.31), 0.055)
	for c: Array in [[-2.02, 1.35, 0.19], [-1.25, 0.82, -0.25], [1.01, 1.56, 0.12], [1.33, 1.07, -0.16], [1.87, 0.87, 0.24]]:
		var root := hood.at(0.51, c[0])
		var out := hood.out(0.51, c[0])
		var edge := root + out * 0.16 - b.y * 0.36
		var point := root + out * (0.25 + flare) + b.z * float(c[2]) - Vector3.UP * float(c[1]) * (1.0 - flare * 0.57)
		point.y = maxf(0.09, point.y)
		k.dark.tube([root, edge, point], [0.19, 0.14, 0.012], INK, 6)
		k.sliver(edge + out * 0.15, point, 0.049, out)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(2.6)
	var pole: Vector3 = (p.get("pole", Vector3.UP) as Vector3).normalized()
	var has := p.has("pole")
	var right: Vector3 = p.right
	var left: Vector3 = p.get("left", Vector3.ZERO)
	var reach := -1.0
	if p.has("jaws"):
		# The jaws are put where they bite; the pole runs from his fist to them.
		var to: Vector3 = p.jaws - right
		pole = to.normalized()
		reach = to.length()
	if p.has("off"):
		left = right + pole * float(p.off)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to := right if s == 0 else left
		var from := h.at(2.75, side * PI * 0.5, -0.20)
		var bend := (f.x * side + Vector3.DOWN * 0.4 - f.z * 0.6).normalized()
		if to.y > from.y + 0.3:
			bend = (f.x * side * 1.3 + Vector3.DOWN * 0.2).normalized()
		var elbow := k.limb(k.dark, from, to, Vector2(1.06, 1.06), bend, [0.34, 0.25, 0.20, 0.27, 0.24], INK, 8)
		var way := (to - elbow).normalized()
		var up := (Vector3.UP - way * way.y).normalized()
		# A cuff in rags.
		for i in 5:
			var a := TAU * (i + 0.3 * (i % 2)) / 5.0
			var o := way.cross(up) * cos(a) + up * sin(a)
			var root := to - way * 0.10 + o * 0.20
			var across := o.cross(way) * 0.12
			k.dark.tri(root - across, root + across, root + way * [0.26, 0.14, 0.34, 0.18, 0.28][i] + o * 0.12 + Vector3.DOWN * 0.10, INK, to)
		if has and (s == 0 or p.has("off")):
			var fingers := pole.cross(way)
			k.hand(k.pale, to - fingers.normalized() * 0.10 + way * 0.08, fingers if fingers.length_squared() > 0.1 else Vector3.RIGHT, way, 0.62, 1.0, LINEN, 0.05, side)
		else:
			var whistles: bool = absf(to.x) < 0.4 and to.y > 2.0
			k.hand(k.pale, to, way if not whistles else Vector3(-0.2, 0.75, -0.4), up, 0.74, 0.95 if p.has("catch") or whistles else float(p.get("open", 0.5)), LINEN, 0.5, side)
	if p.has("catch"):
		# One of yours, held up by the tail, kicking.
		var swing: float = p.catch
		var at := left + Vector3(swing * 0.5, -1.05, 0.15)
		k.whip(k.pale, [left + Vector3(0, 0.25, 0), left + Vector3(0.02, -0.3, 0.08), at + Vector3(0, 0.42, 0)], 0.05, 0.07, BONE, 5)
		k.dark.tube([at + Vector3(0, 0.46, 0), at + Vector3(0, 0.25, 0.02), at + Vector3(swing * 0.2, -0.10, 0.05)], [0.07, 0.24, 0.20], INK, 8)
		k.rat(k.dark, at + Vector3(swing * 0.25, -0.26, 0.10), Vector3(swing, -0.55, 0.75).normalized(), 0.40)
		for c: Array in [[-0.25, 0.1], [0.25, 0.2], [-0.2, -0.15], [0.22, -0.1]]:
			k.dark.tube([at + Vector3(float(c[0]) * 0.5, c[1], 0.1), at + Vector3(float(c[0]) * 1.5 + swing * 0.2, float(c[1]) - 0.18, 0.24)], [0.07, 0.03], INK, 4)
	if p.has("trap"):
		_trap(k, left + Vector3(0.05, 0.30, -0.10) * float(p.trap), Vector3(0.15, 0.85, 0.5).normalized(), float(p.trap))
	if has:
		_pole(k, right, pole, p, reach)
	elif p.get("dropped", false):
		_pole(k, Vector3(-1.7, 0.14, 0.2), Vector3(-0.45, 0.02, 0.9).normalized(), p)


## A gin trap held up, half again its size: two iron jaws sprung open on a plate,
## their teeth in the enemy ink.
static func _trap(k: Knife, at: Vector3, up: Vector3, size: float) -> void:
	var side := up.cross(Vector3(0.3, 0.1, 1.0)).normalized()
	var face := side.cross(up).normalized()
	var r := 0.34 * size
	var base := at - up * r * 0.2
	k.dark.tube([base - side * r * 0.9, base - up * r * 0.05, base + side * r * 0.9], [0.07 * size, 0.10 * size, 0.06 * size], INK, 6)
	for s: float in [-1.0, 1.0]:
		var path := []
		var lift := (up * 0.55 + face * s * 0.85).normalized()
		for i in 7:
			var a := PI * i / 6.0
			path.append(base + side * cos(a) * r * 0.95 + lift * sin(a) * r * (1.0 + 0.06 * float(i % 2)))
		k.dark.tube(path, [0.05, 0.07, 0.075, 0.08, 0.07, 0.07, 0.05], INK, 5)
		for i in range(1, 6):
			var root: Vector3 = path[i]
			k.pale.tube([root, root.lerp(at, [0.28, 0.18, 0.34, 0.2, 0.26][i - 1])], [0.05 * size, 0.01], TRIM, 4)
	k.sliver(base - side * r * 0.6 + up * r * 0.08, base + side * r * 0.55 + up * r * 0.04, 0.05 * size, face)


## The catching pole: as long as two of him, with iron jaws at the end of it.
## On the sweep the jaws grow (`blow`) and gape (`open_jaws`) until they could
## reach the edge of their mark; `reach` is how far from his fist they bite.
static func _pole(k: Knife, at: Vector3, way: Vector3, p: Dictionary, reach := -1.0) -> void:
	var lantern: bool = p.get("lantern", false)
	var blow: float = p.get("blow", 1.0)
	var long := 1.95 if reach < 0.0 else maxf(0.5, reach - 1.05 * blow)
	var butt := at - way * (2.0 if lantern else 1.0)
	if lantern:
		butt.y = maxf(0.0, butt.y)
	var tip := at + way * (1.5 if lantern else long)
	var bow := Vector3(0.03, 0.02, 0) + Vector3.UP * 0.06 * (blow - 1.0)
	k.dark.tube([butt, butt.lerp(tip, 0.4) + bow, tip], [0.085, 0.10 + 0.012 * (blow - 1.0), 0.08 + 0.03 * (blow - 1.0)], INK, 6)
	for u: float in [0.30, 0.36, 0.66]:
		k.pale.tube([butt.lerp(tip, u), butt.lerp(tip, u + 0.025)], [0.14, 0.14], TRIM, 6)
	if lantern:
		# Held over the square: red in the dark, with a heart of bone.
		var swing: float = p.get("swing", 0.0)
		var lamp := tip + Vector3(-0.30 + swing * 0.9, -0.35 + absf(swing) * 0.25, 0.25 - swing * 0.2)
		k.whip(k.dark, [tip - way * 0.1, tip + way * 0.28 + Vector3(-0.15, 0, 0.1), lamp + Vector3.UP * 0.55], 0.08, 0.04, INK, 5)
		k.dark.tube([lamp + Vector3.UP * 0.66, lamp + Vector3.UP * 0.46, lamp + Vector3.UP * 0.36], [0.04, 0.30, 0.42], INK, 7)
		k.dark.tube([lamp + Vector3.DOWN * 0.44, lamp + Vector3.DOWN * 0.30], [0.40, 0.40], INK, 7)
		for i in 5:
			var a := TAU * (i + 0.4) / 5.0
			k.dark.tube([lamp + Vector3(cos(a) * 0.35, -0.34, sin(a) * 0.35), lamp + Vector3(cos(a) * 0.35, 0.42, sin(a) * 0.35)], [0.05, 0.05], INK, 4)
		k.pale.tube([lamp + Vector3.DOWN * 0.30, lamp + Vector3.DOWN * 0.10, lamp + Vector3.UP * 0.14, lamp + Vector3(0.05, 0.42, 0)], [0.10, 0.26, 0.17, 0.01], RED, 6)
		k.sliver(lamp + Vector3(0, -0.24, 0.28), lamp + Vector3(0.02, 0.18, 0.22), 0.11, Vector3.BACK)
		return
	var side := way.cross(Vector3(0.0, 0.8, 0.65)).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	var gape := 0.04 if p.get("shut", false) else 0.98 * float(p.get("open_jaws", 1.0))
	var fat := sqrt(blow)
	for s: float in [-1.0, 1.0]:
		var path := []
		for i in 6:
			var u := i / 5.0
			path.append(tip + (way * (0.10 + 0.95 * u) + side * s * (sin(u * PI * 0.84) * 0.39 + gape * u * 0.55)) * blow)
		k.dark.tube(path, [0.13 * fat, 0.14 * fat, 0.135 * fat, 0.12 * fat, 0.11 * fat, 0.05], TRIM, 6)
		for i in 4:
			var root: Vector3 = path[i + 1]
			k.pale.tube([root - side * s * 0.04 * blow, root - (side * s * [0.24, 0.14, 0.33, 0.24][i] - way * 0.08) * blow], [0.15 * fat, 0.015], TRIM, 4)
	k.dark.tube([tip - way * 0.05, tip + way * 0.16 * blow], [0.16 * fat, 0.18 * fat], INK, 7)
	if p.get("bite", false):
		# Shut on the stones and into them: the setts heaved up round the iron.
		var bit := tip + way * 1.0 * blow
		bit.y = 0.06
		var flat := Vector3(way.x, 0, way.z).normalized()
		var by := flat.cross(Vector3.UP)
		for c: Array in [[0.0, 1.0, 0.42, 0.30], [1.4, 0.8, 0.36, 0.22], [2.5, 1.15, 0.30, 0.34], [3.6, 0.9, 0.40, 0.18], [4.7, 1.25, 0.26, 0.26], [5.6, 0.85, 0.34, 0.28]]:
			var o: Vector3 = flat * cos(c[0]) + by * sin(c[0])
			var sett: Vector3 = bit + o * float(c[1]) * blow * 0.55
			var w: Vector3 = o.cross(Vector3.UP) * float(c[2]) * 0.5
			k.dark.tri(sett - w, sett + w + Vector3.UP * float(c[3]), sett + o * float(c[2]) + Vector3.UP * float(c[3]) * 0.6, INK, bit)
		# Cracks run out from it, each with a kink.
		for c: Array in [[0.6, 1.05, 0.18], [2.0, 0.8, -0.14], [3.3, 1.15, 0.12], [4.4, 0.75, -0.2], [5.3, 0.95, 0.16]]:
			var o: Vector3 = flat * cos(c[0]) + by * sin(c[0])
			var a := bit + o * 0.35 * blow + Vector3.UP * 0.04
			var m := bit + o * float(c[1]) * 0.6 * blow + o.cross(Vector3.UP) * float(c[2]) + Vector3.UP * 0.04
			k.sliver(a, m, 0.05, Vector3.UP)
			k.sliver(m, m + (o * 0.9 - o.cross(Vector3.UP) * float(c[2]) * 1.6).normalized() * float(c[1]) * 0.45 * blow, 0.035, Vector3.UP)
