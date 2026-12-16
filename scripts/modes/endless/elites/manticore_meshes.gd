extends RefCounted
## The Manticore: a lean lion, scarred across the flanks, with a man's bearded face
## and a mouth too wide for it, three rows of teeth deep. Its tail is a scorpion's,
## jointed, carried curled over its back with the barb hung over its own head and
## spines along the last joints. The tail is the thing: it whips it over and flings
## the spines in a fan, and they stand in the street. Or it crouches and leaps, the
## mouth open. The face stays in the dark: eyes, teeth, beard.
## +Z ahead, +X its left, metres; the street at Y 0. A man of the Elites is 4.8;
## its shoulder is a man's height.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Parts := preload("res://scripts/modes/endless/elites/parts.gd")
const Figures := preload("res://scripts/modes/endless/cut_figures.gd")
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")
const BONE := Knife.BONE
const INK := Knife.INK
const FUR := Knife.FUR
const TRIM := Knife.TRIM
const RIM := 0.10
const SHOWN := ["tail_cock0", "tail_whip", "walk0", "leap"]
## Spines that stand on the tail before it flings them, and how many caltrop prints.
## The man's head, grown on it.
const HEAD := 1.28
const SPINES := 5
const PATCHES := 3

static var _mesh_cache := {}

## back: the middle of the body at the rump, the loin and the withers. head: [where,
## the way the face looks]. jaw: 0 shut, 1 as wide as it goes. fore: the wrists, left
## then right; paws: the way they point. hind: where the hind paws are. tail: the
## line of the tail from the root, its last point the barb's root. spines: 1 on the
## tail, 0 flung. bristle: how far they stand out.
const POSES := {
	"idle0": {"back": [Vector3(0, 3.30, -2.10), Vector3(0, 3.20, -0.80), Vector3(0, 3.56, 0.60)],
		"head": [Vector3(0.10, 4.00, 2.40), Vector3(0.10, -0.12, 1.0)], "jaw": 0.18,
		"fore": [Vector3(0.62, 0.26, 1.32), Vector3(-0.58, 0.26, 1.02)], "hind": [Vector3(0.58, 0, -2.10), Vector3(-0.60, 0, -2.40)],
		"tail": [Vector3(0, 4.30, -3.30), Vector3(0, 5.60, -3.40), Vector3(0.10, 6.70, -2.80), Vector3(0.16, 7.30, -1.70), Vector3(0.16, 7.20, -0.60), Vector3(0.10, 6.60, 0.20)]},
	"idle1": {"back": [Vector3(0, 3.34, -2.10), Vector3(0, 3.26, -0.80), Vector3(0, 3.62, 0.60)],
		"head": [Vector3(0.0, 4.06, 2.40), Vector3(-0.04, -0.08, 1.0)], "jaw": 0.24,
		"fore": [Vector3(0.62, 0.26, 1.32), Vector3(-0.58, 0.26, 1.02)], "hind": [Vector3(0.58, 0, -2.10), Vector3(-0.60, 0, -2.40)],
		"tail": [Vector3(0, 4.34, -3.28), Vector3(0, 5.66, -3.30), Vector3(0.04, 6.80, -2.66), Vector3(0.04, 7.34, -1.54), Vector3(0.02, 7.18, -0.46), Vector3(-0.04, 6.54, 0.30)]},
	# A lion's walk, the shoulders working under the hide, the barb swaying over it.
	"walk0": {"back": [Vector3(0, 3.26, -2.10), Vector3(0, 3.16, -0.80), Vector3(0, 3.50, 0.60)],
		"head": [Vector3(0.06, 3.92, 2.46), Vector3(0.06, -0.16, 1.0)], "jaw": 0.16,
		"fore": [Vector3(0.62, 0.26, 2.00), Vector3(-0.58, 0.26, 0.40)], "hind": [Vector3(0.58, 0, -1.50), Vector3(-0.60, 0, -2.90)],
		"paws": [Vector3(0, -0.5, 1.0), Vector3(0, -0.5, 1.0)],
		"tail": [Vector3(0, 4.26, -3.32), Vector3(0, 5.56, -3.44), Vector3(0.16, 6.66, -2.86), Vector3(0.26, 7.26, -1.76), Vector3(0.30, 7.16, -0.64), Vector3(0.26, 6.56, 0.16)]},
	"walk1": {"back": [Vector3(0, 3.36, -2.10), Vector3(0, 3.28, -0.80), Vector3(0, 3.60, 0.60)],
		"head": [Vector3(0.02, 4.04, 2.44), Vector3(0.0, -0.12, 1.0)], "jaw": 0.20,
		"fore": [Vector3(0.62, 0.26, 1.20), Vector3(-0.58, 0.90, 1.30)], "hind": [Vector3(0.58, 0.60, -2.10), Vector3(-0.60, 0, -2.20)],
		"paws": [Vector3(0, -0.5, 1.0), Vector3(0, -1.0, -0.2)], "soles": [Vector3(0, -0.6, -1.0), Vector3(0, 0, 1)],
		"tail": [Vector3(0, 4.36, -3.28), Vector3(0, 5.66, -3.36), Vector3(0.04, 6.76, -2.76), Vector3(0.06, 7.36, -1.66), Vector3(0.06, 7.26, -0.56), Vector3(0.02, 6.66, 0.24)]},
	"walk2": {"back": [Vector3(0, 3.26, -2.10), Vector3(0, 3.16, -0.80), Vector3(0, 3.50, 0.60)],
		"head": [Vector3(-0.06, 3.92, 2.46), Vector3(-0.06, -0.16, 1.0)], "jaw": 0.16,
		"fore": [Vector3(0.62, 0.26, 0.40), Vector3(-0.58, 0.26, 2.00)], "hind": [Vector3(0.58, 0, -2.90), Vector3(-0.60, 0, -1.50)],
		"paws": [Vector3(0, -0.5, 1.0), Vector3(0, -0.5, 1.0)],
		"tail": [Vector3(0, 4.26, -3.32), Vector3(0, 5.56, -3.44), Vector3(-0.08, 6.66, -2.86), Vector3(-0.14, 7.26, -1.76), Vector3(-0.16, 7.16, -0.64), Vector3(-0.16, 6.56, 0.16)]},
	"walk3": {"back": [Vector3(0, 3.36, -2.10), Vector3(0, 3.28, -0.80), Vector3(0, 3.60, 0.60)],
		"head": [Vector3(-0.02, 4.04, 2.44), Vector3(0.0, -0.12, 1.0)], "jaw": 0.20,
		"fore": [Vector3(0.62, 0.90, 1.30), Vector3(-0.58, 0.26, 1.20)], "hind": [Vector3(0.58, 0, -2.20), Vector3(-0.60, 0.60, -2.10)],
		"paws": [Vector3(0, -1.0, -0.2), Vector3(0, -0.5, 1.0)], "soles": [Vector3(0, 0, 1), Vector3(0, -0.6, -1.0)],
		"tail": [Vector3(0, 4.36, -3.28), Vector3(0, 5.66, -3.36), Vector3(0.02, 6.76, -2.76), Vector3(0.0, 7.36, -1.66), Vector3(-0.04, 7.26, -0.56), Vector3(-0.08, 6.66, 0.24)]},
	# The spines: planted, the tail drawn up and back over the rump, every spine up.
	"gather": {"back": [Vector3(0, 3.10, -2.00), Vector3(0, 3.10, -0.70), Vector3(0, 3.40, 0.66)],
		"head": [Vector3(0.0, 3.60, 2.36), Vector3(0.0, -0.30, 1.0)], "jaw": 0.30,
		"fore": [Vector3(0.80, 0.26, 1.60), Vector3(-0.76, 0.26, 1.40)], "hind": [Vector3(0.66, 0, -2.20), Vector3(-0.68, 0, -2.50)],
		"tail": [Vector3(0, 4.40, -3.40), Vector3(0, 5.90, -3.70), Vector3(0, 7.20, -3.30), Vector3(0, 8.00, -2.30), Vector3(0, 8.10, -1.20), Vector3(0, 7.70, -0.40)], "bristle": 1.2},
	"tail_cock0": {"back": [Vector3(0, 2.90, -1.90), Vector3(0, 2.96, -0.60), Vector3(0, 3.24, 0.74)],
		"head": [Vector3(0.0, 3.20, 2.40), Vector3(0.0, -0.36, 1.0)], "jaw": 0.46,
		"fore": [Vector3(0.96, 0.26, 1.80), Vector3(-0.92, 0.26, 1.60)], "hind": [Vector3(0.72, 0, -2.30), Vector3(-0.74, 0, -2.60)],
		"elbow": Vector3(0.6, 0, -1.0),
		"tail": [Vector3(0, 4.10, -3.40), Vector3(0, 5.60, -4.10), Vector3(0, 7.20, -4.40), Vector3(0, 8.60, -4.00), Vector3(0, 9.40, -3.10), Vector3(0, 9.60, -2.10)], "bristle": 1.5},
	"tail_cock1": {"back": [Vector3(0, 2.86, -1.90), Vector3(0, 2.92, -0.60), Vector3(0, 3.20, 0.74)],
		"head": [Vector3(0.06, 3.16, 2.42), Vector3(0.04, -0.38, 1.0)], "jaw": 0.54,
		"fore": [Vector3(0.96, 0.26, 1.80), Vector3(-0.92, 0.26, 1.60)], "hind": [Vector3(0.72, 0, -2.30), Vector3(-0.74, 0, -2.60)],
		"elbow": Vector3(0.6, 0, -1.0),
		"tail": [Vector3(0, 4.12, -3.42), Vector3(0.04, 5.64, -4.16), Vector3(0.08, 7.26, -4.48), Vector3(0.10, 8.70, -4.06), Vector3(0.10, 9.50, -3.20), Vector3(0.06, 9.74, -2.20)], "bristle": 1.6},
	# Over and down: the tail straight out over the head, the spines gone off it in a fan.
	"tail_whip": {"back": [Vector3(0, 3.14, -2.20), Vector3(0, 3.00, -0.84), Vector3(0, 3.06, 0.56)],
		"head": [Vector3(0.0, 3.10, 2.30), Vector3(0.0, -0.50, 1.0)], "jaw": 0.70,
		"fore": [Vector3(0.96, 0.26, 1.90), Vector3(-0.92, 0.26, 1.70)], "hind": [Vector3(0.66, 0, -2.10), Vector3(-0.68, 0, -2.60)],
		"elbow": Vector3(0.6, 0, -1.0),
		"tail": [Vector3(0, 4.80, -2.80), Vector3(0, 6.20, -1.80), Vector3(0, 6.90, -0.10), Vector3(0, 6.60, 1.80), Vector3(0, 5.60, 3.50), Vector3(0, 4.30, 4.70)], "spines": 0.0,
		"fan": true, "arc": [Vector3(0, 8.80, -1.60), Vector3(0, 8.40, 0.60), Vector3(0, 6.90, 2.90), Vector3(0, 4.90, 4.80)]},
	"tail_after": {"back": [Vector3(0, 3.20, -2.10), Vector3(0, 3.12, -0.80), Vector3(0, 3.30, 0.60)],
		"head": [Vector3(0.10, 3.60, 2.36), Vector3(0.10, -0.30, 1.0)], "jaw": 0.40,
		"fore": [Vector3(0.80, 0.26, 1.70), Vector3(-0.76, 0.26, 1.50)], "hind": [Vector3(0.62, 0, -2.10), Vector3(-0.64, 0, -2.50)],
		"tail": [Vector3(0, 4.40, -3.10), Vector3(0, 5.70, -2.80), Vector3(0.10, 6.50, -1.70), Vector3(0.16, 6.60, -0.40), Vector3(0.14, 6.00, 0.60), Vector3(0.10, 5.10, 1.10)], "spines": 0.0},
	# The pounce: down on its elbows, the haunches wound, the tail low and tight.
	"crouch0": {"back": [Vector3(0, 2.20, -1.80), Vector3(0, 2.20, -0.56), Vector3(0, 2.30, 0.80)],
		"head": [Vector3(0.0, 2.50, 2.56), Vector3(0.0, -0.10, 1.0)], "jaw": 0.12,
		"fore": [Vector3(0.80, 0.26, 2.20), Vector3(-0.76, 0.26, 1.96)], "hind": [Vector3(0.70, 0, -1.30), Vector3(-0.72, 0, -1.50)],
		"elbow": Vector3(0.8, 0.6, -1.0),
		"tail": [Vector3(0, 2.90, -3.20), Vector3(0, 3.90, -4.00), Vector3(0, 5.10, -4.20), Vector3(0, 6.00, -3.60), Vector3(0, 6.20, -2.70), Vector3(0, 5.80, -2.10)]},
	"crouch1": {"back": [Vector3(0, 2.14, -1.80), Vector3(0, 2.14, -0.56), Vector3(0, 2.22, 0.82)],
		"head": [Vector3(0.04, 2.42, 2.60), Vector3(0.02, -0.08, 1.0)], "jaw": 0.16,
		"fore": [Vector3(0.80, 0.26, 2.20), Vector3(-0.76, 0.26, 1.96)], "hind": [Vector3(0.70, 0, -1.26), Vector3(-0.72, 0, -1.46)],
		"elbow": Vector3(0.8, 0.6, -1.0),
		"tail": [Vector3(0, 2.84, -3.20), Vector3(0.14, 3.80, -4.02), Vector3(0.30, 4.96, -4.26), Vector3(0.40, 5.86, -3.70), Vector3(0.40, 6.10, -2.80), Vector3(0.30, 5.74, -2.20)]},
	# In the air, stretched as far as it goes; the mouth already open.
	"leap": {"back": [Vector3(0, 4.30, -2.40), Vector3(0, 4.60, -1.00), Vector3(0, 5.00, 0.60)],
		"head": [Vector3(0.0, 5.10, 2.70), Vector3(0.0, -0.20, 1.0)], "jaw": 0.90,
		"fore": [Vector3(0.76, 3.10, 3.80), Vector3(-0.72, 3.40, 3.50)], "hind": [Vector3(0.58, 2.70, -5.00), Vector3(-0.60, 3.00, -4.70)],
		"paws": [Vector3(0, -0.40, 1.0), Vector3(0, -0.30, 1.0)], "soles": [Vector3(0, -0.4, -1.0), Vector3(0, -0.3, -1.0)], "elbow": Vector3(0.3, 0.6, -1.0), "knee": Vector3(0, -0.6, -1.0),
		"tail": [Vector3(0, 5.20, -3.60), Vector3(0, 6.20, -4.70), Vector3(0, 7.30, -5.00), Vector3(0, 8.10, -4.40), Vector3(0, 8.30, -3.50), Vector3(0, 7.90, -2.90)],
		"streak": [Vector3(0.0, 4.40, -2.20), Vector3(0.0, 3.40, -4.60), Vector3(0.0, 2.00, -6.60)]},
	# Down on it: forefeet through the stones, chest to the street, the mouth wide.
	"land": {"back": [Vector3(0, 3.50, -2.30), Vector3(0, 2.90, -1.00), Vector3(0, 2.30, 0.50)],
		"head": [Vector3(0.0, 1.70, 2.60), Vector3(0.0, -0.10, 1.0)], "jaw": 1.0,
		"fore": [Vector3(1.10, 0.26, 2.30), Vector3(-1.06, 0.26, 2.10)], "hind": [Vector3(0.66, 0, -1.80), Vector3(-0.68, 0.40, -2.30)],
		"elbow": Vector3(1.0, 0.4, -0.6), "soles": [Vector3(0, 0, 1), Vector3(0, -0.6, -1.0)],
		"tail": [Vector3(0, 4.80, -3.20), Vector3(0, 6.20, -3.20), Vector3(0, 7.10, -2.30), Vector3(0, 7.20, -1.00), Vector3(0, 6.50, 0.00), Vector3(0, 5.40, 0.50)],
		"heave": [Vector3(0.0, 0, 2.70), 1.80, 1.00, 1.0], "thrown": 1.0},
	"land_after0": {"back": [Vector3(0, 3.30, -2.20), Vector3(0, 2.96, -0.90), Vector3(0, 2.70, 0.52)],
		"head": [Vector3(0.0, 2.40, 2.50), Vector3(0.0, -0.16, 1.0)], "jaw": 0.62,
		"fore": [Vector3(1.00, 0.26, 2.30), Vector3(-0.96, 0.26, 2.10)], "hind": [Vector3(0.62, 0, -2.00), Vector3(-0.64, 0, -2.40)],
		"elbow": Vector3(0.8, 0.3, -0.8),
		"tail": [Vector3(0, 4.50, -3.30), Vector3(0, 5.90, -3.40), Vector3(0.06, 6.90, -2.70), Vector3(0.10, 7.30, -1.50), Vector3(0.10, 6.90, -0.40), Vector3(0.06, 6.10, 0.30)],
		"heave": [Vector3(0.0, 0, 2.70), 2.00, 1.10, 1.0]},
	"land_after1": {"back": [Vector3(0, 3.26, -2.16), Vector3(0, 3.08, -0.86), Vector3(0, 3.10, 0.56)],
		"head": [Vector3(-0.06, 3.20, 2.44), Vector3(-0.06, -0.14, 1.0)], "jaw": 0.30,
		"fore": [Vector3(0.80, 0.26, 2.00), Vector3(-0.76, 0.26, 1.80)], "hind": [Vector3(0.60, 0, -2.10), Vector3(-0.62, 0, -2.40)],
		"tail": [Vector3(0, 4.36, -3.30), Vector3(0, 5.66, -3.40), Vector3(0.08, 6.76, -2.80), Vector3(0.12, 7.30, -1.66), Vector3(0.12, 7.16, -0.56), Vector3(0.08, 6.56, 0.20)],
		"heave": [Vector3(0.0, 0, 2.70), 2.00, 1.10, 1.0]},
	"flinch": {"back": [Vector3(0, 3.20, -2.20), Vector3(0, 3.30, -0.90), Vector3(0, 3.80, 0.40)],
		"head": [Vector3(-0.30, 4.70, 1.90), Vector3(-0.40, 0.50, 0.80)], "jaw": 0.80,
		"fore": [Vector3(0.70, 0.90, 1.30), Vector3(-0.58, 0.26, 0.80)], "hind": [Vector3(0.58, 0, -2.10), Vector3(-0.60, 0, -2.40)],
		"paws": [Vector3(0, -0.2, 1.0), Vector3(0, -0.5, 1.0)],
		"tail": [Vector3(0, 4.20, -3.40), Vector3(0, 5.40, -3.80), Vector3(-0.20, 6.60, -3.50), Vector3(-0.40, 7.40, -2.60), Vector3(-0.50, 7.70, -1.50), Vector3(-0.50, 7.40, -0.70)]},
	# Up on its haunches with its head back, then down, over, and the tail after it.
	"fall0": {"back": [Vector3(0, 3.00, -2.10), Vector3(0, 3.40, -0.80), Vector3(0, 4.20, 0.30)],
		"head": [Vector3(0.20, 5.20, 1.40), Vector3(0.20, 0.80, 0.50)], "jaw": 1.0,
		"fore": [Vector3(0.80, 1.80, 1.40), Vector3(-0.70, 1.00, 1.30)], "hind": [Vector3(0.58, 0, -1.80), Vector3(-0.60, 0, -2.10)],
		"paws": [Vector3(0, 0.2, 1.0), Vector3(0, -0.3, 1.0)],
		"tail": [Vector3(0, 4.00, -3.40), Vector3(0, 5.00, -4.20), Vector3(0.30, 6.00, -4.60), Vector3(0.60, 6.80, -4.30), Vector3(0.80, 7.10, -3.60), Vector3(0.90, 6.90, -3.00)]},
	"fall1": {"back": [Vector3(0, 2.70, -2.20), Vector3(0, 2.40, -0.90), Vector3(0, 2.10, 0.50)],
		"head": [Vector3(0.40, 1.60, 2.30), Vector3(0.50, -0.60, 0.80)], "jaw": 0.70, "roll": 0.30,
		"fore": [Vector3(1.10, 0.26, 2.00), Vector3(-0.70, 0.26, 1.00)], "hind": [Vector3(0.58, 0, -2.00), Vector3(-0.60, 0, -2.30)],
		"tail": [Vector3(0, 3.40, -3.40), Vector3(0.30, 4.00, -4.50), Vector3(0.70, 4.20, -5.40), Vector3(1.10, 3.80, -6.10), Vector3(1.40, 3.10, -6.40), Vector3(1.50, 2.40, -6.30)], "spines": 0.6},
	"fall2": {"back": [Vector3(0, 2.00, -2.20), Vector3(0, 1.80, -0.90), Vector3(0, 1.90, 0.50)],
		"head": [Vector3(0.30, 1.60, 2.50), Vector3(0.40, -0.30, 1.0)], "jaw": 0.80, "roll": 1.10,
		"fore": [Vector3(1.00, 0.50, 1.80), Vector3(-0.80, 0.70, 1.90)], "hind": [Vector3(0.90, 0.40, -2.60), Vector3(-0.70, 0.60, -3.00)],
		"paws": [Vector3(0.4, -0.4, 0.8), Vector3(-0.2, -0.5, 0.8)], "soles": [Vector3(0.3, 0, -1), Vector3(-0.2, 0, -1)],
		"tail": [Vector3(0, 2.40, -3.30), Vector3(0.40, 2.60, -4.60), Vector3(1.00, 2.40, -5.70), Vector3(1.70, 2.00, -6.40), Vector3(2.30, 1.50, -6.70), Vector3(2.70, 1.10, -6.60)], "spines": 0.6},
	"fall3": {"back": [Vector3(0, 1.98, -2.24), Vector3(0, 1.78, -0.92), Vector3(0, 1.86, 0.50)],
		"head": [Vector3(0.20, 1.50, 2.60), Vector3(0.30, -0.40, 1.0)], "jaw": 1.0, "dead": true, "roll": 1.40,
		"fore": [Vector3(0.80, 0.10, 2.00), Vector3(-0.50, 0.20, 2.20)], "hind": [Vector3(0.80, 0.10, -2.80), Vector3(-0.50, 0.20, -3.10)],
		"paws": [Vector3(0.2, -0.9, 0.3), Vector3(-0.1, -0.9, 0.3)], "soles": [Vector3(0.2, -1, -0.4), Vector3(0, -1, -0.4)],
		"tail": [Vector3(0, 2.30, -3.30), Vector3(0.50, 2.30, -4.70), Vector3(1.20, 2.10, -5.80), Vector3(2.00, 1.90, -6.50), Vector3(2.80, 1.80, -6.70), Vector3(3.40, 1.90, -6.40)], "spines": 0.6},
}

