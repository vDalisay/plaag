extends RefCounted
## The Mother of Cats, cut as her intro page's portrait: a stooped crone whose skirts are a
## haystack of cats. Under the hood a long bone nose; across her shoulders a great tom; out
## of her black skirts eyes, more of them the nearer she is to pouring, and tails from under
## the hem. Her long arms end in long-nailed hands. When she pours she flings the hem up and
## the cats leap out of it. Right is -X. Vectors are metres from her feet, +Z ahead.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const TRIM := Knife.TRIM
const RIM := 0.10
## Strokes that go where their mark is; none is cut again for a quarter.
const AIMED := {"cock0": false, "rake0": false, "cock1": false, "rake1": false, "fling_tom": false, "tom_past": false}
const SHOWN := ["walk0", "hold1", "spring", "walk2", "spent0", "ward1", "bow0", "rake0"]
## Timed from their own start (figure.gd), so the hem flies up on the drawing the cats come
## out; the Ward's pour (mother_of_cats.gd pose_action), her Barrage (barrage.gd TURNS) and the
## new moves (countryside.md) too.
const BLOWS := ["mark_pour", "recover", "rest", "ward_pour", "ward_poured", "rakes", "rakes_rest", "claw", "claw_rest", "tom", "tom_rest"]
const JOLT := Vector3(1.06, 0.93, 1.06)
const SHAKE := Vector3(1.03, 0.98, 1.03)
const HIT := Vector3(1.08, 0.9, 1.08)
## The Barrage's first rake lands this far in; the second as it ends (barrage.gd).
const RAKE_LANDS := 1.25

