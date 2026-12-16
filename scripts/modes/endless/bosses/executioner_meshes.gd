extends RefCounted
## The Executioner: a headsman bowed under his own axe, whose back goes over his
## hood like a hill; when he strikes he throws the whole of that back after it.
## Right is -X. Vectors are metres from his feet, +Z ahead.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const RED := Knife.RED
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.135
## His Ward's swings (ward_cast.gd): one every WHIRL_SWING s of the strike, each
## cutting WHIRL_CUT s after its start.
const WHIRL_SWING := 0.8
const WHIRL_CUT := 0.3
## Strokes that go where their mark is; the true are cut again for each quarter.
const AIMED := {"gather": true, "raise": true, "hold": true, "unwind": true, "sweep": true, "hit": true, "past": true, "stuck0": true, "stuck1": true, "drag0": true, "drag1": true, "hop": true, "hop2": true, "touch": true, "heave": true, "heave2": true, "yank": true, "wrench2": true, "brake": true, "drop": true, "split": true, "bury": true, "chop": true, "wrench": true, "lift": true, "wgather": true, "whold": true, "wunwind": true, "wsweep": true, "wpast": true, "whit": true, "wstuck": true, "drag2": true, "drag3": true, "run0": true, "run1": true, "skid": true, "wind0": true, "wind1": true, "dunwind": true, "dsweep": true, "dhit": true, "ready0": true, "ready1": true, "ready2": true}
const BLOWS := ["arc", "dash", "turn", "stuck", "dash_rest", "block", "land"]
const BRACED := ["stuck", "dash_rest", "land", "dash"]
const SHOWN := ["sweep", "hit", "heave", "hop", "touch", "split", "drop", "yank"]