## Scars across the flanks: [side, from (along, round), to, width]. Claws of
## something bigger, once: three on its left, one long one on its right.
const SCARS := [[-1.0, 1.62, 0.56, 2.46, 1.74, 0.10], [-1.0, 1.86, 0.46, 2.74, 1.52, 0.09], [-1.0, 2.12, 0.62, 2.84, 1.26, 0.08],
	[1.0, 1.10, 0.40, 2.30, 1.86, 0.11], [1.0, 2.86, 1.40, 3.20, 2.10, 0.08]]


static func cut(name: String) -> Knife:
	var p: Dictionary = POSES[name]
	var k := Knife.new()
	var back: Array = p.back
	var rump: Vector3 = back[0]
	var loin: Vector3 = back[1]
	var withers: Vector3 = back[2]
	var along := (withers - rump).normalized()
	var top := along.cross(Vector3(1, 0, 0)).normalized()
	var tail_root := rump + (rump - loin).normalized() * 0.46 + top * 0.10
	var chest := withers + (withers - loin).normalized() * 0.62 - top * 0.34
	var h := Knife.Hide.new([tail_root, rump, loin, withers, chest], [Vector2(0.26, 0.26), Vector2(0.58, 0.64), Vector2(0.42, 0.50), Vector2(0.70, 0.88), Vector2(0.58, 0.80)], 0.0, 3, _lean, top)
	k.skin(k.dark, h, 12, INK)
	_flanks(k, h)
	var fore: Array = p.fore
	var hind: Array = p.hind
	var paws: Array = p.get("paws", [Vector3(0, -0.6, 1.0), Vector3(0, -0.6, 1.0)])
	var soles: Array = p.get("soles", [Vector3(0, 0, 1), Vector3(0, 0, 1)])
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var shoulder := withers + Vector3(s * 0.50, 0, 0) - top * 0.40 + along * 0.10
		_foreleg(k, shoulder, fore[i], paws[i], s, p)
		var hip := rump + Vector3(s * 0.42, 0, 0) - top * 0.18 + along * 0.12
		_hindleg(k, hip, hind[i], soles[i], p)
	var tail_line: Array = p.tail
	var line: Array = [tail_root] + tail_line
	_tail(k, line, float(p.get("spines", 1.0)), float(p.get("bristle", 1.0)))
	var given: Array = p.head
	var head := _head(k, withers + along * 0.30 + top * 0.20, given[0], given[1], p)
	if p.get("fan", false):
		_fan(k, line, p.arc)
	if p.has("streak"):
		_streak(k, p.streak)
	if p.has("heave"):
		var hv: Array = p.heave
		Parts.heave(k, hv[0], float(hv[1]), float(hv[2]), float(hv[3]))
	if p.has("thrown"):
		var at: Vector3 = p.heave[0]
		var size: float = p.thrown
		for c in 2:
			var side := 1.0 if c == 0 else -1.0
			Parts.thrown(k, at + Vector3(side * 1.10, 0, 0.10), size, 1.6, [[side * 0.5, 0.9, 0.22], [side * 1.1, 0.7, 0.18], [side * 0.1, 0.6, 0.16]])
	if p.has("roll"):
		var moved := _lie(k, float(p.roll), withers.lerp(rump, 0.5))
		head = [moved * (head[0] as Vector3), moved.basis * (head[1] as Vector3), moved.basis * (head[2] as Vector3), moved.basis * (head[3] as Vector3)]
	k.set_meta(&"body", {"head": head})
	return k


