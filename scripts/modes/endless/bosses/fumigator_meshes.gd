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
## Strokes that go where their mark is; none is cut again for a quarter.
const AIMED := {"swing": false, "swing1": false, "heave": false, "throw": false, "after": false, "follow": false}
## The drawings in which his lens glints (figure.gd).
const GLINT := ["lift", "lift1", "heave", "prime3", "burst"]
const SHOWN := ["lift", "walk0", "throw", "walk2", "spent0", "ward0", "bow1", "heave"]
## Timed from their own start (figure.gd), so the pot leaves his glove and the cloud
## bursts on the drawings they do; "The Jet" and "The Censer" (pits.md) too.
const BLOWS := ["flask", "prime", "vapour", "bow", "vapour_rest", "jet", "jet_rest", "censer", "censer_rest"]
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
	# Thrown back; then the coat comes down round the tank, and the mask comes off.
	"fall0": {"bare": true, "bend": [-18, -28, -30, -26], "twist": 14, "hip": 2.1, "rf": Vector3(-0.4, 0.22, 0.48), "lf": Vector3(0.42, 0.36, 0.22), "right": Vector3(-1.85, 4.15, -0.3), "left": Vector3(1.9, 4.25, -0.2), "tip": -40, "look": 10, "open": 0.0, "pot_at": Vector3(-1.6, 0.0, 0.9), "puff": 1},
	"fall1": {"heap": 2.3, "spread": 1.05, "tip": 10},
	"fall2": {"heap": 1.25, "spread": 1.4, "tip": 50},
	"fall3": {"heap": 0.55, "spread": 1.75, "tip": 80, "shed": true},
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
		"flask", "censer":
			return _pot_throw(t, since, action == "censer")
		"prime", "jet":
			return _prime(t, since)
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
		"bow", "vapour_rest", "censer_rest", "jet_rest":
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
	return ["walk%d" % posmod(beat / 4, 4), 0.0, 1.0]


