extends RefCounted
## The Houndmaster as the Church keeps it: one great black hound with three heads
## on one deep chest, sent out of the cathedral's kennel against the plague. A
## caparison of linen with the cross on its back, a collar on every neck with
## prayers tied to them; the eldest head tonsured under a broken halo, one bound
## in a linen halter, one blindfolded. It bays with all three to call the pack,
## lunges, and the heads snap one after another. No man is inside it.
## +Z ahead, +X its left, metres; the street at Y 0.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const GREY := Knife.GREY
const RED := Knife.RED
const TRIM := Knife.TRIM
const RIM := 0.07
## The whole beast is drawn a little over its footprint: it is the size of a horse.
const GROW := 1.15
const SHOWN := ["hold0", "loose", "walk0", "bare0"]

## back: the middle of the body at the rump, the loin and the withers. fore and
## hind: [ahead, lift] of the left foot and the right. heads: [where the skull is,
## where it looks, jaw (0 shut, 1 wide), ears (0 pricked, 1 laid back)] of the
## left head, the eldest in the middle and the right. tail: points from its root.
## stiff: the legs straight out of the body; roll: lying over on its side.
const POSES := {
	"idle0": {"back": [Vector3(0, 1.24, -1.05), Vector3(0, 1.32, -0.38), Vector3(0, 1.58, 0.30)],
		"fore": [[0.52, 0.0], [0.40, 0.0]], "hind": [[-1.22, 0.0], [-1.08, 0.0]], "hackles": 0.4,
		"heads": [[Vector3(0.98, 1.50, 1.40), Vector3(0.62, -0.38, 0.80), 0.3, 0.3], [Vector3(0.02, 2.40, 1.30), Vector3(0.0, -0.06, 1.0), 0.08, 0.0], [Vector3(-1.02, 1.80, 1.20), Vector3(-0.80, -0.10, 0.62), 0.0, 0.1]],
		"tail": [Vector3(0, -0.06, -0.30), Vector3(0.05, -0.36, -0.52), Vector3(0.08, -0.70, -0.58), Vector3(0.04, -0.92, -0.50)]},
	"idle1": {"back": [Vector3(0, 1.26, -1.05), Vector3(0, 1.35, -0.38), Vector3(0, 1.62, 0.30)],
		"fore": [[0.52, 0.0], [0.40, 0.0]], "hind": [[-1.22, 0.0], [-1.08, 0.0]], "hackles": 0.45,
		"heads": [[Vector3(1.04, 1.44, 1.34), Vector3(0.78, -0.44, 0.62), 0.42, 0.4], [Vector3(0.0, 2.46, 1.28), Vector3(0.14, 0.0, 1.0), 0.04, 0.0], [Vector3(-1.06, 1.86, 1.10), Vector3(-0.90, -0.04, 0.45), 0.18, 0.2]],
		"tail": [Vector3(0, -0.06, -0.30), Vector3(0.08, -0.36, -0.52), Vector3(0.14, -0.68, -0.60), Vector3(0.12, -0.90, -0.54)]},
	# A heavy walk, the feet in pairs across; the heads nod out of step.
	"walk0": {"back": [Vector3(0, 1.20, -1.02), Vector3(0, 1.29, -0.34), Vector3(0, 1.54, 0.34)],
		"fore": [[0.92, 0.0], [0.12, 0.0]], "hind": [[-1.48, 0.0], [-0.80, 0.12]], "hackles": 0.5,
		"heads": [[Vector3(0.96, 1.40, 1.50), Vector3(0.58, -0.46, 0.82), 0.32, 0.35], [Vector3(0.02, 2.34, 1.38), Vector3(0.0, -0.12, 1.0), 0.1, 0.05], [Vector3(-1.0, 1.84, 1.28), Vector3(-0.74, -0.06, 0.70), 0.05, 0.15]],
		"tail": [Vector3(0, -0.04, -0.32), Vector3(0.10, -0.32, -0.56), Vector3(0.18, -0.64, -0.64), Vector3(0.16, -0.86, -0.58)]},
	"walk1": {"back": [Vector3(0, 1.26, -1.02), Vector3(0, 1.35, -0.34), Vector3(0, 1.60, 0.34)],
		"fore": [[0.56, 0.0], [0.42, 0.22]], "hind": [[-1.10, 0.16], [-1.16, 0.0]], "hackles": 0.5,
		"heads": [[Vector3(0.98, 1.50, 1.44), Vector3(0.62, -0.32, 0.80), 0.22, 0.3], [Vector3(0.02, 2.42, 1.34), Vector3(0.04, -0.04, 1.0), 0.06, 0.0], [Vector3(-1.02, 1.74, 1.32), Vector3(-0.72, -0.20, 0.72), 0.12, 0.2]],
		"tail": [Vector3(0, -0.04, -0.32), Vector3(0.04, -0.34, -0.56), Vector3(0.06, -0.68, -0.62), Vector3(0.0, -0.90, -0.56)]},
	"walk2": {"back": [Vector3(0, 1.20, -1.02), Vector3(0, 1.29, -0.34), Vector3(0, 1.54, 0.34)],
		"fore": [[0.12, 0.0], [0.92, 0.0]], "hind": [[-0.80, 0.12], [-1.48, 0.0]], "hackles": 0.5,
		"heads": [[Vector3(0.98, 1.56, 1.36), Vector3(0.64, -0.22, 0.80), 0.18, 0.3], [Vector3(0.0, 2.34, 1.38), Vector3(-0.04, -0.12, 1.0), 0.1, 0.05], [Vector3(-1.0, 1.70, 1.38), Vector3(-0.70, -0.30, 0.72), 0.2, 0.2]],
		"tail": [Vector3(0, -0.04, -0.32), Vector3(-0.06, -0.32, -0.56), Vector3(-0.10, -0.64, -0.64), Vector3(-0.06, -0.86, -0.58)]},
	"walk3": {"back": [Vector3(0, 1.26, -1.02), Vector3(0, 1.35, -0.34), Vector3(0, 1.60, 0.34)],
		"fore": [[0.42, 0.22], [0.56, 0.0]], "hind": [[-1.16, 0.0], [-1.10, 0.16]], "hackles": 0.5,
		"heads": [[Vector3(0.96, 1.46, 1.44), Vector3(0.62, -0.38, 0.80), 0.28, 0.35], [Vector3(0.02, 2.42, 1.34), Vector3(0.0, -0.04, 1.0), 0.06, 0.0], [Vector3(-1.02, 1.82, 1.26), Vector3(-0.78, -0.10, 0.66), 0.06, 0.15]],
		"tail": [Vector3(0, -0.04, -0.32), Vector3(0.0, -0.34, -0.56), Vector3(0.02, -0.68, -0.62), Vector3(0.06, -0.90, -0.56)]},
	# Gathered: back on its haunches, the heads down and drawn in, every hackle up.
	"gather": {"back": [Vector3(0, 0.94, -1.18), Vector3(0, 1.06, -0.48), Vector3(0, 1.26, 0.16)],
		"fore": [[0.80, 0.0], [0.66, 0.0]], "hind": [[-0.92, 0.0], [-1.04, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(0.96, 0.86, 1.16), Vector3(0.50, -0.50, 0.80), 0.55, 1.0], [Vector3(0.0, 1.24, 1.18), Vector3(0.0, -0.50, 1.0), 0.45, 0.85], [Vector3(-0.98, 0.96, 1.06), Vector3(-0.56, -0.46, 0.76), 0.62, 0.9]],
		"tail": [Vector3(0, -0.10, -0.26), Vector3(0.04, -0.40, -0.40), Vector3(0.06, -0.70, -0.40), Vector3(0.02, -0.84, -0.30)]},
	# It rears and bays with all three, throats to the sky: the pack is called.
	"hold0": {"back": [Vector3(0, 1.12, -1.22), Vector3(0, 1.42, -0.56), Vector3(0, 1.96, 0.06)],
		"fore": [[0.56, 0.0], [0.70, 0.40]], "hind": [[-1.00, 0.0], [-1.14, 0.0]], "hackles": 0.9,
		"heads": [[Vector3(0.80, 1.66, 1.32), Vector3(0.46, -0.26, 0.86), 0.9, 0.9], [Vector3(0.0, 3.10, 0.72), Vector3(0.0, 1.0, 0.30), 1.0, 0.5, -0.4], [Vector3(-0.88, 2.32, 0.96), Vector3(-0.56, 0.62, 0.55), 0.8, 0.6, -0.4]],
		"tail": [Vector3(0, 0.10, -0.30), Vector3(0.04, 0.18, -0.62), Vector3(0.08, 0.10, -0.94), Vector3(0.06, -0.04, -1.16)]},
	"hold1": {"back": [Vector3(0, 1.14, -1.22), Vector3(0, 1.46, -0.56), Vector3(0, 2.02, 0.04)],
		"fore": [[0.56, 0.0], [0.66, 0.46]], "hind": [[-1.00, 0.0], [-1.14, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(0.82, 1.58, 1.38), Vector3(0.50, -0.34, 0.80), 1.0, 1.0], [Vector3(0.04, 3.14, 0.66), Vector3(0.08, 1.0, 0.22), 0.72, 0.5, -0.4], [Vector3(-0.92, 2.40, 0.90), Vector3(-0.60, 0.68, 0.46), 0.95, 0.7, -0.4]],
		"tail": [Vector3(0, 0.12, -0.30), Vector3(0.06, 0.22, -0.62), Vector3(0.12, 0.16, -0.94), Vector3(0.14, 0.02, -1.16)]},
	# Higher still, the forepaw clawing the air, every jaw at its widest: it is coming.
	"hold2": {"back": [Vector3(0, 1.08, -1.28), Vector3(0, 1.54, -0.64), Vector3(0, 2.26, -0.06)],
		"fore": [[0.50, 0.22], [0.60, 0.74]], "hind": [[-0.98, 0.0], [-1.16, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(0.80, 1.92, 1.22), Vector3(0.46, -0.06, 0.88), 1.0, 1.0], [Vector3(0.02, 3.44, 0.50), Vector3(0.0, 1.0, 0.18), 1.0, 0.6, -0.4], [Vector3(-0.92, 2.66, 0.80), Vector3(-0.58, 0.78, 0.40), 1.0, 0.75, -0.4]],
		"tail": [Vector3(0, 0.14, -0.30), Vector3(0.04, 0.30, -0.60), Vector3(0.10, 0.30, -0.94), Vector3(0.10, 0.18, -1.20)]},
	"hold3": {"back": [Vector3(0, 1.10, -1.28), Vector3(0, 1.58, -0.64), Vector3(0, 2.32, -0.08)],
		"fore": [[0.50, 0.26], [0.56, 0.82]], "hind": [[-0.98, 0.0], [-1.16, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(0.84, 1.86, 1.28), Vector3(0.50, -0.12, 0.84), 0.92, 1.0], [Vector3(0.06, 3.50, 0.46), Vector3(0.08, 1.0, 0.14), 0.9, 0.6, -0.4], [Vector3(-0.96, 2.72, 0.76), Vector3(-0.62, 0.82, 0.36), 1.0, 0.8, -0.4]],
		"tail": [Vector3(0, 0.16, -0.30), Vector3(0.08, 0.34, -0.60), Vector3(0.16, 0.34, -0.94), Vector3(0.18, 0.20, -1.20)]},
# The bite's hold: down and forward, every head drawn back to strike, jaws wide.
	"snarl0": {"back": [Vector3(0, 1.02, -1.15), Vector3(0, 1.06, -0.45), Vector3(0, 1.16, 0.28)],
		"fore": [[0.95, 0.0], [0.78, 0.0]], "hind": [[-0.95, 0.0], [-1.08, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(0.98, 1.0, 1.45), Vector3(0.5, -0.42, 0.78), 0.9, 1.0], [Vector3(0.0, 1.28, 1.6), Vector3(0.0, -0.35, 1.0), 1.0, 1.0], [Vector3(-0.98, 1.04, 1.4), Vector3(-0.52, -0.38, 0.78), 0.85, 1.0]],
		"tail": [Vector3(0, -0.10, -0.26), Vector3(0.04, -0.38, -0.40), Vector3(0.06, -0.66, -0.36), Vector3(0.02, -0.80, -0.26)]},
	"snarl1": {"back": [Vector3(0, 0.98, -1.18), Vector3(0, 1.02, -0.47), Vector3(0, 1.12, 0.28)],
		"fore": [[1.0, 0.0], [0.82, 0.06]], "hind": [[-0.95, 0.0], [-1.1, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(1.02, 0.96, 1.5), Vector3(0.52, -0.45, 0.76), 1.0, 1.0], [Vector3(0.02, 1.22, 1.68), Vector3(0.04, -0.38, 1.0), 0.85, 1.0], [Vector3(-1.0, 1.0, 1.46), Vector3(-0.54, -0.40, 0.76), 1.0, 1.0]],
		"tail": [Vector3(0, -0.10, -0.26), Vector3(0.06, -0.38, -0.40), Vector3(0.10, -0.64, -0.38), Vector3(0.08, -0.80, -0.28)]},
	# The bite grows as the Executioner's axe grew: the heads swell (swell: how much
	# larger than their own size), rear back over it, lunge into the three marks with
	# their jaws wide, snap shut there, and shrink back home.
	"swell0": {"back": [Vector3(0, 1.04, -1.24), Vector3(0, 1.34, -0.58), Vector3(0, 1.84, 0.02)], "swell": 1.3,
		"fore": [[0.60, 0.0], [0.72, 0.30]], "hind": [[-0.98, 0.0], [-1.12, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(1.06, 2.10, 1.02), Vector3(0.42, 0.30, 0.86), 0.6, 0.9], [Vector3(0.0, 3.0, 0.62), Vector3(0.0, 0.62, 0.78), 0.7, 0.8, -0.2], [Vector3(-1.10, 2.30, 0.86), Vector3(-0.44, 0.40, 0.80), 0.65, 0.9]],
		"tail": [Vector3(0, 0.10, -0.30), Vector3(0.04, 0.20, -0.62), Vector3(0.08, 0.14, -0.94), Vector3(0.06, 0.0, -1.16)]},
	"swell1": {"back": [Vector3(0, 1.06, -1.30), Vector3(0, 1.50, -0.66), Vector3(0, 2.16, -0.08)], "swell": 1.45,
		"fore": [[0.52, 0.18], [0.62, 0.66]], "hind": [[-0.98, 0.0], [-1.16, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(1.20, 2.40, 0.80), Vector3(0.50, 0.50, 0.70), 0.95, 1.0], [Vector3(0.04, 3.40, 0.30), Vector3(0.04, 0.85, 0.52), 1.0, 0.9, -0.3], [Vector3(-1.24, 2.62, 0.62), Vector3(-0.50, 0.62, 0.60), 0.9, 1.0, -0.3]],
		"tail": [Vector3(0, 0.14, -0.30), Vector3(0.04, 0.30, -0.60), Vector3(0.10, 0.30, -0.94), Vector3(0.10, 0.18, -1.20)]},
	"swell2": {"back": [Vector3(0, 1.08, -1.30), Vector3(0, 1.54, -0.66), Vector3(0, 2.22, -0.10)], "swell": 1.5,
		"fore": [[0.52, 0.22], [0.58, 0.74]], "hind": [[-0.98, 0.0], [-1.16, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(1.24, 2.34, 0.86), Vector3(0.52, 0.42, 0.74), 1.0, 1.0], [Vector3(0.0, 3.46, 0.24), Vector3(-0.04, 0.88, 0.48), 0.92, 0.9, -0.3], [Vector3(-1.20, 2.68, 0.58), Vector3(-0.48, 0.66, 0.58), 1.0, 1.0, -0.35]],
		"tail": [Vector3(0, 0.16, -0.30), Vector3(0.08, 0.34, -0.60), Vector3(0.16, 0.34, -0.94), Vector3(0.18, 0.20, -1.20)]},
	# Thrown down the length of its necks into the marks, every jaw at its widest.
	"lunge": {"back": [Vector3(0, 1.10, -0.56), Vector3(0, 1.18, 0.16), Vector3(0, 1.30, 0.92)], "swell": 1.65,
		"fore": [[1.78, 0.16], [1.52, 0.0]], "hind": [[-1.40, 0.0], [-1.18, 0.10]], "hackles": 1.0,
		"heads": [[Vector3(1.46, 0.96, 1.80), Vector3(0.62, -0.50, 0.60), 1.0, 1.0, 0.2], [Vector3(0.0, 1.10, 2.10), Vector3(0.0, -0.50, 0.86), 1.0, 1.0], [Vector3(-1.46, 1.0, 1.76), Vector3(-0.62, -0.48, 0.62), 1.0, 1.0, -0.2]],
		"tail": [Vector3(0, 0.06, -0.34), Vector3(0.02, 0.10, -0.72), Vector3(0.06, 0.02, -1.08), Vector3(0.04, -0.14, -1.36)]},
	# The bite: shut in the marks, a little past where the lunge left them.
	"snap": {"back": [Vector3(0, 1.04, -0.46), Vector3(0, 1.12, 0.26), Vector3(0, 1.20, 1.02)], "swell": 1.7,
		"fore": [[1.86, 0.0], [1.66, 0.0]], "hind": [[-1.30, 0.0], [-1.10, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(1.62, 0.74, 1.98), Vector3(0.64, -0.62, 0.48), 0.0, 1.0, 0.25], [Vector3(0.0, 0.86, 2.40), Vector3(0.0, -0.66, 0.74), 0.0, 1.0], [Vector3(-1.62, 0.78, 1.94), Vector3(-0.64, -0.60, 0.50), 0.06, 1.0, -0.25]],
		"tail": [Vector3(0, 0.04, -0.34), Vector3(0.0, 0.0, -0.70), Vector3(0.02, -0.14, -1.02), Vector3(0.0, -0.34, -1.24)]},
	# And back: the heads come home shrinking, the right one still worrying what it bit.
	"shrink0": {"back": [Vector3(0, 1.14, -0.70), Vector3(0, 1.22, -0.02), Vector3(0, 1.38, 0.70)], "swell": 1.35,
		"fore": [[1.30, 0.0], [1.12, 0.0]], "hind": [[-1.20, 0.0], [-1.04, 0.0]], "hackles": 0.9,
		"heads": [[Vector3(1.18, 1.20, 1.70), Vector3(0.62, -0.36, 0.72), 0.15, 0.7], [Vector3(0.0, 1.50, 1.90), Vector3(0.06, -0.30, 1.0), 0.25, 0.6], [Vector3(-1.20, 1.10, 1.62), Vector3(-0.70, -0.40, 0.66), 0.45, 0.9, -0.3]],
		"tail": [Vector3(0, 0.0, -0.32), Vector3(0.06, -0.14, -0.62), Vector3(0.10, -0.40, -0.84), Vector3(0.08, -0.64, -0.90)]},
	"shrink1": {"back": [Vector3(0, 1.18, -0.82), Vector3(0, 1.26, -0.14), Vector3(0, 1.44, 0.58)], "swell": 1.12,
		"fore": [[1.08, 0.0], [0.84, 0.0]], "hind": [[-1.16, 0.0], [-1.0, 0.0]], "hackles": 0.8,
		"heads": [[Vector3(1.02, 1.34, 1.70), Vector3(0.60, -0.30, 0.80), 0.2, 0.5], [Vector3(0.0, 1.92, 1.72), Vector3(0.0, -0.18, 1.0), 0.3, 0.4], [Vector3(-1.08, 1.20, 1.86), Vector3(-0.72, -0.44, 0.70), 0.8, 0.9, 0.2]],
		"tail": [Vector3(0, -0.02, -0.32), Vector3(0.06, -0.24, -0.58), Vector3(0.12, -0.56, -0.70), Vector3(0.10, -0.80, -0.66)]},
	# The fire's: reared, the heads thrown up and back, smoke at every jaw.
	"breathe0": {"back": [Vector3(0, 1.10, -1.22), Vector3(0, 1.40, -0.56), Vector3(0, 1.90, 0.06)],
		"fore": [[0.56, 0.0], [0.64, 0.2]], "hind": [[-1.00, 0.0], [-1.14, 0.0]], "hackles": 0.9, "smoke": 1.0,
		"heads": [[Vector3(0.84, 2.0, 1.05), Vector3(0.45, 0.75, 0.5), 0.6, 0.6], [Vector3(0.0, 3.05, 0.55), Vector3(0.0, 0.9, 0.4), 0.55, 0.5, -0.4], [Vector3(-0.86, 2.3, 0.85), Vector3(-0.5, 0.78, 0.38), 0.6, 0.6, -0.4]],
		"tail": [Vector3(0, 0.10, -0.30), Vector3(0.04, 0.18, -0.62), Vector3(0.08, 0.10, -0.94), Vector3(0.06, -0.04, -1.16)]},
	"breathe1": {"back": [Vector3(0, 1.12, -1.22), Vector3(0, 1.44, -0.56), Vector3(0, 1.96, 0.04)],
		"fore": [[0.56, 0.0], [0.62, 0.28]], "hind": [[-1.00, 0.0], [-1.14, 0.0]], "hackles": 1.0, "smoke": 1.25,
		"heads": [[Vector3(0.86, 2.06, 1.0), Vector3(0.42, 0.8, 0.45), 0.7, 0.7], [Vector3(0.04, 3.12, 0.5), Vector3(0.06, 0.92, 0.36), 0.7, 0.5, -0.4], [Vector3(-0.9, 2.38, 0.8), Vector3(-0.46, 0.82, 0.34), 0.5, 0.7, -0.4]],
		"tail": [Vector3(0, 0.12, -0.30), Vector3(0.06, 0.22, -0.62), Vector3(0.12, 0.16, -0.94), Vector3(0.14, 0.02, -1.16)]},
	# The spit: all three thrown forward at once, jaws at their widest.
	"spit": {"back": [Vector3(0, 1.14, -0.80), Vector3(0, 1.24, -0.10), Vector3(0, 1.42, 0.60)],
		"fore": [[1.2, 0.0], [1.0, 0.12]], "hind": [[-1.3, 0.0], [-1.15, 0.06]], "hackles": 1.0, "smoke": 0.7,
		"heads": [[Vector3(1.0, 1.5, 2.0), Vector3(0.45, -0.05, 0.9), 1.0, 0.9], [Vector3(0.0, 1.9, 2.25), Vector3(0.0, -0.05, 1.0), 1.0, 0.9], [Vector3(-1.0, 1.55, 1.95), Vector3(-0.45, -0.05, 0.9), 1.0, 0.9]],
		"tail": [Vector3(0, 0.04, -0.34), Vector3(0.02, 0.06, -0.70), Vector3(0.06, -0.06, -1.04), Vector3(0.04, -0.24, -1.28)]},
	# The pack called: stood, the heads turned back over its shoulders to them.
	"bayed": {"back": [Vector3(0, 1.26, -1.05), Vector3(0, 1.34, -0.38), Vector3(0, 1.62, 0.30)],
		"fore": [[0.52, 0.0], [0.40, 0.0]], "hind": [[-1.22, 0.0], [-1.08, 0.0]], "hackles": 0.6,
		"heads": [[Vector3(1.0, 1.75, 1.15), Vector3(0.75, 0.2, -0.62), 0.5, 0.3], [Vector3(0.06, 2.5, 1.12), Vector3(0.35, 0.35, -0.86), 0.7, 0.2], [Vector3(-0.98, 1.85, 1.08), Vector3(-0.8, 0.25, -0.55), 0.4, 0.3]],
		"tail": [Vector3(0, 0.04, -0.32), Vector3(0.10, 0.10, -0.62), Vector3(0.16, 0.20, -0.90), Vector3(0.14, 0.34, -1.10)]},
	# The lunge: thrown at the mark, the eldest's jaws wide, the others behind it.
	"loose": {"back": [Vector3(0, 1.14, -0.62), Vector3(0, 1.24, 0.08), Vector3(0, 1.36, 0.84)],
		"fore": [[1.70, 0.24], [1.42, 0.0]], "hind": [[-1.44, 0.0], [-1.22, 0.12]], "hackles": 0.9,
		"heads": [[Vector3(1.02, 1.06, 2.20), Vector3(0.56, -0.52, 0.70), 0.55, 0.8], [Vector3(0.0, 1.28, 2.74), Vector3(0.0, -0.36, 1.0), 1.0, 0.9], [Vector3(-1.04, 1.42, 2.06), Vector3(-0.66, -0.20, 0.74), 0.12, 0.6]],
		"tail": [Vector3(0, 0.04, -0.34), Vector3(0.02, 0.06, -0.70), Vector3(0.06, -0.06, -1.04), Vector3(0.04, -0.24, -1.28)]},
	# Past it: the left head bites, the eldest's jaws shut on nothing.
	"point": {"back": [Vector3(0, 1.14, -0.52), Vector3(0, 1.20, 0.14), Vector3(0, 1.30, 0.88)],
		"fore": [[1.56, 0.0], [1.46, 0.0]], "hind": [[-1.24, 0.0], [-1.04, 0.06]], "hackles": 0.8,
		"heads": [[Vector3(1.08, 0.86, 2.44), Vector3(0.60, -0.62, 0.70), 1.0, 0.9], [Vector3(0.04, 1.40, 2.52), Vector3(0.06, -0.20, 1.0), 0.18, 0.6], [Vector3(-1.08, 1.28, 2.20), Vector3(-0.66, -0.36, 0.74), 0.62, 0.8]],
		"tail": [Vector3(0, 0.02, -0.34), Vector3(0.06, -0.06, -0.68), Vector3(0.10, -0.24, -0.98), Vector3(0.08, -0.46, -1.16)]},
	# Back from it: the right head snaps, then all three stand and pant.
	"coil0": {"back": [Vector3(0, 1.20, -0.86), Vector3(0, 1.28, -0.18), Vector3(0, 1.48, 0.54)],
		"fore": [[1.02, 0.0], [0.76, 0.0]], "hind": [[-1.16, 0.0], [-1.00, 0.0]], "hackles": 0.7,
		"heads": [[Vector3(1.0, 1.38, 1.74), Vector3(0.60, -0.30, 0.80), 0.2, 0.5], [Vector3(0.0, 2.04, 1.70), Vector3(0.0, -0.16, 1.0), 0.3, 0.3], [Vector3(-1.10, 1.16, 1.98), Vector3(-0.74, -0.46, 0.70), 1.0, 0.9]],
		"tail": [Vector3(0, -0.02, -0.32), Vector3(0.06, -0.24, -0.58), Vector3(0.12, -0.56, -0.70), Vector3(0.10, -0.80, -0.66)]},
	"coil1": {"back": [Vector3(0, 1.24, -0.98), Vector3(0, 1.34, -0.30), Vector3(0, 1.60, 0.40)],
		"fore": [[0.66, 0.0], [0.52, 0.0]], "hind": [[-1.18, 0.0], [-1.04, 0.0]], "hackles": 0.55,
		"heads": [[Vector3(0.98, 1.54, 1.48), Vector3(0.66, -0.24, 0.80), 0.45, 0.3], [Vector3(0.02, 2.28, 1.40), Vector3(0.0, -0.02, 1.0), 0.36, 0.1], [Vector3(-1.02, 1.80, 1.30), Vector3(-0.78, -0.12, 0.66), 0.5, 0.2]],
		"tail": [Vector3(0, -0.04, -0.32), Vector3(0.04, -0.32, -0.56), Vector3(0.08, -0.64, -0.64), Vector3(0.06, -0.86, -0.58)]},
	# Its pack loosed: it lopes, gathered and stretched.
	"bare0": {"back": [Vector3(0, 1.14, -0.90), Vector3(0, 1.42, -0.28), Vector3(0, 1.50, 0.38)],
		"fore": [[0.24, 0.0], [0.06, 0.30]], "hind": [[-0.52, 0.08], [-0.72, 0.0]], "hackles": 0.6,
		"heads": [[Vector3(0.94, 1.32, 1.50), Vector3(0.54, -0.50, 0.80), 0.4, 0.6], [Vector3(0.0, 2.04, 1.48), Vector3(0.0, -0.30, 1.0), 0.3, 0.5], [Vector3(-0.98, 1.62, 1.38), Vector3(-0.66, -0.26, 0.76), 0.2, 0.5]],
		"tail": [Vector3(0, 0.0, -0.32), Vector3(0.04, -0.12, -0.62), Vector3(0.08, -0.36, -0.86), Vector3(0.06, -0.58, -0.98)]},
	"bare1": {"back": [Vector3(0, 1.26, -1.16), Vector3(0, 1.32, -0.44), Vector3(0, 1.46, 0.34)], "lift": 0.14,
		"fore": [[1.16, 0.26], [0.98, 0.10]], "hind": [[-1.72, 0.18], [-1.56, 0.0]], "hackles": 0.5,
		"heads": [[Vector3(0.96, 1.44, 1.62), Vector3(0.56, -0.36, 0.80), 0.5, 0.7], [Vector3(0.0, 2.08, 1.60), Vector3(0.0, -0.20, 1.0), 0.4, 0.6], [Vector3(-1.0, 1.70, 1.48), Vector3(-0.64, -0.22, 0.76), 0.3, 0.6]],
		"tail": [Vector3(0, 0.02, -0.32), Vector3(0.02, 0.0, -0.66), Vector3(0.04, -0.14, -0.98), Vector3(0.02, -0.30, -1.20)]},
	"bare2": {"back": [Vector3(0, 1.14, -0.90), Vector3(0, 1.42, -0.28), Vector3(0, 1.50, 0.38)],
		"fore": [[0.06, 0.30], [0.24, 0.0]], "hind": [[-0.72, 0.0], [-0.52, 0.08]], "hackles": 0.6,
		"heads": [[Vector3(0.96, 1.40, 1.46), Vector3(0.60, -0.40, 0.78), 0.3, 0.6], [Vector3(0.0, 2.00, 1.50), Vector3(0.04, -0.34, 1.0), 0.35, 0.5], [Vector3(-0.96, 1.54, 1.42), Vector3(-0.60, -0.40, 0.76), 0.45, 0.5]],
		"tail": [Vector3(0, 0.0, -0.32), Vector3(-0.04, -0.12, -0.62), Vector3(-0.06, -0.36, -0.86), Vector3(-0.02, -0.58, -0.98)]},
	"bare3": {"back": [Vector3(0, 1.26, -1.16), Vector3(0, 1.32, -0.44), Vector3(0, 1.46, 0.34)], "lift": 0.14,
		"fore": [[0.98, 0.10], [1.16, 0.26]], "hind": [[-1.56, 0.0], [-1.72, 0.18]], "hackles": 0.5,
		"heads": [[Vector3(0.98, 1.50, 1.58), Vector3(0.60, -0.30, 0.78), 0.35, 0.7], [Vector3(0.0, 2.12, 1.58), Vector3(0.0, -0.16, 1.0), 0.45, 0.6], [Vector3(-0.98, 1.64, 1.52), Vector3(-0.60, -0.32, 0.76), 0.5, 0.6]],
		"tail": [Vector3(0, 0.02, -0.32), Vector3(-0.02, 0.0, -0.66), Vector3(-0.02, -0.14, -0.98), Vector3(0.02, -0.30, -1.20)]},
	# The eldest bays once more before it calls again; the others listen.
	"blow0": {"back": [Vector3(0, 1.22, -1.06), Vector3(0, 1.36, -0.40), Vector3(0, 1.70, 0.28)],
		"fore": [[0.54, 0.0], [0.42, 0.0]], "hind": [[-1.18, 0.0], [-1.06, 0.0]], "hackles": 0.6,
		"heads": [[Vector3(0.98, 1.64, 1.30), Vector3(0.50, -0.10, 0.86), 0.0, 0.2], [Vector3(0.0, 2.90, 1.00), Vector3(0.04, 0.94, 0.42), 1.0, 0.4, -0.35], [Vector3(-1.02, 1.78, 1.20), Vector3(-0.50, -0.02, 0.86), 0.06, 0.2]],
		"tail": [Vector3(0, 0.04, -0.30), Vector3(0.04, 0.0, -0.62), Vector3(0.08, -0.22, -0.90), Vector3(0.06, -0.46, -1.04)]},
	# Struck: it shies to one side, all three thrown back and crying out.
	"flinch": {"back": [Vector3(0.16, 1.24, -1.00), Vector3(0.10, 1.32, -0.38), Vector3(-0.06, 1.56, 0.24)],
		"fore": [[0.36, 0.20], [0.30, 0.0]], "hind": [[-1.16, 0.0], [-1.00, 0.0]], "hackles": 1.0,
		"heads": [[Vector3(1.10, 1.40, 1.10), Vector3(0.86, 0.10, 0.40), 0.8, 1.0, 0.3], [Vector3(-0.02, 2.50, 0.96), Vector3(0.12, 0.80, 0.34), 0.6, 1.0, -0.3], [Vector3(-1.0, 2.24, 0.80), Vector3(-0.70, 0.66, 0.10), 0.9, 1.0, -0.4]],
		"tail": [Vector3(0, -0.10, -0.24), Vector3(0.10, -0.40, -0.30), Vector3(0.16, -0.66, -0.18), Vector3(0.12, -0.80, 0.0)]},
	# Down: rears in its pain, the forelegs give, it goes over on its side.
	"fall0": {"back": [Vector3(0, 1.08, -1.16), Vector3(0, 1.42, -0.58), Vector3(0, 1.98, 0.0)],
		"fore": [[0.66, 0.52], [0.46, 0.74]], "hind": [[-0.98, 0.0], [-1.14, 0.0]], "hackles": 0.8,
		"heads": [[Vector3(1.0, 1.60, 0.86), Vector3(0.80, -0.10, 0.40), 0.9, 1.0, 0.4], [Vector3(0.10, 2.88, 0.42), Vector3(0.30, 0.90, -0.30), 0.8, 1.0, -0.5], [Vector3(-1.12, 2.56, 0.40), Vector3(-0.70, 0.70, -0.10), 1.0, 1.0, -0.6]],
		"tail": [Vector3(0, -0.12, -0.24), Vector3(0.06, -0.44, -0.32), Vector3(0.10, -0.72, -0.24), Vector3(0.08, -0.86, -0.08)]},
	"fall1": {"back": [Vector3(0, 1.10, -1.00), Vector3(0, 0.96, -0.34), Vector3(0, 0.82, 0.36)], "fallen": true,
		"fore": [[0.92, 0.0], [0.80, 0.0]], "hind": [[-1.10, 0.0], [-0.98, 0.0]], "hackles": 0.3,
		"heads": [[Vector3(1.0, 0.46, 1.18), Vector3(0.60, -0.66, 0.50), 0.4, 0.8], [Vector3(0.0, 0.52, 1.44), Vector3(0.04, -0.80, 0.60), 0.5, 0.8], [Vector3(-1.04, 0.44, 1.10), Vector3(-0.64, -0.60, 0.50), 0.3, 0.8]],
		"tail": [Vector3(0, -0.10, -0.26), Vector3(0.04, -0.42, -0.40), Vector3(0.06, -0.74, -0.42), Vector3(0.02, -0.90, -0.30)]},
	"fall2": {"back": [Vector3(0, 0.94, -1.08), Vector3(0, 0.96, -0.40), Vector3(0, 1.02, 0.32)], "fallen": true, "stiff": true, "roll": 0.85,
		"fore": [[0.62, 0.0], [0.42, 0.0]], "hind": [[-0.74, 0.0], [-0.92, 0.0]], "hackles": 0.2,
		"heads": [[Vector3(0.94, 0.92, 1.54), Vector3(0.56, -0.30, 0.80), 0.5, 0.8], [Vector3(0.0, 1.26, 1.74), Vector3(0.0, -0.30, 1.0), 0.6, 0.8], [Vector3(-0.98, 0.98, 1.48), Vector3(-0.58, -0.30, 0.80), 0.4, 0.8]],
		"tail": [Vector3(0, -0.04, -0.32), Vector3(0.04, -0.20, -0.64), Vector3(0.06, -0.44, -0.92), Vector3(0.02, -0.60, -1.10)]},
	"fall3": {"back": [Vector3(0, 0.94, -1.10), Vector3(0, 0.96, -0.40), Vector3(0, 1.00, 0.34)], "fallen": true, "stiff": true, "roll": 1.42, "dead": true,
		"fore": [[0.86, 0.0], [0.70, 0.0]], "hind": [[-1.06, 0.0], [-1.30, 0.0]], "hackles": 0.0,
		"heads": [[Vector3(0.98, 0.90, 1.66), Vector3(0.66, -0.06, 0.76), 0.45, 0.9, 0.3], [Vector3(0.0, 1.10, 1.92), Vector3(0.0, -0.06, 1.0), 0.62, 0.9], [Vector3(-1.0, 0.94, 1.60), Vector3(-0.70, -0.04, 0.72), 0.3, 0.9, -0.3]],
		"tail": [Vector3(0, 0.0, -0.32), Vector3(0.04, -0.04, -0.66), Vector3(0.10, -0.10, -0.98), Vector3(0.16, -0.12, -1.26)]},
}