## high: her shoulders; flare: the hem flung up (0 down, 1 over her knees); stoop: her back
## bent ahead; twist: the shoulders turned to her left; sway: the skirts swung to her left;
## lump: where the cats under the skirt are; rf, lf: her feet; right, left: her hands, open
## so much (`open`, 0 a fist); cat: the tom on her shoulders crouched (0), sat (1) or arched
## (2); eyes: how many pairs look out of the skirts; burst: cats leaping out of the hem
## (angle to her left, metres out, height); trail: the claw's path drawn behind it.
const POSES := {
	# She shuffles; the skirts rock and the cats under them move.
	"walk0": {"high": 3.40, "stoop": 0.55, "twist": -6, "sway": -0.14, "lump": 0.0, "rf": Vector3(-0.42, 0.12, 0.55), "lf": Vector3(0.42, 0.18, -0.20), "right": Vector3(-1.05, 1.75, 1.05), "left": Vector3(1.10, 1.90, 0.95), "open": 0.35, "cat": 1.0, "eyes": 2, "tails": 0.0},
	"walk1": {"high": 3.52, "stoop": 0.50, "twist": 0, "sway": 0.0, "lump": 0.8, "bob": 0.08, "rf": Vector3(-0.42, 0.12, 0.20), "lf": Vector3(0.42, 0.22, 0.20), "right": Vector3(-1.05, 1.85, 0.95), "left": Vector3(1.10, 1.95, 0.90), "open": 0.35, "cat": 1.1, "eyes": 2, "tails": 0.6},
	"walk2": {"high": 3.40, "stoop": 0.55, "twist": 6, "sway": 0.14, "lump": 1.6, "rf": Vector3(-0.42, 0.18, -0.20), "lf": Vector3(0.42, 0.12, 0.55), "right": Vector3(-1.10, 1.90, 0.95), "left": Vector3(1.05, 1.75, 1.05), "open": 0.35, "cat": 1.0, "eyes": 2, "tails": 1.2},
	"walk3": {"high": 3.52, "stoop": 0.50, "twist": 0, "sway": 0.0, "lump": 2.4, "bob": 0.08, "rf": Vector3(-0.42, 0.22, 0.20), "lf": Vector3(0.42, 0.12, 0.20), "right": Vector3(-1.10, 1.95, 0.90), "left": Vector3(1.05, 1.85, 0.95), "open": 0.35, "cat": 1.1, "eyes": 2, "tails": 1.8},
	"stand": {"high": 3.45, "stoop": 0.50, "lump": 0.4, "rf": Vector3(-0.42, 0.12, 0.30), "lf": Vector3(0.42, 0.12, 0.10), "right": Vector3(-1.00, 1.80, 1.00), "left": Vector3(1.00, 1.80, 1.00), "open": 0.3, "cat": 1.0, "eyes": 2, "tails": 0.9},
	# Coming in, and her taunt: the long hands spread, calling them, every eye open.
	"call0": {"high": 3.60, "stoop": 0.20, "twist": -6, "lump": 1.0, "flare": 0.15, "rf": Vector3(-0.45, 0.12, 0.30), "lf": Vector3(0.45, 0.12, 0.05), "right": Vector3(-2.30, 3.00, 0.80), "left": Vector3(2.30, 3.05, 0.70), "open": 1.0, "cat": 1.6, "eyes": 4, "tails": 0.4},
	"call1": {"high": 3.68, "stoop": 0.10, "twist": 6, "lump": 2.2, "flare": 0.22, "bob": 0.05, "rf": Vector3(-0.45, 0.12, 0.30), "lf": Vector3(0.45, 0.12, 0.05), "right": Vector3(-2.40, 3.20, 0.60), "left": Vector3(2.40, 3.25, 0.55), "open": 1.0, "cat": 2.0, "eyes": 5, "tails": 1.4},
	# The pour: sunk on her heels, the hem gathered in both fists...
	"gather": {"high": 2.95, "stoop": 0.85, "lump": 0.6, "rf": Vector3(-0.50, 0.12, 0.25), "lf": Vector3(0.50, 0.12, 0.05), "right": Vector3(-1.25, 0.85, 1.05), "left": Vector3(1.25, 0.85, 1.00), "open": 0.0, "cat": 0.3, "eyes": 2, "tails": 0.2},
	# ...the hem drawn up in them, the eyes under it opening, the tom rising on her back;
	# then on her toes, every eye open and the tom arched, held shaking.
	"hold0": {"high": 3.40, "stoop": 0.40, "lump": 1.4, "flare": 0.30, "rf": Vector3(-0.50, 0.14, 0.25), "lf": Vector3(0.50, 0.14, 0.05), "right": Vector3(-1.45, 1.70, 1.10), "left": Vector3(1.45, 1.70, 1.05), "open": 0.0, "cat": 1.3, "eyes": 4, "tails": 1.0},
	"hold1": {"high": 3.75, "stoop": 0.15, "lump": 2.6, "flare": 0.45, "bob": 0.10, "rf": Vector3(-0.50, 0.26, 0.25), "lf": Vector3(0.50, 0.26, 0.05), "right": Vector3(-1.60, 2.25, 1.05), "left": Vector3(1.60, 2.25, 1.00), "open": 0.0, "cat": 2.0, "eyes": 6, "tails": 1.6},
	# Poured: the hem flung up over her knees and the cats leaping out of it every way.
	"spring": {"high": 3.80, "stoop": -0.10, "lump": 3.0, "flare": 1.0, "bob": 0.14, "rf": Vector3(-0.55, 0.12, 0.30), "lf": Vector3(0.55, 0.12, 0.00), "right": Vector3(-2.10, 3.40, 0.85), "left": Vector3(2.10, 3.45, 0.80), "open": 1.0, "cat": 2.0, "eyes": 0, "burst": [[0.5, 2.5, 0.35], [2.3, 2.6, 0.15], [-1.7, 2.6, 0.45]]},
	"settle": {"high": 2.75, "stoop": 0.80, "lump": 0.2, "flare": 0.40, "rf": Vector3(-0.55, 0.12, 0.30), "lf": Vector3(0.55, 0.12, 0.00), "right": Vector3(-1.75, 1.05, 1.30), "left": Vector3(1.75, 1.10, 1.25), "open": 0.8, "cat": 0.6, "eyes": 0},
	"drop": {"high": 2.90, "stoop": 0.95, "lump": 0.0, "rf": Vector3(-0.48, 0.12, 0.30), "lf": Vector3(0.48, 0.12, 0.00), "right": Vector3(-0.95, 1.05, 1.15), "left": Vector3(0.95, 1.05, 1.15), "open": 0.6, "cat": 0.5, "eyes": 0, "tails": 0.0},
	# The cost: bent double, the skirts empty and flat, her hands on her knees; heaving.
	"bow0": {"high": 2.70, "stoop": 1.10, "lump": 0.0, "rf": Vector3(-0.48, 0.12, 0.30), "lf": Vector3(0.48, 0.12, 0.00), "right": Vector3(-0.80, 1.10, 0.95), "left": Vector3(0.82, 1.05, 0.95), "open": 0.4, "cat": 0.4, "eyes": 0, "tails": 0.0},
	"bow1": {"high": 2.58, "stoop": 1.22, "lump": 0.0, "rf": Vector3(-0.48, 0.12, 0.30), "lf": Vector3(0.48, 0.12, 0.00), "right": Vector3(-0.82, 1.00, 1.00), "left": Vector3(0.80, 0.98, 1.00), "open": 0.4, "cat": 0.7, "eyes": 1, "tails": 0.0},
	# The same with her shoulders bare, while the tom is out on the field.
	"bare0": {"high": 2.70, "stoop": 1.10, "lump": 0.0, "rf": Vector3(-0.48, 0.12, 0.30), "lf": Vector3(0.48, 0.12, 0.00), "right": Vector3(-0.80, 1.10, 0.95), "left": Vector3(0.82, 1.05, 0.95), "open": 0.4, "cat": -1.0, "eyes": 0, "tails": 0.0},
	"bare1": {"high": 2.58, "stoop": 1.22, "lump": 0.0, "rf": Vector3(-0.48, 0.12, 0.30), "lf": Vector3(0.48, 0.12, 0.00), "right": Vector3(-0.82, 1.00, 1.00), "left": Vector3(0.80, 0.98, 1.00), "open": 0.4, "cat": -1.0, "eyes": 1, "tails": 0.0},
	# Fling the Tom: plucked off her shoulders by the scruff in both hands, spitting and
	# spread; drawn back over her hood, held shaking (two drawings boil); flung, both arms after
	# him (the token leaves from between her hands); bent after him; up again to watch.
	"tom0": {"high": 3.55, "stoop": 0.35, "lump": 1.0, "flare": 0.15, "rf": Vector3(-0.50, 0.12, 0.25), "lf": Vector3(0.50, 0.12, 0.05), "twist": -14, "right": Vector3(-1.45, 4.70, 0.70), "left": Vector3(-0.45, 3.55, 1.30), "open": 0.1, "cat": -1.0, "eyes": 3, "tails": 0.6, "held": [Vector3(-1.30, 3.85, 0.95), Vector3(0.15, 1.0, 0.1), 0.6, 1.3]},
	"tom1": {"high": 3.80, "stoop": 0.0, "twist": -6, "lump": 2.2, "flare": 0.28, "bob": 0.08, "rf": Vector3(-0.50, 0.26, 0.55), "lf": Vector3(0.50, 0.14, -0.25), "right": Vector3(-0.70, 5.20, -0.55), "left": Vector3(0.70, 5.25, -0.60), "open": 0.1, "cat": -1.0, "eyes": 5, "tails": 1.4, "held": [Vector3(0.0, 5.85, -0.90), Vector3(0.0, 0.75, -0.75), 1.0, 1.35]},
	"tom1b": {"high": 3.84, "stoop": -0.04, "twist": 6, "lump": 2.8, "flare": 0.32, "bob": 0.10, "rf": Vector3(-0.50, 0.26, 0.55), "lf": Vector3(0.50, 0.14, -0.25), "right": Vector3(-0.75, 5.25, -0.65), "left": Vector3(0.66, 5.30, -0.65), "open": 0.1, "cat": -1.0, "eyes": 6, "tails": 1.9, "held": [Vector3(-0.05, 5.90, -1.00), Vector3(0.0, 0.75, -0.75), -1.0, 1.35]},
	"fling_tom": {"high": 3.65, "stoop": 0.60, "twist": 22, "lump": 1.6, "flare": 0.45, "bob": 0.06, "rf": Vector3(-0.55, 0.12, -0.25), "lf": Vector3(0.55, 0.28, 0.85), "right": Vector3(-0.20, 4.35, 3.00), "left": Vector3(0.80, 3.75, 2.75), "open": 1.0, "cat": -1.0, "eyes": 2, "tails": 0.8},
	"tom_past": {"high": 2.95, "stoop": 1.10, "lump": 0.6, "flare": 0.30, "rf": Vector3(-0.55, 0.12, -0.25), "lf": Vector3(0.55, 0.12, 0.85), "right": Vector3(-0.75, 1.45, 2.45), "left": Vector3(0.75, 1.40, 2.50), "open": 0.9, "cat": -1.0, "eyes": 1, "tails": 0.4},
	"tom_back": {"high": 3.30, "stoop": 0.70, "lump": 0.4, "rf": Vector3(-0.50, 0.12, 0.10), "lf": Vector3(0.50, 0.12, 0.40), "right": Vector3(-1.10, 2.10, 1.25), "left": Vector3(1.05, 2.00, 1.20), "open": 0.6, "cat": -1.0, "eyes": 1, "tails": 0.2},
	# The Barrage: a long-nailed hand drawn back high over her shoulder and raked down across
	# before her as far as she reaches, the claw grown to the prints' size, then the other
	# (the owner's eye: an arm across her, small against prints 2.9 m apart).
	"cock0": {"high": 3.70, "stoop": 0.15, "twist": -40, "lump": 1.8, "flare": 0.2, "rf": Vector3(-0.55, 0.12, -0.25), "lf": Vector3(0.50, 0.14, 0.55), "right": Vector3(-2.05, 4.75, -0.75), "left": Vector3(1.40, 2.10, 1.10), "open": 1.0, "claw": 1.7, "cat": 1.8, "eyes": 4, "tails": 1.0},
	"rake0": {"high": 2.95, "stoop": 1.05, "twist": 40, "lump": 2.8, "flare": 0.40, "bob": 0.0, "rf": Vector3(-0.55, 0.12, -0.25), "lf": Vector3(0.60, 0.12, 0.95), "right": Vector3(2.10, 0.55, 3.30), "left": Vector3(1.60, 2.00, -0.40), "open": 1.0, "claw": 1.7, "cat": 1.6, "eyes": 3, "tails": 0.4, "trail": [Vector3(-2.40, 4.90, -0.2), Vector3(-3.30, 2.40, 2.40), Vector3(0.40, 0.60, 4.60)]},
	"cock1": {"high": 3.70, "stoop": 0.15, "twist": 40, "lump": 0.9, "flare": 0.2, "rf": Vector3(-0.50, 0.14, 0.55), "lf": Vector3(0.55, 0.12, -0.25), "right": Vector3(-1.40, 2.10, 1.10), "left": Vector3(2.05, 4.75, -0.75), "open": 1.0, "claw": 1.7, "cat": 1.8, "eyes": 4, "tails": 1.6},
	"rake1": {"high": 2.95, "stoop": 1.05, "twist": -40, "lump": 0.2, "flare": 0.40, "rf": Vector3(-0.60, 0.12, 0.95), "lf": Vector3(0.55, 0.12, -0.25), "right": Vector3(-1.60, 2.00, -0.40), "left": Vector3(-2.10, 0.55, 3.30), "open": 1.0, "claw": 1.7, "cat": 1.6, "eyes": 3, "tails": 0.8, "trail": [Vector3(2.40, 4.90, -0.2), Vector3(3.30, 2.40, 2.40), Vector3(-0.40, 0.60, 4.60)]},
	# Her Ward: the hands raised over her skirts, the skirts heaving, every eye open.
	"ward0": {"high": 3.70, "stoop": 0.10, "twist": -8, "lump": 0.6, "flare": 0.25, "rf": Vector3(-0.50, 0.12, 0.25), "lf": Vector3(0.50, 0.12, 0.05), "right": Vector3(-1.70, 4.20, 0.70), "left": Vector3(1.70, 4.25, 0.65), "open": 1.0, "cat": 2.0, "eyes": 6, "tails": 0.5},
	"ward1": {"high": 3.78, "stoop": 0.05, "twist": 8, "lump": 2.0, "flare": 0.32, "bob": 0.05, "rf": Vector3(-0.50, 0.12, 0.25), "lf": Vector3(0.50, 0.12, 0.05), "right": Vector3(-1.80, 4.35, 0.60), "left": Vector3(1.80, 4.40, 0.55), "open": 1.0, "cat": 1.7, "eyes": 5, "tails": 1.5},
	# Spent: sunk in her skirts on the ground, her head on her hands.
	"spent0": {"high": 2.05, "stoop": 0.95, "lump": 0.2, "flare": 0.10, "wide": 1.25, "rf": Vector3(-0.50, 0.10, 0.55), "lf": Vector3(0.50, 0.10, 0.50), "right": Vector3(-0.55, 1.70, 1.25), "left": Vector3(0.55, 1.70, 1.25), "open": 0.3, "cat": 0.3, "eyes": 1, "tails": 0.2},
	"spent1": {"high": 1.92, "stoop": 1.05, "lump": 0.9, "flare": 0.10, "wide": 1.25, "rf": Vector3(-0.50, 0.10, 0.55), "lf": Vector3(0.50, 0.10, 0.50), "right": Vector3(-0.50, 1.55, 1.25), "left": Vector3(0.52, 1.55, 1.25), "open": 0.3, "cat": 0.5, "eyes": 0, "tails": 0.8},
	"flinch": {"high": 3.70, "stoop": -0.30, "twist": 16, "lump": 1.2, "flare": 0.15, "rf": Vector3(-0.45, 0.12, 0.40), "lf": Vector3(0.45, 0.16, -0.25), "right": Vector3(-1.60, 3.30, 0.10), "left": Vector3(1.50, 3.00, 0.40), "open": 1.0, "cat": 2.0, "eyes": 3, "tails": 1.0},
	# She is struck back, the tom leaps off her; to her knees in her skirts; face down.
	"fall0": {"high": 3.75, "stoop": -0.40, "twist": 14, "lump": 2.0, "flare": 0.30, "rf": Vector3(-0.45, 0.12, 0.40), "lf": Vector3(0.45, 0.16, -0.25), "right": Vector3(-1.90, 3.60, -0.10), "left": Vector3(1.80, 3.40, 0.10), "open": 1.0, "cat": -1.0, "eyes": 2},
	"kneel": {"high": 2.30, "stoop": 0.60, "lump": 0.4, "flare": 0.05, "wide": 1.2, "rf": Vector3(-0.50, 0.10, 0.50), "lf": Vector3(0.50, 0.10, 0.45), "right": Vector3(-1.10, 1.30, 0.80), "left": Vector3(1.10, 1.30, 0.80), "open": 0.6, "cat": -1.0, "eyes": 1, "tails": 0.4},
	"collapse": {"high": 1.55, "stoop": 1.25, "lump": 0.0, "wide": 1.3, "rf": Vector3(-0.50, 0.10, 0.50), "lf": Vector3(0.50, 0.10, 0.45), "right": Vector3(-1.30, 0.25, 1.55), "left": Vector3(1.30, 0.25, 1.50), "open": 0.7, "cat": -1.0, "eyes": 0, "tails": 0.0},
	"fallen": {"high": 0.85, "stoop": 1.70, "lump": 0.0, "wide": 1.4, "rf": Vector3(-0.50, 0.10, 0.50), "lf": Vector3(0.50, 0.10, 0.45), "right": Vector3(-1.45, 0.18, 2.10), "left": Vector3(1.40, 0.18, 2.05), "open": 0.9, "cat": -1.0, "eyes": 0, "tails": 0.0},
	# Half eaten on her feast (feast.gd): sunk over her skirts as she fell, opened.
	"half_eaten": {"remains": "fallen"},
}