## bend: loin, chest, hump, neck, in degrees ahead. grip: his right hand on the
## haft; axis: up the haft; edge: where the cut looks; off: how far up the haft
## the left hand holds (none: `left` is where that hand is, a fist or open).
## blow: scale the head and the wood above his grip, never the hands.
const POSES := {
	"walk0": {"bend": [10, 24, 54, 96], "twist": -10, "step": 0.62, "bob": 0.0, "grip": Vector3(-1.75, 1.85, -0.15), "axis": Vector3(-0.50, 0.62, -0.55), "edge": Vector3(-1, -0.28, 0), "left": Vector3(1.75, 1.25, 1.35)},
	"walk1": {"bend": [6, 20, 50, 92], "twist": -4, "step": 0.12, "bob": 0.16, "grip": Vector3(-1.75, 2.0, -0.1), "axis": Vector3(-0.46, 0.66, -0.55), "edge": Vector3(-1, -0.28, 0), "left": Vector3(1.85, 1.45, 0.5)},
	"walk2": {"bend": [12, 28, 56, 98], "twist": 10, "step": -0.62, "bob": 0.0, "grip": Vector3(-1.75, 1.85, 0.0), "axis": Vector3(-0.54, 0.58, -0.55), "edge": Vector3(-1, -0.28, 0), "left": Vector3(1.80, 1.40, -0.2)},
	"walk3": {"bend": [6, 20, 50, 92], "twist": 4, "step": -0.12, "bob": 0.16, "grip": Vector3(-1.75, 2.0, -0.1), "axis": Vector3(-0.46, 0.66, -0.55), "edge": Vector3(-1, -0.28, 0), "left": Vector3(1.85, 1.45, 0.4)},
	# He sets the axe beside him and lets it be looked at.
	"plant": {"bend": [2, 10, 34, 92], "twist": -8, "step": 0.2, "wide": 0.35, "grip": Vector3(-2.35, 2.45, 0.7), "axis": Vector3(-0.10, 1, -0.02), "edge": Vector3(-1, 0, 0.2), "left": Vector3(1.75, 1.55, 0.75), "butt": 2.5},
	"plant2": {"bend": [-6, 2, 22, 80], "twist": -8, "step": 0.2, "wide": 0.35, "grip": Vector3(-2.35, 2.60, 0.7), "axis": Vector3(-0.16, 1, -0.02), "edge": Vector3(-1, 0, 0.2), "left": Vector3(1.80, 1.65, 0.75), "butt": 2.6},
	"hoist": {"bend": [4, 14, 36, 84], "twist": -20, "step": 0.4, "grip": Vector3(-1.5, 2.6, 0.2), "axis": Vector3(-0.45, 0.8, -0.75), "edge": Vector3(-0.7, 0.2, 0.7), "left": Vector3(1.6, 1.5, 0.8)},
	# The arc: everything behind his heel, then everything past it.
	"gather": {"bend": [12, 26, 48, 96], "twist": -44, "step": -0.6, "sink": 0.28, "wide": 0.25, "grip": Vector3(-2.15, 1.9, -0.7), "axis": Vector3(-0.80, 0.10, -0.60), "edge": Vector3(-0.5, 0.2, 0.9), "off": 0.85},
	"raise": {"bend": [-6, 8, 30, 78], "twist": -57, "step": -0.55, "wide": 0.2, "grip": Vector3(-1.86, 2.64, -1.05), "axis": Vector3(-0.84, 0.32, -0.55), "edge": Vector3(-0.7, -0.48, 0.8), "off": 0.8},
	"hold": {"bend": [-18, -12, 8, 64], "twist": -60, "step": -0.55, "wide": 0.2, "grip": Vector3(-1.30, 3.2, -1.15), "axis": Vector3(-0.78, 0.60, -0.62), "edge": Vector3(-0.7, -0.48, 0.8), "off": 0.8},
	# The hips go first. One long cut across the front, then the iron alone.
	"unwind": {"bend": [8, 2, 20, 72], "twist": -29, "step": 0.6, "sink": 0.27, "wide": 0.4, "grip": Vector3(-2.2, 2.45, 0.8), "axis": Vector3(-1, 0.22, 0.12), "edge": Vector3(0, -0.5, 1), "off": -0.78, "blow": 1.3},
	"sweep": {"bend": [30, 44, 66, 104], "twist": 28, "step": 1.0, "sink": 0.54, "fore": 0.33, "wide": 0.46, "grip": Vector3(0.24, 1.48, 2.15), "axis": Vector3(0.28, -0.18, 0.96), "edge": Vector3(1, 0, -0.2), "off": -0.94, "butt": 1.22, "blow": 1.78, "sweep": true},
	"hit": {"blow": 1.55, "bend": [31, 48, 68, 109], "twist": 47, "step": 0.95, "sink": 0.62, "fore": 0.29, "wide": 0.45, "grip": Vector3(0.80, 1.30, 2.35), "axis": Vector3(0.42, -0.14, 0.90), "edge": Vector3(0.95, 0.0, -0.4), "off": -0.75, "lodged": true},
	"past": {"bend": [18, 34, 52, 98], "twist": 82, "step": 0.9, "sink": 0.36, "wide": 0.40, "grip": Vector3(2.25, 1.45, 1.45), "axis": Vector3(0.95, -0.16, 0.30), "edge": Vector3(0.15, 0.1, -1), "off": -0.75, "blow": 1.2},
	"stuck0": {"bend": [-14, -14, 2, 60], "twist": 10, "step": 0.95, "sink": 0.30, "wide": 0.50, "fore": -0.45, "grip": Vector3(1.15, 1.55, 1.75), "axis": Vector3(0.62, -0.30, 0.72), "edge": Vector3(0.9, -0.3, -0.2), "off": -0.75, "lodged": true},
	"stuck1": {"bend": [14, 26, 44, 92], "twist": 30, "step": 0.85, "sink": 0.35, "wide": 0.45, "fore": -0.1, "grip": Vector3(1.0, 1.55, 2.0), "axis": Vector3(0.62, -0.30, 0.72), "edge": Vector3(0.9, -0.3, -0.2), "left": Vector3(2.55, 3.35, -0.9), "open": 0.2, "lodged": true},
	# After the sweep he fights the axe out of the stone: back on the haft with
	# both hands, further, shaking; then torn out of it, up, stone and all.
	"heave": {"bend": [-24, -26, -6, 52], "twist": 16, "step": 1.05, "sink": 0.38, "wide": 0.62, "fore": -0.68, "grip": Vector3(1.12, 1.5, 1.72), "axis": Vector3(0.62, -0.30, 0.72), "edge": Vector3(0.9, -0.3, -0.2), "off": -0.75, "lodged": true},
	"heave2": {"bend": [-28, -30, -8, 50], "twist": 20, "step": 1.05, "sink": 0.42, "wide": 0.64, "fore": -0.76, "grip": Vector3(1.1, 1.48, 1.7), "axis": Vector3(0.62, -0.30, 0.72), "edge": Vector3(0.9, -0.3, -0.2), "off": -0.75, "lodged": true},
	"yank": {"bend": [-12, -14, 4, 66], "twist": 6, "step": 0.6, "sink": 0.2, "fore": -0.35, "wide": 0.45, "grip": Vector3(0.6, 2.4, 1.3), "axis": Vector3(-0.15, 0.85, 0.5), "edge": Vector3(0.9, 0.2, 0.3), "off": -0.8, "blow": 1.1},
	# The dash: down on the stone after the hop, the axe pulled back further at
	# every beat and grown with each (the user's ask of 2026-12-14), the off hand
	# on the stones like a runner's; then thrown down the lane, the axe dragged.
	"drag0": {"bend": [24, 38, 58, 98], "twist": -40, "step": -0.7, "sink": 0.6, "wide": 0.5, "grip": Vector3(-1.9, 1.05, -0.9), "axis": Vector3(-0.35, -0.30, -0.88), "edge": Vector3(-0.32, -0.78, 0), "left": Vector3(1.9, 1.6, 1.25), "open": 0.2, "blow": 1.3},
	"drag1": {"bend": [30, 44, 64, 102], "twist": -54, "step": -0.85, "sink": 0.74, "wide": 0.6, "grip": Vector3(-2.05, 0.95, -1.35), "axis": Vector3(-0.30, -0.27, -0.91), "edge": Vector3(-0.32, -0.78, 0), "left": Vector3(2.1, 0.32, 1.5), "open": 0.1, "blow": 1.55},
	"drag2": {"bend": [36, 50, 70, 106], "twist": -64, "step": -0.95, "sink": 0.86, "wide": 0.68, "fore": 0.15, "grip": Vector3(-2.05, 0.85, -1.75), "axis": Vector3(-0.26, -0.24, -0.93), "edge": Vector3(-0.32, -0.78, 0), "left": Vector3(2.15, 0.28, 1.8), "open": 0.1, "blow": 1.8},
	"drag3": {"bend": [42, 56, 76, 110], "twist": -74, "step": -1.05, "sink": 0.96, "wide": 0.76, "fore": 0.25, "grip": Vector3(-2.0, 0.8, -2.1), "axis": Vector3(-0.22, -0.22, -0.95), "edge": Vector3(-0.32, -0.78, 0), "left": Vector3(2.2, 0.26, 2.1), "open": 0.05, "blow": 2.05},
	# The run: the axe straight behind him, its iron in the stone the whole way.
	"run0": {"bend": [38, 52, 72, 106], "twist": -22, "step": 1.05, "sink": 0.38, "fore": 0.6, "wide": 0.3, "grip": Vector3(-1.2, 1.0, -1.0), "axis": Vector3(-0.10, -0.30, -0.95), "edge": Vector3(-0.32, -0.78, 0), "left": Vector3(1.35, 2.4, 2.2), "open": 0.6, "blow": 2.1, "drags": true},
	"run1": {"bend": [42, 56, 74, 108], "twist": -12, "step": -1.05, "sink": 0.3, "bob": 0.24, "fore": 0.7, "wide": 0.3, "grip": Vector3(-1.15, 1.15, -0.85), "axis": Vector3(-0.08, -0.28, -0.96), "edge": Vector3(-0.32, -0.78, 0), "left": Vector3(1.45, 2.2, 2.35), "open": 0.6, "blow": 2.15, "drags": true},
	# The toe of the axe drags a furrow. His fist and his hood lead the last stride.
	# The end of the run (barrage.gd, his slash): he digs his heel in with the
	# axe still dragging; his body goes the other way, round to his right, and
	# takes the iron out wide behind him; held there, sinking; then it comes
	# round low and forward past him, the whole circle of it in front, and bites.
	"skid": {"bend": [16, 26, 48, 94], "twist": -34, "step": 1.25, "sink": 0.7, "fore": -0.35, "wide": 0.55, "grip": Vector3(-1.5, 1.0, -1.45), "axis": Vector3(-0.22, -0.26, -0.94), "edge": Vector3(-0.32, -0.78, 0), "left": Vector3(2.35, 2.35, 1.65), "open": 0.7, "blow": 2.2, "drags": true},
	"wind0": {"bend": [10, 22, 44, 90], "twist": -82, "step": 0.95, "sink": 0.66, "wide": 0.7, "grip": Vector3(-2.45, 1.25, -1.0), "axis": Vector3(-0.86, -0.06, -0.5), "edge": Vector3(-0.4, 0.2, 0.9), "off": 0.85, "blow": 2.3},
	"wind1": {"bend": [18, 32, 54, 100], "twist": -100, "step": 1.05, "sink": 0.82, "wide": 0.78, "fore": -0.15, "grip": Vector3(-2.3, 1.45, -1.7), "axis": Vector3(-0.72, 0.12, -0.68), "edge": Vector3(-0.4, 0.3, 0.85), "off": 0.85, "blow": 2.4},
	"dunwind": {"bend": [8, 2, 20, 72], "twist": -29, "step": 0.75, "sink": 0.35, "wide": 0.5, "grip": Vector3(-2.2, 2.2, 0.8), "axis": Vector3(-1, 0.1, 0.12), "edge": Vector3(0, -0.5, 1), "off": -0.78, "blow": 2.35},
	"dsweep": {"bend": [32, 46, 68, 106], "twist": 30, "step": 1.1, "sink": 0.6, "fore": 0.35, "wide": 0.5, "grip": Vector3(0.24, 1.4, 2.15), "axis": Vector3(0.28, -0.2, 0.96), "edge": Vector3(1, 0, -0.2), "off": -0.94, "butt": 1.22, "blow": 2.5, "sweep": true},
	"dhit": {"blow": 2.2, "bend": [34, 50, 70, 110], "twist": 52, "step": 1.05, "sink": 0.66, "fore": 0.3, "wide": 0.5, "grip": Vector3(0.9, 1.25, 2.3), "axis": Vector3(0.46, -0.16, 0.87), "edge": Vector3(0.95, 0.0, -0.4), "off": -0.75, "lodged": true},
	# His heading has reversed. He plants the outstretched hand and pivots round it.
	"brake": {"bend": [26, 49, 76, 115], "twist": -68, "step": -1.05, "sink": 0.9, "fore": -0.52, "wide": 0.72, "grip": Vector3(-2.2, 1.0, 0.45), "axis": Vector3(-0.96, -0.17, 0.19), "edge": Vector3(-0.3, -0.5, -0.9), "left": Vector3(2.2, 0.32, 0.25), "open": 0.1, "blow": 1.35},
	# The hop back before the run (the user's ask of 2026-12-14: he jumps, he no
	# longer slides): up off both feet over his tucked knees, the axe left ahead
	# of him low; then down, feet reaching, the axe swung under and behind.
	"hop": {"bend": [22, 34, 54, 96], "twist": -16, "step": -0.5, "air": 1.0, "wide": 0.45, "sink": 0.1, "fore": 0.25, "grip": Vector3(-1.7, 1.55, 1.1), "axis": Vector3(-0.30, -0.42, 0.86), "edge": Vector3(-0.4, -0.9, 0.1), "left": Vector3(2.35, 2.75, -0.95), "open": 0.7, "blow": 1.12},
	"hop2": {"bend": [12, 24, 46, 92], "twist": -30, "step": 0.55, "air": 1.0, "wide": 0.6, "grip": Vector3(-2.0, 1.35, 0.15), "axis": Vector3(-0.45, -0.25, -0.86), "edge": Vector3(-0.2, -1, 0), "left": Vector3(2.4, 2.3, 0.9), "open": 0.5},
	# Down on it: haunches, the off hand flat on the stone, the axe already behind.
	"touch": {"bend": [30, 46, 66, 102], "twist": -44, "step": -0.8, "sink": 0.95, "wide": 0.75, "grip": Vector3(-2.1, 0.95, -0.9), "axis": Vector3(-0.38, -0.28, -0.88), "edge": Vector3(-0.32, -0.78, 0), "left": Vector3(2.2, 0.28, 1.2), "open": 0.1},
	# The leap: down on his haunches, up with the axe over him, through the stone.
	"crouch": {"bend": [16, 30, 48, 92], "twist": -22, "step": 0.2, "sink": 0.72, "wide": 0.75, "grip": Vector3(-2.75, 1.75, -0.2), "axis": Vector3(-0.50, 0.80, -0.30), "edge": Vector3(-0.9, 0.2, 0.2), "left": Vector3(2.35, 0.30, 1.35), "open": 0.1},
	"coil": {"bend": [32, 54, 74, 116], "twist": -35, "step": 0.3, "sink": 1.02, "wide": 0.83, "grip": Vector3(-2.55, 1.3, -0.64), "axis": Vector3(-0.56, 0.48, -0.58), "edge": Vector3(-1, 0.1, 0.4), "left": Vector3(2.12, 0.26, 1.61), "open": 0.05},
	"leap": {"bend": [-18, -16, -2, 50], "twist": -14, "step": 0.75, "air": 1.0, "wide": 0.55, "grip": Vector3(-2.05, 4.75, -0.4), "axis": Vector3(-0.42, 0.88, -0.25), "edge": Vector3(0.6, 0.5, 0.3), "left": Vector3(2.95, 3.25, 0.5), "open": 0.1},
	"leap2": {"bend": [-6, 2, 18, 66], "twist": -10, "step": -0.6, "air": 1.0, "wide": 0.60, "grip": Vector3(-1.55, 5.1, 0.3), "axis": Vector3(0.10, 0.96, 0.15), "edge": Vector3(-0.9, 0.1, 0.4), "left": Vector3(2.85, 1.75, 0.8), "open": 0.1, "blow": 1.37},
	"drop": {"bend": [13, 19, 37, 83], "twist": -27, "step": 0.75, "air": 1.0, "wide": 0.68, "grip": Vector3(-2.24, 4.25, 1.23), "axis": Vector3(-0.63, 0.76, 0.19), "edge": Vector3(-0.7, -0.3, 0.68), "left": Vector3(2.4, 3.45, -0.75), "open": 0.12, "blow": 1.72},
	"split": {"bend": [34, 56, 74, 116], "twist": 24, "step": 0.85, "sink": 0.82, "fore": 0.36, "wide": 0.81, "grip": Vector3(-1.66, 1.34, 1.74), "axis": Vector3(-0.43, -0.31, 0.85), "edge": Vector3(-1, -0.45, 0), "left": Vector3(2.72, 3.08, -0.56), "open": 0.05, "blow": 1.8, "split": true},
	"bury": {"bend": [40, 63, 82, 124], "twist": 27, "step": 0.85, "sink": 0.94, "fore": 0.4, "wide": 0.81, "grip": Vector3(-1.85, 0.85, 2.04), "axis": Vector3(-0.4, -0.25, 0.88), "edge": Vector3(-1, -0.33, 0), "left": Vector3(2.46, 0.54, 1.82), "open": 0.15, "blow": 1.55, "lodged": true},
	"chop": {"bend": [22, 40, 60, 98], "twist": 14, "step": 0.75, "sink": 0.55, "fore": 0.1, "wide": 0.70, "grip": Vector3(-1.94, 1.1, 2.28), "axis": Vector3(-0.42, -0.31, 0.88), "edge": Vector3(-0.9, -0.3, -0.14), "left": Vector3(2.38, 0.41, 1.68), "open": 0.1, "lodged": true},
	# The last heave that frees it, shaking: further back on the same haft.
	"wrench2": {"bend": [-16, -24, 0, 56], "twist": -48, "step": 0.75, "sink": 0.34, "fore": -0.42, "wide": 0.70, "grip": Vector3(-1.85, 1.92, 2.22), "axis": Vector3(-0.44, -0.62, 0.72), "edge": Vector3(-0.9, -0.3, -0.14), "off": -0.85, "lodged": true},
	"wrench": {"bend": [-8, -15, 6, 62], "twist": -42, "step": 0.72, "sink": 0.27, "fore": -0.28, "wide": 0.62, "grip": Vector3(-1.83, 1.98, 2.29), "axis": Vector3(-0.44, -0.62, 0.72), "edge": Vector3(-0.9, -0.3, -0.14), "off": -0.85, "lodged": true},
	# His Ward (ward_cast.gd; the user's ask of 2026-12-14, no dance): his back to the
	# one way out, he takes the axe up over his shoulder, plants wide, and winds it
	# far round behind him, low, the whole of him a spring; then three great swings.
	"lift": {"bend": [4, 14, 36, 84], "twist": -20, "step": 0.4, "grip": Vector3(-1.5, 2.6, 0.2), "axis": Vector3(-0.45, 0.8, -0.75), "edge": Vector3(-0.7, 0.2, 0.7), "left": Vector3(1.6, 1.5, 0.8)},
	"ready0": {"bend": [4, 14, 36, 86], "twist": -26, "step": -0.3, "sink": 0.22, "wide": 0.55, "grip": Vector3(-1.45, 2.45, 0.35), "axis": Vector3(-0.42, 0.82, -0.40), "edge": Vector3(-0.8, 0.1, 0.5), "off": 0.85, "blow": 1.9, "long": 1.2},
	"ready1": {"bend": [16, 30, 52, 98], "twist": -72, "step": -0.75, "sink": 0.58, "wide": 0.72, "grip": Vector3(-2.3, 1.95, -1.2), "axis": Vector3(-0.78, 0.26, -0.58), "edge": Vector3(-0.4, 0.3, 0.85), "off": 0.85, "blow": 2.9, "long": 1.55},
	"ready2": {"bend": [22, 36, 58, 102], "twist": -84, "step": -0.85, "sink": 0.74, "wide": 0.8, "grip": Vector3(-2.45, 1.7, -1.5), "axis": Vector3(-0.72, 0.16, -0.68), "edge": Vector3(-0.4, 0.3, 0.85), "off": 0.85, "blow": 3.9, "long": 2.0},
	# The Ward's swings: the arc's drawings with the axe comically huge, so it
	# looks able to reach the edge of the marks (ward_cast.gd REACH; the
	# user's ask of 2026-12-15). [drawing, blow, haft drawn out by].
	"wgather": {"giant": ["gather", 4.2, 2.2]},
	"whold": {"giant": ["hold", 4.4, 2.3]},
	"wunwind": {"giant": ["unwind", 4.6, 2.6]},
	"wsweep": {"giant": ["sweep", 4.8, 2.8]},
	"wpast": {"giant": ["past", 4.6, 2.6]},
	"whit": {"giant": ["hit", 4.4, 2.5]},
	"wstuck": {"giant": ["stuck1", 2.4, 1.4]},
	# Wards: the axe is away round the square, and he turns with it, hands open.
	"cast": {"bend": [12, 26, 46, 92], "twist": 34, "step": 0.9, "sink": 0.35, "wide": 0.35, "right": Vector3(-0.35, 1.25, 3.15), "left": Vector3(2.75, 3.1, -0.6), "open": 0.0, "axe": false},
	"ward0": {"bend": [-4, 0, 16, 70], "twist": -24, "step": 0.2, "wide": 0.5, "sink": 0.15, "right": Vector3(-2.75, 2.75, 0.6), "left": Vector3(2.65, 3.15, 0.4), "open": 0.0, "axe": false},
	"ward1": {"bend": [-8, -4, 12, 66], "twist": 18, "step": 0.2, "wide": 0.5, "sink": 0.15, "right": Vector3(-2.65, 3.25, 0.3), "left": Vector3(2.75, 2.65, 0.7), "open": 0.0, "axe": false},
	# Spent: on his knees, hung on the haft like washing.
	"spent0": {"bend": [16, 38, 66, 130], "kneel": true, "twist": -14, "grip": Vector3(-2.15, 2.55, 0.75), "axis": Vector3(-0.16, 1, 0.02), "edge": Vector3(-1, 0, 0.1), "left": Vector3(2.10, 0.22, 1.35), "open": 0.1, "butt": 2.6},
	"spent1": {"bend": [24, 48, 76, 138], "kneel": true, "twist": -18, "grip": Vector3(-2.15, 2.25, 0.75), "axis": Vector3(-0.22, 1, 0.02), "edge": Vector3(-1, 0, 0.1), "left": Vector3(2.15, 0.22, 1.30), "open": 0.1, "butt": 2.3},
	"flinch": {"bend": [-16, -20, -6, 30], "twist": 26, "step": -0.6, "fore": -0.2, "grip": Vector3(-1.9, 2.1, 0.3), "axis": Vector3(-0.5, 0.3, -0.8), "edge": Vector3(-0.8, -0.2, 0.4), "left": Vector3(2.0, 2.9, -0.2), "open": 0.2},
	"roar": {"bend": [-16, -16, -2, 40], "twist": -10, "step": 0.3, "wide": 0.35, "grip": Vector3(-1.5, 4.0, -0.2), "axis": Vector3(-0.35, 0.92, -0.2), "edge": Vector3(0.9, 0.35, 0.3), "left": Vector3(2.2, 3.7, 0.3), "open": 0.3, "blow": 1.3},
	"point": {"bend": [4, 16, 40, 88], "twist": -30, "step": 0.4, "grip": Vector3(-1.5, 2.6, 0.2), "axis": Vector3(-0.45, 0.8, -0.75), "edge": Vector3(-0.7, 0.2, 0.7), "left": Vector3(0.7, 2.6, 2.5), "open": 0.6},
	# He goes down before the axe does.
	"fall0": {"bend": [-26, -30, -18, 10], "twist": 16, "step": -0.4, "fore": -0.2, "right": Vector3(-2.1, 3.4, -0.4), "left": Vector3(2.1, 3.5, -0.3), "open": 0.2, "stood": true},
	"fall1": {"blind": true, "bend": [-8, -10, 20, 88], "kneel": true, "twist": 8, "right": Vector3(-2.0, 1.3, 0.2), "left": Vector3(2.0, 1.1, 0.3), "open": 0.3, "stood": true},
	"fall2": {"blind": true, "bend": [62, 84, 92, 100], "kneel": true, "twist": -8, "sink": 0.3, "right": Vector3(-1.9, 0.35, 2.3), "left": Vector3(1.6, 0.35, 2.5), "open": 0.1, "stood": true, "tip": 0.32},
	"fall3": {"blind": true, "bend": [80, 92, 96, 98], "kneel": true, "twist": -12, "sink": 0.55, "right": Vector3(-1.9, 0.22, 2.6), "left": Vector3(1.6, 0.22, 2.7), "open": 0.0, "stood": true, "tip": 1.46},
	# Half eaten on his feast (feast.gd): bowed as he fell, the hump opened.
	"half_eaten": {"remains": "fall3"},
}
## Where the Colony bit him, on the hide of his back: [u, a, half along, half round,
## depth] (knife.gd gnaw). The first opens over his ribs; one bays his right flank.
const BITES := [[4.0, PI, 0.75, 1.05, 0.4], [3.0, -PI * 0.5 - 0.2, 0.6, 0.6, 0.62], [3.3, PI * 0.5 + 0.25, 0.5, 0.55, 0.55]]