## Where the three necks leave the chest, from the point of it: left, eldest, right.
const ROOTS := [Vector3(0.30, 0.10, -0.05), Vector3(0.0, 0.38, -0.12), Vector3(-0.30, 0.06, -0.05)]
## How large each head is: the eldest is the greatest.
const HEADS := [1.0, 1.18, 0.95]
## The caparison's hem, torn into strips along the body: [where along it, how far
## the left one hangs, how far the right].
const HEM := [[1.56, 0.30, 0.44], [1.74, 0.54, 0.26], [1.92, 0.34, 0.58], [2.10, 0.62, 0.40], [2.28, 0.28, 0.50],
	[2.46, 0.50, 0.30], [2.64, 0.36, 0.56], [2.82, 0.22, 0.28]]
## The halo's strokes: [from, to] in turns, uneven, with gaps that do not repeat.
const HALO := [[0.0, 0.16], [0.19, 0.30], [0.335, 0.47], [0.50, 0.575], [0.61, 0.76], [0.795, 0.88], [0.91, 0.975]]


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var up := Vector3.UP * float(p.get("lift", 0.0))
	var given: Array = p.back
	var rump: Vector3 = given[0] + up
	var loin: Vector3 = given[1] + up
	var withers: Vector3 = given[2] + up
	var tail_root := rump + (rump - loin).normalized() * 0.30 + Vector3(0, 0.04, 0)
	var chest := withers + (withers - loin).normalized() * 0.42 + Vector3(0, -0.14, 0)
	var h := Knife.Hide.new([tail_root, rump, loin, withers, chest], [Vector2(0.16, 0.16), Vector2(0.48, 0.48), Vector2(0.38, 0.40), Vector2(0.60, 0.68), Vector2(0.48, 0.54)], 0.0, 3, _wave, Vector3.UP)
	k.skin(k.dark, h, 12, INK)
	_coat(k, h, p)
	_legs(k, p, rump, withers, up)
	_tail(k, tail_root, p)
	_ruff(k, h)
	var heads: Array = p.heads
	var eldest: Array = []
	for w in 3:
		var at: Array = _head(k, chest + ROOTS[w], heads[w], w, p)
		if p.has("smoke"):
			_smoke(k, (at[0] as Vector3) + (at[1] as Vector3) * 0.64 * float(HEADS[w]), at[1], float(p.smoke) * float(HEADS[w]), w)
		if w == 1:
			eldest = at
	_caparison(k, h)
	if p.has("roll"):
		var moved := _lie(k, float(p.roll), withers.lerp(rump, 0.5))
		eldest = [moved * (eldest[0] as Vector3), moved.basis * (eldest[1] as Vector3), moved.basis * (eldest[2] as Vector3), moved.basis * (eldest[3] as Vector3)]
	for b: Knife.Block in [k.dark, k.pale, k.marks]:
		for i in b.points.size():
			b.points[i] = b.points[i] * GROW
	# Kept on the drawing, so that an Anointed's glory finds the eldest (anoint.gd).
	eldest[0] = (eldest[0] as Vector3) * GROW
	k.set_meta(&"body", {"head": eldest})
	return k


