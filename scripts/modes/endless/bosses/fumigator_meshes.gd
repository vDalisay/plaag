extends RefCounted
## The Fumigator, cut after the redesign's portrait and model sheet (docs/reference/
## woodcut/fumigator_portrait.webp, fumigator_sheet.webp): a tall hood whose point
## folds back, one sealed lens of the enemy's ink, a short canister snout, a hose
## from it through his left glove and over his shoulder to an upright tank strapped
## to his back, a long split leather coat belted over knee boots, and in his right
## glove a lidded pot that smokes. From far off the pot is the enemy's ink: it is
## what he throws. Right is -X. Vectors are metres from his feet.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const INK := Knife.INK
const TRIM := Knife.TRIM
const INK_FAR := Knife.INK_FAR
const RIM := 0.13
## Strokes that go where their mark is; the true are cut again for each quarter ("The Jet":
## the hose levelled down the lane is tipped down for a page that sees him from in front, up
## for one that sees his back, so that it is never a dot).
const AIMED := {"swing": false, "swing1": false, "heave": false, "throw": false, "after": false, "follow": false, "jet1": true, "jet2": true, "jet3": true, "jet_hit": true, "jet_past": true, "jet_back": true}
## The drawings in which his lens glints (figure.gd).
const GLINT := ["lift", "lift1", "heave", "prime3", "burst", "jet3", "censer2"]
const SHOWN := ["lift", "walk0", "throw", "walk2", "spent0", "ward0", "bow1", "heave"]
## Timed from their own start (figure.gd), so the pot leaves his glove and the cloud
## bursts on the drawings they do; "The Jet" and "The Censer" (pits.md) too.
const BLOWS := ["flask", "prime", "vapour", "bow", "vapour_rest", "jet", "jet_rest", "censer", "censer_rest", "bellows", "bellows_rest"]
## Each step of a held wind-up lands with a jolt, and the last is held shaking (as the
## Executioner's dash: executioner_meshes.gd).
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
## The pot leaves his glove at this share of its mark (fumigator.gd flies it from there).
const THROW_AT := 0.6
const HIP := 2.35
const POT := 0.85
## A puff of his smoke as his page cuts it: three billows, the greatest behind, each
## [middle, size, seed] in the puff's frame.
const LOBES := [[Vector2(0.0, 0.2), 0.78, 0.31], [Vector2(-0.5, -0.24), 0.52, 0.77], [Vector2(0.48, -0.3), 0.46, 0.12]]
## The page shortens what lies ahead on the street and he is drawn leaned back (figure.gd
## LEAN, the camera's 62 degrees: 0.883 / 0.583): what he lays on it facing the page is cut
## this much longer ahead, so that it lies on his ring.
const SPREAD := 1.515
## Where the page sees him from, in his own frame before he is turned (figure.gd LEAN).
const EYE := Vector3(0, 0.583, 0.812)
const LEAN := 0.46
## The far end of the Jet's lane, metres before his boots (fumigator.gd: 9 m from 1 m).
const LANE := 10.0
## The hose pitched further down for a page that sees "The Jet" from before him, up for one
## that sees his back, so that it is a lance from every quarter (degrees, by quarter).
const PITCH := [-12.0, 0.0, 24.0, 0.0]