## Which drawing, how far off the ground, how much of his heading he keeps.
static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var f := maxi(0, floori(since * 12.0))
	# Keep the tells and a single contact with motion off. The street's
	# existing blows supply the camera kick through FollowCamera.
	if UiKit.reduce_motion() or UiKit.shake_scale() <= 0.0:
		match action:
			"arc", "turn":
				return ["gather" if t < 0.3 else "hold", 0.0, 1.0]
			"stuck":
				return ["stuck1", 0.0, 1.0]
			"dash":
				return ["drag0" if f < 25 else "run0", 0.0, 1.0]
			"dash_rest":
				return ["stuck1", 0.0, 1.0]
			"block":
				return ["crouch" if t < 0.47 else "leap", 0.0, 1.0]
			"land":
				return ["chop", 0.0, 1.0]
	match action:
		"walk", "walk_in":
			return ["walk%d" % (posmod(beat / 3, 4) if stride > 0.12 else 1), 0.0, 1.0]
		"entrance":
			var name := "walk1" if t < 0.10 else "hoist" if t < 0.24 else "roar" if t < 0.42 else "plant" if t < 0.52 or beat % 10 < 5 else "plant2"
			return [name, 0.0, 0.5 if t > 0.24 else 1.0]
		"taunt":
			return ["point" if t < 0.6 else "roar", 0.0, 0.9]
		"rage":
			return ["gather" if t < 0.2 else "roar" if beat % 4 < 2 else "hold", 0.0, 0.8]
		"arc", "turn":
			if action == "turn" and f < 2:
				return ["brake", 0.0, 1.0]
			if t >= 0.86:
				return ["unwind", 0.0, 1.0]
			return ["gather" if f < 3 else "raise" if f < 5 else "hold", 0.0, 1.0]
		"dash":
			# One attack from the hop to the slash (charge_lane.gd, barrage.gd):
			# he hops back to the lane's end between 0.25 and 0.83 s, lands, and
			# only then are the lane and its slash marked. He sets himself until
			# 2.05 s, the axe further back and bigger every three drawings, runs
			# 0.68 s with it dragged through the stone, and as he runs out of the
			# lane digs his heel in, his body twisting the other way, and flings
			# the axe out wide behind him: it comes round (dash_rest) as he stops.
			if f < 3:
				return ["coil", 0.0, 1.0, 0.0, 0.0, Vector3(1.06, 0.92, 1.06)]
			if f < 10:
				const HOP := [0.7, 1.35, 1.75, 1.9, 1.75, 1.3, 0.6]
				return ["hop" if f < 7 else "hop2", HOP[f - 3], 1.0, 0.0, 0.0, Vector3(0.93, 1.09, 0.93) if f == 3 else Vector3.ONE]
			if f < 12:
				return ["touch", 0.0, 1.0, 0.0, 0.0, Vector3(1.14, 0.84, 1.14) if f == 10 else Vector3(1.05, 0.95, 1.05)]
			if f < 25:
				# Each new grip lands with a jolt; the last is held, shaking.
				var n := mini((f - 12) / 3, 3)
				var jolt := (f - 12) % 3 == 0 and n > 0
				var shake := n == 3 and f > 21 and f % 2 == 0
				return ["drag%d" % n, 0.0, 1.0, 0.0, 0.0, Vector3(1.06, 0.93, 1.06) if jolt else (Vector3(1.03, 0.98, 1.03) if shake else Vector3.ONE)]
			if f < 30:
				return ["run%d" % (f % 2), 0.0, 1.0, -0.12]
			if f < 31:
				return ["skid", 0.0, 1.0, 0.14, 0.0, Vector3(1.1, 0.9, 1.1)]
			if f < 32:
				return ["wind0", 0.0, 1.0, 0.06]
			if f < 33:
				return ["wind1", 0.0, 1.0, 0.08]
			# Coming round as he stops: the sweep is "dash_rest"'s first drawing.
			return ["dunwind", 0.0, 1.0, -0.12]
		"dash_rest":
			# The slash lands (barrage.gd): the smear, everything past its end and
			# into the stone, a drawing back; then he fights it out as after an arc.
			if f < 1:
				return ["dsweep", 0.0, 1.0, -0.28, 0.0, Vector3(1.12, 0.88, 1.12)]
			if f < 3:
				return ["dhit", 0.0, 1.0, -0.22]
			if f < 5:
				return ["hit", 0.0, 1.0, -0.1]
			return drawing("stuck", t, since, clock, stride)
		"stuck":
			if f < 5:
				# The iron stays where it bit: no follow-through past it.
				return ["sweep" if f == 0 else "hit", 0.0, 1.0, -0.26 if f < 3 else -0.1]
			# Out of the stone and back to his walk over five drawings, turning as
			# he goes, so that the walk takes up where he stands (no jump).
			var left := since / maxf(t, 0.001) - since
			if left < 0.17:
				return ["walk1", 0.0, 1.0]
			if left < 0.42:
				return ["hoist", 0.0, 1.0]
			if left < 0.58:
				return ["yank", 0.0, 1.0]
			# He fights it out of the stone: a breath with a hand off it, a
			# heave that shakes him, slips back, again; torn out at the end.
			var g := (f - 5) % 12
			if g < 4:
				return ["stuck1", 0.0, 1.0]
			if g < 9:
				return ["heave" if g % 2 else "heave2", 0.0, 1.0]
			return ["stuck0", 0.0, 1.0]
		"block":
			if t < 0.47:
				return ["crouch" if f < 6 else "coil", 0.0, 1.0]
			# Hang at the apex. His hands come down before his heels.
			const RISE := [0.42, 1.42, 2.12, 2.49, 2.60, 2.60, 2.52, 2.12, 1.38, 0.52]
			return ["leap" if f < 13 else "leap2" if f < 17 else "drop", RISE[clampi(f - 9, 0, 9)], 1.0]
		"land":
			if f < 5:
				return ["split" if f == 0 else "bury" if f < 3 else "chop", 0.0, 1.0, -0.21 if f < 3 else -0.07]
			var left := since / maxf(t, 0.001) - since
			if left < 0.17:
				return ["hoist", 0.0, 1.0]
			# Three failed pulls, then the long heave that frees it, shaking.
			# Keep the head on the same side of his feet for all of them.
			if left < 0.7:
				return ["wrench" if f % 2 else "wrench2", 0.0, 1.0]
			return ["wrench" if f in [9, 10, 19, 20, 21, 30, 31, 32, 33] else "chop", 0.0, 1.0]
		"ward":
			# The Axe's tell (ward_cast.gd, 2.5 s): up over the shoulder, planted,
			# wound round, and held, sinking, until the stone burns.
			if f < 3:
				return ["lift", 0.0, 1.0]
			if f < 9:
				return ["ready0", 0.0, 1.0, 0.0, 0.0, Vector3(1.04, 0.96, 1.04) if f == 3 else Vector3.ONE]
			if f < 18:
				return ["ready1", 0.0, 1.0]
			return ["ready2", 0.0, 1.0, 0.0, 0.0, Vector3(1.0 + 0.004 * mini(f - 18, 12), 1.0 - 0.005 * mini(f - 18, 12), 1.0 + 0.004 * mini(f - 18, 12))]
		"ward_wait":
			return ["hold", 0.0, 1.0]
		"whirl":
			# Three great swings round him, his right to his left, each through a
			# third of the circle (ward_cast.gd SWING); the last bites into the stone.
			var k := mini(floori(since / WHIRL_SWING), 2)
			var u := since - k * WHIRL_SWING
			if u < WHIRL_CUT - 0.09:
				if k == 0:
					return ["ready2" if u < WHIRL_CUT - 0.18 else "whold", 0.0, 1.0]
				return ["wgather" if u < WHIRL_CUT - 0.2 else "whold", 0.0, 1.0]
			if u < WHIRL_CUT:
				return ["wunwind", 0.0, 1.0, -0.12]
			if u < WHIRL_CUT + 0.1:
				return ["wsweep", 0.0, 1.0, -0.26, 0.0, Vector3(1.1, 0.9, 1.1)]
			if k == 2:
				return ["whit" if u < WHIRL_CUT + 0.5 else "wstuck", 0.0, 1.0, -0.18]
			return ["wpast", 0.0, 1.0, -0.1]
		"exhausted":
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			return ["fall0" if t < 0.22 else "fall1" if t < 0.44 else "fall2" if t < 0.74 else "fall3", 0.0, 0.45]
		"half_eaten":
			return ["half_eaten", 0.0, 0.45]
	return ["walk1" if beat % 12 < 6 else "walk3", 0.0, 1.0]