## What the fire leaves in a throat: one curl of smoke up out of the jaws, black,
## a bone line in it, each head's its own way.
static func _smoke(k: Knife, from: Vector3, look: Vector3, size: float, w: int) -> void:
	var eye := Vector3(0, 0.59, 0.81)
	var way := (look.normalized() * 0.45 + Vector3.UP * 0.85).normalized()
	var side: Vector3 = way.cross(eye).normalized() * float([1.0, -1.0, 0.7][w])
	var s := 0.9 * size
	var line: Array = [from, from + way * 0.34 * s + side * 0.12 * s, from + way * 0.74 * s + side * 0.22 * s, from + way * 1.0 * s - side * 0.04 * s, from + way * 0.84 * s - side * 0.2 * s]
	k.dark.tube(line, [0.03, 0.15 * s, 0.24 * s, 0.17 * s, 0.05], INK, 4)
	k.sliver((line[1] as Vector3) + eye * 0.1 * s, (line[2] as Vector3) + eye * 0.16 * s, 0.06 * s, eye, BONE, side * 0.1 * s)


## Deep at the brisket and drawn up under the loin; a hump of muscle at the withers.
static func _wave(u: float, a: float) -> float:
	var under := maxf(0.0, -cos(a))
	var over := maxf(0.0, cos(a))
	return 1.0 + under * (0.42 * clampf(1.0 - absf(u - 3.15) * 1.1, 0.0, 1.0) - 0.36 * clampf(1.0 - absf(u - 1.95), 0.0, 1.0)) + over * 0.10 * clampf(1.0 - absf(u - 3.0) * 1.4, 0.0, 1.0)


