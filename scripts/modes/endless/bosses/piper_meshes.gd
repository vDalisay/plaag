extends RefCounted
## The Piper travels on one toe. His feet plant for the note and only the
## sickle of his feather keeps dancing. Right is -X, forward +Z, in metres.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const BONE_FAR := Knife.BONE_FAR
const RIM := 0.10
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"breath0": false, "breath0b": false, "breath1": false, "breath1b": false, "blast": true, "note1": true, "note2": true, "note3": true, "chord_breath": false, "chord_breathb": false, "chord_blast0": true, "chord_blast1": true, "chord_blast2": true}
## Eight, as the gallery's places beside the townsfolk are eight (gallery.gd `_beside`).
const SHOWN := ["walk0", "breath1", "blast", "note3", "reel_hold1", "spent0", "leap_air1", "curtsy1"]
## Actions whose first drawing is a contact (figure.gd, once the Town's behaviour
## reads it), and those a bite cannot shake.
const BLOWS := ["ward_blow", "reel_rest", "leap_rest", "chord_rest"]
const BRACED := ["ward_blow", "reel", "leap"]

## bend and sway: loin, waist, chest, neck. rf, lf: his feet. pipe: where it runs
## from his mouth; carry: he holds it in this hand instead, along `pipe`. fat: how
## full the bell is; bell and long: the bell and the pipe drawn bigger than life.
const POSES := {
	"walk0": {"hip": Vector3(0.10, 1.95, 0), "bend": [-14, -10, 22, 44], "sway": [-12, 10, 16, 6], "rf": Vector3(-0.55, 1.05, 0.95), "lf": Vector3(0.12, 0.06, -0.10), "pipe": Vector3(-0.58, -0.62, 0.55), "fly": 0.1},
	"walk1": {"hip": Vector3(0.0, 2.10, 0.1), "bend": [-18, -18, 10, 36], "sway": [6, -6, -8, 0], "rf": Vector3(-0.30, 0.30, 0.75), "lf": Vector3(0.25, 0.05, -0.65), "pipe": Vector3(-0.30, -0.66, 0.65), "fly": 0.6},
	"walk2": {"hip": Vector3(-0.10, 1.95, 0), "bend": [-14, -10, 22, 44], "sway": [12, -10, -16, -6], "rf": Vector3(-0.12, 0.06, -0.10), "lf": Vector3(0.55, 1.05, 0.95), "pipe": Vector3(0.58, -0.62, 0.55), "fly": 0.1},
	"walk3": {"hip": Vector3(0.0, 2.10, 0.1), "bend": [-18, -18, 10, 36], "sway": [-6, 6, 8, 0], "rf": Vector3(-0.25, 0.05, -0.65), "lf": Vector3(0.30, 0.30, 0.75), "pipe": Vector3(0.30, -0.66, 0.65), "fly": 0.6},
	# A bow over backwards, the pipe straight up, the feather on the stones.
	"arch": {"hip": Vector3(0.0, 2.05, 0.55), "bend": [-36, -62, -70, -52], "sway": [0, 4, 8, 0], "rf": Vector3(-0.42, 0.08, -0.25), "lf": Vector3(0.45, 0.06, 0.55), "pipe": Vector3(0.25, 0.92, -0.35), "fly": 0.9},
	"spin0": {"hip": Vector3(0.05, 2.15, 0), "bend": [-6, -10, 4, 16], "sway": [14, -8, -18, -10], "twist": -60, "rf": Vector3(-0.05, 0.05, 0.0), "lf": Vector3(0.95, 1.25, -0.25), "pipe": Vector3(0.80, 0.30, 0.5), "fly": 1.0},
	"spin1": {"hip": Vector3(-0.05, 2.15, 0), "bend": [-6, -10, 4, 16], "sway": [-14, 8, 18, 10], "twist": 60, "rf": Vector3(-0.95, 1.25, -0.25), "lf": Vector3(0.05, 0.05, 0.0), "pipe": Vector3(-0.80, 0.30, 0.5), "fly": 1.0},
	# The note: the whole of him is swung round behind the bell of it.
	"note0": {"hip": Vector3(0.15, 1.85, -0.25), "bend": [-30, -40, -24, 4], "sway": [-10, -14, -10, 0], "twist": -20, "rf": Vector3(-0.65, 0.06, 0.35), "lf": Vector3(0.55, 0.70, 0.75), "pipe": Vector3(-0.92, 0.29, -0.10), "fly": 0.7, "fat": 0.2},
	# The breath, taken in two steps, the bell filling at each; then the blast,
	# the bell as wide as the lane, and it throws him back on his heel.
	"breath0": {"hip": Vector3(0, 1.92, -0.12), "bend": [-16, -22, -6, 18], "sway": [0, 0, 0, 0], "rf": Vector3(-0.74, 0.06, 0.78), "lf": Vector3(0.54, 0.06, -0.73), "pipe": Vector3(0, 0.50, 0.86), "fly": 1.05, "fat": 0.35, "bell": 1.2},
	"breath0b": {"hip": Vector3(0, 1.93, -0.13), "bend": [-17, -23, -7, 16], "sway": [2, -2, 2, 0], "rf": Vector3(-0.74, 0.06, 0.78), "lf": Vector3(0.54, 0.06, -0.73), "pipe": Vector3(0.03, 0.53, 0.85), "fly": 0.85, "fat": 0.38, "bell": 1.25},
	"breath1": {"hip": Vector3(0, 1.98, -0.22), "bend": [-24, -32, -14, 12], "sway": [0, 0, 0, 0], "rf": Vector3(-0.74, 0.06, 0.78), "lf": Vector3(0.54, 0.06, -0.73), "pipe": Vector3(0, 0.72, 0.69), "fly": 1.2, "fat": 0.55, "bell": 1.4, "long": 1.15},
	"breath1b": {"hip": Vector3(0, 2.0, -0.24), "bend": [-25, -34, -15, 10], "sway": [-2, 2, -2, 0], "rf": Vector3(-0.74, 0.06, 0.78), "lf": Vector3(0.54, 0.06, -0.73), "pipe": Vector3(-0.03, 0.75, 0.66), "fly": 1.0, "fat": 0.6, "bell": 1.45, "long": 1.18},
	"blast": {"hip": Vector3(0, 1.70, -0.45), "bend": [-6, 4, 26, 40], "sway": [0, 0, 0, 0], "rf": Vector3(-0.74, 0.06, 0.95), "lf": Vector3(0.54, 0.75, -0.95), "pipe": Vector3(0, -0.18, 1), "fly": 1.4, "fat": 1.0, "bell": 1.8, "long": 1.6},
	"note1": {"hip": Vector3(0, 1.80, 0), "bend": [4, 12, 31, 48], "sway": [0, 0, 0, 0], "rf": Vector3(-0.74, 0.06, 0.78), "lf": Vector3(0.54, 0.06, -0.73), "pipe": Vector3(0, -0.10, 1), "fly": 0.92, "fat": 0.24},
	"note2": {"hip": Vector3(0, 1.52, 0.30), "bend": [16, 32, 54, 68], "sway": [0, 0, 0, 0], "rf": Vector3(-0.74, 0.06, 0.78), "lf": Vector3(0.54, 0.06, -0.73), "pipe": Vector3(0, -0.28, 1), "fly": 0.26, "fat": 0.55},
	"note3": {"hip": Vector3(0, 1.61, 0.18), "bend": [12, 26, 46, 58], "sway": [0, 0, 0, 0], "rf": Vector3(-0.74, 0.06, 0.78), "lf": Vector3(0.54, 0.06, -0.73), "pipe": Vector3(0, -0.20, 1), "fly": 0.50, "fat": 0.40},
	# The curtsy, which is where he can be had.
	"curtsy0": {"hip": Vector3(0.0, 1.55, -0.10), "bend": [22, 34, 46, 60], "sway": [0, 4, 4, 0], "rf": Vector3(-0.35, 0.06, 0.55), "lf": Vector3(0.30, 0.10, -0.95), "pipe": Vector3(-0.75, -0.1, -0.45), "carry": "right", "right": Vector3(-1.9, 2.2, -0.2), "left": Vector3(1.7, 2.1, -0.4), "fly": 0.4},
	"curtsy1": {"hip": Vector3(0.0, 1.10, -0.25), "bend": [46, 68, 88, 108], "sway": [0, 4, 6, 0], "rf": Vector3(-0.40, 0.06, 0.95), "lf": Vector3(0.40, 0.10, -1.10), "pipe": Vector3(-0.75, 0.35, -0.55), "carry": "right", "right": Vector3(-2.0, 2.0, -0.6), "left": Vector3(1.9, 2.0, -0.7), "fly": 0.5},
	"curtsy2": {"hip": Vector3(0.0, 1.02, -0.25), "bend": [52, 76, 96, 116], "sway": [0, 4, 6, 0], "rf": Vector3(-0.40, 0.06, 0.95), "lf": Vector3(0.40, 0.10, -1.10), "pipe": Vector3(-0.75, 0.25, -0.55), "carry": "right", "right": Vector3(-2.0, 1.8, -0.6), "left": Vector3(1.9, 1.8, -0.7), "fly": 0.3},
	# The chord: a long breath with the bell filling, then three blasts, each on its
	# own arc (the drawing turns him to it), the bell bigger and the legs changed at
	# each; then bent double with no breath left, the pipe dragging.
	"chord_breath": {"hip": Vector3(0, 2.0, -0.26), "bend": [-28, -36, -18, 8], "sway": [0, 0, 0, 0], "rf": Vector3(-0.74, 0.06, 0.78), "lf": Vector3(0.54, 0.06, -0.73), "pipe": Vector3(0, 0.85, 0.5), "fly": 1.2, "fat": 0.7, "bell": 1.5, "long": 1.2},
	"chord_breathb": {"hip": Vector3(0, 2.02, -0.28), "bend": [-29, -38, -19, 6], "sway": [2, -2, 2, 0], "rf": Vector3(-0.74, 0.06, 0.78), "lf": Vector3(0.54, 0.06, -0.73), "pipe": Vector3(0.03, 0.87, 0.48), "fly": 1.0, "fat": 0.75, "bell": 1.55, "long": 1.22},
	"chord_blast0": {"hip": Vector3(0.1, 1.72, -0.4), "bend": [-6, 4, 24, 38], "sway": [-6, -4, -2, 0], "rf": Vector3(-0.8, 0.06, 0.9), "lf": Vector3(0.5, 0.7, -0.9), "pipe": Vector3(0, -0.18, 1), "fly": 1.3, "fat": 0.8, "bell": 1.5, "long": 1.4},
	"chord_blast1": {"hip": Vector3(-0.1, 1.72, -0.45), "bend": [-6, 6, 26, 40], "sway": [6, 4, 2, 0], "rf": Vector3(-0.5, 0.75, -0.9), "lf": Vector3(0.7, 0.06, 0.9), "pipe": Vector3(0, -0.18, 1), "fly": 1.4, "fat": 1.0, "bell": 1.8, "long": 1.6},
	"chord_blast2": {"hip": Vector3(0, 1.55, -0.5), "bend": [-10, 0, 22, 36], "sway": [0, 0, 0, 0], "rf": Vector3(-0.9, 0.06, 0.6), "lf": Vector3(0.9, 0.06, 0.5), "pipe": Vector3(0, -0.2, 1), "fly": 1.5, "fat": 1.0, "bell": 2.1, "long": 1.8},
	"chord_rest": {"hip": Vector3(0, 1.45, 0.1), "bend": [40, 66, 90, 110], "sway": [0, 4, 6, 0], "rf": Vector3(-0.6, 0.06, 0.5), "lf": Vector3(0.6, 0.06, -0.3), "pipe": Vector3(-0.3, -0.35, 0.9), "carry": "right", "right": Vector3(-1.3, 1.05, 0.8), "left": Vector3(0.6, 1.25, 0.65), "fly": 0.0},
	# The Ward's long song in three steps, the bell filling, and its blast straight up.
	"ward_tell0": {"hip": Vector3(0.0, 2.22, 0.1), "bend": [-16, -26, -20, -16], "sway": [-4, -8, 6, 4], "rf": Vector3(0.0, 0.05, 0.05), "lf": Vector3(0.6, 1.8, 0.6), "pipe": Vector3(-0.1, 0.95, -0.3), "fly": 1.0, "fat": 0.3, "bell": 1.1},
	"ward_tell1": {"hip": Vector3(0.0, 2.26, 0.1), "bend": [-20, -32, -26, -22], "sway": [4, 8, -6, -4], "twist": 10, "rf": Vector3(-0.6, 1.8, 0.6), "lf": Vector3(0.0, 0.05, 0.05), "pipe": Vector3(0.1, 0.95, -0.32), "fly": 1.2, "fat": 0.6, "bell": 1.3},
	"ward_tell2": {"hip": Vector3(0.0, 2.3, 0.08), "bend": [-24, -38, -30, -26], "sway": [-6, -10, 8, 6], "twist": -10, "rf": Vector3(0.0, 0.05, 0.05), "lf": Vector3(0.7, 1.95, 0.5), "pipe": Vector3(-0.08, 0.96, -0.28), "fly": 1.4, "fat": 0.9, "bell": 1.5, "long": 1.15},
	"ward_blast": {"hip": Vector3(0.0, 1.75, -0.2), "bend": [-8, -18, -22, -30], "sway": [0, 0, 0, 0], "rf": Vector3(-0.7, 0.06, 0.3), "lf": Vector3(0.6, 0.06, -0.4), "pipe": Vector3(0.0, 1.0, -0.1), "fly": 1.5, "fat": 1.0, "bell": 2.0, "long": 1.4},
	# The reel: wound the other way with a knee up, then on one toe with the pipe held
	# out to his side and drawn longer in two steps until the bell is over the frame;
	# round, the way it went cut square on the frame (piper.gd _sweep_square, not
	# in this drawing: it lies square to the street whichever way he faces); dizzy; down.
	"reel_coil": {"hip": Vector3(0.0, 2.1, 0.0), "bend": [-6, -8, 6, 20], "sway": [8, -4, -8, -4], "twist": 35, "rf": Vector3(-0.25, 1.15, 0.45), "lf": Vector3(0.05, 0.05, 0.0), "pipe": Vector3(0.9, 0.2, -0.3), "carry": "right", "right": Vector3(0.5, 2.5, 0.8), "left": Vector3(1.4, 2.3, -0.4), "long": 0.9, "fly": 0.8},
	"reel_hold0": {"hip": Vector3(0.05, 2.15, 0.0), "bend": [-8, -12, 2, 16], "sway": [-10, 8, 12, 6], "twist": -20, "rf": Vector3(-0.6, 1.2, -0.7), "lf": Vector3(0.0, 0.05, 0.0), "pipe": Vector3(-1.0, 0.06, 0.1), "carry": "right", "right": Vector3(-1.4, 2.5, 0.2), "left": Vector3(1.5, 3.0, 0.2), "long": 0.94, "bell": 1.3, "fat": 0.2, "fly": 1.0},
	"reel_hold0b": {"hip": Vector3(0.08, 2.14, 0.0), "bend": [-9, -13, 1, 15], "sway": [-12, 9, 13, 7], "twist": -22, "rf": Vector3(-0.62, 1.25, -0.72), "lf": Vector3(0.0, 0.05, 0.0), "pipe": Vector3(-1.0, 0.08, 0.08), "carry": "right", "right": Vector3(-1.42, 2.52, 0.18), "left": Vector3(1.48, 3.08, 0.25), "long": 0.95, "bell": 1.32, "fat": 0.22, "fly": 1.2},
	"reel_hold1": {"hip": Vector3(0.1, 2.12, 0.0), "bend": [-12, -16, -2, 12], "sway": [-14, 10, 14, 8], "twist": -30, "rf": Vector3(-0.7, 1.5, -0.85), "lf": Vector3(0.0, 0.05, 0.0), "pipe": Vector3(-1.0, 0.08, -0.05), "carry": "right", "right": Vector3(-1.5, 2.6, 0.1), "left": Vector3(1.6, 3.2, 0.3), "long": 1.17, "bell": 1.5, "fat": 0.3, "fly": 1.3},
	"reel_hold1b": {"hip": Vector3(0.14, 2.1, 0.0), "bend": [-13, -17, -3, 11], "sway": [-16, 11, 15, 9], "twist": -32, "rf": Vector3(-0.72, 1.55, -0.88), "lf": Vector3(0.0, 0.05, 0.0), "pipe": Vector3(-1.0, 0.1, -0.07), "carry": "right", "right": Vector3(-1.52, 2.62, 0.08), "left": Vector3(1.58, 3.26, 0.34), "long": 1.18, "bell": 1.52, "fat": 0.32, "fly": 1.5},
	"reel_spin": {"hip": Vector3(-0.05, 2.1, 0.0), "bend": [-6, -10, 4, 16], "sway": [14, -8, -18, -10], "twist": 50, "rf": Vector3(-0.05, 0.05, 0.0), "lf": Vector3(0.9, 1.3, -0.3), "pipe": Vector3(1.0, 0.02, -0.15), "carry": "right", "right": Vector3(0.9, 2.4, 0.3), "left": Vector3(-1.2, 2.9, -0.6), "long": 1.17, "bell": 1.5, "fat": 0.3, "fly": 1.5},
	"dizzy0": {"hip": Vector3(0.25, 1.8, 0.0), "bend": [6, 10, 20, 34], "sway": [20, 16, 10, 24], "rf": Vector3(0.3, 0.05, 0.2), "lf": Vector3(0.25, 0.05, -0.45), "pipe": Vector3(-0.4, -0.6, 0.6), "carry": "right", "right": Vector3(-1.4, 1.6, 0.5), "left": Vector3(1.5, 3.0, 0.2), "fly": 0.6},
	"dizzy1": {"hip": Vector3(-0.25, 1.75, 0.1), "bend": [10, 16, 26, 40], "sway": [-18, -14, -12, -20], "rf": Vector3(-0.45, 0.05, -0.3), "lf": Vector3(-0.2, 0.05, 0.35), "pipe": Vector3(0.3, -0.7, 0.6), "carry": "right", "right": Vector3(-0.6, 1.4, 0.9), "left": Vector3(1.6, 2.2, -0.4), "fly": 0.4},
	# The jeté: a deep plié with the pipe raised; split in the air (the drawing gives
	# the height); down on one toe with the other leg flung back, the stones split.
	"leap_plie": {"hip": Vector3(0.0, 1.25, 0.0), "bend": [10, 18, 30, 44], "sway": [0, 0, 0, 0], "rf": Vector3(-0.85, 0.06, 0.35), "lf": Vector3(0.85, 0.06, 0.35), "pipe": Vector3(-0.2, 0.95, 0.15), "carry": "right", "right": Vector3(-1.0, 3.0, 0.4), "left": Vector3(1.3, 2.0, 0.6), "fly": 0.2},
	"leap_air0": {"hip": Vector3(0.0, 2.05, 0.0), "bend": [-14, -18, 0, 20], "sway": [0, 4, 6, 0], "rf": Vector3(-1.45, 1.6, 0.7), "lf": Vector3(1.4, 1.75, -0.6), "pipe": Vector3(-0.3, 0.85, 0.4), "carry": "right", "right": Vector3(-1.4, 3.1, 0.6), "left": Vector3(1.7, 2.9, 0.0), "fly": 1.2},
	"leap_air1": {"hip": Vector3(0.0, 2.1, 0.0), "bend": [-20, -24, -6, 16], "sway": [0, -4, -6, 0], "rf": Vector3(-1.7, 2.05, 0.75), "lf": Vector3(1.65, 2.2, -0.7), "pipe": Vector3(-0.2, 0.9, 0.3), "carry": "right", "right": Vector3(-1.2, 3.6, 0.3), "left": Vector3(1.4, 3.5, 0.0), "fly": 1.5},
	"leap_land": {"hip": Vector3(0.0, 1.85, 0.25), "bend": [22, 32, 44, 56], "sway": [0, 0, 0, 0], "rf": Vector3(0.0, 0.05, 0.25), "lf": Vector3(0.25, 2.1, -1.45), "pipe": Vector3(-0.35, -0.15, 0.95), "carry": "right", "right": Vector3(-1.3, 2.4, 1.2), "left": Vector3(1.6, 2.6, -0.6), "fly": 1.3, "split": Vector3(0.0, 0.05, 0.4)},
	# Up out of the road: your rats still on him, then flung off as he springs.
	"shrug0": {"hip": Vector3(0.0, 1.1, -0.2), "bend": [20, 40, 60, 80], "sway": [0, 6, 10, 6], "rf": Vector3(-0.85, 0.06, 0.6), "lf": Vector3(0.75, 0.06, 0.4), "pipe": Vector3(-0.5, -0.6, 0.6), "carry": "right", "right": Vector3(-1.0, 1.2, 0.6), "left": Vector3(0.9, 1.3, 0.6), "fly": -0.2, "gnawers": 0.0},
	"shrug1": {"hip": Vector3(0.0, 2.15, 0.0), "bend": [-10, -14, 0, 16], "sway": [10, -6, -12, -6], "twist": -30, "rf": Vector3(-0.05, 0.05, 0.0), "lf": Vector3(0.9, 1.3, -0.3), "pipe": Vector3(-0.8, 0.35, 0.4), "carry": "right", "right": Vector3(-1.9, 3.0, 0.2), "left": Vector3(1.9, 3.1, 0.3), "fly": 1.2, "gnawers": 1.0},
	# Wards: the long song, on one toe, the pipe to heaven.
	"ward0": {"hip": Vector3(0.0, 2.20, 0.1), "bend": [-14, -24, -18, -14], "sway": [10, 8, -10, -6], "twist": -34, "rf": Vector3(0.0, 0.05, 0.05), "lf": Vector3(0.75, 1.75, 0.40), "pipe": Vector3(-0.62, 0.78, -0.20), "fly": 1.2, "fat": 0.3},
	"ward1": {"hip": Vector3(0.0, 2.28, 0.1), "bend": [-18, -30, -24, -20], "sway": [-4, -8, 6, 4], "twist": 0, "rf": Vector3(0.0, 0.05, 0.05), "lf": Vector3(0.55, 1.85, 0.75), "pipe": Vector3(-0.15, 0.92, -0.35), "fly": 1.2, "fat": 0.3},
	"ward2": {"hip": Vector3(0.0, 2.20, 0.1), "bend": [-14, -24, -18, -14], "sway": [-10, -8, 10, 6], "twist": 34, "rf": Vector3(-0.75, 1.75, 0.40), "lf": Vector3(0.0, 0.05, 0.05), "pipe": Vector3(0.62, 0.78, -0.20), "fly": 1.2, "fat": 0.3},
	"ward3": {"hip": Vector3(0.0, 2.28, 0.1), "bend": [-18, -30, -24, -20], "sway": [4, 8, -6, -4], "twist": 0, "rf": Vector3(-0.55, 1.85, 0.75), "lf": Vector3(0.0, 0.05, 0.05), "pipe": Vector3(0.15, 0.92, -0.35), "fly": 1.2, "fat": 0.3},
	# Spent: sat in the road with no breath, legs anyhow.
	"spent0": {"hip": Vector3(0.0, 0.42, -0.55), "bend": [8, 34, 66, 104], "sway": [0, 6, 14, 10], "rf": Vector3(-1.15, 0.14, 1.25), "lf": Vector3(1.05, 0.14, 1.35), "pipe": Vector3(1.0, 0.04, 0.15), "carry": "lap", "right": Vector3(-0.95, 0.75, 0.75), "left": Vector3(1.25, 0.22, 0.55), "fly": -0.6},
	"spent1": {"hip": Vector3(0.0, 0.42, -0.55), "bend": [4, 26, 56, 92], "sway": [0, 6, 14, 10], "rf": Vector3(-1.15, 0.14, 1.25), "lf": Vector3(1.05, 0.14, 1.35), "pipe": Vector3(1.0, 0.04, 0.15), "carry": "lap", "right": Vector3(-0.95, 0.75, 0.75), "left": Vector3(1.25, 0.22, 0.55), "fly": -0.6},
	"flinch": {"hip": Vector3(0.0, 1.95, 0.30), "bend": [-26, -46, -50, -30], "sway": [10, 16, 20, 20], "twist": 20, "rf": Vector3(-0.75, 0.85, 0.55), "lf": Vector3(0.30, 0.06, -0.15), "pipe": Vector3(-0.8, 0.5, 0.1), "carry": "right", "right": Vector3(-1.5, 3.1, 0.4), "left": Vector3(1.6, 3.3, 0.2), "fly": 1.1},
	"mock": {"hip": Vector3(0.0, 1.80, 0.0), "bend": [10, 22, 40, 62], "sway": [18, 22, 26, 34], "rf": Vector3(-0.55, 0.06, 0.30), "lf": Vector3(0.60, 0.55, 0.65), "pipe": Vector3(-0.35, 0.92, 0.1), "carry": "right", "right": Vector3(-1.75, 2.6, 0.4), "left": Vector3(1.35, 3.45, 1.0), "fly": 0.3},
	"mock1": {"hip": Vector3(0.0, 1.85, 0.0), "bend": [6, 14, 30, 50], "sway": [-18, -22, -24, -30], "rf": Vector3(-0.60, 0.55, 0.65), "lf": Vector3(0.55, 0.06, 0.30), "pipe": Vector3(-0.65, 0.75, 0.1), "carry": "right", "right": Vector3(-1.85, 2.9, 0.3), "left": Vector3(1.15, 3.2, 1.1), "fly": 0.6},
	# The pipe bursts and the strings are cut.
	"fall0": {"hip": Vector3(0.05, 2.25, 0.1), "bend": [-24, -44, -52, -40], "sway": [-12, -16, -12, 0], "twist": -50, "rf": Vector3(0.0, 0.06, 0.0), "lf": Vector3(1.0, 1.3, 0.4), "right": Vector3(-1.7, 4.0, 0.0), "left": Vector3(1.8, 3.6, 0.3), "burst": 0.5, "fly": 1.2},
	"fall1": {"hip": Vector3(-0.1, 1.25, 0.0), "bend": [10, -10, 46, 120], "sway": [26, -30, -20, 20], "twist": 40, "rf": Vector3(-0.85, 0.08, -0.35), "lf": Vector3(0.75, 0.08, 0.65), "right": Vector3(-1.7, 1.2, 0.3), "left": Vector3(1.4, 2.9, 0.0), "burst": 1.0, "fly": 0.8},
	"fall2": {"hip": Vector3(0.0, 0.62, -0.5), "bend": [56, 92, 112, 130], "sway": [16, -16, -20, 20], "rf": Vector3(-1.20, 0.10, 0.30), "lf": Vector3(1.15, 0.10, -0.20), "right": Vector3(-1.5, 0.15, 1.6), "left": Vector3(1.6, 0.4, 0.9), "burst": 1.4, "fly": 0.5},
	"fall3": {"hip": Vector3(0.0, 0.34, -0.7), "bend": [84, 92, 96, 96], "sway": [10, -18, -22, 30], "rf": Vector3(-1.25, 0.10, -1.6), "lf": Vector3(1.20, 0.10, -1.1), "right": Vector3(-1.7, 0.12, 1.2), "left": Vector3(1.6, 0.12, 1.7), "burst": 1.5, "fly": -0.2, "eaten": true},
	# Half eaten on his feast (feast.gd): face down where he fell, his back opened.
	"half_eaten": {"remains": "fall3"},
}
## Where the Colony bit him, on the hide of his back: [u, a, half along, half round,
## depth] (knife.gd gnaw): the small of his back, and both flanks where the arms go\n## out from under the cap.
const BITES := [[0.6, PI + 0.2, 0.55, 1.2, 0.45], [2.2, PI * 0.5 + 0.55, 0.65, 0.8, 0.6], [2.2, -PI * 0.5 - 0.55, 0.65, 0.8, 0.6]]


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			if stride <= 0.12:
				return ["walk%d" % (posmod(beat / 5, 2) * 2), 0.0, 1.0]
			var n := posmod(beat / 2, 4)
			return ["walk%d" % n, 0.35 if n % 2 else 0.0, 1.0]
		"entrance":
			if t < 0.14:
				return ["walk1", 0.3, 1.0]
			if t < 0.46:
				return ["arch", 0.0, 0.4]
			if t < 0.68:
				return ["spin%d" % posmod(beat / 2, 2), 0.2, 0.4]
			return ["curtsy0" if t < 0.76 else "curtsy1", 0.0, 0.4]
		"note":
			# Swung round behind it; a breath in two steps; the blast as the
			# dancers are taken; the note held; the pipe let down.
			if t < 0.22:
				return ["note0", 0.0, 1.0]
			if t < 0.58:
				return [("breath0" if t < 0.40 else "breath1") + ("b" if posmod(beat / 2, 2) else ""), 0.0, 1.0, 0.0, 0.0, Vector3(0.97, 1.04, 0.97)]
			if t < 0.70:
				return ["blast", 0.0, 1.0, 0.0, 0.0, Vector3(0.95, 1.06, 0.95)]
			return ["note%d" % (2 + posmod(beat / 2, 2)) if t < 0.92 else "note1", 0.0, 1.0]
		"chord":
			# A long breath, the bell filling; then a blast as each arc strikes (1.35,
			# 1.90 and 2.45 s), the note held between. barrage.gd turns him onto
			# each arc as it strikes, so the drawing adds no turn of its own.
			if since < 1.35:
				if since < 0.3:
					return ["note0", 0.0, 1.0]
				return [("breath0" if since < 0.8 else "chord_breath") + ("b" if posmod(beat / 2, 2) else ""), 0.0, 1.0, 0.0, 0.0, Vector3(0.97, 1.04, 0.97)]
			var arc := clampi(int((since - 1.35) / 0.55), 0, 2)
			if fmod(since - 1.35, 0.55) < 0.22:
				return ["chord_blast%d" % arc, 0.0, 1.0, 0.0, 0.0, Vector3(0.95, 1.06, 0.95)]
			return ["note%d" % (2 + posmod(beat / 2, 2)), 0.0, 1.0]
		"chord_rest":
			# No breath left, bent double over the pipe; then the curtsy, mocking.
			if t < 0.4:
				return ["chord_rest", 0.0, 0.8]
			return ["curtsy0" if t < 0.5 or t > 0.93 else "curtsy1" if beat % 8 < 4 else "curtsy2", 0.0, 0.8]
		"curtsy":
			return ["curtsy0" if t < 0.10 or t > 0.93 else "curtsy1" if beat % 8 < 4 else "curtsy2", 0.0, 0.8]
		"ward_tell":
			# The long song in three steps, the bell fuller at each, until the lanes are cut.
			return ["ward_tell0" if t < 0.33 else "ward_tell1" if t < 0.66 else "ward_tell2", 0.15 if beat % 8 < 4 else 0.05, 0.4]
		"ward_blow":
			return ["ward_blast", 0.0, 1.0, 0.0, 0.0, Vector3(0.95, 1.06, 0.95)]
		"reel":
			# Wound the other way, then out on one toe, the pipe longer in two steps;
			# the spin opens `reel_rest`.
			if t < 0.25:
				return ["reel_coil", 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.95, 1.03)]
			return [("reel_hold0" if t < 0.62 else "reel_hold1") + ("b" if posmod(beat / 2, 2) else ""), 0.0, 1.0]
		"reel_rest":
			# Round, and the ring cut; dizzy twice; sat down hard; up again.
			if t < 0.15:
				return ["reel_spin", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.94, 1.05)]
			return ["dizzy0" if t < 0.38 else "dizzy1" if t < 0.58 else "spent0" if t < 0.85 else "walk1", 0.0, 0.6]
		"leap":
			# A deep plié; then in the air from 0.35 s to 1.40 s, split at the top.
			# piper.gd lifts him (up to 2.6 m) and carries him, so the drawing adds
			# no height of its own. He lands on `leap_rest`'s first frame.
			if t < 0.23:
				return ["leap_plie", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.93, 1.05)]
			var u := clampf((since - 0.35) / 1.05, 0.0, 1.0)
			return ["leap_air1" if u > 0.3 and u < 0.72 else "leap_air0", 0.0, 1.0, 0.0, 0.0, Vector3(0.96, 1.05, 0.96) if u < 0.3 else Vector3.ONE]
		"leap_rest":
			# On one toe, the stones split; then the curtsy, a mocking bow.
			if t < 0.15:
				return ["leap_land", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.93, 1.05)]
			return ["curtsy0" if t < 0.28 or t > 0.9 else "curtsy1" if beat % 8 < 4 else "curtsy2", 0.0, 0.8]
		"shrug":
			# Up off the road with your rats on him, then flung off as he springs.
			return ["shrug0" if t < 0.45 else "shrug1" if t < 0.8 else "walk1", 0.0, 0.35]
		"taunt":
			return ["mock%d" % posmod(beat / 3, 2) if posmod(beat / 3, 2) else "mock", 0.0, 0.5]
		"rage":
			return ["arch" if t < 0.4 else "spin%d" % posmod(beat / 2, 2), 0.0, 0.5]
		"ward":
			return ["ward%d" % posmod(beat / 2, 4), 0.15 if beat % 4 < 2 else 0.0, 0.4]
		"exhausted":
			return ["spent%d" % posmod(beat / 4, 2), 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.28 else "fall1" if t < 0.46 else "fall2" if t < 0.66 else "fall3", 0.0, 0.5]
		"half_eaten":
			return ["half_eaten", 0.0, 0.5]
	return ["walk%d" % (posmod(beat / 5, 2) * 2), 0.0, 1.0]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	# What is left of him: the drawing he fell in, eaten.
	if p.has("remains"):
		p = (POSES[p.remains] as Dictionary).merged({"gnawed": true}, true)
	var gnawed: bool = p.get("gnawed", false)
	if quarter == 2 and AIMED.has(name):
		# Up the page he blows over his own head.
		p = p.merged({"bend": [-8, -10, 6, 20], "pipe": (p.pipe as Vector3) * Vector3(1, 0, 1) + Vector3.UP * 0.34}, true)
	var k := Knife.new()
	var pts: Array = Knife.spine(p.hip, [0.48, 0.56, 0.50, 0.30], p.bend, p.sway)
	var h := Knife.Hide.new(pts, [Vector2(0.5, 0.40), Vector2(0.39, 0.34), Vector2(0.55, 0.44), Vector2(0.44, 0.36), Vector2(0.17, 0.17)], deg_to_rad(float(p.get("twist", 0.0))), 4)
	if gnawed:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 16 if not gnawed else 20, INK)
	_pied(k, h, gnawed)
	if gnawed:
		k.wounds(h, BITES, 3, 0.05)
	_legs(k, h, p)
	_tails(k, h, p)
	var mouth := _head(k, h, pts, p)
	_arms(k, h, p, mouth)
	# The ones that liked the tune.
	if not p.get("eaten", false):
		k.rat(k.dark, h.at(2.9, 1.9, 0.12) + Vector3(0, 0.08, 0), (h.out(2.9, 1.2) + Vector3.UP * 0.6).normalized(), 0.27)
		k.tail(k.pale, h.at(2.9, 2.6, 0.12), (h.out(2.9, 3.0) + Vector3.DOWN * 0.3).normalized(), 0.7, 0.3, LINEN, 0.045, 0.5)
	else:
		for c: Array in [[1.0, 3.2, 0.34], [2.4, 2.8, 0.40], [3.2, 3.6, 0.30]]:
			if gnawed and c[0] != 3.2:
				# Two have had their fill and gone; what they opened shows.
				continue
			var at := h.at(c[0], c[1], 0.18) + Vector3.UP * 0.12
			k.rat(k.dark, at, Vector3(sin(c[1] * 5.0), 0.1, cos(c[1] * 5.0)).normalized(), c[2])
			k.tail(k.pale, at, Vector3(-sin(c[1] * 5.0), 0.1, -cos(c[1] * 5.0)).normalized(), 0.8, 0.4, LINEN, 0.05, 0.3)
	if p.has("split"):
		_split(k, p.split)
	if p.has("gnawers"):
		_gnawers(k, h, float(p.gnawers))
	return k


