extends RefCounted
## The Net-Caster: a fisherman hunched and heavy in black oilskins that shine wet, his
## legs set wide in sea boots to the thigh, rolling as a deck rolls. What tells him is
## big and pale: a bushy beard spilling over his chest, and the net, a great rope grid
## with lead on its hem, swinging from his fist as he goes, never on his back. Over it
## all a sou'wester with a flap that runs down his back like a tail. The haul rope is
## coiled on his right arm. Three floats cross the shoulder. He casts and hauls hand over
## hand, leaning back on the rope as on a mooring. Right is -X. Vectors are metres from
## his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const DARK := Knife.DARK
const FUR := Knife.FUR
const RED := Knife.RED
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.12
## His pale is printed flat, lit or not (foundry.gd): in lantern's dark a shaded bone
## sinks to black, and his beard and his net are what he is known by.
const FLAT_PALE := true
## Strokes that go where their mark is; none is cut again for each quarter.
const AIMED := {"throw1": false, "payout": false, "payout1": false, "snap0": false, "snap1": false, "snap": false, "haul0": false, "haul1": false, "haul2": false, "trawl0": false, "trawl1": false, "trawl_heave": false, "trawl_past": false}
## Timed from their own start (figure.gd), so the net leaves his hands, bites and
## falls on the drawings it does. "net_snap" is the landing's `cast_throw` (net_caster.gd
## pose_action); "The Bolas" and "The Trawl" lay their rope and heave their net on the
## drawings their ring and strip bite in.
const BLOWS := ["cast_mark", "net_snap", "cast_throw", "bolas", "trawl", "bolas_rest", "trawl_rest"]
const SHOWN := ["walk0", "shake0", "measure2", "throw1", "haul0", "blown0", "ward0", "spent0"]
## Metres on the street in his drawing's own (figure.gd SIZE), and how much longer what
## lies ahead on the stone is cut so that it lies true on the page with him leaned back
## (figure.gd LEAN, the camera's 62 degrees: 0.883 / 0.583).
const WORLD := 1.0 / 1.12
const SPREAD := 1.515
## Each step of a held wind-up lands with a jolt (as the Executioner's dash).
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)