## A lion run lean: a deep chest, the belly drawn up to the loin, the flanks flat.
static func _lean(u: float, a: float) -> float:
	var under := maxf(0.0, -cos(a))
	var flank := absf(sin(a))
	var tuck := clampf(1.0 - absf(u - 1.90) * 0.95, 0.0, 1.0)
	var deep := clampf(1.0 - absf(u - 3.30) * 1.10, 0.0, 1.0)
	return 1.0 + under * (0.26 * deep - 0.46 * tuck) - flank * 0.10 * tuck


## The light on the body: along the spine, the shoulder blade, a few ribs, the
## haunch; then the scars across it, which are the brightest thing on it.
static func _flanks(k: Knife, h: Knife.Hide) -> void:
	k.gouge(h, Vector2(0.70, 0.06), Vector2(1.90, 0.0), 0.05, BONE, 0.0, 0.04)
	k.gouge(h, Vector2(2.10, -0.04), Vector2(3.30, 0.04), 0.06, BONE, 0.0, 0.04)
	for s: float in [-1.0, 1.0]:
		k.gouge(h, Vector2(3.40, s * 0.40), Vector2(2.92, s * 1.36), 0.09, BONE, s * 0.10, 0.04)
		k.gouge(h, Vector2(1.16, s * 0.66), Vector2(1.30, s * 1.66), 0.07, BONE, s * 0.10, 0.04)
		for r: Array in ([[2.62, 0.96, 1.86, 0.05], [2.88, 1.00, 2.00, 0.054]] if s > 0.0 else [[2.50, 1.00, 1.80, 0.046], [2.76, 0.94, 1.96, 0.05], [3.00, 1.10, 1.90, 0.04]]):
			k.gouge(h, Vector2(r[0], s * float(r[1])), Vector2(float(r[0]) - 0.18, s * float(r[2])), float(r[3]), BONE, s * 0.10, 0.03)
	for c: Array in SCARS:
		var s: float = c[0]
		k.gouge(h, Vector2(c[1], s * float(c[2])), Vector2(c[3], s * float(c[4])), float(c[5]), BONE, s * 0.06, 0.05)
	# The fringe of hair under the belly.
	k.rags(k.dark, h, 2.70, [[PI + 0.30, 0.16, 0.36], [PI - 0.36, 0.14, 0.44]], INK, 0.1)
	k.rags(k.dark, h, 3.10, [[PI + 0.10, 0.18, 0.50], [PI - 0.60, 0.14, 0.30], [PI + 0.70, 0.14, 0.34]], INK, 0.1)