static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var beat := floori(clock * 12.0)
	var n := floori(since * 12.0)
	match action:
		"walk", "walk_in":
			var i := posmod(beat / 3, 4) if stride > 0.12 else 1
			return ["walk%d" % i, 0.0, 1.0, 0.0, 0.0, Vector3(1.03, 0.96, 1.03) if beat % 3 == 0 and i % 2 == 0 and stride > 0.12 else Vector3.ONE]
		"entrance":
			if t < 0.14:
				return ["stand", 0.0, 0.6]
			if t < 0.22:
				return ["gather", 0.0, 0.6]
			if t < 0.88:
				return ["call%d" % posmod(beat / 4, 2), 0.0, 0.5, 0.0, 0.0, JOLT if t < 0.27 else Vector3.ONE]
			return ["stand", 0.0, 0.5]
		"taunt":
			return ["call%d" % posmod(beat / 3, 2), 0.0, 0.6, 0.0, 0.0, JOLT if t < 0.05 else Vector3.ONE]
		"rage":
			return ["hold1", 0.0, 0.8, 0.0, 0.0, SHAKE if beat % 2 == 0 else Vector3.ONE]
		"mark_pour", "ward_pour":
			# The pour's tell, and the Ward's.
			return _tell(t, since)
		"tom":
			return _tom(t, since)
		"claw":
			# The claw drawn back over her shoulder (the Barrage's), held shaking to its end.
			if n == 0:
				return ["gather", 0.0, 1.0, 0.0, 0.0, JOLT]
			if n < 4:
				return ["hold0", 0.0, 1.0, 0.0, 0.0, JOLT if n == 1 else Vector3.ONE]
			return ["cock0", 0.0, 1.0, 0.0, 0.0, JOLT if n == 4 else (SHAKE if n % 2 == 0 and _left(t, since) < 0.45 else Vector3.ONE)]
		"claw_rest":
			# Raked down across on the drawing the arc bites, past, and the cost.
			if n < 2:
				return ["rake0", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
			if n < 4:
				return ["settle", 0.0, 0.8]
			if _left(t, since) < 0.17:
				return ["stand", 0.0, 0.6]
			return ["bow%d" % posmod((n - 4) / 4, 2), 0.0, 0.5]
		"recover":
			return _poured(t, since, true)
		"ward_poured":
			if n < 4:
				return _poured(t, since, false)
			return ["ward%d" % posmod(beat / 5, 2), 0.0, 0.5]
		"tom_rest":
			# He lands as it begins and runs home to her shoulders by its first second
			# (mother_of_cats.gd fly): bent winded with her shoulders bare until he is back.
			if n == 0:
				return ["tom_back", 0.0, 0.6]
			if _left(t, since) < 0.17:
				return ["stand", 0.0, 0.6]
			if n < 12:
				return ["bare%d" % posmod((n - 1) / 4, 2), 0.0, 0.5]
			return ["bow%d" % posmod((n - 1) / 4, 2), 0.0, 0.5, 0.0, 0.0, JOLT if n == 12 else Vector3.ONE]
		"rest":
			# Six of hers live and she pours none: winded, not still.
			if n == 0:
				return ["drop", 0.0, 0.6]
			if _left(t, since) < 0.17:
				return ["stand", 0.0, 0.6]
			return ["bow%d" % posmod((n - 1) / 4, 2), 0.0, 0.5]
		"rakes":
			return _rakes(t, since)
		"rakes_rest":
			# The second rake lands as her Barrage ends: on this drawing, past, and the cost.
			if n < 2:
				return ["rake1", 0.0, 1.0, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
			if n < 4:
				return ["settle", 0.0, 0.8]
			if _left(t, since) < 0.17:
				return ["stand", 0.0, 0.6]
			return ["bow%d" % posmod((n - 4) / 4, 2), 0.0, 0.5]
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
		"half_eaten":
			return ["half_eaten", 0.0, 0.45]
	return ["walk%d" % posmod(beat / 3, 4), 0.0, 1.0]


## What is left of a blow (BLOWS), read back from its exact phase and the drawing's middle.
static func _left(t: float, since: float) -> float:
	return (since - 1.0 / 24.0) / maxf(t, 0.001) - since


## The pour's tell (1.05 s; 1.00 s in a Ward): sunk on her heels with the hem in her fists,
## then the hem drawn up and the eyes opening, then on her toes, every eye open, the tom
## arched, held shaking until the ring closes. It opens on the gather.
static func _tell(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["gather", 0.0, 0.8, 0.0, 0.0, JOLT]
	var left := _left(t, since)
	if left < 0.42:
		return ["hold1", 0.0, 0.8, 0.0, 0.0, JOLT if left > 0.34 else (SHAKE if n % 2 == 0 else Vector3.ONE)]
	if left < 0.75:
		return ["hold0", 0.0, 0.8, 0.0, 0.0, JOLT if left > 0.67 else Vector3.ONE]
	return ["gather", 0.0, 0.8, 0.0, 0.0, SHAKE if n % 3 == 0 else Vector3.ONE]


## Fling the Tom (`tom`, 1.5 s; he leaves her hands at 0.55 of it, mother_of_cats.gd
## TOM_RELEASE, from between the hands of the drawing then on): plucked off her shoulders,
## drawn back over her hood and held shaking, flung, bent after him, up to watch him land.
static func _tom(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["tom0", 0.0, 1.0, 0.0, 0.0, JOLT]
	var whole := since + _left(t, since)
	var flung := floori(whole * 0.55 * 12.0 + 0.0001)
	if n >= flung:
		var after := n - flung
		if after < 2:
			return ["fling_tom", 0.0, 1.0, 0.0, 0.0, HIT if after == 0 else Vector3.ONE]
		if after < 5:
			return ["tom_past", 0.0, 1.0]
		return ["tom_back", 0.0, 0.8]
	if n * 9 < flung * 4:
		return ["tom0", 0.0, 1.0]
	var first := (n - 1) * 9 < flung * 4
	return ["tom1" if n % 2 == 0 or first else "tom1b", 0.0, 1.0, 0.0, 0.0, JOLT if first else (SHAKE if n % 2 == 1 else Vector3.ONE)]


## Poured (`recover`, 1.45 s, open): the cats come out of her on the first drawing, as they
## do in the world; she comes down past her heels, bent double heaving, and up at the last.
static func _poured(t: float, since: float, rest: bool) -> Array:
	var n := floori(since * 12.0)
	if n < 2:
		return ["spring", 0.0, 0.8, 0.0, 0.0, HIT if n == 0 else Vector3.ONE]
	if n < 4:
		return ["settle", 0.0, 0.8, 0.0, 0.0, Vector3(1.05, 0.92, 1.05) if n == 2 else Vector3.ONE]
	if not rest:
		return ["drop", 0.0, 0.6]
	if n < 5:
		return ["drop", 0.0, 0.6]
	if _left(t, since) < 0.17:
		return ["stand", 0.0, 0.6]
	return ["bow%d" % posmod((n - 5) / 4, 2), 0.0, 0.5]


## Her Barrage (`rakes`, 2.2 s): the hem gathered, the right claw drawn back over her
## shoulder, held shaking, raked down as the first prints land (1.25 s); the left drawn back
## at once and held shaking until the second land as it ends (`rakes_rest` strikes).
static func _rakes(t: float, since: float) -> Array:
	var n := floori(since * 12.0)
	if n == 0:
		return ["gather", 0.0, 1.0, 0.0, 0.0, JOLT]
	if since < 0.5:
		return ["hold0", 0.0, 1.0, 0.0, 0.0, JOLT if n == 1 else Vector3.ONE]
	if since < RAKE_LANDS:
		return ["cock0", 0.0, 1.0, 0.0, 0.0, JOLT if since < 0.5 + 1.0 / 12.0 else (SHAKE if n % 2 == 0 and since > 0.85 else Vector3.ONE)]
	if since < RAKE_LANDS + 2.0 / 12.0:
		return ["rake0", 0.0, 1.0, 0.0, 0.0, HIT if since < RAKE_LANDS + 1.0 / 12.0 else Vector3.ONE]
	var left := _left(t, since)
	return ["cock1", 0.0, 1.0, 0.0, 0.0, JOLT if since < RAKE_LANDS + 3.0 / 12.0 else (SHAKE if n % 2 == 0 and left < 0.4 else Vector3.ONE)]


## Where the Colony bit her: [u, a, half along, half round, depth] (knife.gd gnaw).
## All three in the dome of her skirts, where the page sees it; the hem stays whole.
const BITES := [[1.25, 0.1, 0.34, 0.28, 0.4], [1.05, -0.95, 0.24, 0.16, 0.5], [1.05, 1.05, 0.24, 0.16, 0.5]]


static func cut(name: String, _quarter := 0) -> Knife:
	var p: Dictionary = POSES[name]
	# What is left of her: the drawing she fell in, eaten.
	if p.has("remains"):
		p = (POSES[p.remains] as Dictionary).merged({"gnawed": true}, true)
	var gnawed: bool = p.get("gnawed", false)
	var k := Knife.new()
	var high: float = p.high + float(p.get("bob", 0.0))
	var flare: float = p.get("flare", 0.0)
	var stoop: float = p.stoop
	var sway: float = p.get("sway", 0.0)
	var wide: float = p.get("wide", 1.0)
	var lump: float = p.get("lump", 0.0)
	var hem := maxf(0.12, 0.14 + 0.95 * flare * minf(1.0, high / 2.0))
	var pts := [Vector3(sway * 0.5, hem, -0.04), Vector3(sway * 0.3, maxf(hem + 0.3, high * 0.30), -0.08), Vector3(sway * 0.1, high * 0.52, -0.12),
		Vector3(0, high * 0.70, -0.04 + stoop * 0.22), Vector3(0.04, high * 0.86, stoop * 0.58), Vector3(0.10, high, stoop * 0.95)]
	var h := Knife.Hide.new(pts,
		[Vector2((1.42 + 1.05 * flare) * wide, (1.20 + 0.85 * flare) * wide), Vector2((1.50 + 0.30 * flare) * wide, 1.18 * wide), Vector2(1.36, 1.02), Vector2(1.08, 0.84), Vector2(0.98, 0.78), Vector2(0.62, 0.55)],
		deg_to_rad(float(p.get("twist", 0.0))), 3,
		# The cats under her skirts: lumps that move round her between drawings.
		func(u: float, a: float) -> float: return 1.0 + clampf(1.0 - u / 1.8, 0.0, 1.0) * (0.11 * maxf(0.0, cos(a * 3.0 + lump)) + 0.05 * cos(a * 7.0 + lump * 2.3)))
	if gnawed:
		k.gnaw(h, BITES)
	k.skin(k.dark, h, 18 if not gnawed else 22, INK)
	# The torn hem.
	k.rags(k.dark, h, 0.02, [[0.2, 0.22, 0.34], [-0.9, 0.18, 0.42], [1.3, 0.26, 0.30], [2.2, 0.20, 0.48], [-2.0, 0.24, 0.36], [3.0, 0.22, 0.40], [-2.8, 0.18, 0.30]], INK, 0.35)
	# Two little feet under it.
	for s: int in 2:
		var foot: Vector3 = p.rf if s == 0 else p.lf
		k.dark.tube([foot + Vector3(0, 0.12, -0.24), foot, foot + Vector3(0, -0.04, 0.38)], [0.17, 0.19, 0.08], INK, 6)
	# Her shawl's edges, lit: a band crossing the skirt and the light down her lit side.
	_band(k, h, 2.75, 3.35, 0.13)
	for c: Array in [[0.15, 1.05, 1.25, 1.35, 0.075], [3.85, -0.80, 2.40, -1.20, 0.09], [3.30, 3.45, 1.95, 2.25, 0.085], [1.6, 0.6, 0.6, 0.9, 0.055]]:
		if not gnawed or Knife.clear_of(BITES, c):
			k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 0.14)
	if gnawed:
		k.wounds(h, BITES, 3, 0.06)
	_eyes(k, h, int(p.get("eyes", 0)))
	_tails(k, h, float(p.get("tails", -1.0)))
	_hood(k, h.middle(5.0) + Vector3(0.12, 0.14, 0.40), stoop)
	_arms(k, h, p)
	var cat: float = p.get("cat", 1.0)
	if cat >= 0.0:
		_cat(k, h.at(4.15, -2.05), cat)
	if p.has("burst"):
		for c: Array in p.burst:
			var a := float(c[0])
			var way := Vector3(sin(a), 0.0, cos(a))
			_leaper(k, Vector3(0, 0.25 + float(c[2]), 0) + way * float(c[1]), way, 1.3)
	if p.has("held"):
		# The tom in her hands: by the scruff, spread and spitting.
		var held: Array = p.held
		spread_tom(k, held[0], held[1], Vector3(0, 0.59, 0.81), float(held[3]), float(held[2]))
	if p.has("trail"):
		# The nails' path, raked behind them: four strokes as far apart as her nails, the
		# outer lit, so that the rake is as wide as the prints it leaves.
		var path: Array = p.trail
		var across := ((path[2] as Vector3) - (path[0] as Vector3)).cross(Vector3(0, 0.59, 0.81)).normalized()
		for c: Array in [[-0.27, 0.0, 0.13], [-0.09, 0.08, 0.12], [0.09, 0.18, 0.10], [0.27, 0.30, 0.08]]:
			var off := across * float(c[0])
			var from: Vector3 = (path[0] as Vector3).lerp(path[1], float(c[1]))
			k.dark.tube([from + off * 0.6, (path[1] as Vector3) + off, ((path[1] as Vector3).lerp(path[2], 0.6)) + off * 1.1, (path[2] as Vector3) + off * 1.2], [0.01, float(c[2]), float(c[2]) * 0.8, 0.012], INK, 4)
		k.sliver((path[1] as Vector3) - across * 0.36, (path[1] as Vector3).lerp(path[2], 0.55) - across * 0.40, 0.045, Vector3(0, 0.59, 0.81))
	return k


## The tom spread, as she holds him up by the scruff and as he flies (token_meshes.gd `tom`):
## his legs out four ways with their claws out in bone, his back bristling, his head up and
## spitting, ears flat, the tail lashing (`lash`, -1 to 1). Cut across `face` with his head
## up `up`; `size` 1 is as he sits on her shoulders.
static func spread_tom(k: Knife, at: Vector3, up: Vector3, face: Vector3, size: float, lash: float) -> void:
	face = face.normalized()
	up = (up - face * up.dot(face)).normalized()
	var side := up.cross(face).normalized()
	var s := size
	k.dark.tube([at - up * 0.52 * s, at - up * 0.18 * s + face * 0.06 * s, at + up * 0.22 * s + face * 0.06 * s, at + up * 0.46 * s], [0.30 * s, 0.44 * s, 0.42 * s, 0.30 * s], INK, 10)
	var head := at + up * 0.76 * s + face * 0.12 * s
	k.dark.tube([head - up * 0.22 * s, head + face * 0.08 * s, head + up * 0.20 * s], [0.22 * s, 0.37 * s, 0.25 * s], INK, 9)
	for e: float in [-1.0, 1.0]:
		# Ears laid flat out to the sides, in the far ink.
		var ear := head + side * e * 0.22 * s + up * 0.12 * s
		k.dark.tube([ear, ear + (side * e * 0.95 + up * 0.30).normalized() * 0.20 * s, ear + (side * e * 0.95 + up * 0.25 - face * 0.2).normalized() * 0.40 * s], [0.17 * s, 0.13 * s, 0.008], Knife.INK_FAR, 5)
		# Fore legs out and up, hind legs out and down, claws out.
		for leg: Array in [[0.30, 0.27, Vector3(0.85, 0.50, 0.0), 0.62, 0.15], [-0.36, 0.25, Vector3(0.80, -0.62, 0.0), 0.68, 0.19]]:
			var root := at + up * float(leg[0]) * s + side * e * float(leg[1]) * s
			var lv: Vector3 = leg[2]
			var way := (side * e * lv.x + up * lv.y).normalized()
			var paw := root + way * float(leg[3]) * s
			k.dark.tube([root, root.lerp(paw, 0.5) + face * 0.06 * s - up * 0.04 * s, paw], [float(leg[4]) * s, float(leg[4]) * 0.72 * s, 0.10 * s], INK, 6)
			for i in 3:
				var fan := (way + side * e * (i - 1) * 0.35 + up * (i - 1) * 0.25 * e).normalized()
				var tip := paw + fan * 0.20 * s
				k.pale.tube([paw + fan * 0.06 * s, tip, tip - way * 0.06 * s + face * 0.04 * s], [0.035 * s, 0.025 * s, 0.003], BONE, 4)
	# The tail lashing out under him.
	var root := at - up * 0.50 * s
	k.whip(k.dark, [root, root - up * 0.35 * s + side * 0.25 * lash * s, root - up * 0.70 * s - side * 0.10 * lash * s, root - up * 0.92 * s + side * 0.42 * lash * s], 0.13 * s, 0.05 * s, INK)
	# Spitting: the slits in the enemy's ink, the mouth open on two bone fangs.
	k.slits(head + face * 0.36 * s + up * 0.07 * s, face, side, 0.085 * s, 0.22 * s, TRIM, 0.55)
	for e: float in [-1.0, 1.0]:
		k.pale.tube([head + face * 0.38 * s - up * 0.10 * s + side * e * 0.07 * s, head + face * 0.42 * s - up * 0.25 * s + side * e * 0.04 * s], [0.045 * s, 0.003], BONE, 4)
	# His fur on end along his lit side, and the light down his flank.
	k.sliver(at + up * 0.40 * s - side * 0.36 * s + face * 0.12 * s, at - up * 0.32 * s - side * 0.40 * s + face * 0.12 * s, 0.075 * s, face)
	for c: Array in [[0.30, 0.42], [0.05, 0.47], [-0.20, 0.45]]:
		var base := at + up * float(c[0]) * s - side * float(c[1]) * s
		k.dark.tube([base, base - side * 0.20 * s + up * 0.06 * s], [0.07 * s, 0.006], INK, 4)


## The tom as he flies (token_meshes.gd `tom`, at 1.6 times): spread to the page.
static func thrown_tom(k: Knife) -> void:
	spread_tom(k, Vector3.ZERO, Vector3.UP, Vector3(0, 0.59, 0.81), 1.0, 1.0)


## The tom running home across the field to her, cut along +Z (his own ahead) and turned by
## the token's yaw: legs under him (`stretch` 0) or flung out fore and aft (1), tail up.
static func running_tom(k: Knife, stretch: float) -> void:
	var s := 1.1
	var eye := Vector3(0, 0.59, 0.81)
	var lift := 0.55 + 0.10 * stretch
	var hind := Vector3(0, lift, -0.50 * s)
	var chest := Vector3(0, lift + 0.06, 0.30 * s)
	var head := Vector3(0, lift + 0.24, 0.66 * s)
	k.dark.tube([hind - Vector3(0, 0, 0.12) * s, hind, (hind + chest) * 0.5 + Vector3.UP * (0.10 - 0.08 * stretch), chest, chest + Vector3(0, 0.05, 0.14) * s], [0.26 * s, 0.32 * s, 0.30 * s, 0.32 * s, 0.24 * s], INK, 9)
	k.dark.tube([head - Vector3(0, 0.06, 0.18) * s, head, head + Vector3(0, -0.04, 0.20) * s], [0.22 * s, 0.30 * s, 0.14 * s], INK, 8)
	for e: float in [-1.0, 1.0]:
		var ear := head + Vector3(0.15 * e, 0.16, -0.04) * s
		k.dark.tube([ear, ear + Vector3(0.10 * e, 0.10, -0.24) * s], [0.13 * s, 0.006], Knife.INK_FAR, 5)
		# Fore legs reaching on, hind legs driving back; gathered under him between.
		var fore := chest + Vector3(0.16 * e, -0.10, 0.0) * s
		var fore_to := fore + Vector3(0.04 * e, -lift + 0.12, lerpf(0.10, 0.62, stretch) + 0.10 * e * (1.0 - stretch)) * s
		k.dark.tube([fore, fore.lerp(fore_to, 0.5) + Vector3(0, 0, 0.06) * s, fore_to], [0.12 * s, 0.09 * s, 0.07 * s], INK, 5)
		var back := hind + Vector3(0.18 * e, -0.06, 0.0) * s
		var back_to := back + Vector3(0.04 * e, -lift + 0.10, lerpf(0.30, -0.66, stretch) - 0.10 * e * (1.0 - stretch)) * s
		k.dark.tube([back, back.lerp(back_to, 0.4) + Vector3(0, 0.12, -0.10) * s, back_to], [0.16 * s, 0.10 * s, 0.07 * s], INK, 5)
	k.whip(k.dark, [hind, hind + Vector3(0.0, 0.30, -0.30) * s, hind + Vector3(0.12, 0.70, -0.40) * s, hind + Vector3(0.30, 0.86, -0.20) * s], 0.12 * s, 0.05 * s, INK)
	k.sliver(hind + Vector3(-0.22, 0.20, 0.0) * s, chest + Vector3(-0.22, 0.24, 0.0) * s, 0.07 * s, (eye + Vector3.LEFT * 0.4).normalized())
	k.slits(head + Vector3(0, 0.04, 0.22) * s, Vector3(0, 0.3, 1).normalized(), Vector3.RIGHT, 0.08 * s, 0.17 * s, TRIM, 0.5)


## A band of her shawl crossing the skirts, lit.
static func _band(k: Knife, h: Knife.Hide, start: float, end: float, wide: float) -> void:
	var last := []
	for i in 23:
		var a := TAU * i / 22.0 - 1.74
		var u := lerpf(start, end, 0.5 - 0.5 * cos(a + 1.74))
		var v := wide * (0.78 + 0.21 * sin(a * 3.0))
		var ring := [h.at(u, a, 0.05), h.at(u + v, a, 0.05)]
		if i:
			k.marks.quad(last[0], last[1], ring[1], ring[0], BONE, h.middle(u))
		last = ring


## Eyes looking out of the skirts in the enemy's ink, the first pairs low and to the front.
static func _eyes(k: Knife, h: Knife.Hide, count: int) -> void:
	var at := [[0.75, 0.30, 0.34], [1.05, -0.80, 0.28], [0.60, 1.20, 0.30], [1.55, 0.10, 0.24], [0.85, -1.60, 0.29], [1.35, 2.05, 0.25]]
	for i in mini(count, at.size()):
		var c: Array = at[i]
		var spot := h.at(float(c[0]), float(c[1]), 0.06)
		var out := h.out(float(c[0]), float(c[1]))
		k.slits(spot, out, Vector3.UP.cross(out).normalized(), 0.09, float(c[2]), TRIM, 0.45)


## Tails out from under the hem, flicking.
static func _tails(k: Knife, h: Knife.Hide, flick: float) -> void:
	if flick < 0.0:
		return
	for c: Array in [[2.5, 0.9], [-2.3, 0.7], [1.2, 0.6]]:
		var a := float(c[0])
		var root := h.at(0.05, a, -0.1)
		root.y = 0.12
		var out := Vector3(sin(a), 0.0, cos(a))
		var side := out.cross(Vector3.UP)
		var bend := sin(flick * 2.0 + a) * 0.45
		k.whip(k.dark, [root, root + out * 0.45 * float(c[1]) + Vector3.UP * 0.05, root + out * 0.85 * float(c[1]) + side * bend * 0.5 + Vector3.UP * 0.2, root + out * 1.0 * float(c[1]) + side * bend + Vector3.UP * 0.42], 0.11, 0.03, INK)


## Her hood, sunk ahead, its lit edge, and the long bone nose out of it.
static func _hood(k: Knife, at: Vector3, stoop: float) -> void:
	var b := Basis(Vector3.RIGHT, -0.55 + stoop * 0.55) * Basis(Vector3.BACK, -0.21)
	k.dark.tube([at - b.y * 0.55, at, at + b.y * 0.48, at + b * Vector3(-0.02, 0.82, -0.16), at + b * Vector3(-0.19, 1.0, -0.31)], [0.60, 0.70, 0.62, 0.36, 0.06], INK, 12)
	var edge := []
	for v: Vector3 in [Vector3(-0.60, -0.17, 0.34), Vector3(-0.46, 0.25, 0.52), Vector3(-0.14, 0.60, 0.55), Vector3(0.22, 0.58, 0.51), Vector3(0.49, 0.29, 0.48), Vector3(0.64, -0.27, 0.26)]:
		edge.append(at + b * v)
	k.strap(k.pale, edge, [0.03, 0.12, 0.16, 0.14, 0.07, 0.02], 0.12, b.z, BONE)
	var mid := at + b.z * 0.62
	# A long hooked nose and a chin under it, catching the light; two slits.
	k.pale.tube([mid + b.y * 0.12, mid + b.z * 0.30 - b.y * 0.08, mid + b.z * 0.40 - b.y * 0.30], [0.08, 0.09, 0.015], LINEN, 6)
	k.sliver(mid - b.y * 0.42 + b.z * 0.10, mid - b.y * 0.36 + b.z * 0.28 + b.x * 0.12, 0.06, b.z)
	k.slits(mid + b.y * 0.22 + b.z * 0.05, b.z, b.x, 0.10, 0.12, BONE, 0.4)


## Long thin arms out of wide black sleeves, the hands long-nailed.
static func _arms(k: Knife, h: Knife.Hide, p: Dictionary) -> void:
	var f := h.turn(4.7)
	for s: int in 2:
		var side := -1.0 if s == 0 else 1.0
		var to: Vector3 = p.right if s == 0 else p.left
		var from := h.at(4.75, side * PI * 0.5, -0.12)
		var bend := (f.x * side + Vector3.DOWN * 0.7 - f.z * 0.3).normalized()
		if to.y > from.y:
			bend = (f.x * side * 1.2 + Vector3.DOWN * 0.3).normalized()
		var reach := (to - from).length()
		var arm := maxf(1.3, reach * 0.56)
		if s == 0 and p.get("gnawed", false):
			# Her right arm, out before her, picked to the bone, the long fingers too.
			k.picked(from, Knife.joint(from, to, arm, arm, bend), to, 0.24, 0.075, Vector3.UP)
			continue
		var elbow := k.limb(k.dark, from, to, Vector2(arm, arm), bend, [0.24, 0.24, 0.22, 0.30, 0.34], INK, 7)
		var way := (to - elbow).normalized()
		var lit := Vector3.UP - way * way.y
		lit = lit.normalized() if lit.length_squared() > 0.02 else Vector3.BACK
		k.sliver(from.lerp(elbow, 0.25) + lit * 0.2, elbow + lit * 0.2, 0.055, lit)
		# The sleeve's ragged mouth, and the thin wrist out of it.
		k.dark.tube([to - way * 0.42, to - way * 0.22], [0.36, 0.20], INK, 7)
		_claw(k, to - way * 0.18, way, lit, float(p.get("claw", 1.15)), float(p.get("open", 0.4)), side)


## A long hand with long hooked nails; `open` 0 a fist, 1 spread wide.
static func _claw(k: Knife, at: Vector3, along: Vector3, back: Vector3, size: float, open: float, side: float) -> void:
	along = along.normalized()
	back = (back - along * back.dot(along)).normalized()
	var across := along.cross(back) * side
	var curl := 1.0 - open
	k.strap(k.dark, [at - along * 0.10 * size, at + along * 0.14 * size, at + along * 0.36 * size], [0.13 * size, 0.22 * size, 0.21 * size], 0.20 * size, back, INK)
	for i in 4:
		var s := (i - 1.5) / 1.5
		var root := at + along * 0.34 * size + across * s * 0.17 * size
		var long: float = [0.62, 0.74, 0.70, 0.52][i] * size
		var way := (along + across * s * (0.15 + 0.5 * open)).normalized()
		var mid := root + (way * cos(curl * 1.0) - back * sin(curl * 1.0)) * long * 0.5
		var tip := mid + (way * cos(curl * 2.2) - back * sin(curl * 2.2)) * long * 0.5
		var hook := tip + (way * cos(curl * 2.2 + 0.9) - back * sin(curl * 2.2 + 0.9)) * 0.26 * size
		k.dark.tube([root, mid, tip, hook], [0.075 * size, 0.06 * size, 0.045 * size, 0.004], INK, 5)
		if i == 1 or i == 2:
			k.sliver(mid + back * 0.05, tip + back * 0.04, 0.035 * size, back)
	var t0 := at + across * -0.20 * size + along * 0.05 * size
	var t1 := t0 + (along * 0.5 - across * 0.8 - back * curl * 0.5).normalized() * 0.30 * size
	k.dark.tube([t0, t1, t1 + (along - back * curl).normalized() * 0.28 * size], [0.08 * size, 0.06 * size, 0.004], INK, 5)


## The tom across her shoulders: crouched (0), sat (1) or arched (2), his tail curled behind
## her hood and his ears breaking her outline from over her head.
static func _cat(k: Knife, root: Vector3, arch: float) -> void:
	var up := Vector3.UP * (0.50 + 0.40 * arch)
	var back := root + up * 0.66 + Vector3.FORWARD * 0.21
	var at := root + up + Vector3(0.10, 0.13, 0.51 - 0.12 * maxf(0.0, arch - 1.0))
	k.dark.tube([root - up * 0.34, root, back, at], [0.36, 0.51, 0.52, 0.30], INK, 10)
	k.sliver(root - Vector3.RIGHT * 0.49, back - Vector3.RIGHT * 0.50, 0.087, Vector3.LEFT, BONE, Vector3.LEFT * 0.055)
	k.whip(k.dark, [root, root + Vector3(-0.66, 0.16, -0.79), back + Vector3(-0.96, 0.30 * arch, -0.70), back + Vector3(-1.30, 0.55 * arch, -0.35), back + Vector3(-1.55, 0.40, -0.05)], 0.13, 0.056, INK)
	var b := Basis(Vector3.RIGHT, -0.40 - 0.12 * arch) * Basis(Vector3.BACK, -0.13)
	k.dark.tube([at - b.y * 0.31, at + b.z * 0.10, at + b.y * 0.31], [0.20, 0.51, 0.34], INK, 9)
	for s: float in [-1, 1]:
		var ear := at + b * Vector3(0.30 * s, 0.16, 0.05)
		k.dark.tube([ear, ear + b * Vector3(0.10 * s, 0.20, -0.07), ear + b * Vector3(0.23 * s, 0.73 + s * 0.09, -0.20)], [0.24, 0.18, 0.008], Knife.INK_FAR, 6)
		var paw := at + b * Vector3(0.25 * s, -0.72, 0.32)
		k.dark.tube([back, paw, paw + b.z * 0.18], [0.19, 0.14, 0.12], INK, 7)
		k.sliver(paw + b.y * 0.12, paw + b.z * 0.23, 0.052, b.z)
	k.slits(at + b.z * 0.59, b.z, b.x, 0.095, 0.30, TRIM, 0.55)


## A cat leaping out of her skirts: stretched long, fore paws reaching, tail streaming.
static func _leaper(k: Knife, at: Vector3, way: Vector3, size: float) -> void:
	var side := way.cross(Vector3.UP).normalized()
	var head := at + way * 0.62 * size + Vector3.UP * 0.12 * size
	var hind := at - way * 0.55 * size
	k.dark.tube([hind, at - way * 0.1 * size + Vector3.UP * 0.08 * size, head - way * 0.2 * size], [0.24 * size, 0.30 * size, 0.22 * size], INK, 8)
	k.dark.tube([head - way * 0.14 * size, head + way * 0.04 * size, head + way * 0.16 * size], [0.24 * size, 0.30 * size, 0.16 * size], INK, 8)
	for s: float in [-1.0, 1.0]:
		k.dark.tube([head + side * s * 0.17 * size + Vector3.UP * 0.12 * size, head + side * s * 0.26 * size + Vector3.UP * 0.46 * size - way * 0.08 * size], [0.13 * size, 0.008], INK, 5)
		# Fore paws reaching, hind legs kicked out behind.
		k.dark.tube([head - way * 0.25 * size + side * s * 0.12 * size, head + way * 0.35 * size + side * s * 0.16 * size - Vector3.UP * 0.25 * size], [0.08 * size, 0.04 * size], INK, 5)
		k.dark.tube([hind + side * s * 0.12 * size, hind - way * 0.55 * size + side * s * 0.14 * size - Vector3.UP * 0.18 * size], [0.09 * size, 0.04 * size], INK, 5)
	k.sliver(hind + Vector3.UP * 0.2 * size, head - way * 0.15 * size + Vector3.UP * 0.26 * size, 0.06 * size, Vector3.UP)
	k.whip(k.dark, [hind, hind - way * 0.3 * size + Vector3.UP * 0.45 * size, hind - way * 0.15 * size + Vector3.UP * 0.85 * size + side * 0.25 * size, hind + Vector3.UP * 0.95 * size + side * 0.4 * size], 0.12 * size, 0.05 * size, INK)
	k.slits(head + way * 0.18 * size + Vector3.UP * 0.06 * size, (way + Vector3.UP * 0.6).normalized(), side, 0.06 * size, 0.13 * size, TRIM, 0.5)