## bend: waist, chest, shoulders, neck, degrees forward; sway: to his left. rf, lf:
## his ankles. right, left: his hands. carry: the net hanging from his left fist, its
## hem swung by `swing`; hang: from his right, swung back to cast; spread: held out before
## him by its top; pile: dropped in a heap by him. rope: where the haul rope runs to out
## of his right hand. chin: degrees down. hat: the sou'wester knocked off by so much.
const POSES := {
	# His roll: the weight thrown from one wide-set boot to the other, the net swinging.
	"walk0": {"bend": [14, 18, 22, 4], "sway": [-9, -5, 0, 0], "rf": Vector3(-0.70, 0.0, 0.45), "lf": Vector3(0.72, 0.0, -0.38), "right": Vector3(-1.10, 1.80, 0.55), "left": Vector3(1.10, 2.35, 0.42), "carry": true, "swing": Vector3(0.18, 0.0, -0.30), "chin": -14},
	"walk1": {"bend": [16, 20, 24, 4], "sway": [-2, -1, 0, 0], "bob": 0.08, "rf": Vector3(-0.68, 0.0, 0.02), "lf": Vector3(0.70, 0.28, 0.16), "right": Vector3(-1.12, 1.85, 0.30), "left": Vector3(1.08, 2.42, 0.48), "carry": true, "swing": Vector3(0.05, 0.0, -0.05), "chin": -14},
	"walk2": {"bend": [14, 18, 22, 4], "sway": [9, 5, 0, 0], "rf": Vector3(-0.72, 0.0, -0.38), "lf": Vector3(0.70, 0.0, 0.45), "right": Vector3(-1.08, 1.90, 0.05), "left": Vector3(1.12, 2.30, 0.50), "carry": true, "swing": Vector3(-0.12, 0.0, 0.30), "chin": -14},
	"walk3": {"bend": [16, 20, 24, 4], "sway": [2, 1, 0, 0], "bob": 0.08, "rf": Vector3(-0.70, 0.28, 0.16), "lf": Vector3(0.68, 0.0, 0.02), "right": Vector3(-1.12, 1.82, 0.45), "left": Vector3(1.10, 2.40, 0.44), "carry": true, "swing": Vector3(0.0, 0.0, 0.05), "chin": -14},
	# He comes in: a look at the crowd from under the brim, and the net shaken out.
	"glare0": {"bend": [24, 28, 28, -2], "sink": 0.22, "rf": Vector3(-0.90, 0.0, 0.35), "lf": Vector3(0.90, 0.0, -0.15), "right": Vector3(-1.20, 1.45, 1.00), "left": Vector3(1.15, 2.05, 0.70), "carry": true, "swing": Vector3(0.0, 0.0, 0.10), "chin": -18},
	"glare1": {"bend": [22, 26, 26, -4], "sink": 0.18, "rf": Vector3(-0.90, 0.0, 0.35), "lf": Vector3(0.90, 0.0, -0.15), "right": Vector3(-1.20, 1.50, 1.00), "left": Vector3(1.15, 2.10, 0.70), "carry": true, "swing": Vector3(0.05, 0.0, 0.0), "chin": -24},
	"shake0": {"bend": [6, 8, 12, 4], "rf": Vector3(-0.78, 0.0, 0.30), "lf": Vector3(0.78, 0.0, -0.20), "right": Vector3(-1.15, 3.05, 1.25), "left": Vector3(1.20, 2.85, 1.15), "spread": true, "chin": -10},
	"shake1": {"bend": [4, 6, 10, 2], "bob": 0.06, "rf": Vector3(-0.78, 0.0, 0.30), "lf": Vector3(0.78, 0.0, -0.20), "right": Vector3(-1.30, 2.75, 1.05), "left": Vector3(1.10, 3.25, 1.30), "spread": true, "wave": 0.5, "chin": -12},
	# The cast: the net gathered at his hip and swung back, then flung, the rope paying out.
	"measure0": {"bend": [12, 18, 24, 6], "twist": 34, "sink": 0.12, "rf": Vector3(-0.80, 0.0, 0.10), "lf": Vector3(0.80, 0.0, 0.25), "right": Vector3(-1.55, 2.20, 0.05), "left": Vector3(-0.80, 2.45, 0.60), "hang": true, "swing": Vector3(-0.40, 0.20, -0.45), "chin": -10},
	"measure1": {"bend": [14, 20, 26, 8], "twist": 46, "sink": 0.16, "rf": Vector3(-0.80, 0.0, 0.10), "lf": Vector3(0.80, 0.0, 0.25), "right": Vector3(-1.65, 2.35, -0.30), "left": Vector3(-0.95, 2.60, 0.30), "hang": true, "swing": Vector3(-0.55, 0.35, -0.70), "chin": -10},
	# The last swing back, furthest and highest, before it goes.
	"measure2": {"bend": [16, 22, 28, 10], "twist": 58, "sink": 0.20, "rf": Vector3(-0.80, 0.0, 0.10), "lf": Vector3(0.80, 0.0, 0.30), "right": Vector3(-1.70, 2.60, -0.70), "left": Vector3(-1.05, 2.75, 0.05), "hang": true, "swing": Vector3(-0.75, 0.55, -1.05), "chin": -14},
	"throw0": {"bend": [16, 22, 24, 6], "twist": -18, "rf": Vector3(-0.80, 0.0, -0.20), "lf": Vector3(0.80, 0.0, 0.55), "right": Vector3(0.05, 2.95, 1.75), "left": Vector3(1.30, 2.90, 1.15), "open": 0.15, "rope": Vector3(0.6, 3.6, 3.6), "chin": -12},
	"throw1": {"bend": [24, 30, 30, 8], "rf": Vector3(-0.80, 0.0, -0.30), "lf": Vector3(0.75, 0.0, 0.70), "right": Vector3(-0.40, 2.45, 2.15), "left": Vector3(0.60, 2.45, 2.00), "open": 0.1, "rope": Vector3(-0.2, 2.6, 5.0), "chin": -10},
	"payout": {"bend": [18, 24, 24, 6], "rf": Vector3(-0.80, 0.0, -0.20), "lf": Vector3(0.75, 0.0, 0.60), "right": Vector3(-0.60, 2.30, 1.65), "left": Vector3(0.85, 2.05, 0.25), "rope": Vector3(-0.3, 1.6, 5.0), "chin": -10},
	"payout1": {"bend": [17, 23, 23, 6], "bob": 0.04, "rf": Vector3(-0.80, 0.0, -0.20), "lf": Vector3(0.75, 0.0, 0.60), "right": Vector3(-0.55, 2.25, 1.60), "left": Vector3(0.80, 2.15, 0.35), "rope": Vector3(-0.35, 1.3, 5.0), "chin": -12},
	# The net bites: he yanks the rope home, goes back on his heels past it, and stands.
	"snap0": {"bend": [-14, -18, -10, 0], "sink": 0.22, "rf": Vector3(-0.70, 0.0, 0.75), "lf": Vector3(0.75, 0.0, -0.45), "right": Vector3(-0.30, 2.05, 0.75), "left": Vector3(0.30, 2.20, 1.25), "rope": Vector3(-0.2, 0.25, 4.8), "jaw": 0.9, "chin": -16},
	"snap1": {"bend": [-26, -30, -22, -6], "twist": 16, "sink": 0.34, "rf": Vector3(-0.70, 0.0, 0.95), "lf": Vector3(0.75, 0.0, -0.55), "right": Vector3(-0.25, 1.95, 0.45), "left": Vector3(1.50, 2.65, -0.35), "open": 0.7, "rope": Vector3(-0.2, 0.25, 4.8), "jaw": 0.4, "chin": -6},
	"snap": {"bend": [-4, 0, 8, 2], "rf": Vector3(-0.70, 0.0, 0.55), "lf": Vector3(0.75, 0.0, -0.40), "right": Vector3(-0.40, 2.35, 1.40), "left": Vector3(0.30, 2.20, 0.95), "rope": Vector3(-0.2, 0.3, 4.5), "chin": -10},
	# The Barrage: the net whirled round his head, low then high and wide (two drawings a
	# height, the net on either side), and brought down on the stone as the nets land.
	"swing0": {"bend": [2, 4, 8, -6], "twist": 16, "sink": 0.08, "rf": Vector3(-0.82, 0.0, 0.20), "lf": Vector3(0.82, 0.0, -0.10), "right": Vector3(-0.95, 3.90, 0.35), "left": Vector3(0.85, 2.20, 0.85), "hang": true, "swing": Vector3(-1.4, 2.2, 0.5), "chin": -20},
	"swing1": {"bend": [0, 2, 6, -6], "twist": 26, "sink": 0.08, "rf": Vector3(-0.82, 0.0, 0.20), "lf": Vector3(0.82, 0.0, -0.10), "right": Vector3(-0.80, 4.00, 0.05), "left": Vector3(0.85, 2.25, 0.80), "hang": true, "swing": Vector3(-0.5, 2.3, -1.6), "chin": -22},
	"swing2": {"bend": [-6, -4, 2, -10], "twist": -12, "bob": 0.05, "rf": Vector3(-0.86, 0.0, 0.25), "lf": Vector3(0.86, 0.0, -0.15), "right": Vector3(-0.50, 4.55, 0.20), "left": Vector3(1.00, 2.55, 0.70), "hang": true, "swing": Vector3(2.4, 3.4, 0.2), "jaw": 0.6, "chin": -30},
	"swing3": {"bend": [-6, -4, 2, -10], "twist": 30, "rf": Vector3(-0.86, 0.0, 0.25), "lf": Vector3(0.86, 0.0, -0.15), "right": Vector3(-0.60, 4.60, -0.05), "left": Vector3(1.00, 2.50, 0.75), "hang": true, "swing": Vector3(-2.0, 3.5, -1.1), "jaw": 1.0, "chin": -28},
	"slam": {"bend": [30, 36, 30, 8], "sink": 0.35, "rf": Vector3(-0.80, 0.0, 0.55), "lf": Vector3(0.80, 0.0, -0.30), "right": Vector3(-0.45, 1.25, 1.85), "left": Vector3(0.60, 1.45, 1.40), "open": 0.2, "hang": true, "swing": Vector3(0.2, -0.05, 1.2), "jaw": 1.0, "chin": -6},
	# The haul: back on the rope as on a mooring, hand over hand.
	"haul0": {"bend": [-18, -22, -14, -2], "sink": 0.25, "rf": Vector3(-0.62, 0.0, 0.95), "lf": Vector3(0.70, 0.0, -0.50), "right": Vector3(-0.20, 2.05, 1.60), "left": Vector3(0.28, 1.85, 0.45), "rope": Vector3(0.0, 0.25, 4.6), "chin": -10},
	"haul1": {"bend": [-16, -20, -12, 0], "sink": 0.22, "rf": Vector3(-0.62, 0.0, 0.95), "lf": Vector3(0.70, 0.0, -0.50), "right": Vector3(-0.25, 1.85, 0.50), "left": Vector3(0.25, 2.10, 1.55), "rope": Vector3(0.0, 0.25, 4.6), "chin": -6},
	"haul2": {"bend": [-22, -26, -18, -4], "sink": 0.30, "rf": Vector3(-0.62, 0.0, 1.05), "lf": Vector3(0.70, 0.0, -0.55), "right": Vector3(-0.22, 1.95, 1.10), "left": Vector3(0.22, 1.90, 0.70), "rope": Vector3(0.0, 0.25, 4.6), "chin": -14},
	# "The Bolas": three leads knotted to the end of his haul rope, whirled over his head
	# in his right fist (each turn two drawings, the leads on either side), wider each
	# time; then swung down and laid flat round him on the stone as far out as its ring,
	# his boots in the clear middle of it; past it, and coiled home.
	"whirl0": {"bend": [0, 2, 4, -8], "twist": 10, "sink": 0.06, "rf": Vector3(-0.82, 0.0, 0.20), "lf": Vector3(0.82, 0.0, -0.10), "right": Vector3(-0.70, 4.30, 0.25), "left": Vector3(1.05, 2.30, 0.70), "carry": true, "swing": Vector3(0.20, 0.0, 0.30), "whirl": [1.3, 4.6, 0.9], "jaw": 0.2, "chin": -22},
	"whirl0b": {"bend": [0, 2, 4, -8], "twist": 4, "sink": 0.08, "rf": Vector3(-0.82, 0.0, 0.20), "lf": Vector3(0.82, 0.0, -0.10), "right": Vector3(-0.62, 4.35, 0.12), "left": Vector3(1.05, 2.28, 0.72), "carry": true, "swing": Vector3(0.10, 0.0, 0.10), "whirl": [1.3, 4.6, 4.0], "jaw": 0.3, "chin": -22},
	"whirl1": {"bend": [-4, -2, 2, -10], "twist": 18, "sink": 0.12, "rf": Vector3(-0.88, 0.0, 0.25), "lf": Vector3(0.88, 0.0, -0.15), "right": Vector3(-0.55, 4.55, 0.20), "left": Vector3(1.10, 2.40, 0.70), "carry": true, "swing": Vector3(0.30, 0.0, 0.40), "whirl": [2.1, 4.9, 2.0], "jaw": 0.5, "chin": -28},
	"whirl1b": {"bend": [-4, -2, 2, -10], "twist": 8, "sink": 0.14, "rf": Vector3(-0.88, 0.0, 0.25), "lf": Vector3(0.88, 0.0, -0.15), "right": Vector3(-0.48, 4.60, 0.08), "left": Vector3(1.10, 2.36, 0.72), "carry": true, "swing": Vector3(0.10, 0.0, 0.15), "whirl": [2.1, 4.9, 5.1], "jaw": 0.7, "chin": -28},
	"whirl2": {"bend": [-8, -6, 0, -12], "twist": 26, "sink": 0.18, "rf": Vector3(-0.95, 0.0, 0.30), "lf": Vector3(0.95, 0.0, -0.20), "right": Vector3(-0.42, 4.80, 0.15), "left": Vector3(1.15, 2.45, 0.65), "carry": true, "swing": Vector3(0.45, 0.0, 0.50), "whirl": [2.9, 5.05, 1.5], "jaw": 1.0, "chin": -32, "hat": Vector3(0.0, 0.06, -0.10)},
	"whirl2b": {"bend": [-9, -7, -1, -12], "twist": 14, "sink": 0.20, "rf": Vector3(-0.95, 0.0, 0.30), "lf": Vector3(0.95, 0.0, -0.20), "right": Vector3(-0.36, 4.85, 0.02), "left": Vector3(1.15, 2.42, 0.68), "carry": true, "swing": Vector3(0.15, 0.0, 0.20), "whirl": [2.9, 5.05, 4.6], "jaw": 0.8, "chin": -32, "hat": Vector3(0.0, 0.08, -0.12)},
	"lash": {"bend": [30, 36, 32, 8], "twist": 40, "sink": 0.40, "rf": Vector3(-0.98, 0.0, 0.60), "lf": Vector3(0.92, 0.0, -0.35), "right": Vector3(0.60, 1.30, 1.50), "left": Vector3(1.30, 1.95, 0.20), "carry": true, "swing": Vector3(0.50, 0.0, -0.30), "lash": [3.75, 4.65, 0.35, 6.0], "jaw": 1.0, "chin": -8, "hat": Vector3(0.0, 0.14, 0.10)},
	"lash_past": {"bend": [36, 42, 36, 10], "twist": 54, "sink": 0.46, "rf": Vector3(-0.98, 0.0, 0.60), "lf": Vector3(0.92, 0.0, -0.35), "right": Vector3(1.05, 1.10, 1.05), "left": Vector3(1.35, 1.75, -0.15), "carry": true, "swing": Vector3(0.70, 0.0, -0.50), "lash": [3.9, 4.4, 0.9, 6.9], "slack": 0.35, "jaw": 0.6, "chin": -2, "hat": Vector3(0.0, 0.02, 0.22)},
	"coil0": {"bend": [10, 14, 18, 4], "twist": -10, "sink": 0.12, "rf": Vector3(-0.80, 0.0, 0.30), "lf": Vector3(0.80, 0.0, -0.20), "right": Vector3(-1.10, 2.20, 0.80), "left": Vector3(0.30, 2.65, 1.10), "hang": true, "swing": Vector3(-0.10, 0.0, 0.10), "coil": [0.35, 1.7], "jaw": 0.6, "chin": -16},
	"coil1": {"bend": [14, 18, 22, 6], "twist": -4, "sink": 0.16, "rf": Vector3(-0.80, 0.0, 0.30), "lf": Vector3(0.80, 0.0, -0.20), "right": Vector3(-0.95, 2.40, 0.60), "left": Vector3(0.20, 1.75, 1.35), "hang": true, "swing": Vector3(0.05, 0.0, 0.0), "coil": [0.35, 1.7], "jaw": 0.2, "chin": -20},
	# "The Trawl": the net flung out low and underarm along the quay, flat across its
	# strip (net_caster.gd flies and lays it); held, leaned back on the rope like a man on
	# a mooring; heaved home with all it holds in one pull, the catch in a heap at his
	# boots, back on his heels past it and forward again.
	"trawl0": {"bend": [22, 28, 24, 4], "twist": -8, "sink": 0.48, "rf": Vector3(-0.88, 0.0, 1.25), "lf": Vector3(0.85, 0.30, -0.75), "right": Vector3(-0.35, 2.75, 2.25), "left": Vector3(0.55, 2.90, 2.00), "open": 0.3, "rope": Vector3(0.0, 0.50, 3.8), "jaw": 1.0, "chin": -6, "hat": Vector3(0.0, 0.08, 0.14)},
	"trawl1": {"bend": [-30, -34, -26, -8], "sink": 0.44, "rf": Vector3(-0.70, 0.0, 1.15), "lf": Vector3(0.80, 0.0, -0.60), "right": Vector3(-0.18, 1.90, 1.25), "left": Vector3(0.20, 1.80, 0.50), "rope": Vector3(0.0, 0.30, 3.6), "jaw": 0.7, "chin": -14},
	"trawl_heave": {"bend": [-40, -44, -32, -10], "twist": 12, "sink": 0.30, "rf": Vector3(-0.70, 0.28, 1.15), "lf": Vector3(0.82, 0.0, -0.80), "right": Vector3(-0.30, 2.60, 0.05), "left": Vector3(0.30, 2.40, -0.15), "rope": Vector3(0.85, 0.40, 1.30), "heap": [1.15, 1.25, 1.3], "jaw": 1.0, "chin": -26, "hat": Vector3(0.0, 0.26, -0.32)},
	"trawl_past": {"bend": [-46, -48, -36, -12], "twist": 18, "sink": 0.22, "rf": Vector3(-0.70, 0.32, 1.20), "lf": Vector3(0.82, 0.0, -0.85), "right": Vector3(-1.35, 2.95, -0.30), "left": Vector3(1.25, 2.80, -0.40), "open": 0.8, "heap": [1.15, 1.25, 1.25], "jaw": 0.7, "chin": -30, "hat": Vector3(0.0, 0.34, -0.46)},
	"trawl_back": {"bend": [12, 16, 20, 4], "sink": 0.20, "rf": Vector3(-0.78, 0.0, 0.55), "lf": Vector3(0.80, 0.0, -0.40), "right": Vector3(-0.95, 1.80, 0.90), "left": Vector3(0.85, 1.70, 1.05), "open": 0.5, "heap": [1.35, 0.95, 1.15], "jaw": 0.5, "chin": -18, "hat": Vector3(0.0, 0.06, -0.10)},
	# Blown: hands on his knees, the net dropped by his boot.
	"blown0": {"bend": [34, 40, 30, 0], "sink": 0.35, "rf": Vector3(-0.78, 0.0, 0.30), "lf": Vector3(0.78, 0.0, -0.10), "right": Vector3(-0.74, 1.00, 0.62), "left": Vector3(0.76, 1.05, 0.40), "pile": true, "jaw": 0.8, "chin": -20},
	"blown1": {"bend": [38, 44, 34, 4], "sink": 0.38, "rf": Vector3(-0.78, 0.0, 0.30), "lf": Vector3(0.78, 0.0, -0.10), "right": Vector3(-0.74, 0.98, 0.62), "left": Vector3(0.76, 1.02, 0.40), "pile": true, "jaw": 0.3, "chin": -14},
	# Warded: behind his net, held up before him like a wall.
	"ward0": {"bend": [4, 6, 10, 2], "rf": Vector3(-0.80, 0.0, 0.25), "lf": Vector3(0.80, 0.0, -0.15), "right": Vector3(-1.15, 3.45, 1.15), "left": Vector3(1.10, 3.35, 1.20), "spread": true, "wave": 0.0, "chin": -10},
	"ward1": {"bend": [5, 7, 11, 2], "bob": 0.04, "rf": Vector3(-0.80, 0.0, 0.25), "lf": Vector3(0.80, 0.0, -0.15), "right": Vector3(-1.18, 3.38, 1.18), "left": Vector3(1.14, 3.45, 1.14), "spread": true, "wave": 0.5, "chin": -10},
	# Spent: on his knees, the net in a heap beside him.
	"spent0": {"kneel": true, "bend": [30, 34, 30, 12], "rf": Vector3(-0.60, 0.0, -0.75), "lf": Vector3(0.62, 0.0, -0.70), "right": Vector3(-0.75, 0.95, 0.85), "left": Vector3(0.80, 0.90, 0.80), "pile": true, "jaw": 0.5, "chin": 0},
	"spent1": {"kneel": true, "bend": [34, 38, 34, 16], "rf": Vector3(-0.60, 0.0, -0.75), "lf": Vector3(0.62, 0.0, -0.70), "right": Vector3(-0.75, 0.90, 0.85), "left": Vector3(0.80, 0.85, 0.80), "pile": true, "jaw": 0.1, "chin": 6},
	"flinch": {"bend": [-14, -20, -18, -8], "twist": 14, "rf": Vector3(-0.75, 0.0, 0.45), "lf": Vector3(0.75, 0.0, -0.35), "right": Vector3(-1.75, 2.95, 0.30), "left": Vector3(1.45, 2.85, 0.50), "open": 0.1, "carry": true, "swing": Vector3(0.30, 0.0, -0.20), "jaw": 0.8, "chin": -18, "hat": Vector3(0.05, 0.30, -0.20)},
	# He staggers, goes down on his knees, falls on his face, and the net comes down over him.
	"fall0": {"bend": [-22, -28, -24, -16], "sink": 0.2, "rf": Vector3(-0.75, 0.25, 0.85), "lf": Vector3(0.80, 0.0, 0.20), "right": Vector3(-1.75, 3.35, -0.20), "left": Vector3(1.60, 2.80, 0.00), "open": 0.0, "carry": true, "swing": Vector3(0.35, 0.0, 0.30), "jaw": 1.0, "chin": -28, "hat": Vector3(0.0, 0.55, -0.70)},
	"fall1": {"kneel": true, "bend": [44, 52, 44, 30], "sink": 0.1, "rf": Vector3(-0.60, 0.0, -0.75), "lf": Vector3(0.62, 0.0, -0.70), "right": Vector3(-1.05, 0.25, 1.35), "left": Vector3(0.95, 0.25, 1.25), "open": 0.3, "jaw": 0.6, "chin": 10, "pile": true, "bare": true},
	"fall2": {"down": 0.0},
	"fall3": {"down": 1.0},
	# Half eaten on his feast (feast.gd): under his net still, eaten through it.
	"half_eaten": {"down": 1.0, "gnawed": true},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	match action:
		"walk", "walk_in":
			return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]
		"entrance":
			if t < 0.20:
				return ["glare0", 0.0, 0.5]
			if t < 0.72:
				return ["shake0" if beat % 4 < 2 else "shake1", 0.0, 0.4]
			return ["glare1" if t < 0.86 else "walk1", 0.0, 0.4]
		"cast_mark":
			# The net leaves his hands at 0.35 (net_caster.gd flies it from there) and
			# lands as the mark ends: the yank is on the drawing it bites in. `_left` cannot be
			# read on the first drawing (its phase is next to nothing).
			var n := floori(since * 12.0)
			if n == 0:
				return ["measure0", 0.0, 0.8]
			var left := _left(t, since)
			var at := floori(0.35 * (since + left) * 12.0)
			if left < 0.09:
				return ["snap0", 0.0, 1.0]
			if n < at - 2:
				return ["measure0" if n < at - 3 else "measure1", 0.0, 0.8]
			if n < at:
				return ["measure2", 0.0, 0.8]
			if n < at + 2:
				return ["throw0", 0.0, 1.0]
			if n < at + 4:
				return ["throw1", 0.0, 1.0]
			return ["payout" if (n - at - 4) % 6 < 3 else "payout1", 0.0, 1.0]
		"net_snap":
			# After the net bites (net_caster.gd's `cast_throw`, read as this by pose_action).
			var n := floori(since * 12.0)
			if n < 1:
				return ["snap0", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.92, 1.05)]
			return ["snap1" if n < 3 else "snap", 0.0, 1.0]
		"bolas":
			return _bolas_blow(t, since)
		"bolas_rest":
			# Laid round him, past it, then coiled home hand over hand.
			var n := floori(since * 12.0)
			if n < 1:
				return ["lash", 0.0, 0.0, 0.0, 0.0, Vector3(1.06, 0.92, 1.06)]
			if n < 3:
				return ["lash_past", 0.0, 0.0]
			if n < 11:
				return ["coil%d" % posmod((n - 3) / 3, 2), 0.0, 0.5, 0.0, 0.0, JOLT if (n - 3) % 3 == 0 else Vector3.ONE]
			return ["blown%d" % posmod((n - 11) / 5, 2), 0.0, 0.5]
		"cast_throw":
			# The Barrage (barrage.gd: two pairs of nets, 0.55 s apart, landing 1.3 s
			# after each is marked); not the first drawing, where `_left` cannot be read.
			var n := floori(since * 12.0)
			if n == 0:
				return ["measure0", 0.0, 0.8]
			var total := since + _left(t, since)
			var first := total - 0.55
			for hit: float in [first, total]:
				# The drawing a landing falls in, and the one before it (`since` is a middle).
				if since > hit - 0.125 and since < hit + 0.045:
					return ["slam", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.92, 1.05) if since > hit - 0.042 else Vector3.ONE]
			if since < 0.2:
				return ["measure0", 0.0, 0.8]
			if since > first and since < first + 0.17:
				return ["snap1", 0.0, 1.0]
			# High and wide for the last 0.6 s before each landing.
			var high := (first if since < first else total) - since < 0.6
			return [("swing2" if high else "swing0") if n % 4 < 2 else ("swing3" if high else "swing1"), 0.0, 0.8]
		"trawl_rest":
			# Heaved home, on his heels past it, forward again over the heap, then blown.
			var n := floori(since * 12.0)
			if n < 1:
				return ["trawl_heave", 0.0, 1.0, 0.0, 0.0, Vector3(1.06, 0.90, 1.06)]
			if n < 3:
				return ["trawl_past", 0.0, 1.0]
			if n < 5:
				return ["trawl_back", 0.0, 0.7]
			return ["blown%d" % posmod((n - 5) / 5, 2), 0.0, 0.5]
		"trawl":
			# "The Trawl" (net_caster.gd: 1.3 s, its strip struck as it ends): swung back,
			# flung low along the strip as the net leaves (0.25 s: net_caster.gd flies it
			# from there), leaned back on the rope, held shaking, and heaved as it bites.
			var n := floori(since * 12.0)
			if since < 0.25:
				return ["measure1" if n < 1 else "measure2", 0.0, 0.8, 0.0, 0.0, JOLT if n == 0 else Vector3.ONE]
			var left := _left(t, since)
			if left < 0.125:
				return ["trawl_heave", 0.0, 1.0, 0.0, 0.0, Vector3(1.06, 0.90, 1.06) if left < 0.042 else Vector3.ONE]
			if since < 0.42:
				return ["trawl0", 0.0, 1.0, 0.0, 0.0, JOLT if n == 3 else Vector3.ONE]
			return ["trawl1", 0.0, 1.0, 0.0, 0.0, JOLT if n == 5 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
		"haul":
			return ["haul%d" % posmod(beat / 3, 3), 0.0, 1.0]
		"recover":
			# Down on his knees' hands with a slump, then the boil.
			if since < 1.0 / 12.0:
				return ["blown1", 0.0, 0.5, 0.0, 0.0, Vector3(1.04, 0.94, 1.04)]
			return ["blown%d" % posmod(beat / 5, 2), 0.0, 0.5]
		"ward":
			return ["ward%d" % posmod(beat / 4, 2), 0.0, 0.4]
		"exhausted":
			if since < 1.0 / 12.0:
				return ["spent1", 0.0, 0.35, 0.0, 0.0, Vector3(1.07, 0.88, 1.07)]
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			if t < 0.20:
				return ["fall0", 0.0, 0.4]
			if t < 0.42:
				# On his knees with a jolt, then face down with a thud.
				return ["fall1", 0.0, 0.4, 0.0, 0.0, Vector3(1.05, 0.9, 1.05) if t < 0.26 else Vector3.ONE]
			if t < 0.62:
				return ["fall2", 0.0, 0.4, 0.0, 0.0, Vector3(1.06, 0.82, 1.06) if t < 0.48 else Vector3.ONE]
			return ["fall3", 0.0, 0.4]
		"half_eaten":
			return ["half_eaten", 0.0, 0.4]
	return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]