## The stones split under his toe: a few setts heaved and cracks run out, each
## with a kink.
static func _split(k: Knife, at: Vector3) -> void:
	for c: Array in [[0.3, 0.55, 0.34, 0.26], [1.6, 0.7, 0.28, 0.2], [2.7, 0.5, 0.36, 0.3], [3.9, 0.65, 0.3, 0.22], [5.1, 0.6, 0.32, 0.28]]:
		var o := Vector3(sin(c[0]), 0.0, cos(c[0]))
		var sett: Vector3 = at + o * float(c[1])
		var w := o.cross(Vector3.UP) * float(c[2]) * 0.6
		k.dark.tri(sett - w, sett + w + Vector3.UP * float(c[3]), sett + o * float(c[2]) * 1.4 + Vector3.UP * float(c[3]) * 0.6, INK, sett - o)
	for c: Array in [[0.9, 1.3, 0.2], [2.1, 1.0, -0.16], [3.3, 1.45, 0.14], [4.5, 0.9, -0.2], [5.6, 1.2, 0.18]]:
		var o := Vector3(sin(c[0]), 0.0, cos(c[0]))
		var a: Vector3 = at + o * 0.3 + Vector3.UP * 0.04
		var m := a + o * float(c[1]) * 0.6 + o.cross(Vector3.UP) * float(c[2])
		k.sliver(a, m, 0.05, Vector3.UP)
		k.sliver(m, m + (o * 0.9 - o.cross(Vector3.UP) * float(c[2]) * 1.6).normalized() * float(c[1]) * 0.45, 0.035, Vector3.UP)