static func cut(name: String, quarter := 0) -> Knife:
	# A giant (the Ward's): another drawing with the axe grown and the haft drawn out.
	var giant: Array = (POSES[name] as Dictionary).get("giant", [])
	if not giant.is_empty():
		name = giant[0]
	var p: Dictionary = POSES[name]
	# What is left of him: the drawing he fell in, eaten.
	if p.has("remains"):
		p = (POSES[p.remains] as Dictionary).merged({"gnawed": true}, true)
	# From behind, a forward shaft points straight into the hump. Carry
	# the blade farther round the same arc before printing that quarter.
	if quarter == 2 and name in ["sweep", "hit"]:
		p = p.merged({"grip": Vector3(2.16, 1.48, 1.64), "axis": Vector3(0.92, -0.08, 0.53)}, true)
	elif quarter == 2 and name in ["split", "bury", "chop", "wrench", "wrench2"]:
		var shaft: Vector3 = p.axis
		p = p.merged({"axis": Vector3(-0.88, shaft.y, 0.53)}, true)
	elif quarter == 2 and name in ["raise", "hold"]:
		p = p.merged({"axis": Vector3(-0.98, 0.39, -0.08)}, true)
	elif quarter == 1 and name == "drop":
		p = p.merged({"axis": Vector3(-0.11, 0.74, 0.71)}, true)
	elif quarter == 1 and name == "unwind":
		p = p.merged({"axis": Vector3(-0.74, -0.18, 0.65)}, true)
	if not giant.is_empty():
		p = p.merged({"blow": giant[1], "long": giant[2]}, true)
	var eye := Vector3(0, 0.59, 0.81)
	if name in ["sweep", "hit", "split", "bury"]:
		eye = Vector3(0, 0.78, 0.63)
	eye = eye.rotated(Vector3.UP, -PI * 0.5 * quarter)
	var k := Knife.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var kneel: bool = p.get("kneel", false)
	var air: float = p.get("air", 0.0)
	var sink: float = p.get("sink", 0.0)
	var wide: float = p.get("wide", 0.0)
	var hip := Vector3(0, (0.95 if kneel else 1.72) - sink + float(p.get("bob", 0.0)), float(p.get("fore", 0.0)))
	var pts: Array = Knife.spine(hip, [0.78, 0.82, 0.66, 0.50], p.bend)
	var twist := deg_to_rad(float(p.get("twist", 0.0)))
	var hem := hip + Vector3(0, -minf(0.95, hip.y - 0.06), -0.10 if not kneel else -0.25)
	var h := Knife.Hide.new([hem] + pts, [Vector2(1.16, 1.04) * (1.1 if kneel else 1.0), Vector2(0.90, 0.80), Vector2(1.10, 0.96), Vector2(1.66, 1.48), Vector2(1.39, 1.26), Vector2(0.56, 0.50)],
		twist, 3, func(u: float, a: float) -> float:
			# Heavy folds low down, a split between the shoulders above.
			var low := clampf(1.2 - u, 0.0, 1.0)
			return 1.0 + low * (0.10 * cos(a * 7.0 + 0.6) + 0.06 * cos(a * 4.0 + 2.0)) - 0.10 * smoothstep(2.4, 3.4, u) * maxf(0.0, cos((a - PI) * 1.0)) * (1.0 if absf(a - PI) < 0.34 else 0.0))
	var eaten: bool = p.get("gnawed", false)
	if eaten:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 22, INK)
	if not kneel:
		k.rags(k.dark, h, 0.0, [[0.2, 0.22, 0.34], [0.75, 0.2, 0.52], [1.3, 0.24, 0.22], [1.95, 0.2, 0.48], [2.5, 0.22, 0.30], [3.1, 0.2, 0.60], [3.7, 0.22, 0.26], [4.3, 0.2, 0.50], [4.95, 0.24, 0.30], [5.6, 0.22, 0.44]], INK, 0.2)
	_legs(k, p, hip, kneel, air, wide)
	# The knife's light: down the ridges of the back, longest at the turn.
	for c: Array in [[1.25, 2.72, 3.75, 2.66, 0.11, 0.10], [1.9, 2.30, 3.35, 2.18, 0.085, 0.14], [2.35, 1.96, 3.05, 1.80, 0.06, 0.10], [1.55, 3.50, 3.95, 3.60, 0.13, -0.10], [1.45, 3.92, 3.05, 4.10, 0.075, -0.12]]:
		if not eaten or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[2], c[3]), Vector2(c[0], c[1]), c[4], BONE, c[5])
	for c: Array in [[0.05, 1.15, 0.95, 1.22, 0.10], [0.1, 2.35, 1.1, 2.30, 0.075], [0.05, 4.75, 0.75, 4.68, 0.11], [0.1, 5.35, 1.25, 5.3, 0.06], [0.1, 3.55, 0.85, 3.5, 0.085]]:
		if not eaten or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	for c: Array in [[4.15, 1.05, 3.25, 0.80, 0.075], [4.0, 1.45, 3.0, 1.30, 0.05], [4.2, -0.95, 3.35, -0.78, 0.09], [3.9, -1.4, 3.1, -1.25, 0.045], [2.9, 0.95, 2.1, 0.75, 0.06], [2.8, -1.0, 2.2, -0.82, 0.05]]:
		if not eaten or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	_apron(k, h, hip, kneel, pts)
	_hood(k, h, pts, p)
	if eaten:
		k.wounds(h, BITES, 3, 0.075)
	else:
		# A scar sewn over the hump in linen, no two stitches alike.
		for i in 4:
			var u := 2.30 + 0.30 * i
			k.gouge(h, Vector2(u, 3.02 - 0.05 * (i % 2)), Vector2(u + [0.10, -0.06, 0.12, 0.02][i], 3.36 + [0.04, 0.10, 0.0, 0.06][i]), 0.06, LINEN)
	_arms(k, h, p, eye)
	return k