## What is left of a blow (BLOWS: `t` is the exact phase where the drawing starts, and
## `since` the drawing's middle, from the blow's start), read back from the two.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## "The Bolas" (net_caster.gd: 1.3 s, its ring struck as it ends): whirled over his head
## in three turns that widen, each landing with a jolt and spun (the leads on either
## side, a drawing each), the last held shaking; laid round him on the drawing the ring
## bites in. He faces the page throughout (keeps nothing of his mark), so that the rope
## laid on the stone lies on its ring.
static func _bolas_blow(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		# `_left` cannot be read on the first drawing (its phase is next to nothing).
		return ["whirl0", 0.0, 0.0, 0.0, 0.0, JOLT]
	var left := _left(t, since)
	if left < 0.125:
		return ["lash", 0.0, 0.0, 0.0, 0.0, Vector3(1.06, 0.92, 1.06) if left < 0.042 else Vector3.ONE]
	var total := since + left
	var steps := [["whirl0", 0.0], ["whirl1", 0.35], ["whirl2", total - 0.55]]
	var step := 0
	for i in steps.size():
		if since >= float(steps[i][1]):
			step = i
	var first := floori(float(steps[step][1]) * 12.0)
	var key: String = steps[step][0] + ("b" if (n - first) % 2 == 1 else "")
	return [key, 0.0, 0.0, 0.0, 0.0, JOLT if n == first else (SHAKE if step == 2 and n % 2 == 0 else Vector3.ONE)]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	if p.has("down"):
		_fallen(k, float(p.down), p.get("gnawed", false))
		return k
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (1.0 if kneel else 1.72) - float(p.get("sink", 0.0)) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.60, 0.60, 0.42, 0.20], p.bend, p.get("sway", []))
	_legs(k, hip, p, kneel)
	var hem := hip + Vector3(0, -0.50, 0.04)
	var h := Knife.Hide.new([hem] + pts, [Vector2(0.86, 0.80), Vector2(0.78, 0.70), Vector2(0.84, 0.76), Vector2(0.96, 0.72), Vector2(1.08, 0.66), Vector2(0.34, 0.32)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			# Oilskin stiff with wet: a few heavy creases low, the hump of a back that pulls.
			var low := clampf(1.0 - u / 1.8, 0.0, 1.0)
			var hump := smoothstep(3.2, 4.3, u) * (1.0 - smoothstep(4.6, 5.4, u)) * maxf(0.0, -cos(a)) * 0.20
			return 1.0 + low * (0.09 * cos(a * 5.0 + 0.4) + 0.05 * cos(a * 9.0 + 1.1)) + hump)
	k.skin(k.dark, h, 22, INK)
	k.rags(k.dark, h, 0.04, [[0.4, 0.22, 0.16], [1.3, 0.24, 0.26], [2.3, 0.22, 0.12], [3.2, 0.24, 0.30], [4.2, 0.22, 0.14], [5.2, 0.24, 0.22]], INK, 0.5)
	# The wet on it: long fat knives of light over the shoulders and down the back, where
	# the page looks; longest where the oilskin turns, none alike.
	for c: Array in [[4.35, 0.85, 1.0, 0.62, 0.12], [4.25, 5.45, 2.4, 5.62, 0.09], [4.45, PI + 0.30, 1.6, PI + 0.42, 0.13], [4.30, PI - 0.75, 2.6, PI - 0.95, 0.10], [3.9, 2.0, 1.9, 2.25, 0.075]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_head(k, pts, h, p)
	if p.get("carry", false):
		_carry(k, p.left, p.get("swing", Vector3.ZERO), 1.0)
	if p.get("hang", false):
		_carry(k, p.right, p.get("swing", Vector3.ZERO), -1.0)
	if p.get("pile", false):
		_pile(k, Vector3(1.65, 0.0, 0.60), 1.0)
	if p.has("heap"):
		# The Trawl's catch heaved home: the net in a heap at his boots, bigger.
		_pile(k, Vector3(float(p.heap[0]), 0.0, float(p.heap[1])), float(p.heap[2]))
	_arms(k, h, p)
	if p.has("whirl") or p.has("lash") or p.has("coil"):
		_bolas(k, p)
	# Three floats sewn through the oilskin. The wide net is now the
	# only ring he carries, and the hat breaks the skyline on its own.
	_floats(k, h.at(4.02, -1.42, 0.23), h.at(3.66, -0.96, 0.27), h.at(2.91, -0.82, 0.26))
	return k


## Short thick legs set wide, in sea boots to the thigh, their tops turned down and wet.
static func _legs(k: Knife, hip: Vector3, p: Dictionary, kneel: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = (p.rf if s == 0 else p.lf) + Vector3(0, 0.14, 0)
		var from := hip + Vector3(side * 0.42, -0.10, 0.0)
		var bend := Vector3(side * 0.35, -0.6 if kneel else 0.0, 1.0)
		var knee := k.limb(k.dark, from, ankle, Vector2(0.92, 0.86), bend, [0.34, 0.32, 0.28, 0.27, 0.22], DARK, 7)
		var shin := (ankle - knee).normalized()
		var thigh := (knee - from).normalized()
		# The boot: from the ankle past the knee, big as a bucket, its top folded down.
		var top := knee - thigh * 0.30
		k.dark.tube([ankle - shin * 0.04, ankle.lerp(knee, 0.5), knee, top], [0.27, 0.29, 0.31, 0.33], INK, 8)
		var fold := []
		var widths := []
		var across := thigh.cross(Vector3.UP if absf(thigh.y) < 0.9 else Vector3.BACK).normalized()
		var round_up := thigh.cross(across).normalized()
		for j in 10:
			var a := TAU * j / 9.0
			fold.append(top + thigh * (0.03 * sin(a * 3.0 + side)) + (across * cos(a) + round_up * sin(a)) * 0.37)
			widths.append(0.085 + 0.025 * sin(a * 2.0 + 0.5 * side))
		k.pale.tube(fold, widths, BONE, 5)
		var front := Vector3.BACK - shin * shin.z
		front = front.normalized() if front.length_squared() > 0.02 else Vector3.UP
		k.sliver(ankle.lerp(knee, 0.85) + front * 0.30, ankle.lerp(knee, 0.20) + front * 0.27, 0.07, front)
		var toe := Vector3(side * 0.18, -0.9 if kneel else 0.0, -0.4 if kneel else 1.0).normalized()
		var sole := ankle - Vector3(0, 0.08, 0)
		k.dark.tube([sole - toe * 0.20, sole + toe * 0.10, sole + toe * 0.40], [0.22, 0.24, 0.16], INK, 7)


## The sou'wester and the face under it: two eyes glinting out of the dark, and below
## them the beard, pale and wide, spilling over his chest; when he gasps a mouth in it.
static func _head(k: Knife, pts: Array, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(4.6)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3.BACK
	flat = flat.normalized()
	var left := Vector3.UP.cross(flat)
	var chin := deg_to_rad(float(p.get("chin", 0.0)))
	var face := flat * cos(chin) - Vector3.UP * sin(chin)
	var up := face.cross(left)
	# Thrust out ahead of the hump, as a man looks who is always under a brim.
	var c := neck + up * 0.22 + flat * 0.22
	var head := Knife.Hide.new([c - up * 0.24 + face * 0.02, c, c + up * 0.20, c + up * 0.30],
		[Vector2(0.29, 0.27), Vector2(0.34, 0.32), Vector2(0.31, 0.29), Vector2(0.14, 0.13)], 0.0, 2, Callable(), face)
	k.skin(k.dark, head, 12, INK)
	k.slits(c + face * 0.33 + up * 0.06, (face + up * 0.3).normalized(), left, 0.10, 0.13, BONE, 0.25)
	# The nose, a pale knob of weather between the eyes and the beard.
	k.pale.tube([c + face * 0.26 - up * 0.02, c + face * 0.40 - up * 0.08, c + face * 0.44 - up * 0.15], [0.07, 0.085, 0.06], BONE, 7)
	_beard(k, c, face, up, left, float(p.get("jaw", 0.0)))
	_hat(k, c + up * 0.16 + p.get("hat", Vector3.ZERO), up.lerp(Vector3.UP, 0.4).normalized(), flat, Vector3.UP.cross(flat))


## The beard: a wide fan of pale locks from ear to ear, out over his chest and down to
## his belt, a few strands cut in it; a mouth torn in it when he gasps.
static func _beard(k: Knife, c: Vector3, face: Vector3, up: Vector3, left: Vector3, jaw: float) -> void:
	var down := (-up * 0.80 + face * 0.42).normalized()
	var beard := Knife.Hide.new([c - up * 0.08 + face * 0.20, c - up * 0.08 + face * 0.30 + down * 0.30, c + face * 0.30 + down * 0.62, c + face * 0.26 + down * 0.92, c + face * 0.18 + down * 1.10],
		[Vector2(0.38, 0.20), Vector2(0.48, 0.25), Vector2(0.50, 0.24), Vector2(0.38, 0.18), Vector2(0.14, 0.08)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.16 * cos(a * 5.0 + u * 1.9) * smoothstep(0.6, 2.5, u) + 0.07 * cos(a * 11.0 + u), face)
	k.skin(k.pale, beard, 14, BONE)
	# Its locks, hanging past it, none the same length.
	k.rags(k.pale, beard, 3.3, [[-1.0, 0.30, 0.38], [-0.35, 0.28, 0.55], [0.30, 0.30, 0.44], [0.95, 0.28, 0.34]], BONE, 0.12)
	for s2: Array in [[0.5, -0.55, 3.4, -0.70, 0.086], [0.7, 0.10, 3.6, 0.02, 0.112], [0.6, 0.62, 3.2, 0.78, 0.081], [1.4, -1.10, 3.0, -1.25, 0.061]]:
		k.gouge(beard, Vector2(s2[0], s2[1]), Vector2(s2[2], s2[3]), s2[4], INK, 0.12, 0.03, k.pale)
	if jaw > 0.05:
		var m := beard.at(0.55, 0.0, 0.04)
		k.marks.quad(m - left * 0.11, m + left * 0.10, m + left * 0.06 - up * (0.06 + 0.12 * jaw), m - left * 0.07 - up * (0.06 + 0.11 * jaw), RED, m - face)


## A sou'wester: a low crown, the brim turned up a little before and sloping long
## behind into a flap down his back, flaring as it goes; wet light along the front of
## the brim, over the crown and down the flap.
static func _hat(k: Knife, at: Vector3, up: Vector3, ahead: Vector3, left: Vector3) -> void:
	ahead = (ahead - up * ahead.dot(up)).normalized()
	left = up.cross(ahead).normalized()
	var crown := Knife.Hide.new([at, at + up * 0.37, at + up * 0.68 - ahead * 0.06, at + up * 0.86 - ahead * 0.22], [0.54, 0.50, 0.32, 0.11], 0.0, 2, Callable(), ahead)
	k.skin(k.dark, crown, 14, INK)
	var n := 20
	var rings := 3
	var grid := []
	for r in rings + 1:
		var t := r / float(rings)
		var line := []
		for i in n + 1:
			var a := TAU * i / float(n)
			var behind := pow(maxf(0.0, -cos(a)), 1.5)
			var before := maxf(0.0, cos(a))
			var reach := 0.40 + t * (0.42 + 0.10 * before + 0.50 * behind)
			var drop := t * (0.20 * before * before - 0.16 * (1.0 - before) - 0.62 * behind) + t * t * 0.10 * before
			line.append(at + (ahead * cos(a) + left * sin(a)) * reach + up * (0.02 + drop))
		grid.append(line)
	for r in rings:
		for i in n:
			var mid: Vector3 = (grid[r][i] + grid[r + 1][i + 1]) * 0.5
			for d: float in [0.035, -0.035]:
				k.dark.quad(grid[r][i] + up * d, grid[r + 1][i] + up * d, grid[r + 1][i + 1] + up * d, grid[r][i + 1] + up * d, INK, mid - up * d * 10.0)
	for i in n:
		k.dark.quad(grid[rings][i] + up * 0.035, grid[rings][i + 1] + up * 0.035, grid[rings][i + 1] - up * 0.035, grid[rings][i] - up * 0.035, INK, at)
	# The wet light: a thick wet edge all round the brim, broadest before where it turns
	# up, so that it is a hat from behind too; a crescent over the crown, a streak down the flap.
	var edge := []
	var widths := []
	for j in n + 1:
		var i := j % n
		var a := TAU * j / float(n)
		var before := maxf(0.0, cos(a))
		edge.append((grid[rings][i] as Vector3) + up * 0.04)
		widths.append(0.045 + 0.050 * before * before)
	k.pale.tube(edge, widths, BONE, 5)
	k.gouge(crown, Vector2(0.3, 0.7), Vector2(1.6, 1.4), 0.075, BONE, 0.0, 0.02)
	var flap0: Vector3 = (grid[1][9] as Vector3).lerp(grid[1][10], 0.5) + up * 0.06
	var flap1: Vector3 = (grid[rings][9] as Vector3).lerp(grid[rings][10], 0.6) + up * 0.06
	k.sliver(flap0 - left * 0.10, flap1 - left * 0.18, 0.10, (up - ahead * 0.5).normalized(), BONE)
	k.sliver(flap0 + left * 0.20, (grid[rings][12] as Vector3) + up * 0.06, 0.07, (up - ahead * 0.5).normalized(), BONE)


## A net's cords laid on a hide as a diamond grid: `n` cords each way, each turning
## `twist` radians from u0 to the end; pale rope, a little uneven, so it is never lace.
static func _netted(k: Knife, h: Knife.Hide, n: int, twist: float, u0: float, u1: float, width: float, ink := BONE) -> void:
	var steps := 9
	for fam: float in [-1.0, 1.0]:
		for i in n:
			var a0 := TAU * (i + 0.18 * sin(i * 2.3 + fam)) / n + (0.0 if fam > 0.0 else PI / n)
			var path := []
			for j in steps + 1:
				var t := j / float(steps)
				var u := lerpf(u0, u1, t)
				path.append(h.at(u, a0 + fam * twist * t + 0.05 * sin(t * 7.0 + i), 0.045))
			k.pale.tube(path, Knife.taper(width, width * 1.1, steps + 1), ink, 4)


## Lead on a ring of a hide, in the enemy's ink: one weight gone.
static func _leads(k: Knife, h: Knife.Hide, u: float, sizes: Array) -> void:
	for i in sizes.size():
		if float(sizes[i]) <= 0.0:
			continue
		var a := TAU * (i + 0.2 * sin(i * 1.7)) / sizes.size()
		var at := h.at(u, a, 0.07)
		var along := h.out(u, a).cross(h.turn(u).y).normalized()
		k.marks.tube([at - along * float(sizes[i]), at, at + along * float(sizes[i])], [0.12, 0.17, 0.11], TRIM, 6)


## The net hanging from his fist: gathered at the horn, falling in a bell to the stone,
## its hem dragging and swung by his roll; pale rope in diamonds over the dark inside of
## it, the lead round its hem. From far off its dark is the enemy's ink.
static func _carry(k: Knife, hand: Vector3, swing: Vector3, side: float) -> void:
	var foot := Vector3(hand.x + 0.30 * side, 0.10, hand.z) + swing
	var path := [hand + Vector3(0.0, -0.10, 0.0), hand.lerp(foot, 0.22) + swing * 0.05, hand.lerp(foot, 0.55) + swing * 0.25, hand.lerp(foot, 0.85) + swing * 0.15, foot]
	var bell := Knife.Hide.new(path, [Vector2(0.10, 0.10), Vector2(0.30, 0.26), Vector2(0.56, 0.46), Vector2(0.78, 0.62), Vector2(0.86, 0.68)], 0.2, 3,
		func(u: float, a: float) -> float: return 1.0 + (0.11 * cos(a * 5.0 + u * 1.3) + 0.05 * cos(a * 9.0 + 0.4)) * smoothstep(0.5, 2.0, u), Vector3.BACK)
	k.skin(k.dark, bell, 16, INK_FAR, false)
	_netted(k, bell, 5, 1.82, 0.55, 4.0, 0.060)
	var snout := bell.at(2.84, -0.14, 0.075)
	k.rat(k.dark, snout, (Vector3.LEFT + Vector3.UP * 0.44 + Vector3.BACK * 0.2).normalized(), 0.39)
	# The hem's rope, thick, and its lead.
	var hem := []
	for j in 17:
		hem.append(bell.at(4.0, TAU * j / 16.0, 0.05))
	k.pale.tube(hem, Knife.taper(0.065, 0.065, 17), BONE, 5)
	_leads(k, bell, 4.0, [0.19, 0.17, 0.21, 0.16, 0.18])
	# The horn in his fist: the cords gathered and lashed.
	k.pale.tube([hand + Vector3(0.0, 0.10, 0.0), hand + Vector3(0.02, -0.12, 0.0), hand.lerp(path[1], 0.6)], [0.11, 0.13, 0.15], BONE, 6)


## The net in a heap on the stone: its dark, rope in diamonds over it, lead round it.
static func _pile(k: Knife, at: Vector3, size: float) -> void:
	var pile := Knife.Hide.new([at + Vector3(0, 0.04, 0), at + Vector3(0.05, 0.32 * size, 0.02), at + Vector3(0.08, 0.56 * size, 0.0)], [Vector2(1.00, 0.80) * size, Vector2(0.72, 0.58) * size, Vector2(0.22, 0.18) * size], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.18 * cos(a * 4.0 + u * 2.0) + 0.10 * cos(a * 9.0 + 0.6), Vector3.BACK)
	k.skin(k.dark, pile, 16, INK_FAR)
	_netted(k, pile, 5, 1.4, 0.0, 2.0, 0.045)
	_leads(k, pile, 0.12, [0.12, 0.09, 0.13, 0.10, 0.0, 0.11, 0.12])


## A sheet of net held up by its top rope: open, so what is behind it shows through its
## diamonds; pale rope, the lead along its hem.
static func _spread(k: Knife, top: Array, low: Array, face: Vector3, wave: float) -> void:
	var cols := top.size() - 1
	var rows := 4
	var sheet := []
	for r in rows + 1:
		var line := []
		var y := r / float(rows)
		for c in cols + 1:
			var at: Vector3 = (top[c] as Vector3).lerp(low[c], y)
			at += face * sin(y * 3.0 + c * 1.7 + wave * TAU) * 0.10 * y
			line.append(at)
		sheet.append(line)
	# Diamonds: cords running down each way, some cut short by the edge.
	for fam: float in [-1.0, 1.0]:
		for i in 8:
			var x0 := (i - 1.8 + 0.08 * sin(i * 2.1 + fam)) / 3.5
			var path := []
			for j in 9:
				var y := j / 8.0
				var x := x0 + fam * y * 0.62
				if x < -0.01 or x > 1.01:
					continue
				path.append(_sheet_at(sheet, rows, cols, x, y) + face * 0.04)
			if path.size() > 1:
				k.pale.tube(path, Knife.taper(0.058, 0.071, path.size()), BONE, 4)
	var head := []
	var foot := []
	for j in 13:
		head.append(_sheet_at(sheet, rows, cols, j / 12.0, 0.0) + face * 0.04)
		foot.append(_sheet_at(sheet, rows, cols, j / 12.0, 1.0) + face * 0.04)
	k.pale.tube(head, Knife.taper(0.07, 0.07, 13), BONE, 5)
	k.pale.tube(foot, Knife.taper(0.065, 0.065, 13), BONE, 5)
	var leads := [0.12, 0.09, 0.13, 0.08, 0.12, 0.0, 0.10, 0.13]
	for i in leads.size():
		if float(leads[i]) <= 0.0:
			continue
		var x := (i + 0.4 + 0.2 * sin(i * 2.3)) / leads.size()
		var at := _sheet_at(sheet, rows, cols, x, 1.0) + face * 0.07
		var along := (_sheet_at(sheet, rows, cols, minf(1.0, x + 0.05), 1.0) - _sheet_at(sheet, rows, cols, maxf(0.0, x - 0.05), 1.0)).normalized()
		k.marks.tube([at - along * float(leads[i]), at, at + along * float(leads[i])], [0.12, 0.17, 0.11], TRIM, 6)


static func _sheet_at(sheet: Array, rows: int, cols: int, x: float, y: float) -> Vector3:
	var fx := clampf(x, 0.0, 1.0) * cols
	var fy := clampf(y, 0.0, 1.0) * rows
	var c := mini(int(fx), cols - 1)
	var r := mini(int(fy), rows - 1)
	var top: Vector3 = (sheet[r][c] as Vector3).lerp(sheet[r][c + 1], fx - c)
	var low: Vector3 = (sheet[r + 1][c] as Vector3).lerp(sheet[r + 1][c + 1], fx - c)
	return top.lerp(low, fy - r)


## His arms: big hands, oilskin sleeves lit along their tops, the haul rope coiled on
## the right forearm. The left carries the net, or what he hauls.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(3.6)
	var elbows := []
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var from := h.at(4.0, side * PI * 0.5, -0.20)
		var to: Vector3 = p.right if s == 0 else p.left
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.3).normalized()
		var elbow := k.limb(k.dark, from, to, Vector2(1.0, 0.95), bend, [0.32, 0.28, 0.26, 0.29, 0.31], INK, 8)
		elbows.append(elbow)
		var way := (to - elbow).normalized()
		var up := Vector3.UP - way * way.y
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		var lift := Vector3.UP - (elbow - from).normalized() * (elbow - from).normalized().y
		lift = lift.normalized() if lift.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.2) + lift * 0.29, from.lerp(elbow, 0.9) + lift * 0.26, 0.08 if s else 0.09, lift)
		var grip: bool = p.has("rope") or (s == 0 and (p.has("whirl") or p.has("lash"))) or (s == 1 and p.has("coil")) or p.get("spread", false) or (s == 1 and p.get("carry", false)) or (s == 0 and p.get("hang", false))
		k.hand(k.dark, to + way * 0.06, way, up, 0.98, 0.85 if grip else float(p.get("open", 0.55)), INK, 0.3, side)
	var right: Vector3 = p.right
	var left: Vector3 = p.left
	_coil(k, elbows[0], right, not p.has("rope") and not p.has("whirl") and not p.has("lash"))
	if p.has("rope"):
		# The haul rope runs out of his right fist to what he has caught.
		var end: Vector3 = p.rope
		var mid := right.lerp(end, 0.5) + Vector3(0, -0.12 - 0.05 * (end - right).length(), 0)
		k.pale.tube(Knife.curve([right, mid, end], 4), Knife.taper(0.07, 0.06, 9), BONE, 5)
		if (left - right).length() > 0.3 and (end - left).length() < (end - right).length() + 0.4:
			k.pale.tube([left + (end - left).normalized() * -0.3, left, left.lerp(end, 0.2)], [0.065, 0.07, 0.07], BONE, 5)
	if p.get("spread", false):
		var top := [right + Vector3(-0.10, 0.04, 0.12), right.lerp(left, 0.5) + Vector3(0, -0.22, 0.10), left + Vector3(0.10, 0.04, 0.12)]
		var low := [Vector3(right.x - 0.40, 0.45, right.z + 0.35), Vector3((right.x + left.x) * 0.5, 0.25, (right.z + left.z) * 0.5 + 0.55), Vector3(left.x + 0.40, 0.40, left.z + 0.35)]
		_spread(k, top, low, Vector3(0, 0.25, 1).normalized(), float(p.get("wave", 0.0)))


## "The Bolas": his haul rope with three leads knotted to its end, from his right fist.
## `whirl` [radius, height, angle]: whirled flat over his head, the leads out at `angle`
## (from ahead round to his left), the rope trailing; `lash` [from, to, from angle, to
## angle], in metres on the street: laid flat round him in a spiral as far out as its
## ring (net_caster.gd, 3.4 to 5 m), drawn ahead SPREAD times as long because the page
## shortens what lies on the stone and he is drawn leaned back (figure.gd), so that it
## lies on the ring, he faces the page throughout; `slack` throws it in kinks; `coil`
## [x, z]: hauled home in his left fist to a heap by his boots.
static func _bolas(k: Knife, p: Dictionary) -> void:
	var fist: Vector3 = p.right
	if p.has("whirl"):
		var w: Array = p.whirl
		var a := float(w[2])
		var out := Vector3(sin(a), 0.0, cos(a) * 1.3)
		var trail := -Vector3(cos(a), 0.0, -sin(a) * 1.3).normalized()
		var tip := Vector3(fist.x, float(w[1]), fist.z) + out * float(w[0])
		var mid := fist.lerp(tip, 0.5) + trail * 0.16 * float(w[0]) + Vector3.UP * 0.12
		k.pale.tube(Knife.curve([fist, mid, tip], 4), Knife.taper(0.085, 0.075, 9), BONE, 5)
		_bolas_leads(k, tip, out.normalized(), trail)
		return
	if p.has("lash"):
		var l: Array = p.lash
		var slack := float(p.get("slack", 0.0))
		var path := []
		for i in 33:
			var u := i / 32.0
			var a := lerpf(float(l[2]), float(l[3]), u)
			var r := lerpf(float(l[0]), float(l[1]), u) + slack * 0.35 * sin(u * 23.0)
			path.append(Vector3(sin(a) * r * WORLD, 0.10, cos(a) * r * WORLD * SPREAD))
		var foot: Vector3 = path[0]
		var drop := [fist, fist.lerp(foot, 0.35) + Vector3(0.0, -0.25, 0.0), fist.lerp(foot, 0.75) + Vector3(0.0, -0.35, 0.0), foot]
		k.pale.tube(Knife.curve(drop, 4), Knife.taper(0.085, 0.085, 13), BONE, 5)
		k.pale.tube(path, Knife.taper(0.10, 0.09, path.size()), BONE, 5)
		var end: Vector3 = path[-1]
		var along := (end - (path[-2] as Vector3)).normalized()
		_bolas_leads(k, end, along, along.cross(Vector3.UP).normalized())
		return
	# Hauled home: from his left fist down to the heap, and the heap.
	var c: Array = p.coil
	var heap := Vector3(float(c[0]), 0.08, float(c[1]))
	var left: Vector3 = p.left
	k.pale.tube(Knife.curve([left, left.lerp(heap, 0.5) + Vector3(0.12, 0.0, 0.10), heap + Vector3(0.0, 0.25, 0.0)], 4), Knife.taper(0.085, 0.08, 9), BONE, 5)
	for i in 3:
		var ring := []
		for j in 11:
			var a := TAU * j / 10.0 + i * 0.9
			ring.append(heap + Vector3(cos(a) * (0.62 - 0.08 * i), 0.05 + 0.07 * i + 0.03 * sin(a * 2.0 + i), sin(a) * (0.50 - 0.06 * i)))
		k.pale.tube(ring, Knife.taper(0.08, 0.08, 11), BONE, 5)
	_bolas_leads(k, heap + Vector3(0.55, 0.05, 0.35), Vector3(0.8, 0.0, 0.6).normalized(), Vector3(-0.6, 0.0, 0.8))


## The bolas' end: a knot and three leads in the enemy's ink on short cords, splayed out
## along `out` and trailing `trail`.
static func _bolas_leads(k: Knife, at: Vector3, out: Vector3, trail: Vector3) -> void:
	k.dark.tube([at - out * 0.10, at + out * 0.08], [0.13, 0.10], INK, 6)
	for c: Array in [[0.0, 0.62, 0.24], [0.9, 0.50, 0.21], [-0.8, 0.56, 0.22]]:
		var way := (out + trail * float(c[0]) * 0.8).normalized()
		var lead := at + way * float(c[1])
		k.pale.tube([at, at.lerp(lead, 0.5) + trail * 0.05, lead], [0.05, 0.05, 0.045], BONE, 4)
		var lump := float(c[2])
		k.marks.tube([lead - way * lump * 0.7, lead, lead + way * lump * 0.8], [lump * 0.60, lump, lump * 0.55], TRIM, 7)


static func _floats(k: Knife, top: Vector3, mid: Vector3, low: Vector3) -> void:
	var line := Knife.curve([top, mid, low], 4)
	k.pale.tube(line, Knife.taper(0.052, 0.045, 9), BONE, 5)
	for c: Array in [[1, 0.18], [4, 0.15], [7, 0.20]]:
		var i: int = c[0]
		var at: Vector3 = line[i]
		var along: Vector3 = (line[i + 1] - line[i - 1]).normalized()
		var r: float = c[1]
		k.pale.tube([at - along * r, at, at + along * r], [r * 0.72, r, r * 0.66], BONE, 7)


static func _coil(k: Knife, elbow: Vector3, wrist: Vector3, bight: bool) -> void:
	var way := (wrist - elbow).normalized()
	var side := way.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.5:
		side = Vector3.RIGHT
	var up := side.cross(way)
	for i in 3:
		var at := elbow.lerp(wrist, 0.28 + 0.21 * i)
		var ring := []
		for j in 9:
			var a := TAU * j / 8.0
			ring.append(at + (side * cos(a) + up * sin(a)) * (0.36 - 0.02 * i) + way * 0.05 * sin(a + i))
		k.pale.tube(ring, Knife.taper(0.068, 0.068, 9), BONE, 5)
	if bight:
		var a := elbow.lerp(wrist, 0.40) - up * 0.33
		var b := elbow.lerp(wrist, 0.78) - up * 0.33
		var low := (a + b) * 0.5 + Vector3(0, -0.95, 0) + side * 0.14
		k.pale.tube(Knife.curve([a, a.lerp(low, 0.6) - way * 0.14, low, b.lerp(low, 0.6) + way * 0.14, b], 3), Knife.taper(0.065, 0.065, 13), BONE, 5)


## Face down on the stone, his arms out, the sou'wester rolled off; at the last his
## own net comes down over him.
## Where the Colony bit him, on the hide of his body as it lies (`a` 0 is up):
## [u, a, half along, half round, depth] (knife.gd gnaw). The first opens his
## chest through the net.
const BITES := [[2.0, 0.1, 0.75, 0.7, 0.45], [1.1, 1.15, 0.45, 0.5, 0.55], [3.1, -1.05, 0.45, 0.5, 0.55]]


static func _fallen(k: Knife, over: float, gnawed := false) -> void:
	var body := Knife.Hide.new([Vector3(-1.30, 0.30, 0.05), Vector3(-0.95, 0.46, 0.0), Vector3(-0.30, 0.56, 0.0), Vector3(0.35, 0.50, 0.02), Vector3(0.85, 0.40, 0.0)],
		[Vector2(0.30, 0.24), Vector2(0.92, 0.44), Vector2(0.86, 0.52), Vector2(0.80, 0.46), Vector2(0.76, 0.36)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + 0.05 * cos(a * 5.0 + u * 1.3), Vector3.UP)
	if gnawed:
		k.gnaw(body, BITES)
	k.skin(k.dark, body, 18 if not gnawed else 22, INK)
	for c: Array in [[1.2, 0.5, 3.2, 0.35, 0.10], [1.6, -0.6, 3.4, -0.5, 0.08]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(body, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	if gnawed:
		k.wounds(body, BITES, 3, 0.065)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		if gnawed and s == 1:
			# His left arm, thrown out from under the net, picked to the bone.
			var from := Vector3(-0.95, 0.50, side * 0.80)
			var to := Vector3(-1.55 + 0.25 * s, 0.16, side * 1.75)
			k.picked(from, Knife.joint(from, to, 0.95, 0.90, Vector3(0, 1, 0)), to, 0.3, 0.085, Vector3.UP)
		var ankle := Vector3(2.15 + 0.15 * s, 0.32, side * 0.60)
		var knee := k.limb(k.dark, Vector3(0.85, 0.40, side * 0.36), ankle, Vector2(0.85, 0.80), Vector3(0, 1, 0), [0.32, 0.30, 0.29, 0.29, 0.27], DARK, 7)
		k.dark.tube([ankle + Vector3(-0.35, 0, 0), ankle, ankle + Vector3(0.08, -0.12, 0)], [0.29, 0.27, 0.24], INK, 8)
		k.dark.tube([ankle + Vector3(0.05, -0.10, 0), ankle + Vector3(0.08, -0.30, side * 0.05)], [0.22, 0.16], INK, 7)
		var top := knee + (knee - ankle).normalized() * 0.15
		var fold := []
		for j in 10:
			var a := TAU * j / 9.0
			fold.append(top + Vector3(0.0, sin(a), cos(a)) * 0.36)
		k.pale.tube(fold, Knife.taper(0.08, 0.08, 10), BONE, 5)
		if gnawed and s == 1:
			continue
		var to := Vector3(-1.55 + 0.25 * s, 0.16, side * 1.75)
		var elbow := k.limb(k.dark, Vector3(-0.95, 0.50, side * 0.80), to, Vector2(0.95, 0.90), Vector3(0, 1, 0), [0.30, 0.27, 0.25, 0.28, 0.30], INK, 8)
		k.hand(k.dark, to + (to - elbow).normalized() * 0.06, (to - elbow).normalized(), Vector3.UP, 0.96, 0.35, INK, 0.45, side)
		if s == 0:
			_coil(k, elbow, to, false)
	# The head turned on its cheek, the beard spread pale on the stone.
	var cheek := Vector3(-1.62, 0.34, 0.12)
	var head := Knife.Hide.new([cheek + Vector3(0.20, 0, 0), cheek, cheek + Vector3(-0.24, 0.0, 0.0)], [0.26, 0.32, 0.20], 0.0, 2, Callable(), Vector3.UP)
	k.skin(k.dark, head, 12, INK)
	k.plate(k.pale, [Vector2(-0.05, -0.42), Vector2(0.35, -0.55), Vector2(0.80, -0.35), Vector2(1.00, 0.05), Vector2(0.85, 0.40), Vector2(0.45, 0.48), Vector2(0.05, 0.30)], Transform3D(Basis(Vector3.BACK, Vector3.LEFT, Vector3.DOWN), cheek + Vector3(-0.10, -0.22, 0.10)), 0.10, BONE, INK)
	for c: Array in [[0.15, -0.30, 0.85, -0.25], [0.20, 0.05, 0.95, 0.05], [0.15, 0.28, 0.75, 0.38]]:
		var xf := Transform3D(Basis(Vector3.BACK, Vector3.LEFT, Vector3.DOWN), cheek + Vector3(-0.10, -0.22, 0.10))
		k.sliver(xf * Vector3(c[0], c[1], -0.07), xf * Vector3(c[2], c[3], -0.07), 0.025, Vector3.UP, INK, Vector3.ZERO, k.pale)
	k.slits(cheek + Vector3(0.0, 0.22, 0.26), Vector3(0, 0.8, 0.6).normalized(), Vector3.LEFT, 0.07, 0.10, BONE, 0.0)
	_hat(k, Vector3(-2.75, 0.50, -0.45), Vector3(0.42, 0.86, 0.30).normalized(), Vector3(-0.8, 0.0, 0.6).normalized(), Vector3.ZERO)
	# Three floats fallen from his shoulder to the stones by his hip.
	_floats(k, Vector3(0.42, 0.24, -1.25), Vector3(0.96, 0.18, -1.44), Vector3(1.46, 0.20, -1.36))
	if over < 0.5:
		_pile(k, Vector3(1.05, 0.0, 1.55), 0.85)
		return
	# His net over him: dark, pale rope in diamonds over it, its lead in a ring on the stone.
	var rows := 4
	var cols := 6
	var sheet := []
	for r in rows + 1:
		var line := []
		for c2 in cols + 1:
			var u := lerpf(-0.4, 4.6, r / float(rows))
			var a := lerpf(-1.75, 1.75, c2 / float(cols))
			var at := body.at(clampf(u, 0.0, 4.0), a, 0.10 + 0.06 * sin(c2 * 1.9 + r * 0.7))
			if u < 0.0 or u > 4.0:
				at.x += (u - clampf(u, 0.0, 4.0)) * 0.55
				at.y = 0.12 + 0.18 * (1.0 - absf(a) / 1.75)
			at.y = maxf(at.y, 0.06)
			line.append(at)
		sheet.append(line)
	for r in rows:
		for c2 in cols:
			# Eaten through where they ate him.
			var uc := lerpf(-0.4, 4.6, (r + 0.5) / rows)
			var ac := lerpf(-1.75, 1.75, (c2 + 0.5) / cols)
			if gnawed and not Knife.clear_of(BITES, [uc, ac, uc, ac]):
				continue
			var mid: Vector3 = (sheet[r][c2] + sheet[r + 1][c2 + 1]) * 0.5
			k.dark.quad(sheet[r][c2], sheet[r][c2 + 1], sheet[r + 1][c2 + 1], sheet[r + 1][c2], INK_FAR, mid - Vector3.UP)
	for fam: float in [-1.0, 1.0]:
		for i in 8:
			var x0 := (i - 1.0 + 0.15 * sin(i * 1.9 + fam)) / 5.0
			var path := []
			for j in 9:
				var y := j / 8.0
				var x := x0 + fam * y * 0.55
				if x < -0.01 or x > 1.01:
					continue
				if gnawed and not Knife.clear_of(BITES, [lerpf(-0.4, 4.6, y), lerpf(-1.75, 1.75, x), lerpf(-0.4, 4.6, y), lerpf(-1.75, 1.75, x)]):
					# The rope bitten through: what is left of the line lies apart.
					if path.size() > 1:
						k.pale.tube(path, Knife.taper(0.05, 0.05, path.size()), BONE, 4)
					path = []
					continue
				path.append(_sheet_at(sheet, rows, cols, x, y) + Vector3(0, 0.05, 0))
			if path.size() > 1:
				k.pale.tube(path, Knife.taper(0.05, 0.05, path.size()), BONE, 4)
	for i in 9:
		var t := (i + 0.5) / 9.0
		var x := 0.0 if i < 2 else 1.0 if i > 6 else (t - 0.2) / 0.6
		var y := t / 0.22 if i < 2 else (1.0 - (t - 0.78) / 0.22) if i > 6 else (0.0 if i % 2 == 0 else 1.0)
		var at := _sheet_at(sheet, rows, cols, x, clampf(y, 0.0, 1.0)) + Vector3(0, 0.05, 0)
		k.marks.tube([at - Vector3(0.11, 0, 0.03), at, at + Vector3(0.11, 0, 0.03)], [0.12, 0.17, 0.11], TRIM, 6)