## Your rats on him while he sits, and thrown off as he springs up (`gnawers`: 0
## hanging on, 1 flung clear).
static func _gnawers(k: Knife, h: Knife.Hide, far: float) -> void:
	var i := 0
	for c: Array in [[0.8, 0.9, 0.36], [2.2, -1.3, 0.34], [3.0, 2.6, 0.38], [1.4, -2.4, 0.34]]:
		var out := h.out(c[0], c[1])
		var at := h.at(c[0], c[1], 0.1) + out * far * (1.4 + 0.4 * (i % 3)) + Vector3.UP * far * (0.6 + 0.4 * (i % 2))
		var head := (out * (0.3 + far) + Vector3.UP * (0.9 - far * 0.6)).normalized()
		k.rat(k.dark, at, head, float(c[2]))
		k.tail(k.pale, at - head * float(c[2]) * 0.8, -head, 0.6, 0.5 if i % 2 == 1 else -0.4, LINEN, 0.045, 0.3)
		i += 1


## Half bone, half black: lozenges cut out of the dark side, uneven and torn.
static func _pied(k: Knife, h: Knife.Hide, gnawed := false) -> void:
	for c: Array in [[0.35, 0.45, 0.30, 0.24], [0.95, 1.0, 0.34, 0.26], [1.0, 0.25, 0.24, 0.16], [1.6, 0.55, 0.36, 0.30], [2.2, 1.15, 0.34, 0.30], [2.3, 0.35, 0.28, 0.20], [2.9, 0.75, 0.30, 0.28], [0.45, 1.5, 0.28, 0.26], [1.6, 1.7, 0.30, 0.28],
		[0.6, 4.4, 0.34, 0.24], [1.4, 3.8, 0.36, 0.26], [2.2, 4.3, 0.30, 0.28], [1.3, 5.0, 0.20, 0.16]]:
		var u: float = c[0]
		var a: float = c[1]
		var du: float = c[2]
		var da: float = c[3]
		if gnawed and not Knife.clear_of(BITES, [u, a, u, a]):
			continue
		var q := [h.at(u - du * 0.8, a + 0.03, 0.04), h.at(u + 0.04, a + da, 0.04), h.at(u + du, a - 0.02, 0.04), h.at(u - 0.03, a - da * 0.85, 0.04)]
		k.marks.quad(q[0], q[1], q[2], q[3], TRIM if u in [0.95, 2.9, 1.4] else BONE, h.middle(u))
	for c: Array in [[2.6, 5.9, 1.4, 5.7, 0.05], [2.4, 5.2, 0.6, 5.35, 0.045], [1.0, 5.9, 0.1, 5.8, 0.05]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.04)