## What is left of a blow (BLOWS: `t` is the exact phase where the drawing starts, and
## `since` the drawing's middle, from the blow's start), read back from the two.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## The pot (fumigator.gd: `mark_pot`, 1.15 s): swung back, further back and bigger, heaved
## up over him held shaking (each step landing with a jolt), thrown on the drawing it
## leaves his glove (THROW_AT of the mark; fumigator.gd flies it from there to land as the
## mark ends), past, up off it. "The Censer" (`ring`) is drawn on it until its own drawings
## are cut: swung to and fro the longer hold, and the pot down round him on the drawing the
## ring bites, the mark's last.
static func _pot_throw(t: float, since: float, ring: bool) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		# `_left` cannot be read on the first drawing (its phase is next to nothing).
		return ["swing", 0.0, 1.0, 0.0, 0.0, JOLT]
	var length := since + _left(t, since)
	var at := floori(length * 12.0) - 1 if ring else floori(length * THROW_AT * 12.0)
	if n < at:
		if n >= at - 3:
			return ["heave", 0.0, 1.0, 0.0, 0.0, JOLT if n == at - 3 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
		if n >= 2:
			var key := "swing" if ring and ((n - 2) / 2) % 2 == 1 else "swing1"
			return [key, 0.0, 1.0, 0.0, 0.0, JOLT if n == 2 else Vector3.ONE]
		return ["swing", 0.0, 1.0]
	if n < at + (2 if ring else 1):
		return ["throw", 0.0, 1.0, 0.0, 0.0, Vector3(1.05, 0.94, 1.05) if n == at else Vector3.ONE]
	if n < at + 3:
		return ["after", 0.0, 1.0]
	return ["follow", 0.0, 1.0]


## Fumigate (fumigator.gd: `prime`, 1.65 s, the cloud let out as it ends): his glove back
## on the valve, then braced lower in three steps as the tank swells (each landing with a
## jolt), the last held shaking; the burst is `vapour`'s first drawing. "The Jet" is drawn
## on it until its own drawings are cut (its burst is `jet_rest`'s first).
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


## The cost, open: down into his bow with a squash, the boil, and up again to his walk for
## the last drawings. After "The Jet" the burst comes first, after "The Censer" the
## throw's past (until their own drawings are cut).
static func _bow(t: float, since: float, action: String) -> Array:
	var n := floori(since * 12.0)
	if action == "jet_rest" and n < 4:
		return ["burst" if n < 2 else "burst1", 0.0, 0.5, 0.0, 0.0, Vector3(1.1, 0.88, 1.1) if n == 0 else Vector3.ONE]
	if action == "censer_rest" and n < 3:
		return ["throw" if n < 1 else "after", 0.0, 0.5, 0.0, 0.0, Vector3(1.08, 0.9, 1.08) if n == 0 else Vector3.ONE]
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


static func cut(name: String, _quarter := 0) -> Knife:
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
	var a := (f.y + f.x * 0.06).normalized()
	var swell: float = p.get("swell", 1.0)
	var side := (f.x - a * f.x.dot(a)).normalized()
	var valve := _tank(k, h.middle(3.5) - f.z * (0.78 + 0.2 * (swell - 1.0)) + f.x * 0.42, a, side, swell, float(p.get("hiss", 0.0)), float(p.get("blown", 0.0)))
	var sock := _head(k, h, pts, p)
	var grip: Variant = _arms(k, h, p, valve + side * 0.16 + a * 0.05)
	_hose(k, h, sock, grip, valve)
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
		var c := b + a * u * tall
		var r := 0.335 * s * (0.97 if s > 1.2 else 1.0)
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
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary, valve: Vector3) -> Variant:
	var f := h.turn(4.0)
	var grip: Variant = null
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		# On the valve, his left glove goes where the tank has it, whatever his back does.
		var to: Vector3 = p.right if s == 0 else (valve if p.get("valve", false) else p.left)
		var from := h.at(5.0, side * PI * 0.5, -0.16)
		var bend := (f.x * side + Vector3.DOWN * 0.8 - f.z * 0.4).normalized()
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
		var carry: bool = s == 0 and not p.get("bare", false)
		var holds: bool = s == 1 and p.get("hose", false)
		var fist := carry or holds
		k.hand(k.dark, to + way * 0.2, way, up, 0.88, 0.86 if fist else float(p.get("open", 0.5)), INK, 0.22, side)
		if carry:
			for i in 2:
				var c := to + way * (0.34 + 0.16 * i) + up * 0.2
				k.sliver(c - across * [0.16, 0.18][i], c + across * [0.15, 0.12][i], 0.05, up, BONE)
		if carry:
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
static func _heap(k: Knife, p: Dictionary) -> void:
	var tall: float = p.heap
	var r: float = p.spread
	var top := Vector3(0.1, tall, 0.1)
	var h := Knife.Hide.new([Vector3(0, 0.04, 0), Vector3(0.03, tall * 0.32, 0), Vector3(0.08, tall * 0.7, 0.04), top],
		[Vector2(r, r * 0.9), Vector2(r * 0.8, r * 0.72), Vector2(r * 0.52, r * 0.46), Vector2(0.36, 0.32)], 0.0, 3,
		func(u: float, a: float) -> float: return 1.0 + (0.12 * cos(a * 5.0 + u * 2.0) + 0.08 * cos(a * 3.0 + 1.0)) * clampf(1.0 - u / 3.0, 0.15, 1.0))
	k.skin(k.dark, h, 22, INK)
	k.rags(k.dark, h, 0.1, [[0.4, 0.22, 0.45], [1.3, 0.22, 0.3], [2.2, 0.24, 0.6], [3.2, 0.22, 0.4], [4.1, 0.22, 0.65], [5.1, 0.22, 0.35]], INK, 1.0, Vector3.ZERO)
	for c: Array in [[2.4, 0.3, 0.3, 0.55, 0.11], [2.1, 1.2, 0.4, 1.0, 0.085], [2.2, 5.5, 0.5, 5.2, 0.09]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.2, 0.05)
	var valve := _tank(k, Vector3(-0.75, 0.33, -r * 0.8), Vector3(1.0, 0.06, 0.2).normalized(), Vector3.UP)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var knee := Vector3(side * 0.42, 0.22, r * 0.55)
		var ankle := knee + Vector3(side * 0.12, 0.0, 0.62)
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