## bend: waist, chest, shoulder, neck. rf, lf: his ankles. right: the glove with the
## pot; drop: the way the pot hangs from it (fling: out along his arm). left: the
## other glove; hose: it holds the hose. tip: degrees the head is bowed; look:
## degrees turned (less than nought is to his right). puff: which smoke the pot
## gives. bare: the pot has left his hand. pot_at: it stands on the street. pot: its
## size, growing as he winds up to throw it. valve: his left glove is on the tank's
## valve; swell: how far the tank is blown up; hiss: the gas got out round its cap;
## blown: the cap is off. smoke: his weather round him (banks, turn).
const POSES := {
	"walk0": {"bend": [8, 12, 18, 24], "twist": 6, "rf": Vector3(-0.34, 0.22, 0.55), "lf": Vector3(0.34, 0.36, -0.42), "trail": 0.08, "right": Vector3(-0.92, 2.55, -0.12), "drop": Vector3(0, -1, 0.22), "left": Vector3(0.22, 3.5, 1.0), "hose": true, "tip": 14, "look": -8, "puff": 0},
	"walk1": {"bend": [9, 13, 19, 26], "twist": 2, "bob": 0.08, "rf": Vector3(-0.34, 0.22, 0.06), "lf": Vector3(0.34, 0.56, 0.02), "right": Vector3(-0.92, 2.62, 0.14), "drop": Vector3(0, -1, 0.05), "left": Vector3(0.22, 3.56, 1.0), "hose": true, "tip": 12, "look": -14, "puff": 1},
	"walk2": {"bend": [8, 12, 18, 24], "twist": -6, "rf": Vector3(-0.34, 0.36, -0.42), "lf": Vector3(0.34, 0.22, 0.55), "trail": 0.08, "right": Vector3(-0.92, 2.55, 0.42), "drop": Vector3(0, -1, -0.22), "left": Vector3(0.24, 3.46, 0.98), "hose": true, "tip": 14, "look": -6, "puff": 2},
	"walk3": {"bend": [9, 13, 19, 26], "twist": -2, "bob": 0.08, "rf": Vector3(-0.34, 0.56, 0.02), "lf": Vector3(0.34, 0.22, 0.06), "right": Vector3(-0.92, 2.6, 0.2), "drop": Vector3(0, -1, -0.05), "left": Vector3(0.22, 3.56, 1.0), "hose": true, "tip": 12, "look": 0, "puff": 3},
	# He comes in with the pot held up by his head, and stoops to his work.
	"stand": {"bend": [2, 5, 12, 14], "rf": Vector3(-0.38, 0.22, 0.14), "lf": Vector3(0.38, 0.22, -0.06), "right": Vector3(-0.96, 2.52, 0.22), "left": Vector3(0.24, 3.62, 1.0), "hose": true, "tip": 2, "look": -6, "puff": 0},
	"lift": {"bend": [-4, -6, 2, 0], "twist": -14, "hip": 2.28, "rf": Vector3(-0.5, 0.22, 0.24), "lf": Vector3(0.48, 0.22, -0.14), "right": Vector3(-1.45, 4.9, 0.6), "left": Vector3(0.26, 3.7, 1.0), "hose": true, "tip": -12, "look": -26, "puff": 1},
	"lift1": {"bend": [-6, -9, -2, -4], "twist": -10, "hip": 2.28, "rf": Vector3(-0.5, 0.22, 0.24), "lf": Vector3(0.48, 0.22, -0.14), "right": Vector3(-1.4, 5.05, 0.5), "left": Vector3(0.26, 3.74, 1.0), "hose": true, "tip": -16, "look": -18, "puff": 2},
	"bow0": {"bend": [18, 28, 38, 42], "hip": 2.24, "rf": Vector3(-0.42, 0.22, 0.36), "lf": Vector3(0.42, 0.22, -0.16), "right": Vector3(-0.9, 2.0, 0.95), "left": Vector3(0.26, 3.1, 1.45), "hose": true, "tip": 40, "look": -8, "puff": 0},
	"bow1": {"bend": [32, 46, 56, 54], "hip": 2.0, "hem": 1.08, "rf": Vector3(-0.46, 0.22, 0.42), "lf": Vector3(0.46, 0.22, -0.2), "right": Vector3(-0.86, 1.85, 1.2), "left": Vector3(0.55, 1.75, 1.05), "tip": 52, "look": -12, "puff": 1},
	"bow2": {"bend": [36, 50, 60, 60], "hip": 1.98, "hem": 1.08, "rf": Vector3(-0.46, 0.22, 0.42), "lf": Vector3(0.46, 0.22, -0.2), "right": Vector3(-0.86, 1.8, 1.26), "left": Vector3(0.56, 1.7, 1.08), "tip": 58, "look": -2, "puff": 3},
	# The pot: swung back, further back and bigger, heaved up over him, let go, and his
	# arm goes after it; then up off the throw, the glove still out after it.
	"swing": {"bend": [12, 18, 24, 26], "twist": -32, "hip": 2.25, "rf": Vector3(-0.44, 0.22, -0.32), "lf": Vector3(0.42, 0.22, 0.52), "right": Vector3(-0.95, 2.35, -1.05), "drop": Vector3(0, -1, 0.35), "left": Vector3(0.95, 3.35, 1.05), "tip": 16, "look": 8, "puff": 1},
	"swing1": {"bend": [18, 26, 32, 30], "twist": -52, "hip": 2.12, "rf": Vector3(-0.50, 0.22, -0.42), "lf": Vector3(0.48, 0.22, 0.70), "right": Vector3(-1.25, 2.95, -1.55), "drop": Vector3(0.15, -1, 0.5), "left": Vector3(1.20, 3.45, 1.25), "open": 0.3, "tip": 20, "look": 14, "puff": 2, "pot": 1.0},
	"heave": {"bend": [-4, 0, 8, 10], "twist": 18, "hip": 2.3, "rf": Vector3(-0.44, 0.34, -0.42), "lf": Vector3(0.42, 0.22, 0.58), "right": Vector3(-0.55, 4.35, 1.35), "fling": true, "left": Vector3(1.05, 2.85, -0.25), "tip": -6, "look": 0, "puff": 2, "pot": 1.12},
	"throw": {"bare": true, "bend": [16, 28, 36, 32], "twist": 34, "hip": 2.24, "rf": Vector3(-0.46, 0.42, -0.5), "lf": Vector3(0.42, 0.22, 0.62), "trail": 0.14, "right": Vector3(-0.28, 3.3, 2.0), "left": Vector3(1.05, 2.9, -0.6), "tip": 22, "look": 0, "open": 0.7},
	"after": {"bare": true, "bend": [24, 36, 44, 40], "twist": 44, "hip": 2.18, "rf": Vector3(-0.44, 0.52, -0.44), "lf": Vector3(0.42, 0.22, 0.62), "trail": 0.16, "right": Vector3(0.15, 2.25, 1.65), "left": Vector3(1.05, 3.05, -0.75), "tip": 32, "look": 6, "open": 0.55},
	"follow": {"bare": true, "bend": [10, 18, 24, 24], "twist": 22, "hip": 2.28, "rf": Vector3(-0.44, 0.30, -0.44), "lf": Vector3(0.42, 0.22, 0.62), "trail": 0.1, "right": Vector3(-0.50, 3.15, 1.65), "left": Vector3(1.0, 3.0, -0.4), "tip": 12, "look": 0, "open": 0.4},
	# Fumigate: his left glove back on the tank's valve and turning it, the pot let down at
	# his side; then braced, lower and wider at every step while the tank blows up and its
	# hoops strain, the gas hissing out round the cap...
	"prime0": {"bend": [6, 10, 14, 18], "twist": 20, "hip": 2.3, "rf": Vector3(-0.52, 0.22, 0.30), "lf": Vector3(0.50, 0.22, -0.20), "right": Vector3(-1.05, 2.40, 0.40), "drop": Vector3(0, -1, 0.1), "valve": true, "open": 0.55, "tip": 6, "look": 38, "puff": 0, "hiss": 0.3},
	"prime1": {"bend": [14, 20, 26, 28], "twist": 8, "hip": 2.14, "rf": Vector3(-0.62, 0.22, 0.42), "lf": Vector3(0.60, 0.22, -0.30), "right": Vector3(-1.15, 2.25, 0.55), "drop": Vector3(-0.1, -1, 0.1), "valve": true, "open": 0.0, "tip": 22, "look": 12, "puff": 1, "swell": 1.32, "hiss": 0.6},
	"prime2": {"bend": [22, 30, 36, 36], "hip": 1.98, "rf": Vector3(-0.70, 0.22, 0.50), "lf": Vector3(0.68, 0.22, -0.32), "right": Vector3(-1.22, 2.05, 0.70), "drop": Vector3(-0.15, -1, 0.15), "valve": true, "open": 0.0, "tip": 30, "look": 0, "puff": 2, "swell": 1.75, "hiss": 1.0},
	"prime3": {"bend": [30, 40, 46, 44], "hip": 1.84, "rf": Vector3(-0.78, 0.22, 0.56), "lf": Vector3(0.74, 0.22, -0.36), "right": Vector3(-1.28, 1.90, 0.86), "drop": Vector3(-0.2, -1, 0.2), "valve": true, "open": 0.0, "tip": 38, "look": -4, "puff": 3, "swell": 2.2, "hiss": 1.4},
	# ...and it bursts: thrown up and back with his arms flung wide, the cap blown off the
	# tank and the gas out round him; past it, further back.
	"burst": {"bend": [-14, -20, -18, -12], "hip": 2.42, "rf": Vector3(-0.62, 0.30, 0.20), "lf": Vector3(0.60, 0.30, -0.10), "right": Vector3(-2.10, 4.20, 0.40), "fling": true, "left": Vector3(2.00, 4.40, 0.30), "open": 1.0, "tip": -30, "look": 0, "puff": -1, "swell": 1.05, "blown": 1.0, "smoke": [3, 0.2]},
	"burst1": {"bend": [-22, -30, -26, -18], "twist": -6, "hip": 2.30, "rf": Vector3(-0.62, 0.22, 0.35), "lf": Vector3(0.60, 0.22, -0.15), "trail": 0.1, "right": Vector3(-2.20, 3.85, -0.20), "fling": true, "left": Vector3(2.10, 4.05, -0.30), "open": 0.9, "tip": -40, "look": 6, "puff": -1, "blown": 0.6, "smoke": [3, 0.7]},
	# Wards: low in his own smoke, the pot held out.
	"ward0": {"bend": [6, 10, 16, 20], "hip": 2.2, "rf": Vector3(-0.5, 0.22, 0.22), "lf": Vector3(0.5, 0.22, -0.1), "right": Vector3(-1.0, 3.7, 1.3), "left": Vector3(0.24, 3.42, 1.05), "hose": true, "tip": 10, "look": -10, "puff": -1, "smoke": [3, 0.0]},
	"ward1": {"bend": [8, 12, 18, 24], "hip": 2.2, "rf": Vector3(-0.5, 0.22, 0.22), "lf": Vector3(0.5, 0.22, -0.1), "right": Vector3(-1.0, 3.8, 1.28), "left": Vector3(0.24, 3.4, 1.05), "hose": true, "tip": 14, "look": -4, "puff": -1, "smoke": [3, 0.9]},
	# Spent: down on one knee, the pot set by him, the head hanging.
	"spent0": {"kneel": true, "bare": true, "bend": [22, 38, 54, 62], "hem": 1.3, "rf": Vector3(-0.36, 0.12, -0.9), "lf": Vector3(0.42, 0.22, 0.55), "right": Vector3(-0.98, 0.22, 0.85), "left": Vector3(0.62, 1.3, 0.95), "pot_at": Vector3(-1.5, 0.0, 0.5), "tip": 62, "look": -12, "open": 0.2, "puff": 0},
	"spent1": {"kneel": true, "bare": true, "bend": [26, 44, 60, 70], "hem": 1.3, "rf": Vector3(-0.36, 0.12, -0.9), "lf": Vector3(0.42, 0.22, 0.55), "right": Vector3(-1.0, 0.22, 0.9), "left": Vector3(0.6, 1.25, 0.98), "pot_at": Vector3(-1.5, 0.0, 0.5), "tip": 72, "look": -4, "open": 0.2, "puff": 2},
	"flinch": {"bend": [-12, -20, -18, -14], "twist": 20, "hip": 2.3, "rf": Vector3(-0.4, 0.22, 0.36), "lf": Vector3(0.4, 0.32, -0.32), "trail": 0.24, "right": Vector3(-1.65, 3.3, 0.45), "drop": Vector3(-0.45, -1, 0.1), "left": Vector3(1.6, 3.6, 0.35), "tip": -22, "look": 14, "puff": 3},
	# "The Jet": the pot hooked on his belt (slung) and the hose taken off his shoulder in both
	# fists, its nozzle swinging; then levelled down the lane like a lance while the tank swells
	# out beside him in three steps, its hoops straining, braced further back at each; the jet
	# on the drawing the lane bites, the column of it as long as the lane, and he is thrown back
	# on his heels; the hose bucks up; down; then the tank hangs slack and he wrestles the hose.
	# hold: where the right and left gloves have the hose, the nozzle and the way it hangs.
	# lance: the right glove's hold, the hose's pitch (degrees up), its reach past that glove to
	# the nozzle and its turn (degrees to his left). jet: what comes out (1 the column down the
	# lane, 2 bucking up off it, 3 the last gout, 4 a wisp); spit: the hiss at the nozzle.
	"jet0": {"bend": [6, 8, 12, 14], "twist": 12, "hip": 2.3, "rf": Vector3(-0.46, 0.22, 0.06), "lf": Vector3(0.46, 0.22, 0.34), "slung": true, "hold": [Vector3(0.0, 3.95, 1.05), Vector3(0.72, 4.5, 0.6), Vector3(-0.3, -1.0, 0.35)], "tip": -6, "look": 24, "swell": 1.0},
	"jet1": {"bend": [4, 0, 6, 12], "twist": -18, "hip": 2.2, "rf": Vector3(-0.56, 0.22, -0.46), "lf": Vector3(0.50, 0.22, 0.62), "trail": -0.06, "slung": true, "aim": true, "lance": [Vector3(-0.30, 2.62, 0.62), -10.0, 1.8, 6.0], "tip": 12, "look": 4, "swell": 1.32, "hiss": 0.6},
	"jet2": {"bend": [-4, -10, -4, 6], "twist": -22, "hip": 2.06, "rf": Vector3(-0.64, 0.22, -0.62), "lf": Vector3(0.56, 0.22, 0.74), "trail": -0.04, "slung": true, "aim": true, "lance": [Vector3(-0.28, 2.5, 0.52), -9.0, 1.85, 6.0], "spit": 0.5, "tip": 6, "look": 6, "swell": 1.75, "hiss": 1.0},
	"jet3": {"bend": [-12, -18, -10, 0], "twist": -26, "hip": 1.94, "rf": Vector3(-0.70, 0.22, -0.76), "lf": Vector3(0.60, 0.22, 0.82), "slung": true, "aim": true, "lance": [Vector3(-0.26, 2.4, 0.44), -8.0, 1.9, 6.0], "spit": 1.0, "tip": -2, "look": 6, "swell": 2.2, "hiss": 1.4},
	"jet_hit": {"bend": [-20, -28, -20, -10], "twist": -14, "hip": 2.12, "rf": Vector3(-0.62, 0.22, -0.92), "lf": Vector3(0.56, 0.46, 0.70), "trail": 0.12, "slung": true, "aim": true, "lance": [Vector3(-0.28, 2.66, 0.34), -6.0, 1.85, 4.0], "jet": 1, "tip": -16, "look": 4, "swell": 1.2, "hiss": 0.4},
	"jet_past": {"bend": [-24, -34, -26, -16], "twist": -6, "hip": 2.2, "rf": Vector3(-0.62, 0.22, -1.0), "lf": Vector3(0.52, 0.56, 0.62), "trail": 0.16, "slung": true, "aim": true, "lance": [Vector3(-0.30, 2.95, 0.30), 48.0, 1.7, -8.0], "jet": 2, "tip": -26, "look": -6, "swell": 0.95},
	"jet_back": {"bend": [10, 16, 20, 22], "twist": -12, "hip": 2.14, "rf": Vector3(-0.60, 0.22, -0.62), "lf": Vector3(0.54, 0.22, 0.58), "slung": true, "aim": true, "lance": [Vector3(-0.34, 2.38, 0.66), -30.0, 1.6, 10.0], "jet": 3, "tip": 24, "look": 6, "swell": 0.85},
	"jet_rest0": {"bend": [18, 26, 32, 30], "twist": -26, "hip": 2.08, "rf": Vector3(-0.58, 0.22, -0.40), "lf": Vector3(0.54, 0.22, 0.52), "slung": true, "lance": [Vector3(-0.42, 2.25, 0.72), -38.0, 1.5, 34.0], "spit": 0.35, "tip": 32, "look": 26, "swell": 0.8},
	"jet_rest1": {"bend": [22, 30, 36, 36], "twist": -6, "hip": 2.06, "rf": Vector3(-0.58, 0.22, -0.30), "lf": Vector3(0.54, 0.22, 0.46), "slung": true, "lance": [Vector3(-0.48, 2.3, 0.62), -22.0, 1.5, -32.0], "tip": 26, "look": -22, "swell": 0.82},
	# "The Bellows": a great pair of bellows, 1.5 m, in both gloves before his belly, its nozzle
	# down the gust's lane: taken up; drawn wide open as he leans back; braced lower, held wide
	# and shaking; slammed shut as the gust goes, lunging after it; then worked open and shut
	# while it blows. bellows: the middle of its boards' back ends, its pitch (degrees up), how
	# far open (radians) and its turn (degrees to his left); blow: what comes out of the nozzle.
	"bellows0": {"bend": [6, 8, 12, 14], "twist": 4, "hip": 2.3, "rf": Vector3(-0.46, 0.22, 0.06), "lf": Vector3(0.46, 0.22, 0.34), "slung": true, "bellows": [Vector3(0.0, 2.75, 0.62), -6.0, 0.30, 0.0], "tip": 8, "look": 0},
	"bellows1": {"bend": [-4, -10, -4, 6], "twist": -6, "hip": 2.16, "rf": Vector3(-0.60, 0.22, -0.55), "lf": Vector3(0.54, 0.22, 0.70), "trail": -0.04, "slung": true, "bellows": [Vector3(0.0, 2.92, 0.50), -4.0, 0.62, 0.0], "tip": 4, "look": 2},
	"bellows2": {"bend": [-10, -16, -8, 2], "twist": -8, "hip": 2.0, "rf": Vector3(-0.68, 0.22, -0.74), "lf": Vector3(0.58, 0.22, 0.80), "slung": true, "bellows": [Vector3(0.0, 2.80, 0.48), -6.0, 0.74, 0.0], "tip": 0, "look": 2},
	"bellows_hit": {"bend": [16, 22, 24, 18], "twist": 4, "hip": 2.04, "rf": Vector3(-0.62, 0.22, -0.86), "lf": Vector3(0.56, 0.40, 0.84), "trail": 0.12, "slung": true, "bellows": [Vector3(0.0, 2.40, 0.86), -16.0, 0.05, 0.0], "blow": 1.0, "tip": 16, "look": 0},
	"bellows_rest0": {"bend": [10, 14, 18, 18], "twist": 2, "hip": 2.1, "rf": Vector3(-0.60, 0.22, -0.70), "lf": Vector3(0.56, 0.22, 0.74), "slung": true, "bellows": [Vector3(0.0, 2.56, 0.76), -12.0, 0.38, 0.0], "tip": 12, "look": 0},
	"bellows_rest1": {"bend": [16, 22, 24, 20], "twist": 4, "hip": 2.06, "rf": Vector3(-0.60, 0.22, -0.70), "lf": Vector3(0.56, 0.22, 0.74), "slung": true, "bellows": [Vector3(0.0, 2.44, 0.84), -15.0, 0.06, 0.0], "blow": 0.7, "tip": 16, "look": 0},
	# "The Censer": the pot let down on a chain from his right glove; swung at his hip, out
	# behind him and across before him; swung round over his hood, up on his toes, the chain
	# longer and the pot bigger, its smoke trailing; slammed down on the street at full reach
	# beside him as the ring bites, the smoke bursting out of it; past it, lower; up, the chain
	# taut; then reeled in hand over hand along the street. chain: where the pot is (the bail's
	# top, the pot hanging on along the chain; or its foot when it is on the street, `ground`);
	# reel: the left glove's hold on the chain as he hauls it; burst: the smoke out round it.
	"censer0": {"bend": [6, 10, 16, 20], "twist": -6, "rf": Vector3(-0.42, 0.22, 0.10), "lf": Vector3(0.42, 0.22, 0.20), "right": Vector3(-1.0, 3.25, 1.0), "chain": [Vector3(-1.08, 1.85, 1.12), false], "left": Vector3(0.22, 3.5, 1.0), "hose": true, "tip": 22, "look": -24, "puff": 1},
	"censer1": {"bend": [8, 12, 16, 20], "twist": -24, "hip": 2.28, "rf": Vector3(-0.50, 0.22, -0.10), "lf": Vector3(0.48, 0.22, 0.34), "right": Vector3(-1.25, 2.85, 0.25), "chain": [Vector3(-2.75, 1.75, -0.75), false], "left": Vector3(0.24, 3.45, 1.0), "hose": true, "tip": 14, "look": -36, "pot": 0.95, "puff": 2},
	"censer1b": {"bend": [10, 14, 18, 22], "twist": 16, "hip": 2.28, "rf": Vector3(-0.50, 0.22, 0.26), "lf": Vector3(0.48, 0.22, -0.06), "right": Vector3(-0.85, 2.85, 0.95), "chain": [Vector3(0.45, 1.65, 2.35), false], "left": Vector3(0.26, 3.45, 1.0), "hose": true, "tip": 18, "look": 10, "pot": 0.95, "puff": 3},
	"censer2": {"bend": [-6, -8, -2, 0], "twist": -20, "hip": 2.42, "rf": Vector3(-0.46, 0.36, 0.10), "lf": Vector3(0.46, 0.36, 0.10), "right": Vector3(-0.85, 5.55, 0.35), "chain": [Vector3(-3.05, 5.85, -0.75), false], "wake": [Vector3(-2.2, 6.2, 1.5), 0.9], "left": Vector3(1.25, 3.4, 0.75), "open": 0.8, "tip": -14, "look": -30, "pot": 1.18, "puff": -1},
	"censer2b": {"bend": [-8, -10, -4, -2], "twist": 18, "hip": 2.42, "rf": Vector3(-0.46, 0.36, 0.10), "lf": Vector3(0.46, 0.36, 0.10), "right": Vector3(-0.45, 5.6, 0.2), "chain": [Vector3(1.85, 6.05, -1.7), false], "wake": [Vector3(-0.6, 6.4, -2.6), 0.9], "left": Vector3(1.25, 3.35, 0.85), "open": 0.8, "tip": -18, "look": 22, "pot": 1.22, "puff": -1},
	"censer_hit": {"bend": [20, 28, 32, 32], "twist": -34, "hip": 2.0, "rf": Vector3(-0.92, 0.22, 0.25), "lf": Vector3(0.44, 0.22, -0.30), "right": Vector3(-1.75, 2.35, 0.65), "chain": [Vector3(-3.4, 0.0, 0.7), true], "burst": 1.0, "left": Vector3(1.0, 3.6, -0.2), "open": 0.9, "tip": 34, "look": -34, "pot": 1.25, "puff": -1},
	"censer_past": {"bend": [30, 38, 42, 42], "twist": -38, "hip": 1.86, "rf": Vector3(-1.0, 0.22, 0.30), "lf": Vector3(0.46, 0.30, -0.42), "trail": 0.08, "right": Vector3(-1.95, 1.95, 0.7), "chain": [Vector3(-3.5, 0.0, 0.8), true], "burst": 1.5, "left": Vector3(1.1, 3.4, -0.4), "open": 0.9, "tip": 44, "look": -30, "pot": 1.25, "puff": -1},
	"censer_back": {"bend": [10, 14, 18, 22], "twist": -24, "hip": 2.18, "rf": Vector3(-0.80, 0.22, 0.20), "lf": Vector3(0.44, 0.22, -0.22), "right": Vector3(-1.1, 3.1, 0.45), "chain": [Vector3(-3.2, 0.0, 0.75), true], "left": Vector3(0.9, 3.3, 0.2), "open": 0.6, "tip": 22, "look": -32, "pot": 1.1, "puff": 2},
	"censer_rest0": {"bend": [14, 20, 24, 26], "twist": -16, "hip": 2.2, "rf": Vector3(-0.52, 0.22, 0.10), "lf": Vector3(0.48, 0.22, 0.24), "right": Vector3(-0.55, 3.6, 0.85), "chain": [Vector3(-2.35, 0.0, 1.3), true], "reel": Vector3(-1.15, 2.55, 1.25), "left": Vector3(-1.15, 2.55, 1.25), "tip": 30, "look": -26, "pot": 1.0, "puff": 1},
	"censer_rest1": {"bend": [16, 22, 26, 28], "twist": -10, "hip": 2.18, "rf": Vector3(-0.52, 0.22, 0.14), "lf": Vector3(0.48, 0.22, 0.20), "right": Vector3(-1.2, 2.45, 1.2), "chain": [Vector3(-1.85, 0.0, 1.4), true], "reel": Vector3(-0.3, 3.55, 0.95), "left": Vector3(-0.3, 3.55, 0.95), "tip": 28, "look": -18, "pot": 0.95, "puff": 3},
	# Thrown back; then the coat comes down round the tank, and the mask comes off.
	"fall0": {"bare": true, "bend": [-18, -28, -30, -26], "twist": 14, "hip": 2.1, "rf": Vector3(-0.4, 0.22, 0.48), "lf": Vector3(0.42, 0.36, 0.22), "right": Vector3(-1.85, 4.15, -0.3), "left": Vector3(1.9, 4.25, -0.2), "tip": -40, "look": 10, "open": 0.0, "pot_at": Vector3(-1.6, 0.0, 0.9), "puff": 1},
	"fall1": {"heap": 2.3, "spread": 1.05, "tip": 10},
	"fall2": {"heap": 1.25, "spread": 1.4, "tip": 50},
	"fall3": {"heap": 0.55, "spread": 1.75, "tip": 80, "shed": true},
	# Half eaten on his feast (feast.gd): the heap of his coat opened, him in it.
	"half_eaten": {"heap": 0.55, "spread": 1.75, "tip": 80, "shed": true, "gnawed": true},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var n := floori(since * 12.0)
	match action:
		"walk", "walk_in":
			# The heel lands on the first drawing of each stride.
			var i := posmod(beat / 4, 4)
			return ["walk%d" % i, 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.96, 1.03) if beat % 4 == 0 and i % 2 == 0 else Vector3.ONE]
		"entrance":
			if t < 0.16:
				return ["stand", 0.0, 0.5, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
			if t < 0.55:
				return ["lift" if beat % 6 < 3 else "lift1", 0.0, 0.4]
			return ["bow0" if t < 0.62 else "bow1" if t < 0.86 else "walk1", 0.0, 0.4]
		"taunt":
			return ["stand" if t < 0.15 else "lift" if beat % 6 < 3 else "lift1", 0.0, 0.5]
		"rage":
			if t < 0.3:
				return ["prime1", 0.0, 0.6, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
			return ["prime2" if beat % 4 < 2 else "prime3", 0.0, 0.6, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
		"flask":
			return _pot_throw(t, since)
		"censer":
			return _swing(t, since)
		"censer_rest":
			# Slammed down as the rest begins, past it lower, up with the chain taut; then
			# reeled in hand over hand (a jolt at each haul), and he stands for the walk.
			if n < 1:
				return ["censer_hit", 0.0, 0.4, 0.0, 0.0, Vector3(1.08, 0.88, 1.08)]
			if n < 3:
				return ["censer_past", 0.0, 0.4]
			if n < 4:
				return ["censer_back", 0.0, 0.4]
			if _left(t, since) < 0.17:
				return ["stand", 0.0, 0.5]
			return ["censer_rest%d" % posmod((n - 4) / 2, 2), 0.0, 0.5, 0.0, 0.0, JOLT if n % 2 == 0 else Vector3.ONE]
		"prime":
			return _prime(t, since)
		"jet":
			return _jet(t, since)
		"bellows":
			return _bellows_up(t, since)
		"bellows_rest":
			# Slammed shut as the gust goes; then worked open and shut, a jolt at each blow, for
			# as long as it blows; he stands for the walk.
			if n < 1:
				return ["bellows_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08)]
			if _left(t, since) < 0.17:
				return ["stand", 0.0, 0.5]
			return ["bellows_rest%d" % posmod((n - 1) / 2, 2), 0.0, 0.6, 0.0, 0.0, JOLT if (n - 1) % 4 == 2 else Vector3.ONE]
		"jet_rest":
			# The jet still going as the rest begins; the hose bucks up, comes down with a
			# last gout; then the tank hangs slack and he wrestles the hose as it whips, and
			# stands for the walk.
			if n < 1:
				return ["jet_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08)]
			if n < 3:
				return ["jet_past", 0.0, 1.0]
			if n < 4:
				return ["jet_back", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.93, 1.05)]
			if _left(t, since) < 0.17:
				return ["stand", 0.0, 0.5]
			return ["jet_rest%d" % posmod((n - 4) / 2, 2), 0.0, 0.6, 0.0, 0.0, JOLT if n % 2 == 0 else Vector3.ONE]
		"vapour":
			# The cloud bursts out of him as `fumigate` begins (fumigator.gd _release): flung
			# wide and back, past it; then he stands in it with his pot held up, smoking.
			if n < 2:
				return ["burst", 0.0, 0.5, 0.0, 0.0, Vector3(1.1, 0.88, 1.1) if n == 0 else Vector3.ONE]
			if n < 4:
				return ["burst1", 0.0, 0.5]
			if n < 6 or _left(t, since) < 0.25:
				return ["stand", 0.0, 0.5]
			return ["lift" if (n / 3) % 2 == 0 else "lift1", 0.0, 0.5]
		"bow", "vapour_rest":
			return _bow(t, since, action)
		"ward":
			return _ward(since, beat)
		"exhausted":
			# Down on his knee with a bump, then the boil.
			if since < 1.0 / 12.0:
				return ["spent1", 0.0, 0.35, 0.0, 0.0, Vector3(1.07, 0.88, 1.07)]
			return ["spent%d" % posmod(beat / 6, 2), 0.0, 0.35]
		"death":
			if t < 0.22:
				return ["fall0", 0.0, 0.4]
			if t < 0.40:
				# The coat comes down round the tank with a thud.
				return ["fall1", 0.0, 0.4, 0.0, 0.0, Vector3(1.08, 0.84, 1.08) if t < 0.27 else Vector3.ONE]
			if t < 0.62:
				return ["fall2", 0.0, 0.4]
			return ["fall3", 0.0, 0.4, 0.0, 0.0, Vector3(1.05, 0.9, 1.05) if t < 0.67 else Vector3.ONE]
		"half_eaten":
			return ["half_eaten", 0.0, 0.4]
	return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]


## What is left of a blow (BLOWS: `t` is the exact phase where the drawing starts, and
## `since` the drawing's middle, from the blow's start), read back from the two.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## The pot (fumigator.gd: `mark_pot`, 1.15 s): swung back, further back and bigger, heaved
## up over him held shaking (each step landing with a jolt), thrown on the drawing it
## leaves his glove (THROW_AT of the mark; fumigator.gd flies it from there to land as the
## mark ends), past, up off it.
static func _pot_throw(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		# `_left` cannot be read on the first drawing (its phase is next to nothing).
		return ["swing", 0.0, 1.0, 0.0, 0.0, JOLT]
	var length := since + _left(t, since)
	var at := floori(length * THROW_AT * 12.0)
	if n < at:
		if n >= at - 3:
			return ["heave", 0.0, 1.0, 0.0, 0.0, JOLT if n == at - 3 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
		if n >= 2:
			return ["swing1", 0.0, 1.0, 0.0, 0.0, JOLT if n == 2 else Vector3.ONE]
		return ["swing", 0.0, 1.0]
	if n < at + 1:
		return ["throw", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.94, 1.05) if n == at else Vector3.ONE]
	if n < at + 3:
		return ["after", 0.0, 1.0]
	return ["follow", 0.0, 1.0]


## Fumigate (fumigator.gd: `prime`, 1.65 s, the cloud let out as it ends): his glove back
## on the valve, then braced lower in three steps as the tank swells (each landing with a
## jolt), the last held shaking; the burst is `vapour`'s first drawing.
static func _prime(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n < 3:
		return ["prime0", 0.0, 0.6, 0.0, 0.0, JOLT if n == 0 else Vector3.ONE]
	var length := since + _left(t, since)
	var steps := [["prime1", 3], ["prime2", floori((length - 0.95) * 12.0)], ["prime3", floori((length - 0.5) * 12.0)]]
	var step := 0
	for i in steps.size():
		if n >= int(steps[i][1]):
			step = i
	var first := int(steps[step][1])
	return [steps[step][0], 0.0, 0.6, 0.0, 0.0, JOLT if n == first else (SHAKE if step == 2 and n % 2 == 0 else Vector3.ONE)]


## "The Jet" (fumigator.gd: `jet`, 1.65 s, the lane struck as it ends): the hose taken off
## his shoulder, then levelled down the lane while the tank swells beside him in three steps
## (each landing with a jolt, the hose pitched for the page's quarter), the last held shaking;
## the jet out of the nozzle on the drawing the lane bites. No drawing between: the hold is
## the wind-up, the jet is one drawing.
static func _jet(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	# Taken off first (and `_left` cannot be read on the first drawing).
	if since < 0.25:
		return ["jet0", 0.0, 0.6, 0.0, 0.0, JOLT if n == 0 else Vector3.ONE]
	var left := _left(t, since)
	if left < 0.125:
		return ["jet_hit", 0.0, 1.0, 0.0, 0.0, Vector3(1.08, 0.88, 1.08) if left < 0.042 else Vector3.ONE]
	var steps := [["jet1", 0.25], ["jet2", since + left - 0.95], ["jet3", since + left - 0.5]]
	var step := 0
	for i in steps.size():
		if since >= float(steps[i][1]):
			step = i
	# The step's first drawing: the first whose middle (figure.gd) is past its start.
	var first := ceili(float(steps[step][1]) * 12.0 - 0.5)
	return [steps[step][0], 0.0, 1.0, 0.0, 0.0, JOLT if n == first else (SHAKE if step == 2 and n % 2 == 0 else Vector3.ONE)]


## "The Bellows" (fumigator.gd: `bellows`, 1.65 s, the gust let go as it ends): taken up half
## open, drawn wide as he leans back, then braced lower held wide and shaking, each step landing
## with a jolt; slammed shut on `bellows_rest`'s first drawing.
static func _bellows_up(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if since < 0.25:
		return ["bellows0", 0.0, 0.6, 0.0, 0.0, JOLT if n == 0 else Vector3.ONE]
	var left := _left(t, since)
	if left > 0.6:
		return ["bellows1", 0.0, 1.0, 0.0, 0.0, JOLT if n == 3 else Vector3.ONE]
	return ["bellows2", 0.0, 1.0, 0.0, 0.0, JOLT if left > 0.53 else (SHAKE if n % 2 == 0 else Vector3.ONE)]


## "The Censer" (fumigator.gd: `censer`, 1.65 s, the ring struck as it ends): the pot let
## down on its chain, swung at his hip (each swing two drawings, out behind him and across
## before him), then round over his hood for the last 0.75 s, the chain longer and the pot
## bigger, held shaking; slammed down at full reach on the drawing the ring bites.
static func _swing(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if since < 0.25:
		return ["censer0", 0.0, 0.4, 0.0, 0.0, JOLT if n == 0 else Vector3.ONE]
	var left := _left(t, since)
	if left < 0.125:
		return ["censer_hit", 0.0, 0.4, 0.0, 0.0, Vector3(1.08, 0.88, 1.08) if left < 0.042 else Vector3.ONE]
	var big := left < 0.75
	var first := ceili((since + left - 0.75) * 12.0 - 0.5) if big else 3
	var key := ("censer2" if big else "censer1") + ("b" if posmod((n - first) / 2, 2) == 1 else "")
	return [key, 0.0, 0.4, 0.0, 0.0, JOLT if n == first else (SHAKE if big and n % 2 == 0 else Vector3.ONE)]


## The cost, open: down into his bow with a squash, the boil, and up again to his walk for
## the last drawings.
static func _bow(t: float, since: float, _action: String) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["bow0", 0.0, 0.5, 0.0, 0.0, Vector3(1.05, 0.92, 1.05) if n == 0 else Vector3.ONE]
	var left := _left(t, since)
	if left < 0.17:
		return ["stand", 0.0, 0.5]
	if left < 0.34:
		return ["bow0", 0.0, 0.5]
	return ["bow1" if ((n - 2) / 5) % 2 == 0 else "bow2", 0.0, 0.5]


## His Ward's pots are marked as it begins and land 0.95 s on (fumigator.gd
## WARD_MARK_TIME): swung back, heaved, thrown at 0.6 s, past; then he stands in his smoke.
static func _ward(since: float, beat: int) -> Array:
	if since < 0.17:
		return ["swing", 0.0, 0.6, 0.0, 0.0, JOLT if since < 1.0 / 12.0 else Vector3.ONE]
	if since < 0.34:
		return ["swing1", 0.0, 0.6, 0.0, 0.0, JOLT if since < 0.25 else Vector3.ONE]
	if since < 0.59:
		return ["heave", 0.0, 0.6, 0.0, 0.0, JOLT if since < 0.42 else (SHAKE if beat % 2 == 0 else Vector3.ONE)]
	if since < 0.67:
		return ["throw", 0.0, 0.6, 0.0, 0.0, Vector3(1.05, 0.94, 1.05)]
	if since < 0.84:
		return ["after", 0.0, 0.6]
	if since < 1.0:
		return ["follow", 0.0, 0.6]
	return ["ward%d" % posmod(beat / 4, 2), 0.0, 0.4]


static func cut(name: String, quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	if p.has("heap"):
		_heap(k, p)
		return k
	var kneel: bool = p.get("kneel", false)
	var hip := Vector3(0, (1.22 if kneel else float(p.get("hip", HIP))) + float(p.get("bob", 0.0)), 0.0)
	var pts: Array = Knife.spine(hip, [0.85, 0.65, 0.42, 0.24], p.bend)
	_legs(k, p, hip, kneel)
	var hem: float = p.get("hem", 1.0)
	var foot := Vector3(0, 0.14 if kneel else 0.95, float(p.get("trail", 0.0)))
	var h := Knife.Hide.new([foot, foot.lerp(hip, 0.5) + Vector3(0, 0, -0.03)] + pts,
		[Vector2(0.92, 0.80) * hem, Vector2(0.76, 0.64) * lerpf(hem, 1.0, 0.4), Vector2(0.62, 0.48), Vector2(0.54, 0.42), Vector2(0.70, 0.48), Vector2(0.84, 0.46), Vector2(0.30, 0.28)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		func(u: float, a: float) -> float:
			# Heavy leather folds low, none alike.
			var low := clampf(1.0 - u / 2.2, 0.0, 1.0)
			return 1.0 + low * (0.09 * cos(a * 5.0 + 0.4) + 0.06 * cos(a * 3.0 + 1.3 + u)))
	k.skin(k.dark, h, 22, INK)
	# The skirts, split and hanging in long panels, short before his knees.
	k.rags(k.dark, h, 0.05, [[0.22, 0.26, 0.12], [-0.38, 0.24, 0.10], [1.05, 0.30, 0.30], [-1.15, 0.30, 0.26], [1.9, 0.32, 0.38], [2.75, 0.34, 0.30], [3.6, 0.32, 0.42], [4.4, 0.30, 0.24], [5.2, 0.28, 0.34]], INK, 0.35)
	# The split up his front, its two edges lit, and the folds of the skirts, longest
	# at the turn of them, lit at his left.
	for c: Array in [[2.85, 0.14, 0.05, 0.26, 0.085], [2.45, -0.15, 0.2, -0.30, 0.065], [2.3, 0.82, 0.1, 1.02, 0.09], [1.85, 1.32, 0.05, 1.5, 0.065], [2.15, -0.84, 0.55, -1.04, 0.06], [2.0, 2.7, 0.2, 2.92, 0.075], [1.7, 3.55, 0.1, 3.38, 0.06], [1.15, -1.45, 0.05, -1.62, 0.05]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	# The harness straps from his shoulders to the belt, and the light on his left shoulder.
	for c: Array in [[5.15, 0.78, 3.3, 0.36, 0.085], [5.1, -0.7, 3.35, -0.3, 0.065], [5.35, 1.25, 4.55, 1.62, 0.075]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.0, 0.05)
	# The belt's edges, and its buckle.
	k.gouge(h, Vector2(3.12, 1.5), Vector2(3.14, -1.45), 0.05, BONE, 0.0, 0.06)
	k.gouge(h, Vector2(2.92, 1.3), Vector2(2.94, -0.6), 0.04, BONE, 0.0, 0.06)
	_buckle(k, h.at(3.03, 0.12, 0.07), h.out(3.03, 0.12), h.turn(3.0).y)
	var f := h.turn(4.0)
	var swell: float = p.get("swell", 1.0)
	# As it swells the tank comes out from behind him over his left hip and stands up past
	# his shoulder, leaning away, so that the page sees it grow beside him (the owner's eye,
	# 2026-12-15: behind him it read as his crouch).
	# With his glove on its valve (Fumigate) it rises over his shoulder instead, the glove up
	# on it.
	var out := maxf(0.0, swell - 1.0)
	var on_valve: bool = p.get("valve", false)
	var a := (f.y.lerp(Vector3.UP, minf(out * 1.2, 0.9)) + f.x * (0.06 + (0.04 if on_valve else 0.1) * out)).normalized()
	var side := (f.x - a * f.x.dot(a)).normalized()
	var at := h.middle(3.5) - f.z * (0.78 + 0.06 * out) + f.x * (0.42 + (0.16 if on_valve else 0.52) * out) + Vector3.UP * (0.3 if on_valve else 0.12) * out
	var valve := _tank(k, at, a, side, swell, float(p.get("hiss", 0.0)), float(p.get("blown", 0.0)))
	var sock := _head(k, h, pts, p)
	var held := _held(p, quarter)
	var grip: Variant = _arms(k, h, p, valve + side * 0.16 + a * 0.05, held)
	if p.has("bellows"):
		_bellows(k, _bellows_at(p), float(p.get("blow", 0.0)))
	if held.has("n"):
		_hose_held(k, h, held, valve)
		_nozzle(k, held["n"], held["d"], float(p.get("spit", 0.0)))
		if p.has("jet"):
			_column(k, held["n"], held["d"], quarter, int(p.jet))
	else:
		_hose(k, h, sock, grip, valve)
	if p.get("slung", false):
		# The pot hooked on his belt at his right hip, its lid shut.
		_pot(k, h.at(3.0, -PI * 0.62, 0.16), Vector3.DOWN, 0.62, -1)
	if p.has("pot_at"):
		_set_down(k, p.pot_at, int(p.get("puff", 0)))
	if p.has("smoke"):
		var smoke: Array = p.smoke
		_smoke(k, float(smoke[1]), int(smoke[0]))
	return k


## Knee boots under the coat, the knees bent as drawn: a turned cuff, a knife of
## light down each shin.
static func _legs(k: Knife, p: Dictionary, hip: Vector3, kneel: bool) -> void:
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var ankle: Vector3 = p.get("rf" if s == 0 else "lf", Vector3(side * 0.36, 0.22, 0.0))
		var hj := hip + Vector3(side * 0.30, -0.06, 0.0)
		var bend := Vector3(0, ((0.6 if ankle.z > 0.2 else -0.3) if kneel else -0.15), 1.0)
		var knee := k.limb(k.dark, hj, ankle, Vector2(1.22, 1.2), bend, [0.30, 0.27, 0.23, 0.21, 0.20], INK, 7)
		var dn := (ankle - knee).normalized()
		var fwd := Vector3(side * 0.12, 0.0, 1.0).normalized()
		var top := knee.lerp(ankle, 0.14)
		k.dark.tube([top - dn * 0.04, top + dn * 0.12, ankle], [0.29, 0.26, 0.21], INK, 8)
		var face := (fwd - dn * fwd.dot(dn)).normalized()
		var across := dn.cross(face).normalized()
		k.sliver(top + face * 0.27 + across * 0.20, top + face * 0.28 - across * 0.18 + dn * 0.03, 0.05, face, BONE)
		k.sliver(top.lerp(ankle, 0.2) + face * 0.24 + across * 0.07, ankle + face * 0.19 + across * 0.03, 0.06, face, BONE)
		var toe: Vector3
		if kneel and ankle.z < 0.0:
			toe = ankle + Vector3(0, -0.08, -0.36)
		elif ankle.y > 0.3:
			toe = ankle + fwd * 0.3 + Vector3.DOWN * minf(0.3, ankle.y - 0.06)
		else:
			toe = Vector3(ankle.x, 0.08, ankle.z) + fwd * 0.46
		var heel := ankle - fwd * 0.14 + Vector3.DOWN * 0.1
		k.dark.tube([heel, ankle + Vector3.DOWN * 0.06 + fwd * 0.08, toe], [0.16, 0.18, 0.12], INK, 7)


## The buckle, square and not quite true.
static func _buckle(k: Knife, at: Vector3, out: Vector3, along: Vector3) -> void:
	var x := along.cross(out).normalized()
	var xf := Transform3D(Basis(x, out.cross(x), out), at)
	k.plate(k.pale, [Vector2(-0.17, -0.13), Vector2(0.16, -0.15), Vector2(0.18, 0.12), Vector2(-0.15, 0.14)], xf, 0.04, BONE)
	k.plate(k.marks, [Vector2(-0.09, -0.06), Vector2(0.09, -0.08), Vector2(0.10, 0.05), Vector2(-0.08, 0.07)], Transform3D(xf.basis, at + out * 0.03), 0.03, INK)


## The tank, upright on his back: a black bottle with a stopper, two bone straps
## round it held by rivets, the light down its side `x`. Gives back its valve. `swell`
## blows its belly up and strains its hoops; `hiss` is the gas curling out round the cap;
## `blown` takes the cap off and stands the gas up out of the neck in a jet.
static func _tank(k: Knife, b: Vector3, a: Vector3, x: Vector3, swell := 1.0, hiss := 0.0, blown := 0.0) -> Vector3:
	var z := x.cross(a).normalized()
	var s := swell
	var tall := 1.0 + 0.22 * (s - 1.0)
	# Let down (`swell` under one), the hoops hang loose on it and slip.
	var slack := 0.06 if s < 0.95 else 0.0
	k.dark.tube([b, b + a * 0.07 * tall, b + a * 0.3 * tall, b + a * 0.62 * tall, b + a * 0.9 * tall, b + a * 1.14 * tall, b + a * 1.26 * tall, b + a * 1.32 * tall],
		[0.20 * (0.5 + 0.5 * s), 0.29 * s, 0.31 * s, 0.33 * s, 0.31 * s, 0.27 * s, 0.15, 0.11], INK, 10)
	var top := b + a * 1.32 * tall
	k.dark.tube([top, top + a * 0.10], [0.11, 0.105], INK, 8)
	# The gas shows green: the cap on its stopper, a gauge down its side, the valve.
	var neck := top + a * 0.10
	if blown <= 0.0:
		var lift := a * 0.06 * hiss
		k.marks.tube([neck + lift, neck + a * 0.05 + lift, neck + a * 0.11 + lift], [0.17, 0.17, 0.09], TRIM, 8)
	else:
		# The cap gone up off it, and the gas standing out of the neck, a black heart in it.
		k.marks.tube([neck, neck + a * 0.45 * blown + x * 0.08, neck + a * 1.05 * blown - x * 0.06, neck + a * 1.5 * blown + x * 0.1], [0.10, 0.24 * blown, 0.30 * blown, 0.02], TRIM, 8)
		k.sliver(neck + a * 0.15, neck + a * 1.1 * blown, 0.07, z, INK, x * 0.06)
		var cap := neck + a * 1.95 * blown + x * 0.3
		k.marks.tube([cap - a * 0.05, cap + a * 0.05], [0.17, 0.12], TRIM, 7)
	if hiss > 0.0:
		# Curls of it round the cap, longer as the pressure grows; no two alike.
		for c: Array in [[0.0, 0.34, 0.9], [2.2, 0.26, -0.7], [4.1, 0.30, 0.5]]:
			var o := x * cos(c[0]) + z * sin(c[0])
			var from := neck + a * 0.04 + o * 0.12
			k.sliver(from, from + (o * float(c[1]) + a * 0.12) * (0.6 + hiss), 0.045 * (0.7 + 0.3 * hiss), z.cross(o).normalized(), TRIM, a * float(c[2]) * 0.1 * hiss)
	var face := x * cos(0.6) - z * sin(0.6)
	var g := Basis(face.cross(a).normalized(), a, face)
	k.plate(k.marks, [Vector2(-0.05, -0.17), Vector2(0.05, -0.17), Vector2(0.055, 0.15), Vector2(0.0, 0.19), Vector2(-0.055, 0.15)], Transform3D(g, b + a * 0.62 * tall + face * 0.33 * s), 0.02, TRIM, TRIM)
	for u: float in [0.54, 0.7]:
		k.sliver(b + a * u * tall + face * 0.345 * s - g.x * 0.05, b + a * u * tall + face * 0.345 * s + g.x * 0.05, 0.02, face, INK)
	for u: float in [0.32, 0.92]:
		var c := b + a * (u * tall - slack) + x * slack * 0.5
		var r := 0.335 * s * (0.97 if s > 1.2 else 1.0) + slack
		k.pale.tube([c - a * 0.045, c + a * 0.045], [r, r], BONE, 12)
		for ang: float in [0.4, 1.5, 2.5, 3.6]:
			var o := x * cos(ang) + z * sin(ang)
			k.marks.gem(c + o * (r + 0.015), o, 0.045, INK)
	k.sliver(b + a * 0.42 * tall + x * 0.30 * s, b + a * 1.1 * tall + x * 0.27 * s, 0.06, x, BONE)
	var valve := b + a * 1.18 * tall + x * 0.22 * s
	k.marks.tube([valve - x * 0.06, valve + x * 0.08], [0.085, 0.075], TRIM, 6)
	return valve + x * 0.06


## The head: hooded, bowed, the mask out of the dark of it. Gives back where the
## hose goes in.
static func _head(k: Knife, h: Knife.Hide, pts: Array, p: Dictionary) -> Vector3:
	var f := h.turn(5.8)
	var neck: Vector3 = pts[-1]
	var flat := Vector3(f.z.x, 0.0, f.z.z)
	if flat.length_squared() < 0.05:
		flat = Vector3(f.y.x, 0.0, f.y.z) * signf(f.y.z + 0.01)
	flat = flat.normalized().rotated(Vector3.UP, deg_to_rad(float(p.get("look", -10.0))))
	var left := Vector3.UP.cross(flat)
	var tip := deg_to_rad(float(p.get("tip", 10.0)))
	var face := flat * cos(tip) - Vector3.UP * sin(tip)
	var up := left.cross(face) * -1.0
	# The hood follows the mask down only by half.
	var bow := flat * cos(tip * 0.55) - Vector3.UP * sin(tip * 0.55)
	var mid := neck + Vector3.UP * 0.24 + flat * 0.10
	_hood(k, mid, bow, left.cross(bow) * -1.0, left)
	return _mask(k, mid, face, up, left)


## The hood, as drawn: tall, sunk to his shoulders, its point folded back and over
## to his left; the hem of its mouth lit above only, broken.
static func _hood(k: Knife, mid: Vector3, face: Vector3, up: Vector3, left: Vector3) -> void:
	var back := -face
	var hood := Knife.Hide.new([mid - up * 0.46 + back * 0.10, mid - up * 0.14 + back * 0.12, mid + up * 0.20 + back * 0.14, mid + up * 0.48 + back * 0.22,
		mid + up * 0.70 + back * 0.36 + left * 0.04, mid + up * 0.80 + back * 0.56 + left * 0.10, mid + up * 0.72 + back * 0.74 + left * 0.18],
		[Vector2(0.66, 0.56), Vector2(0.50, 0.46), Vector2(0.47, 0.44), Vector2(0.36, 0.33), Vector2(0.22, 0.20), Vector2(0.11, 0.10), Vector2(0.025, 0.025)], 0.0, 2,
		func(u: float, a: float) -> float: return 1.0 + 0.06 * cos(a * 3.0 + 0.9 + u) + 0.04 * cos(a * 5.0), face)
	k.skin(k.dark, hood, 12, INK)
	# It falls on his shoulders in a short cape, torn.
	k.rags(k.dark, hood, 0.05, [[1.3, 0.38, 0.30], [2.2, 0.42, 0.42], [3.0, 0.40, 0.36], [3.8, 0.42, 0.44], [4.7, 0.38, 0.28], [5.6, 0.30, 0.22]], INK, 0.4, -up)
	# The fold up to its point, lit at his left; two shorter ones.
	k.gouge(hood, Vector2(1.4, 1.05), Vector2(5.4, 0.35), 0.085, BONE, 0.0, 0.03)
	k.gouge(hood, Vector2(2.2, -1.0), Vector2(3.6, -1.35), 0.055, BONE, 0.0, 0.03)
	k.gouge(hood, Vector2(1.2, 2.6), Vector2(3.4, 2.9), 0.06, BONE, 0.0, 0.03)
	var hole := mid + face * 0.33 + up * 0.02
	for c: Array in [[-1.30, -0.45, 0.075], [-0.25, 0.60, 0.11], [0.85, 1.40, 0.065]]:
		var n := 4
		var was: Array[Vector3] = []
		for i in n + 1:
			var a := lerpf(c[0], c[1], i / float(n))
			var r := 0.44 + (0.03 if i % 2 else 0.0)
			var w := float(c[2]) * Knife.BOLD * sin(PI * pow(i / float(n), 0.7))
			var ring := left * sin(a) * 0.95 + up * cos(a) * 0.92
			var now: Array[Vector3] = [hole + ring * r + face * 0.03, hole + ring * (r - w) + face * 0.03]
			if was:
				k.marks.quad(was[0], now[0], now[1], was[1], BONE, hole - face)
			was = now


## The mask, sealed: one round lens of the enemy's ink in a ring of bone, and under
## it a short canister snout banded twice, its cap pierced three times. Gives back
## where the hose goes in.
static func _mask(k: Knife, mid: Vector3, face: Vector3, up: Vector3, left: Vector3) -> Vector3:
	k.dark.tube([mid - face * 0.04, mid + face * 0.20, mid + face * 0.38], [0.30, 0.31, 0.25], INK, 10)
	k.sliver(mid + face * 0.30 + up * 0.25 + left * 0.10, mid + face * 0.26 + left * 0.27 - up * 0.06, 0.05, (face + left).normalized(), BONE)
	var n := (face + up * 0.3).normalized()
	var lx := (left - n * left.dot(n)).normalized()
	var at := mid + face * 0.39 + up * 0.08 - left * 0.05
	var b := Basis(lx, n.cross(lx), n)
	k.plate(k.pale, _round(0.19, [0.0, 0.03, -0.02, 0.04, 0.0, -0.03, 0.02, 0.05, -0.01, 0.02, -0.04]), Transform3D(b, at), 0.05, BONE)
	k.plate(k.marks, _round(0.145, [0.02, -0.02, 0.0, 0.03, -0.03, 0.01, 0.0, -0.02, 0.02]), Transform3D(b, at + n * 0.03), 0.03, TRIM)
	k.set_meta("eye", at + n * 0.3)
	var s0 := mid + face * 0.30 - up * 0.21 - left * 0.02
	var ax := (face * 0.82 - up * 0.57).normalized()
	k.dark.tube([s0, s0 + ax * 0.14, s0 + ax * 0.32, s0 + ax * 0.38], [0.13, 0.15, 0.15, 0.14], INK, 9)
	for c: float in [0.13, 0.27]:
		k.pale.tube([s0 + ax * (c - 0.025), s0 + ax * (c + 0.025)], [0.165, 0.165], BONE, 9)
	var cx := (left - ax * left.dot(ax)).normalized()
	var cb := Basis(cx, ax.cross(cx), ax)
	var cap := s0 + ax * 0.39
	k.plate(k.pale, _round(0.125, [0.0, 0.02, -0.02, 0.03, 0.0, -0.02, 0.02, 0.0]), Transform3D(cb, cap), 0.03, BONE)
	for i in 3:
		var a := PI * 0.5 + TAU * i / 3.0
		k.plate(k.marks, _round(0.032, [0.0, 0.1, 0.0, -0.1, 0.05]), Transform3D(cb, cap + cb * (Vector3(cos(a), sin(a), 0.0) * 0.058) + ax * 0.02), 0.02, INK)
	return s0 + ax * 0.18 - up * 0.13


## A round outline, cut by hand.
static func _round(r: float, wob: Array) -> Array:
	var out := []
	for i in wob.size():
		var a := TAU * i / wob.size()
		out.append(Vector2(cos(a), sin(a)) * r * (1.0 + float(wob[i])))
	return out


## Arms in coat sleeves with turned cuffs, thick gloves. The right one has the pot
## whenever it is not thrown; the left one the hose. Gives back where the left
## glove holds the hose, or null.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, valve: Vector3, held := {}) -> Variant:
	var f := h.turn(4.0)
	var grip: Variant = null
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var from := h.at(5.0, side * PI * 0.5, -0.16)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
		var to: Vector3
		if held:
			# Both fists on the hose ("The Jet"), closed round it where it runs.
			to = _reach(from, held["r"] if s == 0 else held["l"], bend)
		elif s == 1 and p.has("reel"):
			# Hauling the censer's chain in, his left fist on it.
			to = _reach(from, p.reel, bend)
		else:
			# On the valve, his left glove goes where the tank has it, whatever his back does.
			to = p.right if s == 0 else (valve if p.get("valve", false) else p.left)
		var elbow := k.limb(k.dark, from, to, Vector2(0.9, 0.86), bend, [0.28, 0.25, 0.24, 0.27, 0.31], INK, 8)
		var way := (to - elbow).normalized()
		var up := Vector3.UP - way * way.y
		up = up.normalized() if up.length_squared() > 0.02 else Vector3.BACK
		var across := way.cross(up).normalized()
		k.sliver(to - way * 0.10 - across * 0.24 + up * 0.12, to - way * 0.04 + across * 0.25 + up * 0.14, 0.05, up, BONE)
		k.sliver(elbow.lerp(to, 0.2) + up * 0.22, to - way * 0.22 + up * 0.26, 0.065, up)
		if s == 1:
			k.sliver(from.lerp(elbow, 0.15) + up * 0.2 + across * 0.05, elbow + up * 0.2, 0.06, up)
		k.dark.tube([to - way * 0.08, to + way * 0.18], [0.20, 0.16], INK, 7)
		var carry: bool = s == 0 and not p.get("bare", false) and not p.get("slung", false)
		var holds: bool = s == 1 and p.get("hose", false)
		var fist: bool = carry or holds or held.size() > 0 or (s == 1 and p.has("reel"))
		k.hand(k.dark, to + way * 0.2, way, up, 0.88, 0.86 if fist else float(p.get("open", 0.5)), INK, 0.22, side)
		if carry:
			for i in 2:
				var c := to + way * (0.34 + 0.16 * i) + up * 0.2
				k.sliver(c - across * [0.16, 0.18][i], c + across * [0.15, 0.12][i], 0.05, up, BONE)
		if carry and p.has("chain"):
			_chained(k, to + way * 0.42, p)
		elif carry:
			var drop: Vector3 = (to - from).normalized() if p.get("fling", false) else p.get("drop", Vector3.DOWN)
			_pot(k, to + way * 0.42, drop, float(p.get("pot", POT)), int(p.get("puff", 0)))
		if holds:
			grip = to + way * 0.42
	return grip


## The hose: from under the snout down his front, through his left glove when he
## has it, over his left shoulder and down to the tank's valve.
static func _hose(k: Knife, h: Knife.Hide, sock: Vector3, grip: Variant, valve: Vector3) -> void:
	var f := h.turn(4.5)
	var pts := [sock, sock + Vector3.DOWN * 0.16 + f.z * 0.06]
	pts.append(grip if grip != null else h.at(4.3, 0.35, 0.12))
	pts.append(h.at(4.95, 0.95, 0.14) + Vector3.UP * 0.06)
	pts.append(h.at(5.1, 1.45, 0.12) + Vector3.UP * 0.16)
	pts.append(h.at(4.9, 2.1, 0.10) + Vector3.UP * 0.10)
	pts.append(valve)
	var path := Knife.curve(pts, 3)
	k.dark.tube(path, Knife.taper(0.07, 0.07, path.size()), INK, 6)
	var lit := Vector3.UP * 0.05 + f.x * 0.02
	k.sliver(path[2] + lit + f.z * 0.04, path[5] + lit + f.z * 0.04, 0.04, f.z, BONE)
	k.sliver(path[7] + lit, path[11] + lit, 0.045, Vector3.UP, BONE)


## "The Censer": the pot on its chain from the glove's `grip`. Swung or hanging, it hangs on
## along the chain; on the street it stands, the chain run slack along the stones to its
## handle, through his left fist when he reels it in. Its smoke trails behind it as it goes
## round (wake: where, and how big), or bursts out round it where it lands (burst).
static func _chained(k: Knife, grip: Vector3, p: Dictionary) -> void:
	var ch: Array = p.chain
	var at: Vector3 = ch[0]
	var size := float(p.get("pot", POT))
	var pts := [grip]
	if p.has("reel"):
		pts.append(p.reel)
	if ch[1]:
		var top := at + Vector3.UP * 1.63 * size
		var last: Vector3 = pts[-1]
		# Slack: down to the stones short of the pot, along them, and up to its handle.
		pts.append(last.lerp(at, 0.55) + Vector3.DOWN * last.y * 0.75)
		pts.append(at.lerp(last, 0.3 if p.has("reel") else 0.22) * Vector3(1, 0, 1) + Vector3.UP * 0.08)
		pts.append(top)
		pot(k, at, size, int(p.get("puff", 0)))
	else:
		pts.append(at)
		_pot(k, at, (at - grip).normalized(), size, int(p.get("puff", 0)))
	_links(k, Knife.curve(pts, 4))
	if p.has("wake"):
		var tr: Array = p.wake
		var r := float(tr[1])
		var b := Basis(Vector3.RIGHT, -0.5)
		_green(k, Basis(b.x * r, b.y * r, b.z), tr[0], (b * Vector3.BACK) * 0.12, 0.1, r, 12)
	if p.has("burst"):
		var big := float(p.burst)
		var b := Basis(Vector3.RIGHT, -0.5)
		for c: Array in [[-0.9, 0.5, 0.75], [0.85, 0.65, 0.7], [0.05, 1.35, 0.85]]:
			var r := float(c[2]) * big
			var flip := -1.0 if c[0] > 0.0 else 1.0
			_green(k, Basis(b.x * r * flip, b.y * r, b.z * flip), at + Vector3(float(c[0]) * big, float(c[1]) * big, 0.3), (b * Vector3.BACK) * 0.14, 0.1, r, 12)


## A chain along `path`: black, its links lit in bone by turns.
static func _links(k: Knife, path: Array) -> void:
	k.dark.tube(path, Knife.taper(0.055, 0.05, path.size()), INK, 5)
	for i in range(1, path.size() - 1, 2):
		var way: Vector3 = path[i + 1] - path[i - 1]
		way = way.normalized()
		var out := (EYE - way * EYE.dot(way)).normalized()
		var across := way.cross(out).normalized() * (0.05 if i % 4 == 1 else -0.05)
		k.sliver(path[i] - way * 0.09 + across, path[i] + way * 0.09 + across, 0.085, out, BONE)


## Where his gloves have the hose in "The Jet", and its nozzle and the way it points; or
## nothing. r, l: the holds of the right and left gloves; n, d: the nozzle and its way; over:
## from the gloves the hose runs on over his left shoulder (as he takes it off), otherwise
## back under his right arm. An aimed lance is pitched for its quarter (PITCH).
static func _held(p: Dictionary, quarter: int) -> Dictionary:
	if p.has("bellows"):
		var b := _bellows_at(p)
		return {"r": b.grip_top, "l": b.grip_low}
	if p.has("hold"):
		var hold: Array = p.hold
		var r: Vector3 = hold[0]
		var hang: Vector3 = hold[2]
		hang = hang.normalized()
		return {"r": r, "l": hold[1], "n": r + hang * 0.62, "d": hang, "over": true}
	if not p.has("lance"):
		return {}
	var lance: Array = p.lance
	var pitch: float = float(lance[1]) + (float(PITCH[quarter]) if p.get("aim", false) else 0.0)
	var d := Vector3(0, sin(deg_to_rad(pitch)), cos(deg_to_rad(pitch))).rotated(Vector3.UP, deg_to_rad(float(lance[3])))
	var r: Vector3 = lance[0]
	var reach := float(lance[2])
	return {"r": r, "l": r + d * (reach - 0.66), "n": r + d * reach, "d": d, "over": false}


## The bellows as a pose holds them (POSES "bellows"): its way `d`, across `x` and up `u`, the
## hinge its boards turn on at the nozzle's root, the way back along the top and bottom boards
## from it, and the holds of his gloves on the two handles (right on the top).
static func _bellows_at(p: Dictionary) -> Dictionary:
	var b: Array = p.bellows
	var pitch := deg_to_rad(float(b[1]))
	var d := Vector3(0.0, sin(pitch), cos(pitch)).rotated(Vector3.UP, deg_to_rad(float(b[3])))
	var x := d.cross(Vector3.UP).normalized()
	var u := x.cross(d).normalized()
	var half := float(b[2]) * 0.5
	var hinge: Vector3 = b[0] + d * BELLOWS
	var top := -d * cos(half) + u * sin(half)
	var low := -d * cos(half) - u * sin(half)
	return {"d": d, "x": x, "u": u, "hinge": hinge, "top": top, "low": low,
		"grip_top": hinge + top * (BELLOWS + 0.30) + u * 0.04, "grip_low": hinge + low * (BELLOWS + 0.30) - u * 0.04}


## How long the bellows' boards are, from the hinge back; the nozzle is a third of that again.
const BELLOWS := 1.1
## A board's outline: across, and back from the hinge.
const BOARD := [Vector2(-0.10, 0.0), Vector2(-0.20, 0.18), Vector2(-0.29, 0.45), Vector2(-0.31, 0.72), Vector2(-0.27, 0.92), Vector2(-0.15, 1.06), Vector2(0.0, 1.1),
	Vector2(0.15, 1.06), Vector2(0.27, 0.92), Vector2(0.31, 0.72), Vector2(0.29, 0.45), Vector2(0.20, 0.18), Vector2(0.10, 0.0)]


## The bellows (`b` from _bellows_at): two pear-shaped boards of black wood hinged at the
## nozzle, lit along their edges, an iron strap nailed across each at the hinge; the leather
## between them black, bellied out and creased in bone the wider they are open; a turned
## handle off each board's back for his fists; the nozzle black, banded in bone. Blowing,
## the air goes out of it in three hard strokes and a black curl of his poison.
static func _bellows(k: Knife, b: Dictionary, blow: float) -> void:
	var d: Vector3 = b.d
	var x: Vector3 = b.x
	var u: Vector3 = b.u
	var hinge: Vector3 = b.hinge
	var edges := []
	for s: int in 2:
		var along: Vector3 = b.top if s == 0 else b.low
		var n := x.cross(along).normalized() * (-1.0 if s == 0 else 1.0)
		var xf := Transform3D(Basis(x, along, x.cross(along)), hinge + n * 0.04)
		k.plate(k.dark, BOARD, xf, 0.07, INK)
		var rim := []
		for v: Vector2 in BOARD:
			rim.append(xf * Vector3(v.x, v.y, 0.0))
		edges.append(rim)
		# The light along the board's edge at his left, and the nailed strap.
		k.sliver(xf * Vector3(0.27, 0.40, 0.0) + n * 0.05, xf * Vector3(0.25, 0.96, 0.0) + n * 0.05, 0.04, n, BONE, x * 0.04)
		k.sliver(xf * Vector3(-0.22, 0.26, 0.0) + n * 0.05, xf * Vector3(0.22, 0.26, 0.0) + n * 0.05, 0.05, n, INK if s == 0 else BONE)
		for c: float in [-0.14, 0.0, 0.14]:
			k.marks.gem(xf * Vector3(c, 0.26, 0.0) + n * 0.07, n, 0.035, BONE)
		var end: Vector3 = hinge + along * (BELLOWS - 0.02)
		var grip: Vector3 = b.grip_top if s == 0 else b.grip_low
		k.dark.tube([end, end.lerp(grip, 0.5) + n * 0.03, grip, grip - along * 0.12], [0.06, 0.05, 0.065, 0.05], INK, 6)
		k.sliver(end.lerp(grip, 0.2) + n * 0.06, grip + n * 0.06, 0.03, n, BONE)
	# The leather, bellied out to either side and at the back, creased.
	var open := (edges[0][6] as Vector3).distance_to(edges[1][6])
	var belly := 0.04 + 0.16 * clampf(open / 0.8, 0.0, 1.0)
	var heart := hinge - d * BELLOWS * 0.5
	for i in BOARD.size() - 1:
		var a0: Vector3 = edges[0][i]
		var a1: Vector3 = edges[0][i + 1]
		var b0: Vector3 = edges[1][i]
		var b1: Vector3 = edges[1][i + 1]
		var m0 := (a0 + b0) * 0.5
		var m1 := (a1 + b1) * 0.5
		var w0: float = absf((BOARD[i] as Vector2).x) / 0.31
		var w1: float = absf((BOARD[i + 1] as Vector2).x) / 0.31
		m0 += (m0 - heart).normalized() * belly * w0
		m1 += (m1 - heart).normalized() * belly * w1
		k.dark.quad(a0, a1, m1, m0, INK, heart)
		k.dark.quad(m0, m1, b1, b0, INK, heart)
		if i in [1, 3, 8, 10] and open > 0.2:
			k.sliver(a0.lerp(m0, 0.5), a1.lerp(m1, 0.5), 0.03, (m0 - heart).normalized(), BONE)
	# The nozzle.
	var tip := hinge + d * 0.46
	k.dark.tube([hinge - d * 0.06, hinge + d * 0.10, hinge + d * 0.30, tip], [0.15, 0.12, 0.08, 0.065], INK, 8)
	k.pale.tube([hinge + d * 0.16, hinge + d * 0.22], [0.11, 0.11], BONE, 8)
	k.pale.tube([tip - d * 0.05, tip], [0.075, 0.075], BONE, 8)
	if blow > 0.0:
		for c: Array in [[0.0, 0.9], [0.5, 0.7], [-0.5, 0.75]]:
			var way := (d + x * float(c[0]) * 0.35 + u * 0.05).normalized()
			k.sliver(tip + way * 0.12, tip + way * (0.5 + float(c[1]) * blow), 0.045, u, BONE)
		# A black curl of the poison with one bone cut, never his green.
		var tilt := Basis(Vector3.RIGHT, -0.5)
		var r := 0.22 + 0.12 * blow
		var c := tip + d * (0.55 + 0.4 * blow) + u * 0.1
		k.plate(k.dark, _billow(0.4, 14), Transform3D(Basis(tilt.x * r, tilt.y * r, tilt.z), c), 0.06, INK)
		k.sliver(c + (tilt.x * -0.5 + tilt.y * 0.1) * r + tilt.z * 0.05, c + (tilt.x * 0.1 + tilt.y * 0.55) * r + tilt.z * 0.05, 0.04, tilt.z, BONE, (tilt.x * -0.1 + tilt.y * 0.1) * r)

## Where a glove must be for its fist (as _arms draws it) to close on `want`.
static func _reach(from: Vector3, want: Vector3, bend: Vector3) -> Vector3:
	var to := want
	for i in 3:
		var elbow := Knife.joint(from, to, 0.9, 0.86, bend)
		to = want - (to - elbow).normalized() * 0.42
	return to


## The hose in both fists: from the nozzle through them, then over his left shoulder to the
## tank, or on past his right fist like a lance's butt, under his right arm and across his
## back to it.
static func _hose_held(k: Knife, h: Knife.Hide, held: Dictionary, valve: Vector3) -> void:
	var pts := [held["n"]]
	if held["over"]:
		pts += [held["r"], held["l"], h.at(5.1, 1.45, 0.12) + Vector3.UP * 0.16, h.at(4.9, 2.1, 0.10) + Vector3.UP * 0.10, valve]
	else:
		var rr: Vector3 = held["r"]
		var back: Vector3 = held["d"]
		pts += [held["l"], rr, rr - back * 0.4 + Vector3.DOWN * 0.12, h.at(2.75, -PI * 0.62, 0.3), h.at(3.15, -PI * 0.88, 0.3), h.at(3.6, PI * 0.86, 0.3), valve]
	var path := Knife.curve(pts, 3)
	k.dark.tube(path, Knife.taper(0.08, 0.07, path.size()), INK, 6)
	var lit := Vector3.UP * 0.07
	k.sliver(path[1] + lit, path[6] + lit, 0.045, Vector3.UP, BONE)
	k.sliver(path[8] + lit, path[11] + lit, 0.045, Vector3.UP, BONE)


## The nozzle on the hose's end: black, flaring to its mouth, banded twice in bone, the mouth
## ringed in his green; `spit`, the gas hissing out of it before it lets go.
static func _nozzle(k: Knife, n: Vector3, d: Vector3, spit: float) -> void:
	var b := n - d * 0.52
	k.dark.tube([b, b + d * 0.2, b + d * 0.42, n], [0.10, 0.11, 0.15, 0.21], INK, 8)
	for u: float in [0.12, 0.3]:
		k.pale.tube([b + d * (u - 0.035), b + d * (u + 0.035)], [0.14 + 0.06 * u, 0.14 + 0.06 * u], BONE, 8)
	k.marks.tube([n - d * 0.01, n + d * 0.03], [0.215, 0.21], TRIM, 8)
	if spit > 0.0:
		var x := d.cross(Vector3.UP).normalized()
		var z := d.cross(x).normalized()
		for c: Array in [[0.0, 0.42, 0.9], [2.1, 0.32, -0.7], [4.2, 0.36, 0.5]]:
			var o := x * cos(c[0]) + z * sin(c[0])
			var from := n + o * 0.12
			k.sliver(from, from + (d * 0.3 + o * float(c[1])) * (0.6 + spit), 0.05 * (0.7 + 0.3 * spit), o.cross(d).normalized(), TRIM, d * float(c[2]) * 0.1 * spit)


## The street at `g` (metres from his boots, +Z the way he faces) found in his drawing's own
## frame when it is turned the quarter `q` and leaned back (figure.gd LEAN).
static func _ground(g: Vector3, q: int) -> Vector3:
	var turn := PI * 0.5 * q
	return (Basis(Vector3.RIGHT, LEAN) * g.rotated(Vector3.UP, turn)).rotated(Vector3.UP, -turn)


## "The Jet" as the page prints it: one billowing column of his green out of the nozzle `at`
## (pointing `d`), cut flat in the page's own plane for the quarter `q`, so that seen from
## there it lies over the lane (fumigator.gd: 9 m from 1 m before him) whatever the lean does
## to the street ahead of him. `kind`: 1 the column down the lane, 2 bucking up off it, 3 the
## last gout. Ink behind it a little larger (its edge, and the bone rim), his green
## over that, the undersides of its billows cut in ink from the nicks, its heart black by the
## nozzle and a curl over its head.
static func _column(k: Knife, at: Vector3, d: Vector3, q: int, kind: int) -> void:
	var eye := EYE.rotated(Vector3.UP, -PI * 0.5 * q)
	var up := Vector3(0, EYE.z, -EYE.y).rotated(Vector3.UP, -PI * 0.5 * q)
	var right := up.cross(eye)
	var way := Vector2(d.dot(right), d.dot(up)).normalized()
	var side := Vector2(-way.y, way.x)
	var c := [Vector2(), way * 0.5, way * 0.9 + Vector2(0, -0.3), way * 1.3 + Vector2(0, -0.7)]
	var w := Vector2(0.14, 0.42)
	var lobes := 3
	if kind == 1:
		var far := _ground(Vector3(0, 0, LANE - 1.1), q) - at
		var near := _ground(Vector3(0, 0, 2.5), q) - at
		var edge := _ground(Vector3(0.8, 0, LANE), q) - _ground(Vector3(0, 0, LANE), q)
		var end := Vector2(far.dot(right), far.dot(up))
		c = [Vector2(), way * 1.1, Vector2(near.dot(right), near.dot(up)).lerp(end, 0.3), end]
		w = Vector2(0.16, maxf(0.6, Vector2(edge.dot(right), edge.dot(up)).length() * 0.98))
		lobes = 8
	elif kind == 2:
		c = [Vector2(), way * 1.4, way * 2.4 + side * 0.5 + Vector2(0, 0.9), way * 2.8 + side * 1.4 + Vector2(0, 2.0)]
		w = Vector2(0.16, 0.62)
		lobes = 5
	var bloom := 0.55 if kind == 1 else 1.0
	var b := Basis(right, up, eye)
	k.plate(k.dark, _plume(c, w, lobes, 0.08, bloom), Transform3D(b, at - eye * 0.05), 0.04, INK)
	k.plate(k.marks, _plume(c, w, lobes, 0.0, bloom), Transform3D(b, at + eye * 0.01), 0.02, TRIM, TRIM)
	var lift := eye * 0.04
	# Its heart black out of the nozzle.
	var h0 := _bez(c, 0.02)
	var h1 := _bez(c, 0.16 if kind == 1 else 0.4)
	k.sliver(at + right * h0.x + up * h0.y + lift, at + right * h1.x + up * h1.y + lift, 0.07, eye, INK)
	# The undersides of its billows, cut in from every nick of both sides, each running in
	# under the next billow to the middle, rounded the way the gas goes.
	for m in range(1, lobes + 1):
		for e: int in 2:
			var s := (m - (0.11 if e == 0 else 0.38)) / (float(lobes) + (0.0 if e == 0 else 0.5))
			if s < 0.12 or s > 0.94:
				continue
			var t := _bez_way(c, s)
			var o := Vector2(-t.y, t.x) * (1.0 if e == 0 else -1.0)
			var r := lerpf(w.x, w.y, smoothstep(0.0, bloom, s))
			var s2 := minf(s + 0.55 / lobes, 0.98)
			var t2 := _bez_way(c, s2)
			var p0 := _bez(c, s) + o * r * 1.02
			var p1 := _bez(c, s2) + Vector2(-t2.y, t2.x) * (1.0 if e == 0 else -1.0) * r * (0.05 + 0.2 * (m % 3))
			k.sliver(at + right * p0.x + up * p0.y + lift, at + right * p1.x + up * p1.y + lift, 0.05 + 0.05 * r, eye, INK, (right * t.x + up * t.y) * r * 0.32)
	# A curl turning over its head.
	var t1 := _bez_way(c, 1.0)
	var o1 := Vector2(-t1.y, t1.x)
	var e0 := _bez(c, 1.0)
	var c0 := e0 + o1 * w.y * 0.6 - t1 * w.y * 0.3
	var c1 := e0 - o1 * w.y * 0.25 + t1 * w.y * 0.5
	k.sliver(at + right * c0.x + up * c0.y + lift, at + right * c1.x + up * c1.y + lift, 0.06 + 0.03 * w.y, eye, INK, (right * t1.x + up * t1.y) * w.y * 0.35)


## The column's outline in the page, `grow` larger all round: each side billowing in `lobes`
## (the two sides out of step, none alike), widening to its full by `bloom` of the way, its
## head one great billow of three.
static func _plume(c: Array, w: Vector2, lobes: int, grow: float, bloom: float) -> Array:
	var n := lobes * 5
	var one := []
	var two := []
	for i in n + 1:
		var s := i / float(n)
		var mid := _bez(c, s)
		var t := _bez_way(c, s)
		var o := Vector2(-t.y, t.x)
		var r := lerpf(w.x, w.y, smoothstep(0.0, bloom, s))
		one.append(mid + o * (r * (0.92 + 0.4 * pow(absf(sin(PI * s * lobes + 0.35)), 0.5)) + grow))
		two.append(mid - o * (r * (0.92 + 0.36 * pow(absf(sin(PI * s * (lobes + 0.5) + 1.2)), 0.5)) + grow))
	var t := _bez_way(c, 1.0)
	var o := Vector2(-t.y, t.x)
	var head := _bez(c, 1.0)
	for j in range(1, 12):
		var a := PI * 0.5 - PI * j / 12.0
		var r := w.y * (1.0 + 0.3 * pow(absf(sin(a * 3.0 + 0.6)), 0.5)) + grow
		one.append(head + (t * cos(a) + o * sin(a)) * r)
	two.reverse()
	return one + two


## A point along a curve of four points (a cubic Bezier)...
static func _bez(c: Array, s: float) -> Vector2:
	var o := 1.0 - s
	return c[0] * (o * o * o) + c[1] * (3.0 * o * o * s) + c[2] * (3.0 * o * s * s) + c[3] * (s * s * s)


## ...and the way it goes there.
static func _bez_way(c: Array, s: float) -> Vector2:
	var o := 1.0 - s
	var v: Vector2 = (c[1] - c[0]) * (3.0 * o * o) + (c[2] - c[1]) * (6.0 * o * s) + (c[3] - c[2]) * (3.0 * s * s)
	return v.normalized()


## The pot, as drawn: squat and black, a lid with a knob, a rigid handle over it
## gripped at `grip`, the light on its belly and lid, and smoke from the vent.
static func _pot(k: Knife, grip: Vector3, drop: Vector3, size: float, puff: int) -> void:
	var d := drop.normalized()
	var up := -d
	var seen := Vector3(0, 0.59, 0.81)
	var out := seen - up * seen.dot(up)
	out = out.normalized() if out.length_squared() > 0.01 else Vector3.BACK
	var across := up.cross(out).normalized()
	var rim := grip + d * 0.95 * size
	var bail := Knife.curve([rim + (across * 0.42 - up * 0.02) * size, rim + (across * 0.44 + up * 0.45) * size, grip + (across * 0.15 - up * 0.05) * size,
		grip + (-across * 0.15 - up * 0.05) * size, rim + (-across * 0.44 + up * 0.45) * size, rim + (-across * 0.42 - up * 0.02) * size], 3)
	k.dark.tube(bail, Knife.taper(0.045 * size, 0.045 * size, bail.size()), INK, 6)
	k.dark.gem(bail[0], across, 0.07 * size, INK)
	k.dark.gem(bail[-1], -across, 0.07 * size, INK)
	k.sliver(bail[2] + (across * 0.05 + out * 0.03) * size, bail[6] + (up * 0.04 + out * 0.03) * size, 0.035 * size, out, BONE)
	_body(k, rim, up, out, across, size)
	_puffs(k, rim + up * 0.27 * size, across, puff)


static func _body(k: Knife, rim: Vector3, up: Vector3, out: Vector3, across: Vector3, size: float) -> void:
	k.dark.tube([rim + up * 0.02 * size, rim - up * 0.06 * size, rim - up * 0.26 * size, rim - up * 0.48 * size, rim - up * 0.62 * size, rim - up * 0.68 * size],
		[0.40 * size, 0.48 * size, 0.57 * size, 0.53 * size, 0.36 * size, 0.18 * size], INK_FAR, 10)
	k.dark.tube([rim + up * 0.02 * size, rim + up * 0.11 * size, rim + up * 0.18 * size], [0.42 * size, 0.33 * size, 0.13 * size], INK, 10)
	k.dark.tube([rim + up * 0.18 * size, rim + up * 0.24 * size, rim + up * 0.29 * size], [0.06 * size, 0.09 * size, 0.08 * size], INK, 7)
	# The lid's seam lit at his left, two knives of light down the belly, the vent.
	k.sliver(rim + (across * 0.40 + out * 0.14 + up * 0.03) * size, rim + (-across * 0.12 + out * 0.42 + up * 0.03) * size, 0.05 * size, (out + up).normalized(), BONE, out * 0.06 * size)
	k.sliver(rim + (across * 0.36 + out * 0.36 - up * 0.12) * size, rim + (across * 0.20 + out * 0.46 - up * 0.50) * size, 0.075 * size, out, BONE, (across * 0.12 + out * 0.04) * size)
	k.marks.tube([rim - up * 0.005 * size, rim + up * 0.03 * size], [0.435 * size, 0.435 * size], TRIM, 12)
	for phi: float in [-0.62, -0.05, 0.5]:
		var n := out * cos(phi) + across * sin(phi)
		var side := up.cross(n).normalized()
		var tall: float = 1.0 if absf(phi) < 0.2 else 0.82
		k.plate(k.marks, [Vector2(-0.06, -0.1), Vector2(0.06, -0.1), Vector2(0.06, 0.02), Vector2(0.035, 0.08 * tall), Vector2(0.0, 0.1 * tall), Vector2(-0.035, 0.08 * tall), Vector2(-0.06, 0.02)],
			Transform3D(Basis(side * size * 1.1, up * size * 1.25, n), rim + (n * 0.575 - up * 0.26) * size), 0.02, TRIM, TRIM)
	k.sliver(rim + (out * 0.12 + up * 0.15 - across * 0.12) * size, rim + (out * 0.06 + up * 0.17 + across * 0.04) * size, 0.04 * size, up, BONE)


## A pot set down on the street, its handle up.
static func _set_down(k: Knife, at: Vector3, puff: int) -> void:
	pot(k, at, POT, puff)


## The same pot standing by itself, `at` its foot: the one he sets at his marks (token_meshes.gd).
static func pot(k: Knife, at: Vector3, size: float, puff: int) -> void:
	_pot(k, at + Vector3.UP * 1.63 * size, Vector3.DOWN, size, puff)


## Two puffs off the lid, rising, each billowing as his smoke does; `puff` says which.
static func _puffs(k: Knife, at: Vector3, across: Vector3, puff: int) -> void:
	if puff < 0:
		return
	var tilt := Basis(Vector3.RIGHT, -0.5)
	var o := (tilt * Vector3.BACK) * 0.07
	var sway := 1.0 if puff % 2 == 0 else -1.0
	var first := at + Vector3.UP * (0.34 + 0.06 * (puff % 2)) + across * 0.05 * sway
	k.dark.tube([at, at + Vector3.UP * 0.12 + across * 0.03 * sway, first - Vector3.UP * 0.12], [0.035, 0.05, 0.09], INK, 5)
	for i in 2:
		var r: float = [0.22, 0.16][i] * (1.0 + 0.12 * ((puff + i) % 3))
		var c: Vector3 = first if i == 0 else at + Vector3.UP * (0.80 + 0.08 * (puff % 3)) - across * (0.14 + 0.05 * (puff % 2)) * sway
		var flip := -1.0 if (puff + i) % 2 else 1.0
		var b := tilt * Basis(Vector3.BACK, 0.3 * sin(puff * 1.7 + i))
		b = Basis(b.x * r * flip, b.y * r, b.z * flip)
		_green(k, b, c, o, 0.1, r)


## A puff of his smoke: green, as all he lets out, cut as the billows on his page are. Behind
## it all black a little larger, which edges it in ink and takes the bone rim; then billow
## over billow, the greatest behind, each in front parted from those behind it by a
## crescent of ink along its underside; a curl of ink cut turning over the greatest's top.
## `b` its frame, `c` its middle, `o` toward the page.
static func gas(k: Knife, b: Basis, c: Vector3, o: Vector3, thick: float, r: float) -> void:
	_green(k, b, c, o, thick, r)


static func _green(k: Knife, b: Basis, c: Vector3, o: Vector3, _thick: float, r: float, fine := 22) -> void:
	var deep := b.z.length()
	var thin := 0.1 * o.length() / deep
	for l: Array in LOBES:
		var at: Vector2 = l[0]
		var s: float = l[1] * 1.12
		k.plate(k.dark, _billow(l[2], fine), Transform3D(Basis(b.x * s, b.y * s, b.z), c + b * Vector3(at.x, at.y, 0.0) - o * 0.5), 0.6 * o.length() / deep, INK)
	for i in LOBES.size():
		var l: Array = LOBES[i]
		var at: Vector2 = l[0]
		var s: float = l[1]
		var mid := c + b * Vector3(at.x, at.y, 0.0)
		var face := Basis(b.x * s, b.y * s, b.z)
		if i > 0:
			k.plate(k.marks, _billow(l[2], fine), Transform3D(face, mid + b * Vector3(0.05, -0.1, 0.0) * s + o * (i * 0.45 - 0.15)), thin, INK, INK)
		k.plate(k.marks, _billow(l[2], fine), Transform3D(face, mid + o * (i * 0.45)), thin, TRIM, TRIM)
		if i == 0:
			k.sliver(mid + b * Vector3(-0.52, -0.02, 0.0) * s + o * 0.15, mid + b * Vector3(0.36, 0.2, 0.0) * s + o * 0.15, 0.16 * r, o.normalized(), INK, b * Vector3(0.0, 0.36, 0.0) * s)


## One billow's outline, about its middle and a unit across: five to seven bumps with a
## nick between each, cut round in `fine` strokes.
static func _billow(seed: float, fine := 22) -> Array:
	var out := []
	var m := 5 + int(seed * 2.99)
	for j in fine:
		var a := TAU * j / float(fine)
		var f := 0.86 + 0.18 * absf(sin(a * m * 0.5 + seed * 7.0)) + 0.04 * sin(a * 3.0 + seed * 4.0)
		out.append(Vector2(cos(a), sin(a) * 0.9) * f)
	return out


## His own weather round him (a Ward, the burst): heavy banks of it low round his boots,
## green, billowing; `banks` of the seven, each the larger the fewer there are, and cut
## coarser so that the drawing stays light.
static func _smoke(k: Knife, turn: float, banks := 7) -> void:
	var tilt := Basis(Vector3.RIGHT, -0.5)
	var out := (tilt * Vector3.BACK) * 0.14
	var all := [[0.4, 1.75, 0.55, 0.85], [1.3, 1.95, 0.95, 1.0], [2.2, 1.85, 0.45, 0.9], [3.1, 1.9, 1.15, 0.95], [4.0, 1.8, 0.6, 1.05], [4.9, 1.75, 1.2, 0.85], [5.7, 1.9, 0.5, 0.95]]
	var grow := 1.0 + 0.45 * (all.size() - banks) / float(all.size())
	for i in banks:
		var c: Array = all[int(i * all.size() / float(banks))]
		var a: float = c[0] + turn * 0.30
		var r: float = c[3] * grow * (1.0 + 0.12 * sin(turn * 3.0 + c[0] * 2.0))
		var flip := -1.0 if cos(a) > 0.0 else 1.0
		var at := Vector3(cos(a) * c[1] * grow, float(c[2]) + 0.12 * sin(turn * 2.0 + c[0]), sin(a) * c[1] * 0.8 * grow)
		var b := tilt * Basis(Vector3.BACK, 0.25 * sin(c[0] * 3.0))
		b = Basis(b.x * r * flip, b.y * r, b.z * flip)
		_green(k, b, at, out, 0.22, r, 22 if banks == all.size() else 12)


## The coat without him: it comes down round the tank, the boots out from under
## it, the pot set by and smoking; last the mask comes off and lies looking up.
## Where the Colony bit into the heap of him: [u, a, half along, half round, depth]
## (knife.gd gnaw), up the mound and round it. The first opens his chest.
const BITES := [[1.85, 0.15, 0.7, 1.25, 0.42], [1.0, -1.05, 0.5, 0.55, 0.6], [1.0, 1.65, 0.45, 0.5, 0.55]]


static func _heap(k: Knife, p: Dictionary) -> void:
	var gnawed: bool = p.get("gnawed", false)
	var tall: float = p.heap
	var r: float = p.spread
	var top := Vector3(0.1, tall, 0.1)
	var h := Knife.Hide.new([Vector3(0, 0.04, 0), Vector3(0.03, tall * 0.32, 0), Vector3(0.08, tall * 0.7, 0.04), top],
		[Vector2(r, r * 0.9), Vector2(r * 0.8, r * 0.72), Vector2(r * 0.52, r * 0.46), Vector2(0.36, 0.32)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + (0.12 * cos(a * 5.0 + u * 2.0) + 0.08 * cos(a * 3.0 + 1.0)) * clampf(1.0 - u / 3.0, 0.15, 1.0))
	if gnawed:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 22 if not gnawed else 26, INK)
	k.rags(k.dark, h, 0.1, [[0.4, 0.22, 0.45], [1.3, 0.22, 0.3], [2.2, 0.24, 0.6], [3.2, 0.22, 0.4], [4.1, 0.22, 0.65], [5.1, 0.22, 0.35]], INK, 1.0, Vector3.ZERO)
	for c: Array in [[2.4, 0.3, 0.3, 0.55, 0.11], [2.1, 1.2, 0.4, 1.0, 0.085], [2.2, 5.5, 0.5, 5.2, 0.09]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.2, 0.05)
	if gnawed:
		k.wounds(h, BITES, 3, 0.06)
	var valve := _tank(k, Vector3(-0.75, 0.33, -r * 0.8), Vector3(1.0, 0.06, 0.2).normalized(), Vector3.UP)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var knee := Vector3(side * 0.42, 0.22, r * 0.55)
		var ankle := knee + Vector3(side * 0.12, 0.0, 0.62)
		if gnawed and s == 1:
			# His left leg, out of the heap, picked to the bone above the boot.
			k.picked(knee + Vector3(-side * 0.1, 0.12, -0.55), knee, ankle, 0.27, 0.085, Vector3.UP, 0)
			k.dark.tube([ankle - Vector3(0, 0.05, 0), ankle + Vector3(side * 0.06, 0.28, 0.12), ankle + Vector3(side * 0.1, 0.46, 0.16)], [0.18, 0.17, 0.12], INK, 7)
			continue
		k.dark.tube([knee, knee.lerp(ankle, 0.3), ankle], [0.27, 0.26, 0.21], INK, 8)
		k.dark.tube([ankle - Vector3(0, 0.05, 0), ankle + Vector3(side * 0.06, 0.28, 0.12), ankle + Vector3(side * 0.1, 0.46, 0.16)], [0.18, 0.17, 0.12], INK, 7)
		k.sliver(knee + Vector3(0, 0.22, 0.05), ankle + Vector3(0, 0.18, -0.05), 0.06, Vector3.UP, BONE)
	_set_down(k, Vector3(-r * 1.15, 0.0, r * 0.7), 1 if tall > 1.0 else 3)
	var tip := deg_to_rad(float(p.tip))
	if p.get("shed", false):
		var face := Vector3(0.25, 0.9, 0.36).normalized()
		var left := (Vector3.RIGHT - face * face.x).normalized()
		var sock := _mask(k, Vector3(0.7 * r, 0.30, 0.95 * r), face, face.cross(left).normalized() * -1.0, left)
		var lie := Vector3(0, 0.5, 1).normalized()
		_hood(k, top + Vector3(0, -0.1, -0.1), lie, Vector3.RIGHT.cross(lie) * -1.0, Vector3.RIGHT)
		_loose(k, sock, valve)
		return
	var face := Vector3(0, -sin(tip), cos(tip))
	var up := Vector3.RIGHT.cross(face) * -1.0
	var bow := Vector3(0, -sin(tip * 0.55), cos(tip * 0.55))
	var mid := top + Vector3(0, 0.3, 0.06)
	_hood(k, mid, bow, Vector3.RIGHT.cross(bow) * -1.0, Vector3.RIGHT)
	_loose(k, _mask(k, mid, face, up, Vector3.RIGHT), valve)


## The hose let go: from the mask down and along the street to the tank.
static func _loose(k: Knife, sock: Vector3, valve: Vector3) -> void:
	var pts := []
	for i in 6:
		var t := i / 5.0
		var at := sock.lerp(valve, t) + Vector3(0.3 * sin(t * PI), 0.0, 0.25 * sin(t * PI * 2.0))
		at.y = maxf(lerpf(sock.y, valve.y, t) - 1.2 * sin(t * PI), 0.08)
		pts.append(at)
	var path := Knife.curve(pts, 3)
	k.dark.tube(path, Knife.taper(0.07, 0.07, path.size()), INK, 6)
	k.sliver(path[3] + Vector3.UP * 0.06, path[8] + Vector3.UP * 0.06, 0.045, Vector3.UP, BONE)
