extends RefCounted
## The Starving Bear: a wild bear come down out of the forest in the plague year,
## starved to the frame. No chain, no collar: nobody's bear. The hide hangs off it;
## the spine and the hip bones stand up through it as a ridge and the ribs show as
## cuts. Its head is too big for what is left of the body, the jaw hangs open and
## the eyes are sunk in it. It rears to maul, a black tower over the street with
## its claws in the enemy's ink, and brings both paws down; or it runs low and
## long and bites at the end of it. It stops to eat the dead.
## +Z ahead, +X its left, metres; the street at Y 0. A man of the Elites is 4.8.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const INK := Knife.INK
const FUR := Knife.FUR
const TRIM := Knife.TRIM
const RIM := 0.10
const SHOWN := ["rear0", "slam", "walk0", "rush0"]
## The head over a bear's own: too big for the body.
const HEAD := 1.32

## back: the middle of the body at the rump, the loin and the withers. head: [where
## the skull is, where it looks]. jaw: 0 shut, 1 as wide as it goes. fore: the
## wrists, left then right; paws: where the claws point (default forward and down).
## hind: the heels; soles: where the feet point. elbow: the way the elbows bend
## (x mirrored). stream: the way the loose hide hangs. ears: 0 up, 1 laid flat.
const POSES := {
	"idle0": {"back": [Vector3(0, 2.12, -1.90), Vector3(0, 2.00, -0.85), Vector3(0, 2.24, 0.30)],
		"head": [Vector3(0.36, 1.80, 2.12), Vector3(0.46, -0.48, 0.86)], "jaw": 0.46,
		"fore": [Vector3(0.98, 0.32, 0.92), Vector3(-0.94, 0.32, 0.66)], "hind": [Vector3(0.86, 0.0, -1.80), Vector3(-0.88, 0.0, -2.08)]},
	"idle1": {"back": [Vector3(0, 2.14, -1.90), Vector3(0, 2.06, -0.85), Vector3(0, 2.30, 0.30)],
		"head": [Vector3(0.22, 1.90, 2.18), Vector3(0.30, -0.40, 0.94)], "jaw": 0.56,
		"fore": [Vector3(0.98, 0.32, 0.92), Vector3(-0.94, 0.32, 0.66)], "hind": [Vector3(0.86, 0.0, -1.80), Vector3(-0.88, 0.0, -2.08)]},
	# A heavy amble, the shoulders rolling, the great head swinging low.
	"walk0": {"back": [Vector3(0, 2.08, -1.92), Vector3(0, 1.96, -0.86), Vector3(0, 2.18, 0.32)],
		"head": [Vector3(0.34, 1.80, 2.28), Vector3(0.36, -0.44, 0.94)], "jaw": 0.40,
		"fore": [Vector3(0.98, 0.32, 1.38), Vector3(-0.92, 0.32, 0.18)], "hind": [Vector3(0.86, 0.0, -2.48), Vector3(-0.88, 0.0, -1.36)]},
	"walk1": {"back": [Vector3(0, 2.16, -1.92), Vector3(0, 2.06, -0.86), Vector3(0, 2.28, 0.32)],
		"head": [Vector3(0.10, 1.94, 2.30), Vector3(0.10, -0.36, 1.0)], "jaw": 0.46,
		"fore": [Vector3(0.98, 0.32, 0.80), Vector3(-0.96, 0.74, 0.78)], "hind": [Vector3(0.88, 0.40, -1.92), Vector3(-0.88, 0.0, -1.92)],
		"paws": [Vector3(0, -0.75, 0.66), Vector3(0, -0.95, -0.30)]},
	"walk2": {"back": [Vector3(0, 2.08, -1.92), Vector3(0, 1.96, -0.86), Vector3(0, 2.18, 0.32)],
		"head": [Vector3(-0.30, 1.80, 2.28), Vector3(-0.32, -0.44, 0.94)], "jaw": 0.40,
		"fore": [Vector3(0.96, 0.32, 0.18), Vector3(-0.94, 0.32, 1.38)], "hind": [Vector3(0.86, 0.0, -1.36), Vector3(-0.88, 0.0, -2.48)]},
	"walk3": {"back": [Vector3(0, 2.16, -1.92), Vector3(0, 2.06, -0.86), Vector3(0, 2.28, 0.32)],
		"head": [Vector3(-0.08, 1.94, 2.30), Vector3(-0.06, -0.36, 1.0)], "jaw": 0.46,
		"fore": [Vector3(0.98, 0.74, 0.78), Vector3(-0.94, 0.32, 0.80)], "hind": [Vector3(0.86, 0.0, -1.92), Vector3(-0.88, 0.40, -1.92)],
		"paws": [Vector3(0, -0.95, -0.30), Vector3(0, -0.75, 0.66)]},
	# The maul. Up off the forefeet, the head lifting.
	"gather": {"back": [Vector3(0, 2.02, -1.20), Vector3(0, 3.14, -0.60), Vector3(0, 4.20, 0.02)],
		"head": [Vector3(0.0, 4.96, 1.10), Vector3(0.0, 0.26, 1.0)], "jaw": 0.70, "ears": 0.6,
		"fore": [Vector3(1.46, 3.10, 1.10), Vector3(-1.10, 0.32, 0.92)], "hind": [Vector3(0.84, 0.0, -0.80), Vector3(-0.84, 0.0, -1.02)],
		"paws": [Vector3(0.25, 0.10, 1.0), Vector3(0, -0.75, 0.66)], "elbow": Vector3(0.6, -0.6, -0.4), "hang": 1.5, "shoulders": 0.72},
	# Reared: a black tower with its arms out over the street, claws first.
	"rear0": {"back": [Vector3(0, 1.80, -0.50), Vector3(0, 3.50, -0.42), Vector3(0, 5.22, -0.12)], "bow": 0.8,
		"head": [Vector3(0.0, 6.50, 0.86), Vector3(0.0, 0.22, 1.0)], "jaw": 1.0, "ears": 1.0,
		"fore": [Vector3(2.06, 7.00, 1.40), Vector3(-1.94, 7.28, 1.20)], "hind": [Vector3(0.86, 0.0, -0.10), Vector3(-0.82, 0.0, 0.14)],
		"paws": [Vector3(0.35, 0.10, 1.0), Vector3(-0.30, 0.16, 1.0)], "elbow": Vector3(0.9, -0.3, -0.1), "hang": 1.4, "shoulders": 0.80, "soles": [Vector3(0.7, 0, 1), Vector3(-0.6, 0, 1)]},
	"rear1": {"back": [Vector3(0, 1.82, -0.52), Vector3(0, 3.54, -0.46), Vector3(0, 5.28, -0.18)], "bow": 0.8,
		"head": [Vector3(0.12, 6.58, 0.78), Vector3(0.14, 0.32, 1.0)], "jaw": 0.90, "ears": 1.0,
		"fore": [Vector3(2.16, 7.26, 1.28), Vector3(-1.86, 7.52, 1.14)], "hind": [Vector3(0.86, 0.0, -0.10), Vector3(-0.82, 0.0, 0.14)],
		"paws": [Vector3(0.42, 0.18, 1.0), Vector3(-0.26, 0.24, 1.0)], "elbow": Vector3(0.9, -0.3, -0.1), "hang": 1.5, "shoulders": 0.80, "soles": [Vector3(0.5, 0, 1), Vector3(-0.5, 0, 1)]},
	# Both paws down through the stones; the arms smeared after them from on high.
	"slam": {"back": [Vector3(0, 2.56, -1.58), Vector3(0, 2.22, -0.58), Vector3(0, 1.74, 0.56)],
		"head": [Vector3(0.0, 0.98, 2.40), Vector3(0.0, -0.66, 1.0)], "jaw": 0.95, "ears": 1.0,
		"fore": [Vector3(1.30, 0.40, 2.46), Vector3(-1.20, 0.40, 2.62)], "hind": [Vector3(0.86, 0.0, -1.22), Vector3(-0.88, 0.0, -1.52)],
		"paws": [Vector3(0.2, -0.55, 0.80), Vector3(-0.15, -0.55, 0.82)], "elbow": Vector3(0.8, 0.4, -0.4),
		"smear": [[Vector3(1.38, 0.40, 2.46), [[-0.36, 3.0, 0.10], [-0.10, 4.6, 0.18], [0.18, 3.8, 0.14], [0.42, 2.5, 0.09]]],
			[Vector3(-1.28, 0.40, 2.62), [[0.34, 3.2, 0.10], [0.08, 4.8, 0.18], [-0.20, 3.7, 0.13], [-0.44, 2.7, 0.08]]]],
		"heave": [Vector3(0.0, 0, 2.92), 1.95, 1.05, 1.0], "thrown": 1.0},
	"slam1": {"back": [Vector3(0, 2.76, -1.44), Vector3(0, 2.28, -0.48), Vector3(0, 1.56, 0.64)],
		"head": [Vector3(0.0, 0.70, 2.64), Vector3(0.0, -0.80, 1.0)], "jaw": 0.72, "ears": 1.0,
		"fore": [Vector3(1.30, 0.36, 2.46), Vector3(-1.20, 0.36, 2.62)], "hind": [Vector3(0.86, 0.12, -1.14), Vector3(-0.88, 0.0, -1.40)],
		"paws": [Vector3(0.2, -0.55, 0.80), Vector3(-0.15, -0.55, 0.82)], "elbow": Vector3(0.9, 0.5, -0.2),
		"heave": [Vector3(0.0, 0, 2.92), 2.15, 1.20, 1.1], "thrown": 1.6},
	"slam_after0": {"back": [Vector3(0, 2.34, -1.70), Vector3(0, 2.10, -0.70), Vector3(0, 1.86, 0.46)],
		"head": [Vector3(0.06, 1.10, 2.28), Vector3(0.06, -0.62, 1.0)], "jaw": 0.56,
		"fore": [Vector3(1.30, 0.36, 2.46), Vector3(-1.20, 0.36, 2.62)], "hind": [Vector3(0.86, 0.0, -1.40), Vector3(-0.88, 0.0, -1.62)],
		"paws": [Vector3(0.2, -0.60, 0.78), Vector3(-0.15, -0.60, 0.78)], "elbow": Vector3(0.8, 0.3, -0.5),
		"heave": [Vector3(0.0, 0, 2.92), 2.15, 1.20, 1.1]},
	"slam_after1": {"back": [Vector3(0, 2.38, -1.70), Vector3(0, 2.22, -0.70), Vector3(0, 2.00, 0.44)],
		"head": [Vector3(-0.04, 1.28, 2.22), Vector3(-0.04, -0.54, 1.0)], "jaw": 0.40,
		"fore": [Vector3(1.30, 0.36, 2.46), Vector3(-1.20, 0.36, 2.62)], "hind": [Vector3(0.86, 0.0, -1.40), Vector3(-0.88, 0.0, -1.62)],
		"paws": [Vector3(0.2, -0.60, 0.78), Vector3(-0.15, -0.60, 0.78)], "elbow": Vector3(0.8, 0.3, -0.5),
		"heave": [Vector3(0.0, 0, 2.92), 2.15, 1.20, 1.1]},
	# The rush. Down on its elbows, the haunches wound up under it.
	"crouch0": {"back": [Vector3(0, 1.66, -1.52), Vector3(0, 1.62, -0.58), Vector3(0, 1.80, 0.40)],
		"head": [Vector3(0.0, 1.20, 2.12), Vector3(0.0, -0.24, 1.0)], "jaw": 0.50, "ears": 1.0,
		"fore": [Vector3(1.10, 0.32, 1.24), Vector3(-1.06, 0.32, 1.04)], "hind": [Vector3(0.92, 0.0, -0.70), Vector3(-0.90, 0.0, -0.92)],
		"elbow": Vector3(0.6, 0.3, -1.0)},
	"crouch1": {"back": [Vector3(0, 1.62, -1.50), Vector3(0, 1.56, -0.54), Vector3(0, 1.72, 0.44)],
		"head": [Vector3(0.08, 1.10, 2.20), Vector3(0.06, -0.20, 1.0)], "jaw": 0.62, "ears": 1.0,
		"fore": [Vector3(1.10, 0.32, 1.26), Vector3(-1.06, 0.32, 1.06)], "hind": [Vector3(0.92, 0.0, -0.66), Vector3(-0.90, 0.0, -0.88)],
		"elbow": Vector3(0.6, 0.3, -1.0)},
	# Low and long: stretched out, gathered up, thrown off.
	"rush0": {"back": [Vector3(0, 1.92, -2.32), Vector3(0, 1.86, -1.18), Vector3(0, 1.92, 0.12)],
		"head": [Vector3(0.0, 1.56, 2.42), Vector3(0.0, -0.14, 1.0)], "jaw": 0.72, "ears": 1.0,
		"fore": [Vector3(0.86, 0.62, 2.34), Vector3(-0.82, 0.34, 1.96)], "hind": [Vector3(0.76, 0.40, -3.70), Vector3(-0.78, 0.0, -3.34)],
		"paws": [Vector3(0, -0.30, 1.0), Vector3(0, -0.60, 0.80)], "soles": [Vector3(0, -0.6, -1), Vector3(0, -0.3, -1)],
		"elbow": Vector3(0.3, 0.6, -1.0), "stream": Vector3(0, -0.45, -0.90)},
	"rush1": {"back": [Vector3(0, 2.10, -1.58), Vector3(0, 2.34, -0.62), Vector3(0, 2.08, 0.42)],
		"head": [Vector3(0.0, 1.68, 2.50), Vector3(0.0, -0.22, 1.0)], "jaw": 0.60, "ears": 1.0,
		"fore": [Vector3(0.80, 0.32, 0.56), Vector3(-0.82, 0.62, 0.20)], "hind": [Vector3(0.76, 0.30, -0.30), Vector3(-0.78, 0.0, -0.08)],
		"paws": [Vector3(0, -0.80, 0.50), Vector3(0, -0.90, -0.40)], "elbow": Vector3(0.3, 0.2, -1.0), "stream": Vector3(0, -0.60, -0.80)},
	"rush2": {"back": [Vector3(0, 1.86, -2.02), Vector3(0, 1.98, -0.92), Vector3(0, 1.82, 0.26)],
		"head": [Vector3(0.0, 1.42, 2.60), Vector3(0.0, -0.18, 1.0)], "jaw": 0.80, "ears": 1.0,
		"fore": [Vector3(0.80, 0.32, -0.28), Vector3(-0.82, 0.58, 0.44)], "hind": [Vector3(0.78, 0.0, -1.60), Vector3(-0.76, 0.40, -2.46)],
		"paws": [Vector3(0, -0.70, -0.70), Vector3(0, -0.50, 0.85)], "soles": [Vector3(0, 0, 1), Vector3(0, -0.5, -1)],
		"elbow": Vector3(0.3, 0.6, -1.0), "stream": Vector3(0, -0.45, -0.90)},
	# The bite at the end of it: braced on its forepaws, its weight thrown back on the
	# haunches in the skid, the jaws snapping where the gallop carried them and no further
	# (the rush's lane ends under its chest; a head thrown on past the gallop's reach bit
	# the street a body-length beyond it).
	"bite": {"back": [Vector3(0, 1.52, -2.40), Vector3(0, 1.50, -1.28), Vector3(0, 1.62, -0.04)],
		"head": [Vector3(0.0, 1.30, 2.40), Vector3(0.0, -0.12, 1.0)], "jaw": 1.0, "ears": 1.0, "neck": 0.4,
		"fore": [Vector3(0.96, 0.32, 2.00), Vector3(-0.94, 0.32, 1.66)], "hind": [Vector3(0.76, 0.0, -2.98), Vector3(-0.78, 0.10, -2.66)],
		"paws": [Vector3(0.1, -0.40, 0.90), Vector3(-0.1, -0.40, 0.90)], "soles": [Vector3(0, -0.2, -1), Vector3(0, 0, -1)],
		"elbow": Vector3(0.3, 0.5, -1.0), "stream": Vector3(0, -0.40, -0.92),
		"skid": [[Vector3(0.96, 0, 0.40), Vector3(0.98, 0, 1.00), Vector3(0.98, 0, 1.60), Vector3(0.98, 0, 2.30)], [Vector3(-0.94, 0, 0.10), Vector3(-0.96, 0, 0.66), Vector3(-0.95, 0, 1.24), Vector3(-0.94, 0, 1.96)]],
		"lunge": [Vector3(0.0, 2.14, 0.10), Vector3(0.0, 2.00, 0.90), Vector3(0.0, 1.80, 1.60)]},
	"bite_after": {"back": [Vector3(0, 1.96, -1.84), Vector3(0, 1.90, -0.82), Vector3(0, 1.98, 0.40)],
		"head": [Vector3(0.0, 1.56, 2.78), Vector3(0.0, -0.30, 1.0)], "jaw": 0.06, "ears": 0.6, "neck": 0.5,
		"fore": [Vector3(0.96, 0.32, 2.00), Vector3(-0.94, 0.32, 1.66)], "hind": [Vector3(0.78, 0.0, -2.30), Vector3(-0.78, 0.0, -2.12)],
		"skid": [[Vector3(0.96, 0, 0.40), Vector3(0.98, 0, 1.00), Vector3(0.98, 0, 1.60), Vector3(0.98, 0, 2.30)], [Vector3(-0.94, 0, 0.10), Vector3(-0.96, 0, 0.66), Vector3(-0.95, 0, 1.24), Vector3(-0.94, 0, 1.96)]]},
	# Head down to the dead, a paw on it; then a tear out of it.
	"eat0": {"back": [Vector3(0, 2.40, -1.70), Vector3(0, 2.18, -0.70), Vector3(0, 1.88, 0.36)],
		"head": [Vector3(0.24, 0.84, 2.10), Vector3(0.30, -0.86, 0.50)], "jaw": 0.22, "ears": 0.5,
		"fore": [Vector3(1.06, 0.32, 1.40), Vector3(-0.62, 0.42, 2.36)], "hind": [Vector3(0.86, 0.0, -1.60), Vector3(-0.88, 0.0, -1.82)],
		"paws": [Vector3(0, -0.75, 0.66), Vector3(0.1, -0.90, 0.40)], "elbow": Vector3(0.6, 0.3, -1.0)},
	"eat1": {"back": [Vector3(0, 2.36, -1.72), Vector3(0, 2.20, -0.72), Vector3(0, 2.00, 0.32)],
		"head": [Vector3(-0.10, 1.26, 2.02), Vector3(-0.12, -0.50, 1.0)], "jaw": 0.58, "ears": 0.5, "rag": 1.0,
		"fore": [Vector3(1.06, 0.32, 1.40), Vector3(-0.62, 0.42, 2.36)], "hind": [Vector3(0.86, 0.0, -1.60), Vector3(-0.88, 0.0, -1.82)],
		"paws": [Vector3(0, -0.75, 0.66), Vector3(0.1, -0.90, 0.40)], "elbow": Vector3(0.6, 0.3, -1.0)},
	"flinch": {"back": [Vector3(0, 2.06, -2.00), Vector3(0, 2.18, -0.96), Vector3(0, 2.60, 0.14)],
		"head": [Vector3(-0.40, 2.86, 1.62), Vector3(-0.50, 0.60, 0.62)], "jaw": 0.82, "ears": 1.0,
		"fore": [Vector3(1.16, 1.10, 0.90), Vector3(-0.92, 0.32, 0.50)], "hind": [Vector3(0.88, 0.0, -1.90), Vector3(-0.86, 0.0, -2.10)],
		"paws": [Vector3(0.2, -0.2, 1.0), Vector3(0, -0.75, 0.66)]},
	# Down: the head thrown back, the forelegs going, over on its side, still.
	"fall0": {"back": [Vector3(0, 2.00, -1.70), Vector3(0, 2.36, -0.70), Vector3(0, 2.90, 0.18)],
		"head": [Vector3(0.30, 3.40, 1.04), Vector3(0.30, 0.74, 0.56)], "jaw": 1.0, "ears": 1.0,
		"fore": [Vector3(1.32, 1.30, 1.00), Vector3(-1.10, 0.70, 1.10)], "hind": [Vector3(0.86, 0.0, -1.22), Vector3(-0.86, 0.0, -1.42)],
		"paws": [Vector3(0.3, 0.2, 1.0), Vector3(-0.2, -0.3, 1.0)], "elbow": Vector3(0.7, -0.5, -0.4)},
	"fall1": {"back": [Vector3(0, 1.92, -1.80), Vector3(0, 1.62, -0.76), Vector3(0, 1.24, 0.34)],
		"head": [Vector3(0.40, 0.80, 2.00), Vector3(0.40, -0.50, 0.80)], "jaw": 0.72, "ears": 0.8, "roll": 0.30,
		"fore": [Vector3(1.44, 0.30, 1.56), Vector3(-1.04, 0.30, 0.58)], "hind": [Vector3(0.86, 0.0, -1.60), Vector3(-0.88, 0.0, -1.90)],
		"elbow": Vector3(0.9, 0.3, -0.4)},
	"fall2": {"back": [Vector3(0, 1.40, -1.84), Vector3(0, 1.24, -0.72), Vector3(0, 1.34, 0.40)],
		"head": [Vector3(0.20, 1.00, 2.22), Vector3(0.30, -0.30, 1.0)], "jaw": 0.80, "ears": 1.0, "roll": 1.15,
		"fore": [Vector3(1.30, 0.10, 1.30), Vector3(-1.10, 0.24, 1.40)], "hind": [Vector3(1.16, 0.10, -2.10), Vector3(-0.96, 0.10, -2.50)],
		"paws": [Vector3(0.6, -0.4, 0.7), Vector3(-0.3, -0.5, 0.8)], "soles": [Vector3(0.5, 0, -1), Vector3(-0.3, 0, -1)], "elbow": Vector3(0.6, 0.3, -1.0)},
	"fall3": {"back": [Vector3(0, 1.38, -1.86), Vector3(0, 1.22, -0.72), Vector3(0, 1.32, 0.40)],
		"head": [Vector3(0.10, 0.92, 2.34), Vector3(0.20, -0.40, 1.0)], "jaw": 1.0, "dead": true, "roll": 1.42,
		"fore": [Vector3(1.00, -0.30, 1.50), Vector3(-0.66, -0.20, 1.60)], "hind": [Vector3(0.96, -0.20, -2.30), Vector3(-0.62, -0.10, -2.62)],
		"paws": [Vector3(0.2, -0.9, 0.3), Vector3(-0.1, -0.9, 0.3)], "soles": [Vector3(0.2, -1, -0.4), Vector3(0, -1, -0.4)], "elbow": Vector3(0.0, 0.3, -1.0)},
	# The rush straight up the page (beta 4, the owner's point 1): nobody shows the page his
	# back (elites/stage.gd), so these are cut already turned about, its rump to the page
	# (`turned`), and shown facing it (elites.gd `_warn`). Over the hump the head is up and
	# thrown to its left, so the cheek, the gape and the teeth are seen where it runs.
	# `of`: the drawing it is, but for what is given.
	"crouch_up0": {"of": "crouch0", "turned": true, "head": [Vector3(-0.12, 2.40, 2.00), Vector3(0.70, 0.14, 0.70)], "jaw": 0.62},
	"crouch_up1": {"of": "crouch1", "turned": true, "head": [Vector3(-0.10, 2.32, 2.06), Vector3(0.74, 0.16, 0.66)], "jaw": 0.76},
	"rush_up0": {"of": "rush0", "turned": true, "head": [Vector3(-0.12, 2.66, 2.24), Vector3(0.70, 0.18, 0.70)], "jaw": 0.86},
	"rush_up1": {"of": "rush1", "turned": true, "head": [Vector3(-0.14, 2.88, 2.30), Vector3(0.66, 0.14, 0.74)], "jaw": 0.70},
	"rush_up2": {"of": "rush2", "turned": true, "head": [Vector3(-0.10, 2.60, 2.38), Vector3(0.72, 0.16, 0.68)], "jaw": 0.96},
	"bite_up": {"of": "bite", "turned": true, "head": [Vector3(-0.12, 2.40, 2.40), Vector3(0.72, 0.06, 0.70)], "jaw": 1.0},
	"bite_after_up": {"of": "bite_after", "turned": true, "head": [Vector3(-0.12, 2.50, 2.56), Vector3(0.66, -0.06, 0.75)], "jaw": 0.12},
	# And straight down it, at the page: the head low and thrown up to it, the gape wide,
	# the forepaws flung out to either side of the head.
	"crouch_down0": {"of": "crouch0", "head": [Vector3(0.0, 1.06, 2.30), Vector3(0.0, 0.02, 1.0)], "jaw": 0.78,
		"fore": [Vector3(1.34, 0.32, 1.30), Vector3(-1.30, 0.32, 1.10)]},
	"crouch_down1": {"of": "crouch1", "head": [Vector3(0.06, 0.98, 2.36), Vector3(0.05, 0.06, 1.0)], "jaw": 0.88,
		"fore": [Vector3(1.36, 0.32, 1.32), Vector3(-1.32, 0.32, 1.12)]},
	"rush_down0": {"of": "rush0", "head": [Vector3(0.0, 1.30, 2.60), Vector3(0.0, 0.12, 1.0)], "jaw": 0.96,
		"fore": [Vector3(1.22, 0.62, 2.28), Vector3(-1.16, 0.34, 1.96)]},
	"rush_down1": {"of": "rush1", "head": [Vector3(0.0, 1.46, 2.62), Vector3(0.0, 0.06, 1.0)], "jaw": 0.84,
		"fore": [Vector3(1.14, 0.32, 0.60), Vector3(-1.16, 0.62, 0.24)]},
	"rush_down2": {"of": "rush2", "head": [Vector3(0.0, 1.20, 2.74), Vector3(0.0, 0.14, 1.0)], "jaw": 1.0,
		"fore": [Vector3(1.12, 0.32, -0.20), Vector3(-1.16, 0.58, 0.48)]},
	"bite_down": {"of": "bite", "head": [Vector3(0.0, 1.10, 2.50), Vector3(0.0, 0.10, 1.0)], "jaw": 1.0,
		"fore": [Vector3(1.30, 0.32, 2.00), Vector3(-1.28, 0.32, 1.66)]},
	"bite_after_down": {"of": "bite_after", "head": [Vector3(0.0, 1.30, 2.86), Vector3(0.0, -0.04, 1.0)], "jaw": 0.12,
		"fore": [Vector3(1.30, 0.32, 2.00), Vector3(-1.28, 0.32, 1.66)]},
	# Eating up the page, drawn from behind as the rush is: the rump to the page and the
	# hump over it, the head down on the dead past its right shoulder, that paw pinning
	# it; then the head wrenched up to its left with a rag of someone's linen in the teeth.
	"eat_up0": {"of": "eat0", "turned": true, "head": [Vector3(-1.62, 1.02, 1.30), Vector3(-0.42, -0.80, -0.30)], "jaw": 0.48,
		"fore": [Vector3(1.10, 0.32, 1.10), Vector3(-1.40, 0.40, 1.66)], "hind": [Vector3(0.96, 0.0, -1.56), Vector3(-0.96, 0.0, -1.80)]},
	"eat_up1": {"of": "eat1", "turned": true, "head": [Vector3(0.84, 1.66, 1.70), Vector3(0.80, -0.12, 0.56)], "jaw": 0.62,
		"fore": [Vector3(1.10, 0.32, 1.10), Vector3(-1.12, 0.40, 2.06)], "hind": [Vector3(0.96, 0.0, -1.56), Vector3(-0.96, 0.0, -1.80)]},
	# Felled facing up the page, from behind (elites/stage.gd `fall`): the head thrown back
	# over the hump, the jaws to the sky and the page; then over on its right side, the
	# spine ridge to the page and the legs out to its left, and still.
	"fall_up0": {"of": "fall0", "turned": true, "head": [Vector3(0.16, 3.50, 0.50), Vector3(0.22, 0.82, -0.52)], "jaw": 1.0},
	"fall_up1": {"of": "fall1", "turned": true},
	"fall_up2": {"of": "fall2", "turned": true},
	"fall_up3": {"of": "fall3", "turned": true},
}
## Where the jaws are in the rush's drawings, so its lane starts under them (elites.gd):
## side on, and the turned drawings up the page and the ones down it.
const JAWS := {"rush": Vector3(0.0, 1.18, 3.38), "rush_up": Vector3(0.0, 2.20, -3.10), "rush_down": Vector3(0.0, 1.05, 3.50)}