static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool, air: float, wide: float) -> void:
	var step: float = p.get("step", 0.15)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.46, -0.15, 0.0)
		if kneel:
			var knee := Vector3(s * 0.62, 0.34, hip.z + (0.75 if s > 0.0 else 0.55))
			k.dark.tube([top, top.lerp(knee, 0.5) + Vector3(s * 0.1, 0.1, 0), knee, knee + Vector3(0, -0.14, 0.05)], [0.46, 0.46, 0.36, 0.30], INK, 8)
			k.dark.tube([knee + Vector3(0, -0.06, -0.1), Vector3(s * 0.66, 0.22, hip.z - 0.75), Vector3(s * 0.70, 0.18, hip.z - 1.20)], [0.28, 0.24, 0.20], INK, 7)
			continue
		var foot := Vector3(s * (0.55 + wide), 0.16, hip.z * 0.5 + step * s * 0.95)
		if air > 0.0:
			foot = Vector3(s * (0.7 + wide), hip.y - 1.15 + (0.35 if s > 0.0 else 0.0), hip.z - 0.45 + 0.75 * s * step)
		var knee := Knife.joint(top, foot, 0.84, 0.84, Vector3(s * 0.25, 0, 1))
		k.dark.tube([top, top.lerp(knee, 0.5), knee, knee.lerp(foot, 0.4), foot], [0.48, 0.46, 0.34, 0.36, 0.25], INK, 8)
		k.dark.tube([foot + Vector3(0, 0.02, -0.26), foot + Vector3(0, 0.03, 0.02), foot + Vector3(s * 0.06, 0.0, 0.40), foot + Vector3(s * 0.10, -0.06, 0.66)], [0.20, 0.27, 0.23, 0.10], INK, 8)
		k.sliver(knee + Vector3(s * 0.14, 0.22, 0.34), knee + Vector3(s * 0.20, -0.55, 0.28), 0.06, Vector3(s * 0.5, 0.3, 0.8).normalized())
		k.pale.tube([foot + Vector3(0, 0.30, -0.22), foot + Vector3(0, 0.34, 0.24)], [0.05, 0.06], LINEN, 4)