## A foreleg long as a man, the forearm thick; the paw broad, the claws sheathed.
static func _foreleg(k: Knife, shoulder: Vector3, wrist: Vector3, way: Vector3, s: float, p: Dictionary) -> void:
	var bend: Vector3 = p.get("elbow", Vector3(0.15, 0.0, -1.0))
	bend = Vector3(bend.x * s, bend.y, bend.z)
	var elbow := k.limb(k.dark, shoulder, wrist, Vector2(1.62, 1.50), bend, [0.50, 0.40, 0.30, 0.27, 0.22], INK, 8)
	var light := Parts.over(wrist - elbow)
	k.sliver(elbow.lerp(wrist, 0.10) + light * 0.22, elbow.lerp(wrist, 0.70) + light * 0.18, 0.06, light)
	var high := Parts.over(elbow - shoulder)
	k.sliver(shoulder.lerp(elbow, 0.34) + high * 0.36, elbow + high * 0.20, 0.05, high)
	way = way.normalized()
	var pad := wrist + way * 0.30
	k.dark.tube([wrist - way * 0.04, wrist + way * 0.14, pad, pad + way * 0.10], [0.24, 0.30, 0.26, 0.12], INK, 7)
	var side := way.cross(Vector3.UP)
	if side.length_squared() < 0.05:
		side = Vector3(1, 0, 0)
	side = side.normalized()
	for c: float in [-0.15, -0.05, 0.06, 0.16]:
		var root := pad + side * c * s + way * 0.06
		k.pale.tube([root, root + way * 0.12 + Vector3.DOWN * 0.08], [0.036, 0.0], BONE, 3)