static func _legs(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(0.0)
	for s: float in [-1.0, 1.0]:
		var to: Vector3 = p.rf if s < 0.0 else p.lf
		var top: Vector3 = h.middle(0.0) + f.x * s * 0.24 - f.y * 0.05
		var pale := s > 0.0
		var b = k.pale if pale else k.dark
		var ink := LINEN if pale else INK
		var ankle := to + Vector3(0, 0.20, 0)
		var knee := Knife.joint(top, ankle, 1.0, 1.02, Vector3(s * 0.55, 0.15, 1.0))
		var path := [top, top.lerp(knee, 0.4), knee, knee.lerp(ankle, 0.35), ankle]
		b.tube(path, [0.31, 0.27, 0.19, 0.22, 0.12], ink, 8)
		# Torn breeches at the knee.
		for i in 4:
			var a := TAU * i / 4.0 + 0.4
			var along := (ankle - knee).normalized()
			var o := along.cross(Vector3.RIGHT).normalized().rotated(along, a)
			var q := o.cross(along) * 0.12
			var r := knee + o * 0.15
			k.dark.tri(r - q, r + q, r + along * [0.36, 0.22, 0.44, 0.28][i] + o * 0.14, INK, knee)
		# Lozenges down the dark leg, rings on the pale one.
		if pale:
			for c: Array in [[top, knee, 0.45], [knee, ankle, 0.35], [knee, ankle, 0.62]]:
				var at: Vector3 = (c[0] as Vector3).lerp(c[1], c[2])
				var along: Vector3 = ((c[1] as Vector3) - c[0]).normalized()
				k.pale.tube([at - along * 0.11, at + along * 0.11], [0.29 if c[0] == top else 0.22, 0.27 if c[0] == top else 0.19], TRIM, 8)
		else:
			k.sliver(top.lerp(knee, 0.35) + Vector3(-0.05, 0.10, 0.24), knee + Vector3(-0.02, 0.04, 0.18), 0.075, (Vector3.BACK + Vector3.UP * 0.4).normalized())
			k.sliver(knee.lerp(ankle, 0.15) + Vector3(0.03, 0.04, 0.20), knee.lerp(ankle, 0.75) + Vector3(0.02, 0, 0.15), 0.06, (Vector3.BACK + Vector3.UP * 0.3).normalized())
		# A shoe with a toe that curls over.
		var ahead := Vector3(knee.x - top.x, 0, 1.0 if knee.z - top.z > -0.2 else 0.5).normalized()
		var point := ahead if to.y < 0.3 else (ahead * 0.7 + Vector3.DOWN * 0.7).normalized()
		if absf(to.y - 0.05) < 0.02:
			point = (ahead * 0.5 + Vector3.DOWN * 0.28).normalized()
		k.dark.tube([ankle - point * 0.14, ankle + point * 0.12 + Vector3.DOWN * 0.08, ankle + point * 0.42 + Vector3.DOWN * 0.10, ankle + point * 0.70 + Vector3(0, 0.10, 0), ankle + point * 0.62 + Vector3(0, 0.30, 0)], [0.11, 0.15, 0.11, 0.06, 0.02], INK, 7)


## Coat tails and ribbons: they arrive after he does.
static func _tails(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var fly: float = p.get("fly", 0.3)
	var lift := clampf(fly, -0.2, 1.0)
	for c: Array in [[2.2, 1.25, 0.24], [2.75, 1.6, 0.28], [3.35, 1.35, 0.26], [3.95, 1.75, 0.24], [1.55, 0.8, 0.20], [4.6, 0.9, 0.20]]:
		var root := h.at(0.25, c[0], -0.04)
		var o := h.out(0.25, c[0])
		var long: float = c[1]
		var pts := [root + Vector3.UP * 0.12, root + o * 0.28 - Vector3.UP * long * 0.25 * (1.0 - lift * 0.6), root + o * (0.34 + 0.4 * lift) * long * 0.8 - Vector3.UP * long * (0.62 - 0.5 * lift), root + o * (0.42 + 0.55 * lift) * long - Vector3.UP * long * (0.95 - 0.85 * lift)]
		for i in 4:
			pts[i].y = maxf(pts[i].y, 0.06)
		k.strap(k.dark, pts, [0.16, c[2], float(c[2]) * 0.8, 0.02], 0.10, o, INK)
		k.sliver(pts[1] + o * 0.08, pts[2] + o * 0.10, 0.05, o)
		if c[0] == 2.2 or c[0] == 3.95:
			# It has hold of him by the coat.
			var hang: Vector3 = pts[3] + Vector3(0, -0.05, 0)
			var up := (pts[2] - pts[3] as Vector3).normalized()
			k.rat(k.dark, hang - up * 0.16, up, 0.26)
			k.tail(k.pale, hang - up * 0.38, -up, 0.6, 0.35, LINEN, 0.045, 0.3)


static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> Vector3:
	var f := h.turn(3.6)
	var neck: Vector3 = pts[-1]
	var face := (f.z * 0.9 + f.y * 0.35 + Vector3.UP * 0.25).normalized()
	if f.y.y < 0.35 and f.y.z > 0.0:
		face = (f.y * 0.6 + Vector3.BACK * 0.6 - Vector3.UP * 0.1).normalized()
	var up := (f.y + Vector3.UP * 0.25)
	up = (up - face * up.dot(face)).normalized()
	var left := up.cross(face)
	var mid := neck + up * 0.24
	k.dark.tube([neck - up * 0.10, mid - up * 0.14, mid + up * 0.08, mid + up * 0.32], [0.16, 0.27, 0.31, 0.20], INK, 9)
	# A long jaw and a nose like a thorn under the brim.
	k.pale.tube([mid - up * 0.02 + face * 0.18, mid - up * 0.20 + face * 0.30, mid - up * 0.36 + face * 0.34, mid - up * 0.44 + face * 0.44], [0.20, 0.19, 0.11, 0.03], BONE, 8)
	k.pale.tube([mid + up * 0.08 + face * 0.22, mid + up * 0.02 + face * 0.46, mid - up * 0.06 + face * 0.62], [0.11, 0.07, 0.01], BONE, 6)
	k.slits(mid + up * 0.12 + face * 0.315, face, left, 0.07, 0.17, BONE, 0.5)
	k.sliver(mid - up * 0.20 + face * 0.50 - left * 0.16, mid - up * 0.14 + face * 0.46 + left * 0.20, 0.035, face, INK, up * 0.035)
	# The cap: brim like a blade, the point of it thrown over, and the feather.
	var b := Basis(left, up, face) * Basis(Vector3.RIGHT, -0.52) * Basis(Vector3.BACK, 0.22)
	var at := mid + up * 0.28 - face * 0.10
	var quill := at + b * Vector3(-0.30, 0.18, 0.05)
	var laid := b
	if p.get("gnawed", false):
		# Tugged off him while they fed: the cap lies tipped before his face, and
		# the feather is left lying on his back.
		at += Vector3(0.1, -0.3, 0.7)
		b = Basis(Vector3.RIGHT, 0.3) * b
	var n := 14
	var rim: Array[Vector3] = []
	for i in n:
		var a := TAU * i / n
		var r := 0.59 + 0.18 * cos(a) + 0.10 * cos(a * 2.0)
		rim.append(at + b * Vector3(sin(a) * r * 0.9, 0.05 + 0.10 * cos(a * 2.0 + PI), cos(a) * r))
	for i in n:
		var m := (i + 1) % n
		k.dark.tri(at + b.y * 0.14, rim[i], rim[m], INK, at - b.y)
		k.dark.tri(at - b.y * 0.02, rim[i] - b.y * 0.09, rim[m] - b.y * 0.09, INK, at + b.y)
		k.dark.quad(rim[i], rim[m], rim[m] - b.y * 0.09, rim[i] - b.y * 0.09, INK, at)
	k.dark.tube([at, at + b * Vector3(0, 0.26, -0.06), at + b * Vector3(0.10, 0.48, -0.30), at + b * Vector3(0.22, 0.46, -0.66), at + b * Vector3(0.30, 0.22, -0.86)], [0.36, 0.33, 0.24, 0.13, 0.02], INK, 8)
	k.sliver(at + b * Vector3(-0.12, 0.33, 0.14), at + b * Vector3(0.0, 0.56, -0.38), 0.05, (b.y + b.z * 0.3).normalized())
	k.marks.gem(at + b * Vector3(-0.26, 0.20, 0.22), (b * Vector3(-0.6, 0.5, 0.6)).normalized(), 0.17, TRIM)
	_feather(k, quill, laid, float(p.get("fly", 0.3)))
	return mid - up * 0.18 + face * 0.42


## A broad sickle seen from overhead. The tip hooks back towards the shoulder.
static func _feather(k: Knife, at: Vector3, b: Basis, fly: float) -> void:
	var back := Vector3(-b.z.x, 0.0, -b.z.z).normalized()
	var side := Vector3.UP.cross(back)
	var face := (Vector3.UP + side * 0.22).normalized()
	var pts := []
	for c: Array in [[0, 0], [0.26, 0.11], [0.72, 0.55], [1.01, 1.06], [1.14, 1.44], [1.18, 1.63], [1.17, 1.74], [1.06, 2.12], [0.86, 2.36], [0.78, 2.45], [0.32, 2.68], [-0.40, 2.83]]:
		var u := float(c[1]) / 2.83
		var y := 0.63 * sin(u * PI) + u * u * (1.3 * fly - 0.72)
		var v: Vector3 = at + back * float(c[0]) + side * float(c[1]) + Vector3.UP * y
		v.y = maxf(v.y, 0.12)
		pts.append(v)
	k.strap(k.pale, pts, [0.04, 0.12, 0.36, 0.49, 0.52, 0.33, 0.51, 0.42, 0.20, 0.34, 0.21, 0.01], 0.11, face, BONE)
	# The quill dies halfway round the sickle. A solid tip survives the
	# long view while this cut ties the root back into the black cap.
	var shaft := []
	for i in 7:
		shaft.append(pts[i] + face * 0.069)
	k.strap(k.marks, shaft, [0.031, 0.067, 0.12, 0.101, 0.068, 0.031, 0.002], 0.022, face, INK)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, mouth: Vector3) -> void:
	var pipe: Vector3 = (p.get("pipe", Vector3.BACK) as Vector3).normalized()
	var carry: String = p.get("carry", "")
	var burst := p.has("burst")
	var right: Vector3
	var left: Vector3
	var from_mouth := carry == "" and not burst
	if from_mouth:
		left = mouth + pipe * 0.50
		right = mouth + pipe * 1.02
		_pipe(k, mouth - pipe * 0.08, pipe, float(p.get("fat", 0.0)), float(p.get("long", 1.0)), float(p.get("bell", 1.0)))
	else:
		right = p.right
		left = p.left
		if carry == "right":
			_pipe(k, right - pipe * 0.8, pipe, float(p.get("fat", 0.0)), float(p.get("long", 1.0)), float(p.get("bell", 1.0)))
		elif carry == "lap":
			_pipe(k, Vector3(-1.15, 0.62, 0.55), pipe, 0.0)
	if burst:
		_shards(k, float(p.burst))
	var f := h.turn(2.8)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to := right if s == 0 else left
		var from := h.at(3.0, side * PI * 0.5, -0.12)
		var bend := (f.x * side * 1.2 + Vector3.DOWN * 0.5 - f.z * 0.2).normalized()
		if s == 0 and from_mouth:
			bend = (f.x * side * 1.2 + Vector3.UP * 0.6).normalized()
		var pale := s == 0
		var b = k.pale if pale else k.dark
		if p.get("gnawed", false):
			# Both arms, flung out, picked to the bone.
			k.picked(from, Knife.joint(from, to, 0.92, 0.92, bend), to, 0.2, 0.06, Vector3.UP)
			continue
		var elbow := k.limb(b, from, to, Vector2(0.92, 0.92), bend, [0.21, 0.17, 0.14, 0.17, 0.10], LINEN if pale else INK, 8)
		var way := (to - elbow).normalized()
		var up := Vector3.UP - way * way.y
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		if pale:
			for u: float in [0.35, 0.78]:
				var at := from.lerp(elbow, u)
				var al := (elbow - from).normalized() * 0.11
				k.pale.tube([at - al, at + al], [0.20, 0.19], INK, 8)
		else:
			k.sliver(from.lerp(elbow, 0.15) + Vector3.UP * 0.2, elbow + Vector3.UP * 0.14, 0.06, Vector3.UP)
		# A sleeve in three rags at the elbow.
		for i in 3:
			var o: Vector3 = (Vector3.DOWN + f.x * side * [0.2, -0.3, 0.6][i] - f.z * 0.3).normalized()
			var q := way * 0.15
			k.dark.tri(elbow - q, elbow + q, elbow + o * [0.62, 0.42, 0.78][i], INK, elbow + Vector3.UP * 0.2)
			k.dark.tri(elbow - q + up * 0.06, elbow + q + up * 0.06, elbow + o * [0.62, 0.42, 0.78][i], INK, elbow - Vector3.UP * 0.2 - o)
		var holds := from_mouth or (s == 0 and carry == "right")
		if holds:
			var over := pipe.cross(way)
			over = over.normalized() if over.length_squared() > 0.05 else Vector3.RIGHT
			k.hand(k.pale, to - over * 0.10, over, way, 0.58, 0.75, BONE, 0.3, side)
		else:
			k.hand(k.pale, to, way, up, 0.66, 0.15, BONE, 0.7, side)


## Bone, as long as a man, with a bell at the end of it and the ink on its lip.
static func _pipe(k: Knife, at: Vector3, way: Vector3, fat: float, stretch := 1.0, bell := 1.0) -> void:
	# The bore turns up at the end so we can see inside even when he plays low.
	var long := 2.62 * stretch
	var up := Vector3.UP - way * way.y
	up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
	var flare := (way + up * 0.36).normalized()
	var root := at + way * (long - 0.74 * bell)
	var r := (0.54 + fat * 0.38) * bell
	k.pale.tube([at, at + way * 0.28, at + way * 1.34 * stretch, root], [0.08, 0.12, 0.14, 0.21], BONE, 9)
	for u: float in [0.29, 0.41, 0.49, 0.58]:
		k.marks.gem(at + way * long * u + up * 0.13, up, 0.065, INK)
	_bell(k, root - way * 0.09, flare, 0.84 * bell, r)


## The bell of a shawm (beta 3, the owner's point 12: it was a plain black disc in a
## teal ring). A black horn that flares late off the bore, cut along its back in bone;
## its lip turned out, uneven, lit along the top and broken there; inside, the throat
## going down out of sight below its middle, three rings of its wall lit on the near
## side and closing in on the bore. The enemy's ink only where the note comes out, a
## short stroke on the lower lip. `way` runs from the bore out, `r` is the lip's.
static func _bell(k: Knife, root: Vector3, way: Vector3, long: float, r: float) -> void:
	var side := way.cross(Vector3.UP)
	side = side.normalized() if side.length_squared() > 0.02 else Vector3.RIGHT
	var b := [root, way, long, r, side, side.cross(way).normalized()]
	var n := 14
	var rows := []
	for i in 7:
		var ring := []
		for j in n:
			ring.append(_horn(b, i / 6.0, TAU * j / n, 1.0))
		rows.append(ring)
	for i in 6:
		var heart := root + way * long * (i + 0.5) / 6.0
		for j in n:
			var m := (j + 1) % n
			k.dark.quad(rows[i][j], rows[i + 1][j], rows[i + 1][m], rows[i][m], Knife.INK_FAR, heart)
			# The same wall from inside, where it is only black: no line round it.
			if i:
				var c: Vector3 = (rows[i][j] + rows[i + 1][m]) * 0.5
				k.marks.quad(rows[i][j], rows[i + 1][j], rows[i + 1][m], rows[i][m], INK, c * 2.0 - heart)
		if i == 1:
			for j in n:
				k.marks.tri(root + way * long / 6.0, rows[1][j], rows[1][(j + 1) % n], INK, root - way)
	# The lip, turned out and back.
	var lip := root + way * long
	for j in n:
		var a0 := TAU * j / n
		var a1 := TAU * (j + 1) / n
		k.dark.quad(_horn(b, 1.0, a0, 1.0), _horn(b, 1.0, a1, 1.0), _horn(b, 1.0, a1, 1.15), _horn(b, 1.0, a0, 1.15), Knife.INK_FAR, lip - way * long)
	# Cuts along it: [from, to, at, half width, ink, where]. 0 runs round the lip, from
	# angle to angle, at a lift; 1 round the wall inside, at a depth; 2 down the horn's
	# back from the bore, from depth to depth, at an angle.
	for c: Array in [[0.30, 1.45, 1.075, 0.05, BONE, 0], [1.62, 2.80, 1.08, 0.045, BONE, 0], [4.30, 5.05, 1.07, 0.03, TRIM, 0],
			[3.35, 5.95, 0.90, 0.055, BONE, 1], [3.75, 6.20, 0.68, 0.06, BONE, 1], [0.75, 2.30, 0.86, 0.045, BONE, 1],
			[0.14, 0.95, 1.25, 0.05, BONE, 2], [0.22, 0.98, 1.80, 0.06, BONE, 2], [0.32, 0.86, 2.40, 0.045, BONE, 2], [0.40, 0.92, 0.62, 0.035, BONE, 2],
			[0.18, 0.97, 3.55, 0.05, BONE, 2], [0.30, 0.94, 4.25, 0.06, BONE, 2], [0.12, 0.90, 4.95, 0.045, BONE, 2], [0.36, 0.98, 5.65, 0.055, BONE, 2]]:
		var last := []
		for s in 9:
			var u := s / 8.0
			var w: float = float(c[3]) * (sin(PI * pow(u, 0.62)) if s < 8 else 0.0)
			var v := lerpf(c[0], c[1], u)
			var pair := []
			var heart := lip - way * long
			if c[5] == 0:
				pair = [_horn(b, 1.0, v, c[2] - w) + way * 0.015, _horn(b, 1.0, v, c[2] + w) + way * 0.015]
			elif c[5] == 1:
				pair = [_horn(b, c[2] - w, v, 0.97), _horn(b, c[2] + w, v, 0.97)]
				heart = pair[0] * 2.0 - (root + way * long * float(c[2]))
			else:
				var turn: float = w / maxf(0.25, _flare(b, v, c[2]))
				pair = [_horn(b, v, c[2] - turn, 1.025), _horn(b, v, c[2] + turn, 1.025)]
				heart = root + way * long * v
			if s:
				k.marks.quad(last[0], pair[0], pair[1], last[1], c[4], heart)
			last = pair


## How wide the horn of `_bell` is a part `t` of the way out, round at `a`: late to flare,
## never round. `b` is [root, way, long, r, side, up].
static func _flare(b: Array, t: float, a: float) -> float:
	return lerpf(0.17, b[3], pow(clampf(t, 0.0, 1.0), 2.4)) * (1.0 + 0.07 * sin(a * 3.0 + 0.6) + 0.04 * sin(a * 5.0 + 2.0))


## A point on that horn, `lift` times as far out; past 1 on the lip it is turned back.
static func _horn(b: Array, t: float, a: float, lift: float) -> Vector3:
	var out: Vector3 = b[4] * cos(a) + b[5] * sin(a) * 0.9
	return b[0] + b[1] * (b[2] * t - maxf(0.0, lift - 1.0) * 0.6 * b[3]) + out * _flare(b, t, a) * lift

static func _shards(k: Knife, out: float) -> void:
	for c: Array in [[0.4, 3.6, 0.8, 0.5], [2.1, 3.9, 0.5, 0.42], [3.6, 3.4, 0.9, 0.36], [5.2, 3.8, 0.7, 0.45]]:
		var dir := Vector3(sin(c[0]), 0, cos(c[0]))
		var at := dir * out * (1.0 + float(c[2])) + Vector3.UP * maxf(0.12, float(c[1]) * (1.5 - out))
		var along := (dir.rotated(Vector3.UP, 1.2) + Vector3.UP * (0.6 if out < 1.3 else 0.0)).normalized()
		k.pale.tube([at - along * float(c[3]), at + along * float(c[3]) * 0.3, at + along * float(c[3])], [0.11, 0.10, 0.02], BONE, 6)
	# The bell of it, rolling.
	var bell := Vector3(1.3 * out, maxf(0.40, 3.2 * (1.5 - out)), 0.9 * out)
	_bell(k, bell, Vector3(0.2, 0.0, 0.45).normalized(), 0.62, 0.48)