## The apron: linen down his front, soaked from the hem; red is there once.
static func _apron(k: Knife, h: Knife.Hide, hip: Vector3, kneel: bool, _pts: Array) -> void:
	var top := h.at(2.55, 0.0, 0.07)
	var mid := h.at(1.75, 0.0, 0.10)
	var low := h.at(0.95, 0.0, 0.12)
	var end := low + Vector3(0, -(hip.y - 0.22 if not kneel else 0.75) * 0.92, 0.18)
	if end.y < 0.18:
		end.y = 0.18
	var path := Knife.curve([top, mid, low, end], 2)
	var ahead := h.turn(1.2).z
	k.strap(k.pale, path, [0.40, 0.46, 0.54, 0.60, 0.66, 0.72, 0.78], 0.07, ahead, LINEN)
	var left := ahead.cross(Vector3.UP).normalized() * -1.0
	var out := ahead * 0.05
	# The hem is torn, and never in the same place twice.
	var fell: Vector3 = (end - path[path.size() - 2]).normalized()
	fell.y = maxf(fell.y, -0.75)
	for c: Array in [[-0.62, 0.17, 0.30], [-0.24, 0.22, 0.14], [0.12, 0.15, 0.36], [0.40, 0.15, 0.10], [0.64, 0.13, 0.26]]:
		var at := end + left * float(c[0])
		var tooth := at + fell * float(c[2]) + left * 0.06
		tooth.y = maxf(tooth.y, 0.06)
		k.marks.tri(at - left * float(c[1]) + ahead * 0.05, at + left * float(c[1]) + ahead * 0.05, tooth, INK, at - ahead)
	# What soaked into it stands up it like flames, the tallest off the middle.
	for c: Array in [[-0.66, 0.50, 0.11], [-0.36, 0.95, 0.15], [-0.06, 0.42, 0.10], [0.24, 1.25, 0.17], [0.56, 0.62, 0.12]]:
		var foot := end + left * float(c[0]) + out * 1.2
		var tip := end.lerp(low, minf(1.0, float(c[1]))) + left * float(c[0]) * 0.72 + out * 1.2
		k.marks.tri(foot - left * float(c[2]), foot + left * float(c[2]), tip, INK, foot - ahead)
	var spot := end.lerp(low, 0.62) + left * -0.20 + out * 1.5
	k.marks.tri(spot + left * 0.16 + Vector3(0, -0.05, 0), spot - left * 0.13 + Vector3(0, 0.04, 0), spot + left * 0.03 + Vector3(0, -0.62, 0.06), RED, spot - ahead)
	# The strap over his neck, and the badge of his office on the belt.
	for s: float in [-1.0, 1.0]:
		k.whip(k.pale, [top + left * 0.34 * s, h.at(3.2, s * 0.62, 0.05), h.at(4.0, s * 1.1, 0.05)], 0.065, 0.05, LINEN, 4)
	k.marks.gem(h.at(1.1, -0.62, 0.10), h.out(1.1, -0.62), 0.24, TRIM)