## A hind leg: the thigh, the knee forward, the hock high, the paw on its toes.
static func _hindleg(k: Knife, hip: Vector3, paw: Vector3, sole: Vector3, p: Dictionary) -> void:
	sole = sole.normalized()
	var hock := paw + Vector3.UP * 0.96 - sole * 0.36
	var knee := k.limb(k.dark, hip, hock, Vector2(1.40, 1.30), p.get("knee", Vector3(0, -0.1, 1.0)), [0.58, 0.46, 0.28, 0.20, 0.19], INK, 8)
	k.dark.tube([hock, paw - sole * 0.10 + Vector3.UP * 0.12, paw + sole * 0.22], [0.19, 0.20, 0.14], INK, 6)
	var light := Parts.over(knee - hip)
	k.sliver(hip.lerp(knee, 0.26) + light * 0.40, knee + light * 0.20, 0.07, light)
	var shin := Parts.over(hock - knee)
	k.sliver(knee + shin * 0.18, hock + shin * 0.14, 0.046, shin)


## A line through points again at equal steps along it, n + 1 of them.
static func _even(points: Array, n: int) -> Array:
	var path := Knife.curve(points, 4)
	var lengths := [0.0]
	for i in range(1, path.size()):
		lengths.append(float(lengths[i - 1]) + ((path[i] as Vector3) - (path[i - 1] as Vector3)).length())
	var whole: float = lengths[lengths.size() - 1]
	var out := []
	var j := 0
	for i in n + 1:
		var want := whole * i / float(n)
		while j < path.size() - 2 and float(lengths[j + 1]) < want:
			j += 1
		var span := maxf(float(lengths[j + 1]) - float(lengths[j]), 0.0001)
		out.append((path[j] as Vector3).lerp(path[j + 1], clampf((want - float(lengths[j])) / span, 0.0, 1.0)))
	return out