## The ribs that show: [along the hide, where it starts round from the spine, where
## it ends down the flank, width]. Uneven, the last ones short.
const RIBS := [[2.20, 0.52, 1.92, 0.058], [2.42, 0.48, 2.18, 0.066], [2.62, 0.50, 2.34, 0.070], [2.84, 0.56, 2.22, 0.062],
	[3.04, 0.64, 2.04, 0.054], [3.22, 0.74, 1.74, 0.044]]
## The spine where it stands through the hide: [along, how high], tallest at the hump.
const SPINE := [[0.70, 0.06], [0.96, 0.11], [1.22, 0.09], [1.48, 0.15], [1.74, 0.11], [2.00, 0.18], [2.27, 0.13], [2.53, 0.20],
	[2.79, 0.24], [3.03, 0.20], [3.27, 0.14]]
## The loose hide down the belly: [along, round from underneath, half width, length].
const HANGS := [[1.55, 0.35, 0.20, 0.34], [1.95, -0.25, 0.22, 0.62], [2.35, 0.40, 0.20, 0.46], [2.75, -0.45, 0.24, 0.70],
	[3.10, 0.15, 0.22, 0.52], [3.45, -0.60, 0.18, 0.38], [2.15, 1.05, 0.16, 0.32], [2.95, -1.10, 0.16, 0.36]]


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	if p.has("of"):
		p = (POSES[p.of] as Dictionary).merged(p, true)
	var k := Knife.new()
	var back: Array = p.back
	var rump: Vector3 = back[0]
	var loin: Vector3 = back[1]
	var withers: Vector3 = back[2]
	var along := (withers - rump).normalized()
	var top := along.cross(Vector3(1, 0, 0)).normalized()
	var tail_root := rump + (rump - loin).normalized() * 0.52 + top * 0.06
	var chest := withers + (withers - loin).normalized() * 0.66 - top * 0.30
	var h := Knife.Hide.new([tail_root, rump, loin, withers, chest], [Vector2(0.30, 0.28), Vector2(0.80, 0.72), Vector2(0.62, 0.58), Vector2(0.94, 0.92), Vector2(0.74, 0.74)], 0.0, 3, _starved, top)
	k.skin(k.dark, h, 12, INK)
	_bones(k, h)
	_hide(k, h, p)
	var fore: Array = p.fore
	var hind: Array = p.hind
	var paws: Array = p.get("paws", [Vector3(0, -0.75, 0.66), Vector3(0, -0.75, 0.66)])
	var soles: Array = p.get("soles", [Vector3(0, 0, 1), Vector3(0, 0, 1)])
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var shoulder := withers + Vector3(s * float(p.get("shoulders", 0.64)), 0, 0) - top * 0.46 + along * 0.14
		_foreleg(k, shoulder, fore[i], paws[i], s, p)
		var hip := rump + Vector3(s * 0.48, 0, 0) - top * 0.26 + along * 0.10
		_hindleg(k, hip, hind[i], soles[i], Vector3(s * float(p.get("bow", 0.0)), 0, 0))
	k.dark.tube([tail_root, tail_root - along * 0.22 - top * 0.10, tail_root - along * 0.30 - top * 0.30], [0.17, 0.12, 0.03], INK, 5)
	var given: Array = p.head
	var head := _head(k, withers + along * 0.34 + top * 0.12, given[0], given[1], p)
	if p.has("smear"):
		for paw: Array in p.smear:
			_smear(k, paw[0], paw[1])
	if p.has("lunge"):
		_lunge(k, p.lunge)
	if p.has("skid"):
		for path: Array in p.skid:
			Parts.smear(k, path, 0.34)
	if p.has("heave"):
		var hv: Array = p.heave
		Parts.heave(k, hv[0], float(hv[1]), float(hv[2]), float(hv[3]))
	if p.has("thrown"):
		var at: Vector3 = p.heave[0]
		var size: float = p.thrown
		for c in 2:
			var x := 1.25 if c == 0 else -1.2
			Parts.thrown(k, at + Vector3(x, 0, -0.1 * c), 0.8 * size, 0.35 * size, [[0.4 + c, 1.2, 0.14], [1.3 + c, 0.8, 0.12], [2.3 + c, 1.4, 0.15], [3.6 + c, 0.9, 0.11], [4.8 + c, 1.1, 0.13]])
	if p.has("roll"):
		var moved := _lie(k, float(p.roll), withers.lerp(rump, 0.5))
		head = [moved * (head[0] as Vector3), moved.basis * (head[1] as Vector3), moved.basis * (head[2] as Vector3), moved.basis * (head[3] as Vector3)]
	if p.get("turned", false):
		head = _about(k, head)
	k.set_meta(&"body", {"head": head})
	return k