## The muscle the knife finds: a shoulder blade, two ribs, the haunch; fewer on its
## right. A hide's quarter turn left is the figure's right, so `s` 1 is the right.
static func _coat(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		k.gouge(h, Vector2(3.48, s * 0.62), Vector2(3.02, s * 1.62), 0.075, BONE, s * 0.16, 0.02)
		k.gouge(h, Vector2(3.30, s * 1.86), Vector2(3.62, s * 2.30), 0.06, BONE, 0.0, 0.02)
		k.gouge(h, Vector2(2.74, s * 1.70), Vector2(2.44, s * 2.34), 0.058, BONE, s * 0.08, 0.02)
		if s < 0.0:
			k.gouge(h, Vector2(2.50, s * 1.66), Vector2(2.26, s * 2.20), 0.05, BONE, s * 0.06, 0.02)
		k.gouge(h, Vector2(1.36, s * 0.50), Vector2(0.78, s * 1.42), 0.08, BONE, s * -0.14, 0.02)
		k.gouge(h, Vector2(1.10, s * 1.70), Vector2(0.62, s * 2.24), 0.055, BONE, 0.0, 0.02)
	# Along the spine behind the cloth, and the hackles over the rump.
	k.gouge(h, Vector2(1.50, 0.06), Vector2(0.55, 0.02), 0.06, BONE, 0.0, 0.02)
	var amount: float = p.get("hackles", 0.0)
	for row: Array in [[0.70, 0.12, 0.14], [1.05, 0.15, -0.10], [1.40, 0.17, 0.12]]:
		var u: float = row[0]
		var long: float = float(row[1]) * (0.4 + 0.6 * amount)
		var ahead := (h.middle(minf(u + 0.1, h.last)) - h.middle(maxf(u - 0.1, 0.0))).normalized()
		var lie := (h.out(u, float(row[2])) - ahead * (1.4 - 0.6 * amount)).normalized()
		k.rags(k.dark, h, u, [[float(row[2]), 0.30, long], [float(row[2]) * -3.0, 0.24, long * 0.7]], INK, 0.0, lie)


## Legs like posts under the chest, the hind ones bent; feet broad as a man's hand.
static func _legs(k: Knife, p: Dictionary, rump: Vector3, withers: Vector3, up: Vector3) -> void:
	var fore: Array = p.fore
	var hind: Array = p.hind
	var stiff: bool = p.get("stiff", false)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var shoulder := withers + Vector3(s * 0.38, -0.36, 0.10)
		var paw := Vector3(s * 0.36, 0.13 + float(fore[i][1]) + up.y * 1.2, float(fore[i][0]))
		if stiff:
			paw = shoulder + Vector3(s * 0.10, -1.0, float(fore[i][0]) - shoulder.z)
		var elbow := k.limb(k.dark, shoulder, paw, Vector2(0.56, 0.56), Vector3(0, 0.1, -1.0), [0.28, 0.22, 0.17, 0.145, 0.15], INK, 6)
		k.sliver(shoulder.lerp(elbow, 0.2) + Vector3(0, 0.14, 0.20), elbow.lerp(paw, 0.55) + Vector3(0, 0.08, 0.14), 0.055, Vector3(s * 0.3, 0.4, 0.86).normalized())
		_paw(k, paw, Vector3(s * 0.10, 0, 1).normalized(), true)
		var hip := rump + Vector3(s * 0.36, -0.20, 0.06)
		var foot := Vector3(s * 0.34, 0.13 + float(hind[i][1]) + up.y * 1.2, float(hind[i][0]))
		var heel := foot + Vector3(0, 0.38, -0.16)
		var thigh := Vector2(0.56, 0.54)
		if stiff:
			foot = hip + Vector3(s * 0.08, -0.96, float(hind[i][0]) - hip.z)
			heel = hip.lerp(foot, 0.68)
			thigh = Vector2.ONE * hip.distance_to(heel) * 0.5
		var stifle := k.limb(k.dark, hip, heel, thigh, Vector3(0, 0, 1), [0.38, 0.31, 0.18, 0.15, 0.14], INK, 6)
		k.dark.tube([heel, heel.lerp(foot, 0.5), foot], [0.14, 0.12, 0.12], INK, 6)
		k.sliver(hip.lerp(stifle, 0.25) + Vector3(0, 0.18, 0.14), stifle + Vector3(0, 0.10, 0.12), 0.065, Vector3(s * 0.3, 0.5, 0.8).normalized())
		_paw(k, foot, Vector3(s * 0.06, 0, 1).normalized(), false)


static func _paw(k: Knife, at: Vector3, ahead: Vector3, claws: bool) -> void:
	k.dark.tube([at - ahead * 0.08, at + ahead * 0.09, at + ahead * 0.21], [0.15, 0.16, 0.08], INK, 5)
	if claws:
		var side := ahead.cross(Vector3.UP).normalized()
		for c: float in [-0.08, 0.0, 0.075]:
			var root := at + ahead * 0.19 + side * c + Vector3(0, -0.03, 0)
			k.pale.tube([root, root + ahead * (0.10 if c != 0.0 else 0.12) + Vector3(0, -0.07, 0)], [0.03, 0.004], BONE, 3)


## Thick at the root, hanging, a tuft at the end.
static func _tail(k: Knife, root: Vector3, p: Dictionary) -> void:
	var points := [root]
	for at: Vector3 in p.tail:
		points.append(root + at)
	k.whip(k.dark, points, 0.14, 0.04, INK, 6)
	var end: Vector3 = points[-1]
	var along: Vector3 = (end - (points[-2] as Vector3)).normalized()
	var side := along.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.1:
		side = Vector3.RIGHT
	for c: Array in [[0.0, 0.26], [0.09, 0.18], [-0.08, 0.15]]:
		k.dark.tri(end - along * 0.10 + side * 0.06, end - along * 0.10 - side * 0.06, end + along * float(c[1]) + side * float(c[0]), INK, end - side.cross(along))


## A ruff of black where the three necks leave the chest, lying back over the
## shoulders, so that they are one beast.
static func _ruff(k: Knife, h: Knife.Hide) -> void:
	var back := (h.middle(3.0) - h.middle(3.8)).normalized()
	var lie := (back * 0.9 + Vector3.DOWN * 0.45).normalized()
	k.rags(k.dark, h, 3.62, [[-1.55, 0.24, 0.40], [-1.05, 0.22, 0.58], [-0.52, 0.24, 0.46], [0.02, 0.22, 0.62], [0.55, 0.24, 0.44], [1.08, 0.22, 0.56], [1.58, 0.24, 0.36]], INK, 0.35, lie)
	k.rags(k.dark, h, 3.85, [[-2.2, 0.26, 0.34], [2.25, 0.26, 0.30], [PI, 0.3, 0.24]], INK, 0.2, Vector3.DOWN)


## The caparison: one cloth of linen over the back, its edges cut ragged, its hem
## torn into strips of different lengths that drag black; on it the cross in the
## Church's ink.
static func _caparison(k: Knife, h: Knife.Hide) -> void:
	var reach := 1.40
	var first: float = float(HEM[0][0]) - 0.11
	var last: float = float(HEM[HEM.size() - 1][0]) + 0.11
	var rows := 6
	var turns := 9
	for i in rows:
		for n in turns:
			var u0 := lerpf(first, last, i / float(rows))
			var u1 := lerpf(first, last, (i + 1) / float(rows))
			# The ends of the cloth are torn, not hemmed.
			if i == 0:
				u0 += 0.06 * float((n * 7) % 3 - 1)
			if i == rows - 1:
				u1 += 0.05 * float((n * 5) % 3 - 1)
			var a0 := lerpf(-reach, reach, n / float(turns))
			var a1 := lerpf(-reach, reach, (n + 1) / float(turns))
			k.pale.quad(h.at(u0, a0, 0.05), h.at(u1, a0, 0.05), h.at(u1, a1, 0.05), h.at(u0, a1, 0.05), LINEN, h.middle((u0 + u1) * 0.5))
	var half := (last - first) / HEM.size() * 0.5 * 0.86
	for j in HEM.size():
		var row: Array = HEM[j]
		var u: float = row[0]
		for side: int in 2:
			# A quarter turn to the hide's left is the figure's right.
			var a := -reach if side == 0 else reach
			var long: float = row[1 + side]
			var out := h.out(u, a)
			var drop := (Vector3.DOWN + out * 0.22).normalized()
			var a0 := h.at(u - half, a, 0.05)
			var a1 := h.at(u + half, a, 0.05)
			var b0 := a0 + drop * long * 0.60
			var b1 := a1 + drop * long * 0.68
			var tip := (a0 + a1) * 0.5 + drop * long + (a1 - a0) * (0.20 if (j + side) % 2 else -0.16)
			var heart := (a0 + a1) * 0.5 - out * 0.3
			k.pale.quad(a0, a1, b1, b0, LINEN, heart)
			k.pale.tri(b0, b1, tip, INK if long > 0.4 else LINEN, heart)
	# The cross, its arms widening to their ends, cut a little off true.
	var mid := Vector2(2.30, 0.0)
	for arm: Array in [[Vector2(2.86, 0.02), 0.10, 0.24], [Vector2(1.56, -0.03), 0.10, 0.25], [Vector2(2.34, 0.98), 0.14, 0.30], [Vector2(2.28, -0.96), 0.14, 0.29]]:
		_arm(k, h, mid, arm[0], float(arm[1]), float(arm[2]))


## One arm of the cross from the middle to `end` (u, a), `narrow` wide there and
## `wide` at the end, in the hide's own units across.
static func _arm(k: Knife, h: Knife.Hide, from: Vector2, end: Vector2, narrow: float, wide: float) -> void:
	var along_u := absf(end.x - from.x) > absf(end.y - from.y)
	var last: Array[Vector3] = []
	for i in 5:
		var t := i / 4.0
		var c := from.lerp(end, t)
		var w := lerpf(narrow, wide, t * t)
		var span := Vector2(0, w) if along_u else Vector2(w * 0.75, 0)
		var now: Array[Vector3] = [h.at(c.x - span.x, c.y - span.y, 0.075), h.at(c.x + span.x, c.y + span.y, 0.075)]
		if i:
			k.marks.quad(last[0], last[1], now[1], now[0], TRIM, h.middle(c.x))
		last = now


## A neck from the chest and the head at the end of it. Gives back where the head
## is: [middle, face, up, left].
static func _head(k: Knife, root: Vector3, spec: Array, w: int, p: Dictionary) -> Array:
	var swell: float = p.get("swell", 1.0)
	var m: float = float(HEADS[w]) * swell
	# A swollen head's neck thickens with it, not as much.
	var thick := 1.0 + (swell - 1.0) * 0.6
	var at: Vector3 = spec[0]
	var look: Vector3 = (spec[1] as Vector3).normalized()
	var jaw: float = spec[2]
	var laid: float = spec[3]
	var left := Vector3.UP.cross(look)
	if left.length_squared() < 0.09:
		left = Vector3.RIGHT
	left = (left - look * left.dot(look)).normalized()
	if spec.size() > 4:
		left = left.rotated(look, float(spec[4]))
	var top := look.cross(left)
	var dead: bool = p.get("dead", false)
	# The neck, arched, with its spiked collar.
	var nape := at - look * 0.26 * m + top * 0.04
	var along := (nape - root).normalized()
	var neck := Knife.Hide.new([root - along * 0.12, root.lerp(nape, 0.45) + Vector3.UP * 0.08, nape], [Vector2(0.28, 0.31) * thick, Vector2(0.22, 0.24) * thick, Vector2(0.18, 0.19) * thick], 0.0, 2, Callable(), Vector3.UP if absf(along.y) < 0.8 else Vector3.BACK)
	k.skin(k.dark, neck, 8, INK)
	_collar(k, neck, w, p, thick)
	# The skull: broad between the ears, down a heavy muzzle.
	var hh := Knife.Hide.new([at - look * 0.30 * m + top * 0.02, at + top * 0.05 * m, at + look * 0.22 * m, at + (look * 0.42 - top * 0.04) * m, at + (look * 0.58 - top * 0.06) * m],
		[Vector2(0.15, 0.15) * m, Vector2(0.24, 0.19) * m, Vector2(0.16, 0.14) * m, Vector2(0.115, 0.11) * m, Vector2(0.08, 0.085) * m], 0.0, 2, Callable(), top)
	k.skin(k.dark, hh, 10, INK)
	# The lower jaw, let down as far as it means it, red inside.
	var low := (look - top * (0.18 + 1.05 * jaw)).normalized()
	var jaw_up := low.cross(left).normalized()
	if jaw_up.dot(top) < 0.0:
		jaw_up = -jaw_up
	var hinge := at + (look * 0.06 - top * 0.09) * m
	var chin := hinge + low * 0.50 * m
	k.dark.tube([hinge - look * 0.06 * m, hinge + low * 0.22 * m, chin], [0.12 * m, 0.095 * m, 0.05 * m], INK, 7)
	var lip := at + (look * 0.52 - top * 0.10) * m
	if jaw > 0.2:
		for s: float in [-1.0, 1.0]:
			k.marks.tri(hinge + left * s * 0.08 * m, lip + left * s * 0.04 * m, chin + left * s * 0.03 * m, RED, hinge - top * 0.3)
		k.marks.tri(hinge + left * 0.08 * m, hinge - left * 0.08 * m, chin, RED, hinge - top)
		k.marks.tri(hinge + left * 0.07 * m, hinge - left * 0.07 * m, lip, RED, hinge + top)
	if dead:
		var out := hinge + low * 0.24 * m + left * 0.03
		k.marks.tube([out, chin + (left * 0.10 + low * 0.03) * m, chin + (left * 0.18 - top * 0.08 + look * 0.05) * m], [0.05 * m, 0.045 * m, 0.02 * m], RED, 5)
	# Fangs over the lip, shut or open; a few side teeth, not all.
	for s: float in [-1.0, 1.0]:
		var fang := at + (look * 0.47 - top * 0.10) * m + left * s * 0.065 * m
		k.pale.tube([fang, fang + (look * 0.02 - top * (0.17 if s > 0.0 else 0.14)) * m], [0.032 * m, 0.006], BONE, 4)
		if jaw > 0.3:
			var under := chin - low * 0.07 * m + left * s * 0.035 * m
			k.pale.tube([under, under + jaw_up * (0.12 if s < 0.0 else 0.095) * m], [0.028 * m, 0.005], BONE, 4)
			for t: Array in ([[0.36, 0.07], [0.27, 0.05]] if s > 0.0 else [[0.32, 0.06]]):
				var tooth := at + (look * float(t[0]) - top * 0.10) * m + left * s * 0.08 * m
				k.pale.tube([tooth, tooth - top * float(t[1]) * m], [0.02 * m, 0.004], BONE, 4)
	_ears(k, at, look, left, top, m, laid, w)
	# Eyes, two bone slits under the brow, but where it is bound; a light down the muzzle.
	if w != 2:
		for s: float in [-1.0, 1.0]:
			if dead:
				k.gouge(hh, Vector2(1.80, s * 0.55), Vector2(1.50, s * 0.90), 0.016, BONE, 0.0, 0.01)
			else:
				k.gouge(hh, Vector2(1.80, s * 0.52), Vector2(1.50, s * 0.94), 0.026 * m, BONE, s * -0.10, 0.012)
	k.gouge(hh, Vector2(2.10, 0.30), Vector2(3.80, 0.16), 0.03 * m, BONE, 0.0, 0.01)
	if jaw > 0.35 and not dead:
		# The lip drawn off the teeth: two wrinkles down the muzzle.
		for s: float in [-1.0, 1.0]:
			k.gouge(hh, Vector2(2.55, s * 1.05), Vector2(2.95, s * 0.62), 0.03 * m, BONE, 0.0, 0.01)
	if w == 0:
		_halter(k, hh, m)
	elif w == 1:
		_tonsure(k, at, top, look, left, m)
		if not p.get("fallen", false):
			_halo(k, at, look, top, m)
	else:
		_blindfold(k, hh, at, look, left, top, m)
	return [at, look, top, left]


## A collar of the Church's iron round a neck, spiked, with prayers tied to it on
## strips of linen, each held by a black seal.
static func _collar(k: Knife, neck: Knife.Hide, w: int, p: Dictionary, thick := 1.0) -> void:
	var ring := neck.middle(0.40)
	var way := (neck.middle(0.62) - neck.middle(0.20)).normalized()
	k.marks.tube([ring - way * 0.045, ring + way * 0.045], [0.30 * thick, 0.295 * thick], TRIM, 8)
	var over := Vector3.UP - way * way.y
	over = over.normalized() if over.length_squared() > 0.04 else Vector3.BACK
	var side := way.cross(over).normalized()
	for c: float in [-1.35, -0.42, 0.46, 1.30]:
		var out := over * cos(c) + side * sin(c)
		k.pale.tube([ring + out * 0.26 * thick, ring + out * (0.40 if absf(c) < 1.0 else 0.36) * thick], [0.04, 0.004], BONE, 3)
	var lean: float = p.get("hackles", 0.0)
	var list: Array = [[[0.22, 0.62]], [[-0.18, 0.80], [0.20, 0.54]], []][w]
	for strip: Array in list:
		var from := ring + side * float(strip[0]) * thick - over * 0.27 * thick + way * 0.06
		var long: float = strip[1]
		var sway := way * (0.10 + 0.12 * lean) * (1.0 if float(strip[0]) > 0.0 else -0.6)
		var path := [from, from + Vector3.DOWN * long * 0.4 + sway * 0.4, from + Vector3.DOWN * long * 0.75 + sway * 0.8, from + Vector3.DOWN * long + sway]
		var face := (way + side * 0.3).normalized()
		k.strap(k.pale, path, [0.07, 0.085, 0.08, 0.065], 0.02, face, LINEN)
		k.marks.gem(path[3] + face * 0.025, face, 0.09, INK)


## Tall ears at the back of the skull, laid flat when it means it; the right
## head's left ear torn.
static func _ears(k: Knife, at: Vector3, look: Vector3, left: Vector3, top: Vector3, m: float, laid: float, w: int) -> void:
	var size := 2.0 * m
	for s: float in [-1.0, 1.0]:
		var root := at + (top * 0.10 + left * s * 0.14 - look * 0.12) * m
		var up := (top * 0.92 + left * s * 0.24 + look * 0.06).normalized().lerp((top * 0.2 + left * s * 0.42 - look * 0.88).normalized(), laid).normalized()
		var face := (look - up * look.dot(up)).normalized()
		var outer := (left * s - up * (left * s).dot(up) - face * (left * s).dot(face)).normalized()
		var x := outer * size
		var y := up * size
		var z := face * size
		var inner := root - x * 0.045 + z * 0.01
		var rim := root + x * 0.07 + z * 0.01
		var behind := root + x * 0.012 - z * 0.06
		var tip := root + x * 0.02 + y * 0.18 - z * 0.015
		var edge := [rim, tip]
		if w == 2 and s > 0.0:
			edge = [rim, rim.lerp(tip, 0.30), rim.lerp(tip, 0.40) - x * 0.05, rim.lerp(tip, 0.52), tip]
		var heart := (inner + rim + behind + tip) * 0.25
		for e in edge.size() - 1:
			k.dark.tri(inner, edge[e], edge[e + 1], INK, heart)
			k.dark.tri(behind, edge[e], edge[e + 1], INK, heart)
		k.dark.tri(behind, tip, inner, INK, heart)
		k.dark.tri(inner, rim, behind, INK, heart)
		if w != 1:
			var front := (inner + rim) * 0.5 + z * 0.01
			k.sliver(front + y * 0.03, front + y * 0.12 + x * 0.006, 0.016 * size, face, BONE)


## A halter of linen bound twice round the left head's muzzle and up its cheek.
static func _halter(k: Knife, hh: Knife.Hide, m: float) -> void:
	_band(k, hh, 2.46, 2.70, LINEN, 0.025)
	_band(k, hh, 3.12, 3.28, LINEN, 0.022)
	for s: float in [-1.0, 1.0]:
		var a := s * PI * 0.5
		var face := hh.out(1.6, a)
		k.strap(k.pale, [hh.at(2.58, a, 0.03), hh.at(1.70, a * 0.9, 0.035), hh.at(0.70, a * 0.8, 0.04)], [0.032 * m, 0.03 * m, 0.026 * m], 0.016, face, LINEN)
	k.pale.gem(hh.at(2.58, PI * 0.5, 0.06), hh.out(2.58, PI * 0.5), 0.05 * m, GREY)


## A shaved round on the eldest's crown, its fur torn short about it.
static func _tonsure(k: Knife, at: Vector3, top: Vector3, look: Vector3, left: Vector3, m: float) -> void:
	var mid := at + (top * 0.20 - look * 0.10) * m
	var r := [1.0, 0.82, 1.06, 0.9, 1.12, 0.78, 1.0, 0.94, 1.08, 0.86, 1.02, 0.9]
	var last := Vector3.INF
	for i in 13:
		var a := TAU * i / 12.0
		var now := mid + (left * sin(a) * 0.095 + look * cos(a) * 0.11) * m * float(r[i % 12])
		if last != Vector3.INF:
			k.marks.tri(mid, last, now, LINEN, mid - top)
		last = now


## A halo behind the eldest's head, cut in seven uneven strokes of bone, tipped
## back so that the page sees it round whichever way the beast turns.
static func _halo(k: Knife, at: Vector3, look: Vector3, top: Vector3, m: float) -> void:
	var flat := Vector3(look.x, 0, look.z)
	flat = flat.normalized() if flat.length_squared() > 0.01 else Vector3.BACK
	var normal := (Vector3.UP * 0.85 + flat * 0.5).normalized()
	var mid := at - look * 0.22 * m + top * 0.18 * m + Vector3.UP * 0.12
	var x := normal.cross(Vector3.RIGHT if absf(normal.x) < 0.9 else Vector3.BACK).normalized()
	var y := normal.cross(x)
	var r := 0.52 * m
	for n in HALO.size():
		var stroke: Array = HALO[n]
		var path := []
		for i in 5:
			var t := lerpf(float(stroke[0]), float(stroke[1]), i / 4.0) * TAU + 0.4
			var wob := 1.0 + 0.035 * sin(t * 5.0 + 1.3) + 0.02 * sin(t * 11.0)
			path.append(mid + (x * cos(t) + y * sin(t)) * r * wob)
		var fat := 0.062 if n % 3 != 1 else 0.048
		k.pale.tube(path, [fat * 0.2, fat * 0.85, fat, fat * 0.7, fat * 0.15], BONE, 3)


## A linen band over the right head's eyes, knotted behind, its ends flying.
static func _blindfold(k: Knife, hh: Knife.Hide, at: Vector3, look: Vector3, left: Vector3, top: Vector3, m: float) -> void:
	_band(k, hh, 1.30, 1.78, LINEN, 0.03)
	var knot := hh.at(1.1, PI * 0.82, 0.05)
	var back := (-look * 0.8 + top * 0.1).normalized()
	for c: Array in [[0.16, 0.50], [-0.10, 0.36]]:
		var side := left * float(c[0])
		var long: float = c[1]
		k.strap(k.pale, [knot, knot + (back * long * 0.5 + side) * m, knot + (back * long + side * 1.6 - top * 0.10) * m], [0.05 * m, 0.045 * m, 0.012], 0.016, top, LINEN)


## A band laid round a hide from `from` to `to` along it.
static func _band(k: Knife, hh: Knife.Hide, from: float, to: float, ink: Color, grow: float) -> void:
	var sides := 9
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		k.pale.quad(hh.at(from, a0, grow), hh.at(from, a1, grow), hh.at(to, a1, grow), hh.at(to, a0, grow), ink, hh.middle((from + to) * 0.5))


## Over on its side about its middle, and down on the street. Gives back the move.
static func _lie(k: Knife, roll: float, pivot: Vector3) -> Transform3D:
	var turn := Basis(Vector3.BACK, roll)
	var low := INF
	for b: Knife.Block in [k.dark, k.pale, k.marks]:
		for i in b.points.size():
			var v := pivot + turn * (b.points[i] - pivot)
			b.points[i] = v
			low = minf(low, v.y)
	for b: Knife.Block in [k.dark, k.pale, k.marks]:
		for i in b.points.size():
			b.points[i] = b.points[i] + Vector3.DOWN * (low - 0.04)
	return Transform3D(turn, pivot - turn * pivot + Vector3.DOWN * (low - 0.04))