## The scorpion's tail: jointed, each joint swelling and pinched, lit along its back;
## the last joints set with the spines it throws, and the barb hung off the end.
static func _tail(k: Knife, line: Array, spines: float, bristle: float) -> void:
	var n := 9
	var joints := _even(line, n)
	var middle := Vector3.ZERO
	for v: Vector3 in joints:
		middle += v
	middle /= float(joints.size())
	var lit := [1.0, 0.6, 0.0, 0.9, 0.7, 1.0, 0.0, 0.8, 0.6]
	for i in n:
		var a: Vector3 = joints[i]
		var b: Vector3 = joints[i + 1]
		var t := i / float(n - 1)
		var w := lerpf(0.60, 0.32, t)
		var dir := (b - a).normalized()
		var out := dir.cross(Vector3(1, 0, 0)).normalized()
		if out.dot(a.lerp(b, 0.5) - middle) < 0.0:
			out = -out
		# The plate's back is whichever side the light falls on: up, or ahead where it stands.
		var lit_side := Vector3.UP - dir * dir.y
		if lit_side.length() < 0.35:
			lit_side = Vector3.BACK - dir * dir.z
		var plate := Knife.Hide.new([a + dir * 0.02, a.lerp(b, 0.40) + out * w * 0.10, b - dir * 0.04], [Vector2(w * 0.72, w * 0.70), Vector2(w, w * 0.96), Vector2(w * 0.70, w * 0.70)], 0.0, 1, Callable(), lit_side.normalized())
		k.skin(k.dark, plate, 8, INK)
		# The rim where the plate rides over the one before, over its back from flank
		# to flank; the light along it on one flank or the other, never the same twice.
		var s: float = [1.0, -1.0, 1.0, 1.0, -1.0, 1.0, -1.0, -1.0, 1.0][i]
		var reach: float = [1.5, 1.2, 1.6, 0.9, 1.4, 1.6, 1.1, 1.5, 1.3][i]
		k.gouge(plate, Vector2(0.22, -reach), Vector2(0.30, reach * 0.9), lerpf(0.10, 0.08, t), BONE, 0.0, 0.03)
		if float(lit[i]) > 0.0:
			k.gouge(plate, Vector2(0.40, s * 0.42), Vector2(0.40 + 1.30 * float(lit[i]), s * 0.26), lerpf(0.12, 0.09, t), BONE, s * 0.08, 0.03)
		if i in [2, 5]:
			# A notch of old injury in two of the plates.
			k.gouge(plate, Vector2(1.10, 0.20), Vector2(1.50, 0.70), 0.08, BONE, 0.0, 0.03)
	var tip: Vector3 = joints[n]
	var last := (tip - (joints[n - 1] as Vector3)).normalized()
	var under := last.cross(Vector3(1, 0, 0)).normalized()
	if under.dot(tip - middle) > 0.0:
		under = -under
	# The barb: a bulb, then the hook turned in under it, its edge in the enemy's ink.
	var bulb := tip + last * 0.42
	k.dark.tube([tip, bulb, bulb + last * 0.40 + under * 0.14], [0.44, 0.58, 0.34], INK, 8)
	var hook := [bulb + last * 0.40 + under * 0.14, bulb + last * 0.80 + under * 0.56, bulb + last * 0.74 + under * 1.14, bulb + last * 0.40 + under * 1.46]
	k.dark.tube(hook, [0.30, 0.21, 0.11, 0.0], INK, 6)
	k.sliver((hook[1] as Vector3) - under * 0.06 + last * 0.10, (hook[3] as Vector3) + last * 0.05, 0.07, Vector3(0, 0.5, 0.9), TRIM)
	k.sliver(bulb - under * 0.42 + last * 0.02, bulb + last * 0.48 - under * 0.12, 0.11, (-under + Vector3.UP * 0.5).normalized())
	# The spines along the last three joints, standing out of the back and sides.
	var lay := [[6, 0.30, 0.0, 1.00], [6, 0.80, 0.9, 0.82], [7, 0.40, -0.8, 0.94], [7, 0.85, 0.3, 1.06], [8, 0.50, -0.2, 0.88]]
	for c: Array in lay:
		var a: Vector3 = joints[int(c[0])]
		var b: Vector3 = joints[int(c[0]) + 1]
		var dir := (b - a).normalized()
		var out := dir.cross(Vector3(1, 0, 0)).normalized()
		if out.dot(a.lerp(b, 0.5) - middle) < 0.0:
			out = -out
		var root := a.lerp(b, float(c[1]))
		var stand := (out + Vector3(float(c[2]), 0, 0) - dir * 0.25).normalized()
		if spines <= 0.0:
			k.dark.tube([root, root + stand * 0.30], [0.10, 0.04], INK, 4)
			continue
		var long: float = float(c[3]) * bristle * (0.6 if spines < 1.0 else 1.0)
		var end := root + stand * (0.24 + long)
		k.dark.tube([root, root + stand * 0.24, end], [0.16, 0.11, 0.0], INK, 5)
		k.pale.tube([end - stand * 0.26, end + stand * 0.02], [0.06, 0.0], TRIM, 3)


## Where the tail came over from: black streaks fanning to the barb, and the spines
## gone off it ahead, each with its own streak behind.
static func _fan(k: Knife, line: Array, arc: Array) -> void:
	var path := Knife.curve(arc, 3)
	for c: Array in [[0.0, 0.0, 0.24], [0.30, -0.26, 0.15], [-0.34, 0.20, 0.10]]:
		var pts := []
		for v: Vector3 in path:
			pts.append(v + Vector3(float(c[0]), float(c[1]), 0))
		var widths := []
		for i in pts.size():
			widths.append(0.02 + float(c[2]) * pow(i / float(pts.size() - 1), 1.4))
		k.strap(k.dark if float(c[2]) >= 0.2 else k.marks, pts, widths, 0.06, Parts.EYE, INK)
	var from: Vector3 = line[line.size() - 1]
	var ahead := Vector3(0, -0.45, 1.0).normalized()
	for c: Array in [[-0.62, 2.0], [-0.30, 2.8], [0.02, 3.4], [0.34, 2.6], [0.66, 1.8]]:
		var way := ahead.rotated(Vector3.UP, float(c[0])).normalized()
		var at := from + way * float(c[1])
		_spine_at(k, at, way, 1.5)
		var tail_end := at - way * 1.10
		k.strap(k.marks, [tail_end, tail_end.lerp(at, 0.5), at - way * 0.42], [0.0, 0.05, 0.09], 0.04, Parts.EYE, INK)