## Turned about, so that its rump is to the page. Gives back where the head is now.
static func _about(k: Knife, head: Array) -> Array:
	var about := Basis(Vector3.UP, PI)
	for b: Knife.Block in [k.dark, k.pale, k.marks]:
		for i in b.points.size():
			b.points[i] = about * b.points[i]
	return [about * (head[0] as Vector3), about * (head[1] as Vector3), about * (head[2] as Vector3), about * (head[3] as Vector3)]


## What is left of a bear: deep at the brisket, the belly drawn up under the loin
## to nothing, the flanks hollow, a hump of the shoulder over it all.
static func _starved(u: float, a: float) -> float:
	var under := maxf(0.0, -cos(a))
	var over := maxf(0.0, cos(a))
	var flank := absf(sin(a))
	var tuck := clampf(1.0 - absf(u - 1.85) * 1.05, 0.0, 1.0)
	var deep := clampf(1.0 - absf(u - 3.30) * 1.20, 0.0, 1.0)
	var hump := clampf(1.0 - absf(u - 3.00) * 1.50, 0.0, 1.0)
	return 1.0 + under * (0.30 * deep - 0.52 * tuck) + over * 0.18 * hump - flank * 0.16 * tuck


## The frame through the hide: the spine standing up along the back as a ridge, the
## two hip bones, the shoulder blades, the ribs as cuts, fewer on its right.
## A hide's quarter turn left is the figure's right, so `s` 1 is the right.
static func _bones(k: Knife, h: Knife.Hide) -> void:
	for c: Array in SPINE:
		var u: float = c[0]
		k.dark.tube([h.at(u + 0.05, 0.0, -0.04), h.at(u - 0.03, 0.0, float(c[1]))], [0.12, 0.05], INK, 4)
	k.gouge(h, Vector2(0.50, 0.05), Vector2(1.80, -0.02), 0.06, BONE, 0.0, 0.05)
	k.gouge(h, Vector2(1.92, -0.04), Vector2(3.40, 0.03), 0.066, BONE, 0.0, 0.05)
	for s: float in [-1.0, 1.0]:
		# The hip bone, a knob up through the hide, and the light on the haunch under it.
		var base := h.at(1.10, s * 0.82)
		var out := h.out(1.10, s * 0.82)
		var up := (h.out(1.10, 0.0) * 0.8 + out * 0.2).normalized()
		k.dark.tube([base - out * 0.05, base + up * 0.12 + out * 0.04, base + up * 0.22 + out * 0.10], [0.17, 0.12, 0.04], INK, 5)
		k.gouge(h, Vector2(1.18, s * 0.74), Vector2(1.34, s * 1.62), 0.066, BONE, s * 0.10, 0.04)
		if s < 0.0:
			k.gouge(h, Vector2(0.86, s * 1.10), Vector2(1.00, s * 1.80), 0.044, BONE, 0.0, 0.03)
		# The shoulder blade.
		k.gouge(h, Vector2(3.36, s * 0.46), Vector2(2.90, s * 1.34), 0.08, BONE, s * 0.10, 0.04)
		for i in RIBS.size():
			if s > 0.0 and (i == 0 or i == 4):
				continue
			var r: Array = RIBS[i]
			var at: float = r[0]
			k.gouge(h, Vector2(at, s * float(r[1])), Vector2(at - 0.24, s * float(r[2])), float(r[3]), BONE, s * 0.12, 0.03)
		# The ends of the ribs under the chest, seen when it rears.
		for c: Array in ([[3.34, 2.30, 3.10, 2.86, 0.05], [3.02, 2.24, 2.80, 2.80, 0.044], [2.70, 2.30, 2.52, 2.70, 0.038]] if s < 0.0 else [[3.24, 2.36, 3.02, 2.84, 0.046], [2.86, 2.28, 2.66, 2.74, 0.04]]):
			k.gouge(h, Vector2(c[0], s * float(c[1])), Vector2(c[2], s * float(c[3])), float(c[4]), BONE, s * -0.06, 0.03)
		# Where the hide has fallen in behind the ribs.
		k.gouge(h, Vector2(1.86, s * 1.66), Vector2(1.46, s * 2.30), 0.046, BONE, s * 0.10, 0.03)
		if s < 0.0:
			k.gouge(h, Vector2(1.62, s * 1.46), Vector2(1.30, s * 1.96), 0.04, BONE, 0.0, 0.03)
		# The fur along the hump, lying back.
		for f: Array in [[3.62, 0.22, 3.06, 0.36, 0.038], [3.50, 0.70, 3.10, 0.86, 0.034], [3.70, 1.10, 3.30, 1.30, 0.032]]:
			k.gouge(h, Vector2(f[0], s * float(f[1])), Vector2(f[2], s * float(f[3])), float(f[4]), BONE, 0.0, 0.04)