## The hood: one black tooth of cloth sunk before the hump, with nothing in it
## but two cuts, on a torn collar of bone so that it does not drown in the back.
static func _hood(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> void:
	var neck: Vector3 = pts[4]
	var f := h.turn(5.0)
	var along := f.y
	var ahead := f.z
	# Tip his face up to the page whatever his back does.
	var droop: float = 0.0 if p.get("kneel", false) else 1.0
	var face := (along * 0.75 - ahead * 0.10 + Vector3.UP * (0.50 * droop)).normalized()
	var up := (Vector3.UP * 1.0 - h.turn(4.0).z * 0.2)
	up = (up - face * up.dot(face)).normalized()
	var left := up.cross(face)
	var mid := neck + face * 0.30 + up * 0.12
	# A broken crescent catches the light under his hood.
	var collar := []
	for i in 12:
		var a := lerpf(-1.57, 1.42, i / 11.0)
		collar.append(mid + left * sin(a) * 0.86 - up * cos(a) * 0.75 + face * (0.08 + 0.09 * cos(a)))
	k.strap(k.pale, collar, [0.02, 0.06, 0.09, 0.11, 0.13, 0.16, 0.15, 0.13, 0.10, 0.065, 0.04, 0.01], 0.08, face, BONE)
	# The hood itself, its point thrown back and to one side.
	var head := Knife.Hide.new([mid - face * 0.40, mid - face * 0.05, mid + face * 0.22 + up * 0.02, mid + face * 0.34 + up * 0.06], [0.50, 0.70, 0.54, 0.22], 0.0, 2, Callable(), up)
	k.skin(k.dark, head, 12, INK)
	k.dark.tube([mid + up * 0.18 + face * 0.10, mid + up * 0.66 + face * 0.02, mid + up * 1.08 - face * 0.10 + left * 0.12, mid + up * 1.44 - face * 0.20 + left * 0.16], [0.60, 0.40, 0.20, 0.03], INK, 9)
	# The hem of its mouth, a bone line broken in two places, and what looks out.
	var hole := mid + face * 0.52 + up * 0.0
	k.dark.gem(hole - face * 0.20, face, 0.33, INK)
	if not p.get("blind", false):
		k.slits(hole + face * 0.10 + up * 0.06, (face + up * 0.3).normalized(), left, 0.11, 0.23)
	# One long cut on the crown, one stitch.
	k.sliver(mid + up * 1.0 - face * 0.14 + left * 0.10, mid + up * 0.50 + face * 0.34 - left * 0.10, 0.085, (up + face * 0.4).normalized(), BONE, left * 0.08)


static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, eye: Vector3) -> void:
	var frames := h.turn(3.0)
	var shoulders := [h.at(3.15, -PI * 0.5, -0.36), h.at(3.15, PI * 0.5, -0.36)]
	var lens := Vector2(1.42, 1.38)
	var widths := [0.60, 0.46, 0.36, 0.42, 0.27]
	var has_axe: bool = p.get("axe", true) and not p.get("stood", false) and p.has("grip")
	var right: Vector3 = p.get("grip", p.get("right", Vector3.ZERO))
	var left: Vector3 = p.get("left", Vector3.ZERO)
	var axis: Vector3 = (p.get("axis", Vector3.UP) as Vector3).normalized()
	var edge: Vector3 = p.get("edge", Vector3.RIGHT)
	if absf(edge.y) < 0.85:
		# The flat of it is turned to the page: that is the picture of him.
		var flat := axis.cross(eye).normalized()
		edge = flat * (1.0 if flat.dot(edge) >= 0.0 else -1.0)
		# In the stone, the big sharp side is the side that is buried, seen
		# from any quarter (the user's ask of 2026-12-14: the sideways edge
		# read as the axe driven in back first).
		if p.get("lodged", false) or p.has("split"):
			edge = flat * (1.0 if flat.y <= 0.0 else -1.0) + Vector3.DOWN * 0.5
	var both := p.has("off")
	if both:
		left = right + axis * float(p.off)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to := right if s == 0 else left
		var from: Vector3 = shoulders[s]
		var bend := (frames.x * side * 1.0 + Vector3.DOWN * 0.35 - frames.z * 0.5).normalized()
		if p.get("air", 0.0) > 0.0 or to.y > from.y + 0.4:
			bend = (frames.x * side * 1.2 + frames.z * 0.2).normalized()
		if s == 0 and p.get("gnawed", false):
			# His right arm picked to the bone, the hand that held the axe bare.
			k.picked(from, Knife.joint(from, to, lens.x, lens.y, bend), to, float(widths[0]) * 0.92, 0.12, Vector3.UP)
			continue
		var elbow := k.limb(k.dark, from, to, lens, bend, widths, INK, 9)
		# Three cuts on the arm, the long one along the top of it.
		var up := (Vector3.UP - (elbow - from).normalized() * (elbow - from).normalized().y).normalized()
		k.sliver(from.lerp(elbow, 0.12) + up * 0.56, from.lerp(elbow, 0.98) + up * 0.40, 0.09, up, BONE, (elbow - to).normalized() * 0.05)
		var low := (Vector3.UP - (to - elbow).normalized() * (to - elbow).normalized().y).normalized()
		k.sliver(elbow.lerp(to, 0.18) + low * 0.43, elbow.lerp(to, 0.82) + low * 0.30, 0.065, low)
		k.pale.tube([elbow.lerp(to, 0.84), elbow.lerp(to, 0.94)], [0.31, 0.31], LINEN, 9)
		var way := (to - elbow).normalized()
		if has_axe and (s == 0 or both):
			var fingers := axis.cross(way).normalized()
			k.hand(k.dark, to - fingers * 0.16 + way * 0.10, fingers if fingers.length_squared() > 0.1 else Vector3.RIGHT, way, 0.92, 1.0, INK, 0.05, side)
		else:
			k.hand(k.dark, to, way, up, 1.02, float(p.get("open", 0.75)), INK, 0.55, side)
	if has_axe:
		var blow: float = p.get("blow", 1.0)
		var long: float = p.get("long", 1.0)
		axe(k, right, axis, edge, float(p.get("butt", 0.75)), p.get("lodged", false), 1.42, blow, long)
		if p.get("drags", false):
			# The middle of the edge, where it bites the stone on the run
			# (charge_lane.gd strikes sparks and cuts the groove there).
			var at := Knife.set_to(right + axis * sqrt(blow) * long * 2.55, axis, edge)
			at.basis = Basis(at.basis.x * 1.42 * blow, at.basis.y * 1.42 * blow, at.basis.z)
			k.set_meta("iron", at * Vector3(1.37, -0.2, 0.0))
		var head := right + axis * 2.55 * sqrt(blow) * long
		if p.has("sweep"):
			# One hooked shaving from behind his right shoulder, narrowing
			# to a hair at the heel. The iron is clean on the next beat. For
			# the Ward's giant axe the same shaving is carried out to its head.
			var out := maxf(1.0, Vector2(head.x, head.z).length() / 5.35)
			var path := [Vector3(-4.3, 2.94, -1.6), Vector3(-5.09, 2.43, -0.17), Vector3(-5.38, 1.93, 1.17), Vector3(-5.12, 1.46, 2.45), Vector3(-4.28, 1.14, 3.64), Vector3(-3.12, 1.02, 4.47), Vector3(-1.6, 0.91, 4.95), Vector3(-0.15, 0.84, 5.22)]
			var wide: Array = [0.01, 0.14, 0.32, 0.48, 0.46, 0.72, 0.87, 0.94, 0.54]
			var fell := [Vector3(-5.96, 1.32, 1.15), Vector3(-5.71, 1.13, 2.69), Vector3(-4.83, 1.02, 4.12), Vector3(-3.64, 0.94, 4.96), Vector3(-1.85, 0.89, 5.46)]
			var thin: Array = [0.01, 0.074, 0.16, 0.2, 0.025]
			if out > 1.0:
				for i in path.size():
					path[i] = path[i] * Vector3(out, 1.0, out)
				for i in fell.size():
					fell[i] = fell[i] * Vector3(out, 1.0, out)
				var grow := sqrt(out)
				wide = wide.map(func(w: float) -> float: return w * grow)
				thin = thin.map(func(w: float) -> float: return w * grow)
			_streak(k, path + [head], wide, Vector3.UP)
			k.dark.tube(fell, thin, INK, 5)
		elif p.has("split"):
			_streak(k, [Vector3(-2.11, 6.66, -1.14), Vector3(-3.6, 6.51, 0.39), Vector3(-4.19, 5.92, 1.66), Vector3(-4.64, 4.92, 2.78), Vector3(-4.81, 3.83, 3.62), Vector3(-4.74, 2.31, 4.26), Vector3(-4.23, 1.03, 4.56), head], [0.01, 0.15, 0.23, 0.42, 0.64, 0.61, 0.79, 0.24], Vector3(-0.68, 0.26, 0.7))
			k.dark.tube([Vector3(-4.82, 6.42, 0.76), Vector3(-5.37, 5.34, 2.61), Vector3(-5.61, 3.77, 3.56), Vector3(-5.05, 1.64, 4.27)], [0.01, 0.11, 0.17, 0.01], INK, 5)
	elif p.get("stood", false):
		# Where he let go of it: on end in the stones, until it too falls.
		var tip: float = p.get("tip", 0.0)
		axe(k, Vector3(-2.2 - 1.1 * sin(tip), 1.8 * cos(tip) + 0.25, 0.9), Vector3(sin(tip) * 1.0, -cos(tip), 0.15), Vector3(0.9, 0.3, 0.1) if tip > 0.2 else Vector3(1, 0, 0), 1.2, false, 1.42)