## One spine: a black thorn thick at the root, its point in the enemy's ink and a
## bone line along it. `size` 1 is 0.6 m.
static func _spine_at(k: Knife, at: Vector3, way: Vector3, size: float) -> void:
	way = way.normalized()
	var root := at - way * 0.30 * size
	var point := at + way * 0.30 * size
	var face := (Vector3.UP - way * way.y).normalized() if absf(way.y) < 0.95 else Vector3.BACK
	k.dark.tube([root - way * 0.04 * size, root + way * 0.12 * size, at, point], [0.07 * size, 0.13 * size, 0.09 * size, 0.0], INK, 6)
	k.pale.tube([at + way * 0.14 * size, point + way * 0.01], [0.05 * size, 0.0], TRIM, 4)
	k.sliver(root + way * 0.10 * size + face * 0.09 * size, at + way * 0.10 * size + face * 0.06 * size, 0.05 * size, face)


## The leap's wake: one black streak from the haunches back along the ground.
static func _streak(k: Knife, path: Array) -> void:
	var pts := Knife.curve(path, 3)
	var n := pts.size()
	var widths := []
	for i in n:
		widths.append(0.46 * pow(1.0 - i / float(n - 1), 1.3) + 0.01)
	k.strap(k.dark, pts, widths, 0.08, Parts.EYE, INK)
	k.sliver((pts[1] as Vector3) + Vector3.UP * 0.20, (pts[n - 3] as Vector3) + Vector3.UP * 0.10, 0.05, Parts.EYE)


## A man's head on it, in the dark: the mane round it and the beard off it, two eyes
## and a mouth too wide, three rows of teeth in it. Gives back [middle, face, up, left].
static func _head(k: Knife, root: Vector3, at: Vector3, look: Vector3, p: Dictionary) -> Array:
	look = look.normalized()
	var jaw: float = p.get("jaw", 0.2)
	var dead: bool = p.get("dead", false)
	var left := Vector3.UP.cross(look)
	if left.length_squared() < 0.09:
		left = Vector3(1, 0, 0)
	left = (left - look * left.dot(look)).normalized()
	var top := look.cross(left)
	# The neck, thick, and the mane on it.
	var nape := at - look * 0.40 + top * 0.10
	var way := (nape - root).normalized()
	var neck := Knife.Hide.new([root - way * 0.10, root.lerp(nape, 0.5), nape], [Vector2(0.66, 0.74), Vector2(0.58, 0.64), Vector2(0.54, 0.58)], 0.0, 2, Callable(), Vector3.UP if absf(way.y) < 0.8 else Vector3.BACK)
	k.skin(k.dark, neck, 9, INK)
	var lie := (-way * 0.8 + Vector3.DOWN * 0.45).normalized()
	k.rags(k.dark, neck, 1.80, [[-1.70, 0.24, 1.10], [-1.00, 0.24, 1.30], [-0.30, 0.22, 1.00], [0.40, 0.24, 1.24], [1.10, 0.22, 1.16], [1.80, 0.24, 0.96]], INK, 0.42, lie)
	k.rags(k.dark, neck, 1.10, [[-2.40, 0.26, 0.90], [-1.40, 0.24, 0.80], [1.30, 0.24, 0.86], [2.30, 0.26, 1.00], [PI, 0.30, 0.84]], FUR, 0.30, (lie + Vector3.DOWN).normalized())
	for c: Array in [[1.70, -0.80, 0.60, -1.30, 0.05], [1.80, 0.20, 0.90, 0.36, 0.06], [1.60, 1.10, 0.70, 1.60, 0.044], [1.40, -1.90, 0.50, -2.30, 0.04]]:
		k.gouge(neck, Vector2(c[0], c[1]), Vector2(c[2], c[3]), float(c[4]), BONE, 0.0, 0.10)
	# The head, a man's: a skull, the face flat in front, the hair over it. Cut at a
	# man's size, then grown about its middle: too big for him.
	var was := []
	for b: Knife.Block in [k.dark, k.pale, k.marks]:
		was.append(b.points.size())
	var hh := Knife.Hide.new([at - look * 0.42 + top * 0.04, at + top * 0.06, at + look * 0.30 - top * 0.04], [Vector2(0.42, 0.48), Vector2(0.50, 0.58), Vector2(0.44, 0.52)], 0.0, 2, Callable(), top)
	k.skin(k.dark, hh, 10, INK)
	k.rags(k.dark, hh, 0.90, [[-1.10, 0.30, 0.56], [-0.20, 0.30, 0.66], [0.70, 0.28, 0.60], [1.50, 0.26, 0.50]], FUR, 0.40, (-look * 0.9 + Vector3.DOWN * 0.3).normalized())
	k.gouge(hh, Vector2(1.40, -0.40), Vector2(0.30, -0.70), 0.05, BONE, 0.0, 0.06)
	var face := at + look * 0.46 - top * 0.06
	# The eyes: two points of bone under a black brow, the left the higher.
	for s: float in [-1.0, 1.0]:
		var eye := face + top * (0.22 if s > 0.0 else 0.17) + left * s * 0.19 - look * 0.06
		var long := 0.04 if dead else 0.10
		k.sliver(eye - left * s * long * 0.5 + top * 0.01, eye + left * s * long * 0.5 - top * 0.02, 0.09 if not dead else 0.03, look)
	# The mouth, ear to ear: the lips wrap back round the cheeks.
	var gape := jaw * 0.46
	var upper := []
	var lower := []
	for i in 11:
		var t := -1.0 + i / 5.0
		var wrap := look * (-0.28 * t * t) + left * (0.44 * t)
		upper.append(face + wrap - top * (0.10 + 0.17 * t * t) + look * 0.02)
		lower.append(face + wrap - top * (0.16 + 0.17 * t * t + gape * (1.0 - 0.55 * t * t)) + look * (0.02 - 0.10 * jaw))
	# The jaw and chin under the mouth, and the beard hung off them.
	var chin: Vector3 = (lower[5] as Vector3) - top * 0.22 - look * 0.10
	k.dark.tube([(lower[1] as Vector3) - look * 0.20 - top * 0.06, (lower[5] as Vector3) - top * 0.12 - look * 0.06, (lower[9] as Vector3) - look * 0.20 - top * 0.06], [0.16, 0.24, 0.16], INK, 7)
	if jaw > 0.05:
		# The black of the mouth between the lips.
		for i in 10:
			k.dark.tri(upper[i], upper[i + 1], lower[i + 1], INK, face - look)
			k.dark.tri(upper[i], lower[i + 1], lower[i], INK, face - look)
	var hangs := (Vector3.DOWN * 0.8 + look * 0.25 - top * 0.2).normalized()
	for c: Array in [[-0.30, 1.00, FUR], [-0.12, 1.30, INK], [0.06, 1.16, FUR], [0.24, 0.90, INK], [0.40, 0.64, FUR], [-0.44, 0.60, INK]]:
		var from := chin + left * float(c[0]) + look * 0.02
		var long: float = c[1]
		var bend := left * float(c[0]) * 0.3
		k.strap(k.dark, [from, from + hangs * long * 0.5 + bend * 0.5, from + hangs * long + bend], [0.18, 0.13, 0.0], 0.06, look, c[2])
	k.sliver(chin + left * 0.18 + hangs * 0.20 + look * 0.10, chin + left * 0.26 + hangs * 0.86 + look * 0.10, 0.06, look)
	k.sliver(chin - left * 0.10 + hangs * 0.30 + look * 0.10, chin - left * 0.16 + hangs * 0.80 + look * 0.10, 0.045, look)
	# Three rows of teeth above, three below, each row set further in, none even.
	var sizes := [0.11, 0.15, 0.09, 0.13, 0.17, 0.10, 0.14, 0.12, 0.16, 0.08, 0.13]
	for row in 3:
		var deep := look * (-0.07 * row) + top * (0.0 if row == 0 else 0.015 * row)
		var shrink := 1.0 - 0.18 * row
		for i in range(row % 2, 11, 1 if row == 0 else 2):
			var tooth: Vector3 = (upper[i] as Vector3) + deep - left * 0.02 * row
			var long: float = float(sizes[(i + row * 3) % 11]) * shrink * (0.5 if jaw < 0.12 and row > 0 else 1.0)
			k.pale.tube([tooth, tooth - top * long + look * 0.02], [0.05 * shrink, 0.0], BONE, 3)
			if jaw > 0.12:
				var fang: Vector3 = (lower[i] as Vector3) + deep + left * 0.02 * row
				k.pale.tube([fang, fang + top * long * 0.86 + look * 0.02], [0.046 * shrink, 0.0], BONE, 3)
	var blocks := [k.dark, k.pale, k.marks]
	for j in 3:
		var b: Knife.Block = blocks[j]
		for i in range(int(was[j]), b.points.size()):
			b.points[i] = at + (b.points[i] - at) * HEAD
	return [at + top * 0.30 * HEAD, look, top, left]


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