## The loose hide hanging off the belly in strips, and the fur at the hump standing
## up ragged.
static func _hide(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var down: Vector3 = p.get("stream", Vector3.DOWN)
	var long: float = p.get("hang", 1.0)
	for c: Array in HANGS:
		k.rags(k.dark, h, float(c[0]), [[PI + float(c[1]), float(c[2]), float(c[3]) * long]], INK, 0.12, down.normalized())
	var lie := (h.middle(2.6) - h.middle(3.4)).normalized()
	lie = (lie * 0.85 + h.out(3.1, 0.0) * 0.40).normalized()
	k.rags(k.dark, h, 3.10, [[-1.05, 0.18, 0.34], [-0.42, 0.20, 0.46], [0.20, 0.18, 0.38], [0.86, 0.18, 0.30]], INK, 0.2, lie)


## A foreleg from the shoulder to the wrist, the elbow a knob, the hide hanging off
## the back of it; then the paw, its claws in the enemy's ink.
static func _foreleg(k: Knife, shoulder: Vector3, wrist: Vector3, way: Vector3, s: float, p: Dictionary) -> void:
	var bend: Vector3 = p.get("elbow", Vector3(0.25, 0.10, -1.0))
	bend = Vector3(bend.x * s, bend.y, bend.z)
	var elbow := k.limb(k.dark, shoulder, wrist, Vector2(1.0, 0.92), bend, [0.56, 0.42, 0.30, 0.26, 0.27], INK, 8)
	var light := Parts.over(wrist - elbow)
	k.sliver(elbow.lerp(wrist, 0.12) + light * 0.24, elbow.lerp(wrist, 0.78) + light * 0.21, 0.056, light)
	var high := Parts.over(elbow - shoulder)
	k.sliver(shoulder.lerp(elbow, 0.30) + high * 0.40, elbow + high * 0.24, 0.05, high)
	# The hide off the back of the forearm.
	var hang: Vector3 = p.get("stream", Vector3.DOWN)
	var behind := (elbow - wrist).cross(Vector3(s, 0, 0)).normalized()
	var down := (wrist - elbow).normalized()
	for c: Array in [[0.16, 0.40, 0.14], [0.44, 0.52, 0.12], [0.70, 0.30, 0.10]]:
		var root := elbow.lerp(wrist, float(c[0])) + behind * 0.18
		var tip := root + (hang.normalized() * 0.8 + behind * 0.2).normalized() * float(c[1])
		k.dark.tri(root + down * float(c[2]), root - down * float(c[2]), tip, INK, root - behind)
	_paw(k, wrist, way, s)


## A hind leg: the haunch down to the hock, the foot flat on the street as a man's.
static func _hindleg(k: Knife, hip: Vector3, heel: Vector3, sole: Vector3, bow := Vector3.ZERO) -> void:
	sole = sole.normalized()
	var hock := heel + Vector3.UP * 0.46 - sole * 0.06
	var knee := k.limb(k.dark, hip, hock, Vector2(0.98, 0.88), Vector3(0, -0.1, 1.0) + bow, [0.70, 0.52, 0.30, 0.23, 0.21], INK, 8)
	var toe := heel + sole * 0.58
	k.dark.tube([hock, heel + sole * 0.06, toe], [0.21, 0.20, 0.17], INK, 6)
	var light := Parts.over(knee - hip)
	k.sliver(hip.lerp(knee, 0.30) + light * 0.40, knee + light * 0.22, 0.066, light)
	var shin := Parts.over(hock - knee)
	k.sliver(knee + shin * 0.20, hock + shin * 0.16, 0.044, shin)
	var side := sole.cross(Vector3.UP)
	if side.length_squared() < 0.05:
		side = Vector3(1, 0, 0)
	side = side.normalized()
	for c: float in [-0.11, 0.0, 0.10]:
		var root := toe + side * c
		k.pale.tube([root, root + sole * 0.14 + Vector3.DOWN * 0.07], [0.035, 0.0], BONE, 3)


## A paw broad as a man's chest, the claws as long as a hand, in the enemy's ink.
static func _paw(k: Knife, wrist: Vector3, way: Vector3, s: float) -> void:
	way = way.normalized()
	var side := way.cross(Vector3.UP)
	if side.length_squared() < 0.05:
		side = Vector3(1, 0, 0)
	side = side.normalized()
	var flat := side.cross(way).normalized()
	var pad := wrist + way * 0.28
	k.dark.tube([wrist - way * 0.06, wrist + way * 0.12, pad, pad + way * 0.14], [0.26, 0.32, 0.28, 0.13], INK, 7)
	for c: Array in [[-0.21, 0.40], [-0.10, 0.48], [0.0, 0.53], [0.10, 0.45], [0.20, 0.33]]:
		var off: float = float(c[0]) * s
		var root := pad + side * off + way * 0.10 + flat * 0.03
		var long: float = c[1]
		var fan := (way + side * off * 0.8).normalized()
		var mid := root + fan * long * 0.55 - flat * long * 0.10
		var tip := root + fan * long * 0.86 - flat * long * 0.50
		k.pale.tube([root, mid, tip], [0.056, 0.038, 0.0], TRIM, 4)


## A neck out of the hump, and the head on it, too big for what is left of the body:
## the skull broad and low-browed, the eyes sunk under it, the jaw hung open. Gives
## back where the head is: [middle, face, up, left].
static func _head(k: Knife, root: Vector3, at: Vector3, look: Vector3, p: Dictionary) -> Array:
	var m := HEAD
	look = look.normalized()
	var jaw: float = p.get("jaw", 0.4)
	var dead: bool = p.get("dead", false)
	var left := Vector3.UP.cross(look)
	if left.length_squared() < 0.09:
		left = Vector3(1, 0, 0)
	left = (left - look * left.dot(look)).normalized()
	var top := look.cross(left)
	# The neck, stretched in the bite.
	var nape := at - look * 0.50 * m + top * 0.04
	var way := (nape - root).normalized()
	var reach: float = p.get("neck", 0.0)
	var neck := Knife.Hide.new([root - way * 0.15, root.lerp(nape, 0.5) + Vector3.UP * (0.06 - 0.10 * reach), nape], [Vector2(0.80, 0.84), Vector2(0.62 - 0.10 * reach, 0.66 - 0.10 * reach), Vector2(0.56, 0.58)], 0.0, 2, Callable(), Vector3.UP if absf(way.y) < 0.8 else Vector3.BACK)
	k.skin(k.dark, neck, 9, INK)
	k.rags(k.dark, neck, 1.1, [[PI, 0.30, 0.66], [PI + 0.80, 0.24, 0.44], [PI - 0.75, 0.22, 0.54]], INK, 0.12, Vector3.DOWN)
	var lie := (-way * 0.9 + Vector3.DOWN * 0.35).normalized()
	k.rags(k.dark, neck, 1.6, [[-1.30, 0.22, 0.52], [-0.62, 0.22, 0.70], [0.04, 0.24, 0.58], [0.66, 0.22, 0.74], [1.32, 0.22, 0.48]], INK, 0.3, lie)
	k.gouge(neck, Vector2(1.70, 0.34), Vector2(0.50, 0.50), 0.042, BONE, 0.0, 0.04)
	k.gouge(neck, Vector2(1.60, -0.50), Vector2(0.70, -0.66), 0.036, BONE, 0.0, 0.04)
	# The skull: broad over the eyes, a stop, then the long muzzle.
	var hh := Knife.Hide.new([at + (-look * 0.55 + top * 0.06) * m, at + top * 0.12 * m, at + (look * 0.40 + top * 0.02) * m, at + (look * 0.80 - top * 0.12) * m, at + (look * 1.04 - top * 0.16) * m],
		[Vector2(0.42, 0.34) * m, Vector2(0.66, 0.48) * m, Vector2(0.52, 0.36) * m, Vector2(0.34, 0.26) * m, Vector2(0.28, 0.21) * m], 0.0, 2, Callable(), top)
	k.skin(k.dark, hh, 12, INK)
	# The light over the crown, lying back with the fur; more of it on the left.
	for c: Array in [[1.62, -0.52, 0.58, -0.70, 0.036], [1.34, 0.70, 0.70, 0.92, 0.028], [1.96, -1.10, 1.30, -1.40, 0.03]]:
		k.gouge(hh, Vector2(c[0], c[1]), Vector2(c[2], c[3]), float(c[4]), BONE, 0.0, 0.02)
	var laid: float = p.get("ears", 0.2)
	for s: float in [-1.0, 1.0]:
		# The brow over each sunk eye, the eye a point deep under it, the cheekbone.
		if s > 0.0:
			k.gouge(hh, Vector2(2.02, s * 0.42), Vector2(1.80, s * 1.02), 0.04, BONE, s * 0.16, 0.03)
		if dead:
			k.gouge(hh, Vector2(2.06, s * 0.60), Vector2(1.98, s * 0.80), 0.014, BONE, 0.0, -0.01)
		else:
			k.gouge(hh, Vector2(2.08, s * (0.58 if s > 0.0 else 0.62)), Vector2(1.98, s * (0.80 if s > 0.0 else 0.76)), 0.06 if s > 0.0 else 0.05, BONE, 0.0, 0.03)
		k.gouge(hh, Vector2(2.14, s * 1.04), Vector2(2.66, s * 1.36), 0.05, BONE, s * 0.06, 0.03)
		# The ears, round, set wide, one torn; laid back when it means it.
		var ear := hh.at(0.72, s * 1.02)
		var rise := (top * (1.0 - laid) * 0.8 + (-look * 0.9 + left * s * 0.3) * laid + left * s * 0.75).normalized()
		var wide := left * s
		var e := 0.38 * m
		var rim: Array[Vector3] = []
		for i in 7:
			var a := PI * i / 6.0
			var r := e * (0.62 if s < 0.0 and i in [4, 5] else 1.0)
			rim.append(ear + wide * cos(a) * r * 0.62 + rise * sin(a) * r * 0.86)
		for i in 6:
			k.dark.tri(ear, rim[i], rim[i + 1], INK, ear - look)
		k.sliver(ear + rise * e * 0.18 + wide * e * 0.18 + top * 0.06, ear + rise * e * 0.66 - wide * e * 0.06 + top * 0.06, 0.04, top)
	# The light down the muzzle; the nose a black knot.
	k.gouge(hh, Vector2(2.40, -0.40), Vector2(3.30, -0.30), 0.046, BONE, 0.0, 0.03)
	k.gouge(hh, Vector2(2.70, 0.62), Vector2(3.10, 0.52), 0.03, BONE, 0.0, 0.02)
	var nose := at + (look * 1.06 - top * 0.13) * m
	k.dark.tube([nose - look * 0.12 * m, nose + look * 0.04 * m, nose + (look * 0.11 - top * 0.05) * m], [0.25 * m, 0.24 * m, 0.12 * m], INK, 7)
	k.sliver(nose + (top * 0.17 - left * 0.12 + look * 0.02) * m, nose + (top * 0.15 + left * 0.06 + look * 0.06) * m, 0.05, top)
	# The lower jaw hung open, the mouth black in it.
	var low := (look - top * (0.30 + 1.10 * jaw)).normalized()
	var jaw_up := low.cross(left).normalized()
	if jaw_up.dot(top) < 0.0:
		jaw_up = -jaw_up
	var hinge := at + (look * 0.10 - top * 0.30) * m
	var chin := hinge + low * 0.98 * m
	var lip := at + (look * 0.92 - top * 0.22) * m
	for s: float in [-1.0, 1.0]:
		k.dark.tube([hinge + (left * s * 0.34 - look * 0.10) * m, hinge + (left * s * 0.30 + low * 0.45) * m, chin + left * s * 0.10 * m], [0.17 * m, 0.14 * m, 0.11 * m], INK, 6)
		# Only the back of the gape is webbed: the page shows between the jaws.
		k.dark.tri(hinge + left * s * 0.36 * m, hinge.lerp(lip, 0.45) + left * s * 0.30 * m, hinge + (low * 0.40 + left * s * 0.30) * m, INK, hinge - left * s)
		k.sliver(hinge + (left * s * 0.40 + low * 0.25 - jaw_up * 0.10) * m, chin + (left * s * 0.20 - jaw_up * 0.04) * m, 0.046, left * s)
	k.dark.tri(hinge + left * 0.34 * m, hinge - left * 0.34 * m, chin, INK, hinge + jaw_up)
	k.dark.tube([chin - low * 0.10 * m, chin + low * 0.06 * m], [0.16 * m, 0.10 * m], INK, 6)
	if jaw > 0.3:
		# The tongue, a second black, lolling in it.
		var lolls := chin + (low * 0.04 - jaw_up * 0.18) * m
		k.strap(k.dark, [hinge + (low * 0.30 + jaw_up * 0.04) * m, hinge + (low * 0.70 + jaw_up * 0.02) * m, lolls], [0.16 * m, 0.14 * m, 0.07 * m], 0.05, jaw_up, FUR)
	# Teeth: the canines long, their fore edge in the enemy's ink, the rest uneven.
	var fall := (-top * 0.92 + look * 0.16).normalized()
	for s: float in [-1.0, 1.0]:
		var fang := lip + left * s * 0.15 * m
		var long := (0.40 if s > 0.0 else 0.34) * m
		k.pale.tube([fang, fang + fall * long * 0.55, fang + fall * long], [0.07, 0.045, 0.0], BONE, 4)
		k.sliver(fang + look * 0.06 + fall * 0.04, fang + look * 0.04 + fall * long * 0.9, 0.026, look, TRIM)
		for t: Array in ([[0.78, 0.12], [0.62, 0.16], [0.50, 0.08]] if s > 0.0 else [[0.74, 0.10], [0.56, 0.13]]):
			var tooth := at + (look * float(t[0]) - top * 0.22 + left * s * 0.24) * m
			k.pale.tube([tooth, tooth + fall * float(t[1]) * m], [0.04, 0.0], BONE, 3)
		var under := chin + (-low * 0.08 + left * s * 0.11) * m
		k.pale.tube([under, under + jaw_up * (0.30 if s < 0.0 else 0.24) * m], [0.07, 0.0], BONE, 4)
		for t: Array in ([[0.72, 0.09], [0.52, 0.12], [0.34, 0.07]] if s < 0.0 else [[0.66, 0.11], [0.44, 0.08]]):
			var tooth := hinge + (low * float(t[0]) + left * s * (0.30 - 0.18 * float(t[0]))) * m
			k.pale.tube([tooth, tooth + jaw_up * float(t[1]) * m], [0.036, 0.0], BONE, 3)
	if p.get("rag", 0.0) > 0.0:
		# A strip of someone's linen torn away in the teeth.
		var from := lip - top * 0.10
		k.strap(k.pale, [from, from + Vector3.DOWN * 0.36 + left * 0.12, from + Vector3.DOWN * 0.74 + left * 0.02 + look * 0.06, from + Vector3.DOWN * 1.0 + left * 0.16], [0.12, 0.15, 0.12, 0.05], 0.03, look, LINEN)
	return [at + top * 0.18 * m, look, top, left]


## Where the arm came down from: a family of black streaks over the paw, each
## [across, the height it starts, width], nothing at the top and fat over the paw.
static func _smear(k: Knife, paw: Vector3, streaks: Array) -> void:
	for c: Array in streaks:
		var dx: float = c[0]
		var high: float = c[1]
		var wide: float = c[2]
		var from := Vector3(paw.x + dx, high, paw.z - (high - 0.9) * 0.34)
		var to := Vector3(paw.x + dx * 0.55, paw.y + 0.62, paw.z - 0.08)
		var path := [from, from.lerp(to, 0.5) + Vector3(dx * 0.10, 0, -0.16), to]
		var pts := Knife.curve(path, 3)
		var n := pts.size()
		var widths := []
		for i in n:
			widths.append(0.01 + wide * pow(i / float(n - 1), 1.6))
		k.strap(k.dark if wide >= 0.12 else k.marks, pts, widths, 0.06, Parts.EYE, INK)


## The way the head went in the bite: a black streak over the back of the neck
## fattening to the skull, a bone tear along it.
static func _lunge(k: Knife, path: Array) -> void:
	var pts := Knife.curve(path, 3)
	var n := pts.size()
	var widths := []
	for i in n:
		widths.append(0.03 + 0.40 * pow(i / float(n - 1), 1.5))
	k.strap(k.dark, pts, widths, 0.08, Parts.EYE, INK)
	k.sliver((pts[1] as Vector3) + Vector3.UP * 0.12, (pts[n - 2] as Vector3) + Vector3.UP * 0.32, 0.044, Parts.EYE)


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