## Cut two uneven channels out of a curved, solid stroke. Follow the
## strap's changing top plane so the bone stays flush as it turns.
static func _streak(k: Knife, path: Array, widths: Array, face: Vector3) -> void:
	k.strap(k.dark, path, widths, 0.09, face, INK)
	for cut: Array in [[1, -0.41, 0.129, 1], [3, 0.48, 0.078, 0]]:
		var last := []
		var end := path.size() - int(cut[3])
		for i in range(cut[0], end):
			var along: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[i - 1]).normalized()
			var across := along.cross(face).normalized()
			var top := across.cross(along).normalized()
			var u := float(i - int(cut[0])) / (end - 1 - int(cut[0]))
			var w := across * float(cut[2]) * sin(PI * pow(u, 1.45))
			var at: Vector3 = path[i] + top * 0.077 + across * float(widths[i]) * float(cut[1])
			if i > cut[0]:
				k.marks.quad(last[0], last[1], at + w, at - w, BONE, at - top)
			last = [at - w, at + w]


## The axe: a haft and one crescent as tall as a man, notched by use.
## On the blow the blade grows faster than the shaft. His grip stays put.
static func axe(k: Knife, grip: Vector3, axis: Vector3, edge: Vector3, butt: float, lodged: bool, size := 1.0, blow := 1.0, long := 1.0) -> void:
	axis = axis.normalized()
	var wood := axis * sqrt(blow) * long
	var at := Knife.set_to(grip + wood * 2.55, axis, edge)
	at.basis = Basis(at.basis.x * size * blow, at.basis.y * size * blow, at.basis.z)
	k.dark.tube([grip - axis * butt, grip - axis * (butt - 0.12), grip, grip + wood * 1.5, grip + wood * 3.05], [0.17, 0.12, 0.115, 0.115 * blow, 0.125 * blow], INK, 7)
	k.dark.tube([grip + wood * 3.0, grip + wood * 3.22], [0.17 * blow, 0.09 * blow], INK, 6)
	# Cord on the haft, wound by hand.
	for i in 4:
		var u: float = [0.42, 0.62, 0.86, 1.04][i]
		k.pale.tube([grip + axis * u, grip + axis * (u + [0.09, 0.13, 0.08, 0.11][i])], [0.16, 0.16], LINEN, 7)
	# Tall crescent, continuous outside edge. He turns the flat to the street.
	var line := [Vector2(-0.19, 0.38), Vector2(0.21, 0.49), Vector2(0.51, 0.90), Vector2(0.65, 1.42),
		Vector2(0.96, 1.11), Vector2(1.23, 0.64), Vector2(1.36, 0.23), Vector2(1.38, -0.25), Vector2(1.28, -0.71), Vector2(1.06, -1.10), Vector2(0.78, -1.45),
		Vector2(0.65, -1.03), Vector2(0.43, -0.65), Vector2(0.09, -0.39), Vector2(-0.23, -0.30)]
	k.plate(k.dark, line, at, 0.16, INK if size > 1.0 else INK_FAR)
	k.plate(k.dark, [Vector2(-0.08, 0.31), Vector2(-0.48, 0.35), Vector2(-0.59, 0.10), Vector2(-0.47, -0.24), Vector2(-0.08, -0.29)], at, 0.21, INK)
	for side: float in [1, -1]:
		var z := 0.098 * side
		var face := at.basis.z.normalized() * side
		for i in range(3, 10):
			var a: Vector2 = line[i]
			var b: Vector2 = line[i + 1]
			var wa := 0.19 * sin(PI * (i - 3) / 7.0)
			var wb := 0.19 * sin(PI * (i - 2) / 7.0)
			k.marks.quad(at * Vector3(a.x, a.y, z), at * Vector3(b.x, b.y, z), at * Vector3(b.x - wb, b.y, z), at * Vector3(a.x - wa, a.y, z), TRIM, at.origin - face * 9.0)
		if blow > 1.0:
			# The whetted bevel and two chips breaking its light.
			k.sliver(at * Vector3(0.89, 0.86, z), at * Vector3(0.94, -0.92, z), 0.092, face, BONE, at.basis.x * 0.18)
			k.sliver(at * Vector3(0.79, 0.65, z), at * Vector3(0.94, -0.04, z), 0.045, face, BONE, at.basis.x * 0.06)
			k.sliver(at * Vector3(1.34, -0.42, z + 0.01 * side), at * Vector3(0.83, -0.16, z + 0.01 * side), 0.068, face, INK)
			k.sliver(at * Vector3(1.23, -0.7, z + 0.01 * side), at * Vector3(0.88, -0.34, z + 0.01 * side), 0.035, face, INK)
		k.sliver(at * Vector3(0.04, 0.31, z), at * Vector3(0.65, 1.22, z), 0.048, face, BONE, -at.basis.x * 0.06)
		k.sliver(at * Vector3(-0.38, 0.32, z), at * Vector3(0.11, 0.26, z), 0.061, face)
	if lodged:
		# The stone it went into, heaved round where the edge bit.
		var foot := at.origin
		var down := at.basis.x
		if down.y < -0.01:
			foot += down * clampf(foot.y / -down.y, 0.0, 1.3)
		foot.y = 0.0
		for c: Array in [[0.4, 0.95, 0.15], [1.7, 0.60, 0.12], [2.9, 1.15, 0.17], [4.1, 0.55, 0.11], [5.3, 0.85, 0.14]]:
			var dir := Vector3(cos(c[0]), 0, sin(c[0]))
			var across := Vector3(-dir.z, 0, dir.x) * float(c[2])
			k.marks.tri(foot + dir * 0.25 - across + Vector3.UP * 0.05, foot + dir * 0.25 + across + Vector3.UP * 0.05, foot + dir * (0.5 + float(c[1])) + Vector3.UP * 0.05, INK, foot + Vector3.DOWN)