## A spine flung: 0.6 m, along +Z, drawn about its middle. The caller turns it
## along its flight and may grow it.
static func spine() -> Knife:
	var k := Knife.new()
	_spine_at(k, Vector3.ZERO, Vector3.BACK, 1.0)
	k.strap(k.marks, [Vector3(0, 0, -0.95), Vector3(0, 0, -0.62), Vector3(0, 0, -0.32)], [0.0, 0.05, 0.10], 0.04, Vector3.UP, INK)
	return k


## Where the spines came down: three to five of them standing in the cobbles, leant
## every way, within 0.9 m, the stones cracked black round each root. `n` picks one
## of PATCHES ways it fell.
static func caltrops(n: int) -> Knife:
	var k := Knife.new()
	var lays := [
		[[0.00, 0.06, 0.20, -0.30, 1.0], [0.52, 0.30, -0.40, 0.10, 0.9], [-0.48, 0.38, 0.30, 0.40, 1.0], [0.20, -0.62, 0.10, -0.50, 0.8]],
		[[0.10, 0.00, -0.30, 0.20, 1.0], [-0.56, -0.20, 0.40, -0.10, 0.9], [0.60, -0.36, -0.20, -0.40, 0.85], [-0.10, 0.62, 0.20, 0.50, 0.95], [0.58, 0.46, -0.50, 0.30, 0.7]],
		[[-0.20, 0.10, 0.30, 0.20, 1.0], [0.46, -0.40, -0.30, -0.30, 1.0], [0.40, 0.56, -0.20, 0.50, 0.8]],
	]
	var lay: Array = lays[n % lays.size()]
	for c: Array in lay:
		var foot := Vector3(float(c[0]), 0.0, float(c[1]))
		var lean := Vector3(float(c[2]), 1.0, float(c[3])).normalized()
		var size: float = c[4]
		# The crack it stands in, flat on the stones, then the thorn out of it.
		var turn := float(c[0]) * 7.0 + float(c[1]) * 3.0
		var crack: Array[Vector3] = []
		for i in 6:
			var a := turn + TAU * i / 6.0
			var r: float = 0.17 * size * float([1.0, 0.55, 1.25, 0.6, 0.9, 0.5][i])
			crack.append(foot + Vector3(cos(a) * r, 0.03, sin(a) * r))
		for i in 6:
			k.marks.tri(foot + Vector3(0, 0.03, 0), crack[i], crack[(i + 1) % 6], INK, foot + Vector3.DOWN)
		_spine_at(k, foot + lean * 0.26 * size, lean, size * 1.15)
	return k



## The flung spine as "manticore_spine" and the patches as "caltrops0".."caltrops2",
## pooled on the street's figures the way the Torchbearer's fires are (street_meshes.gd).
static func pools(into: Figures) -> void:
	if not _mesh_cache.has("manticore_spine"):
		var flat_mat := ShaderMaterial.new()
		flat_mat.shader = FLAT
		flat_mat.set_shader_parameter("tint", Color.WHITE)
		var mats: Array = [into.ink(Color.WHITE, Figures.BONE, RIM), into.ink(Color.WHITE, Figures.INK, RIM * 0.5), flat_mat]
		_mesh_cache["manticore_spine"] = spine().commit(mats)
		for n in PATCHES:
			_mesh_cache["caltrops%d" % n] = caltrops(n).commit(mats)
	into.pool("manticore_spine", _mesh_cache["manticore_spine"] as ArrayMesh, 24)
	for n in PATCHES:
		into.pool("caltrops%d" % n, _mesh_cache["caltrops%d" % n] as ArrayMesh, 16)


static func clear_cache() -> void:
	_mesh_cache.clear()
