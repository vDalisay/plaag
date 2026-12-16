extends RefCounted
## The Cherub (GLOSSARY): four faces on one neck, a man before, a lion on the right,
## an ox on the left and an eagle behind; four wings, two up behind the faces like
## flames and two wrapped down over the body; straight legs on calves' hooves; the
## hands of a man under the wings; and a sword of flame that turns every way.
## Cut with the Exterminators' knife (bosses/knife.gd) so preview.py can print it,
## but played in the Church's cast (church/cherub_cast.gd) in separate blocks: the
## body in its poses, each face in each of its states (up, low, out, and the lion's
## roar), the sword, the flame, the eagle's shadow and a furrow. The face cluster
## sits on the neck at anchor(); each face is placed round it with face_at().
## +Z is ahead, +X the figure's left, Y 0 the street.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const BONE := Knife.BONE
const LINEN := Knife.LINEN
const GREY := Knife.GREY
const INK := Knife.INK
const DARK := Knife.DARK
const TRIM := Knife.TRIM
const RIM := 0.13
const FACES := ["man", "lion", "ox", "eagle"]
const STATES := ["up", "low", "out"]
## Where each face looks on the neck: the man ahead, the lion on its right (-X),
## the ox on its left, the eagle behind (Ezekiel 1:10).
const TURN := {"man": 0.0, "lion": -PI * 0.5, "ox": PI * 0.5, "eagle": PI}
## The faces look a little up out of the cluster, to the page; they are cut a size
## larger than the body's own hands would say, to be told apart from far off.
const TILT := 0.38
const FACE := 1.45
## A face set down to be bitten is cut this much larger, to be found under the swarm.
const LOW_GROW := 1.3
const LENS := [0.85, 0.95, 0.75, 0.75]
## The upper wings, from the shoulders: wrist, tip and the way the feathers fall at
## the root (left side; the right is mirrored).
const WING := [Vector3(1.75, 1.35, -0.75), Vector3(1.25, 3.35, -0.35), Vector3(0.85, -0.45, -0.25)]
## The lower wings, in the frame of the body: they cross over its front.
const CLOAK := [Vector3(1.25, -1.10, 0.55), Vector3(-0.20, -3.45, 0.85), Vector3(-0.25, -1.0, 0.30)]
const BODY := ["stand0", "stand1", "walk0", "walk1", "land0", "land1", "yoke0", "yoke1", "plough0", "plough1", "bow", "inhale0", "inhale1", "roar", "roar1", "rise0", "rise1", "tuck0", "tuck1", "stoop", "dart0", "dart1", "dash", "skid", "ways0", "ways1", "ways_hit", "wind0", "wind1", "swing0", "swing1", "aim0", "aim1", "throw0", "throw1", "name", "spent0", "spent1", "fall0", "fall1", "fall2", "fall3", "wheel0", "wheel1", "wheel_go", "half_eaten"]
## The new attacks' drawings (church.md, the Astra lane), shown on drawings already cut
## until Opus cuts their own.
const FALLBACK := {}

## hip: its height; bend: loin, chest, shoulders and neck, degrees ahead; step;
## kneel; air: the legs hang; wing, cloak: as WING and CLOAK; right, left: the
## hands. turn, low, out and sword are only for the contact sheet.
const POSES := {
	"stand0": {"hip": 2.05, "bend": [0, 3, 5, 8], "step": 0.15, "right": Vector3(-1.30, 3.70, 1.05), "left": Vector3(1.30, 3.75, 1.0), "open": 0.85, "sword": true},
	"stand1": {"hip": 2.10, "bend": [0, 2, 3, 5], "step": 0.15, "wing": [Vector3(1.85, 1.50, -0.80), Vector3(1.40, 3.50, -0.40), Vector3(0.85, -0.40, -0.25)], "right": Vector3(-1.35, 3.90, 1.0), "left": Vector3(1.35, 3.85, 1.05), "open": 0.8, "sword": true},
	# It walks on its calves' hooves, the wings rising and falling with the stride.
	"walk0": {"hip": 1.98, "bend": [6, 9, 11, 12], "step": 0.62, "wing": [Vector3(1.85, 1.15, -0.85), Vector3(1.45, 3.05, -0.55), Vector3(0.85, -0.45, -0.25)], "right": Vector3(-1.35, 3.50, 1.25), "left": Vector3(1.30, 3.85, 0.75), "open": 0.8},
	"walk1": {"hip": 2.16, "bend": [2, 4, 6, 8], "step": -0.62, "wing": [Vector3(1.70, 1.55, -0.70), Vector3(1.15, 3.65, -0.30), Vector3(0.85, -0.40, -0.25)], "right": Vector3(-1.30, 3.85, 0.80), "left": Vector3(1.35, 3.55, 1.25), "open": 0.8},
	# Down on the street (the end of its descent, the end of a stoop): the sword driven
	# in before it, crouched under the blow, the wings flung up; then deeper, the wings
	# out flat, the faces at the stones.
	"land0": {"hip": 1.25, "bend": [34, 48, 60, 72], "step": 0.75, "wing": [Vector3(2.25, 1.65, -0.40), Vector3(3.05, 3.70, 0.15), Vector3(0.80, -0.20, -0.30)], "cloak": [Vector3(1.95, -0.60, 0.55), Vector3(2.75, -1.85, 0.85), Vector3(0.50, -1.0, 0.20)], "right": Vector3(-0.65, 1.55, 2.65), "left": Vector3(2.0, 1.05, 1.55), "open": 0.3, "blade": Vector3(0.0, -1.0, 0.25)},
	"land1": {"hip": 0.98, "bend": [50, 66, 80, 100], "step": 0.85, "wing": [Vector3(2.55, 0.55, -0.15), Vector3(3.85, 1.05, 0.55), Vector3(0.70, -0.50, -0.20)], "cloak": [Vector3(2.05, -0.30, 0.60), Vector3(3.05, -1.25, 1.0), Vector3(0.50, -1.0, 0.30)], "right": Vector3(-0.55, 0.95, 2.75), "left": Vector3(2.15, 0.25, 1.70), "open": 0.2, "blade": Vector3(0.0, -1.0, 0.12)},
	# The yoke: before the plough it sets the sword's point in the furrow and lowers its
	# horns, the wings swept back; held, sinking, straining at it.
	"yoke0": {"hip": 1.55, "bend": [50, 70, 92, 118], "step": 1.0, "wing": [Vector3(1.60, 0.90, -1.40), Vector3(1.20, 2.20, -2.90), Vector3(0.50, -0.60, -0.70)], "cloak": [Vector3(1.40, -0.60, -0.30), Vector3(0.60, -2.40, -0.90), Vector3(0.30, -1.0, -0.40)], "right": Vector3(-1.10, 1.05, 2.20), "left": Vector3(1.40, 1.55, 0.55), "open": 0.3, "blade": Vector3(0.0, -0.75, 0.66)},
	"yoke1": {"hip": 1.38, "bend": [57, 77, 99, 127], "step": 1.18, "wing": [Vector3(1.50, 0.75, -1.55), Vector3(1.05, 1.85, -3.25), Vector3(0.45, -0.65, -0.75)], "cloak": [Vector3(1.35, -0.60, -0.35), Vector3(0.55, -2.30, -1.0), Vector3(0.30, -1.0, -0.45)], "right": Vector3(-1.05, 0.85, 2.40), "left": Vector3(1.45, 1.40, 0.45), "open": 0.25, "blade": Vector3(0.0, -0.70, 0.71)},
	# The Ox at the plough: low, the neck down before it, the horns in the ground.
	"plough0": {"hip": 1.65, "bend": [58, 78, 100, 128], "step": 0.85, "wing": [Vector3(1.55, 1.05, -1.25), Vector3(1.25, 2.55, -2.55), Vector3(0.55, -0.55, -0.65)], "cloak": [Vector3(1.35, -0.55, -0.25), Vector3(0.55, -2.35, -0.85), Vector3(0.30, -1.0, -0.40)], "right": Vector3(-1.25, 2.55, -0.55), "left": Vector3(1.25, 2.40, -0.40), "open": 0.4, "turn": -PI * 0.5},
	"plough1": {"hip": 1.75, "bend": [56, 76, 98, 124], "step": -0.85, "wing": [Vector3(1.65, 1.25, -1.15), Vector3(1.40, 2.85, -2.35), Vector3(0.60, -0.50, -0.60)], "cloak": [Vector3(1.40, -0.50, -0.20), Vector3(0.65, -2.25, -0.80), Vector3(0.35, -1.0, -0.35)], "right": Vector3(-1.30, 2.70, -0.45), "left": Vector3(1.30, 2.55, -0.55), "open": 0.4, "turn": -PI * 0.5},
	# A face set down on the stones to be bitten; the wings open, as if asking.
	"bow": {"hip": 0.85, "kneel": true, "bend": [62, 92, 118, 152], "wing": [Vector3(1.95, 0.55, -0.45), Vector3(2.65, 1.85, 0.55), Vector3(0.75, -0.60, -0.10)], "cloak": [Vector3(1.55, -0.20, 0.45), Vector3(1.95, -1.70, 0.95), Vector3(0.45, -1.0, 0.20)], "right": Vector3(-1.25, 0.18, 2.35), "left": Vector3(1.25, 0.18, 2.40), "open": 0.9, "turn": -PI * 0.5, "low": "ox"},
	# The Lion draws its breath: it rears, the wings swept up and in, the hands drawn
	# back to the shoulders; held, further back, swelling.
	"inhale0": {"hip": 2.25, "bend": [-8, -16, -22, -26], "step": 0.3, "wing": [Vector3(1.50, 1.90, -0.90), Vector3(0.90, 4.05, -0.90), Vector3(0.70, -0.30, -0.40)], "cloak": [Vector3(1.40, -0.90, 0.30), Vector3(0.90, -2.90, 0.50), Vector3(0.0, -1.0, 0.20)], "right": Vector3(-1.60, 4.30, -0.30), "left": Vector3(1.60, 4.30, -0.30), "open": 0.9, "turn": PI * 0.5, "blade": Vector3(0.25, 0.80, -0.55)},
	"inhale1": {"hip": 2.38, "bend": [-13, -23, -30, -34], "step": 0.3, "wing": [Vector3(1.40, 2.10, -1.0), Vector3(0.75, 4.40, -1.15), Vector3(0.70, -0.25, -0.45)], "cloak": [Vector3(1.30, -0.95, 0.25), Vector3(0.80, -3.0, 0.45), Vector3(0.0, -1.0, 0.20)], "right": Vector3(-1.55, 4.55, -0.60), "left": Vector3(1.55, 4.55, -0.60), "open": 1.0, "turn": PI * 0.5, "blade": Vector3(0.30, 0.70, -0.65)},
	# The Lion roars: thrown forward after its breath, the wings flung back wide, the
	# hands out before it with every claw open; and shuddering with it.
	"roar": {"hip": 2.0, "bend": [14, 24, 32, 40], "step": 0.8, "wing": [Vector3(2.40, 0.90, -1.0), Vector3(3.65, 2.10, -1.45), Vector3(0.90, -0.30, -0.60)], "cloak": [Vector3(1.90, -0.50, 0.10), Vector3(2.55, -2.20, -0.30), Vector3(0.60, -1.0, -0.20)], "right": Vector3(-1.75, 3.45, 2.05), "left": Vector3(1.75, 3.45, 2.0), "open": 1.0, "turn": PI * 0.5, "roar": true},
	"roar1": {"hip": 2.06, "bend": [9, 19, 27, 34], "step": 0.7, "wing": [Vector3(2.50, 1.25, -0.80), Vector3(3.85, 2.65, -1.0), Vector3(0.90, -0.30, -0.50)], "cloak": [Vector3(1.90, -0.60, 0.20), Vector3(2.45, -2.40, -0.10), Vector3(0.60, -1.0, -0.10)], "right": Vector3(-1.90, 3.70, 1.80), "left": Vector3(1.90, 3.65, 1.85), "open": 0.9, "turn": PI * 0.5, "roar": true},
	# The Eagle lifts it: all four wings beat.
	"rise0": {"hip": 2.05, "bend": [8, 10, 12, 18], "air": 1.0, "wing": [Vector3(2.55, 1.85, -0.35), Vector3(4.65, 2.75, 0.05), Vector3(0.35, -0.40, -0.85)], "cloak": [Vector3(2.15, -0.20, 0.05), Vector3(3.75, -0.85, -0.10), Vector3(0.30, -0.45, -0.85)], "right": Vector3(-1.05, 2.95, 0.65), "left": Vector3(1.05, 2.95, 0.60), "open": 0.3, "turn": -PI},
	"rise1": {"hip": 2.05, "bend": [10, 12, 14, 20], "air": 1.0, "wing": [Vector3(2.75, 0.85, -0.15), Vector3(5.05, 0.45, 0.35), Vector3(0.25, -0.35, -0.90)], "cloak": [Vector3(2.05, -0.95, 0.25), Vector3(3.55, -2.15, 0.30), Vector3(0.25, -0.40, -0.88)], "right": Vector3(-1.10, 2.80, 0.70), "left": Vector3(1.10, 2.80, 0.70), "open": 0.3, "turn": -PI},
	# Locked on its shadow: the wings snapped up over its back, the legs drawn up, the
	# sword's point turned down at the street; held, the wings higher.
	"tuck0": {"hip": 2.05, "bend": [12, 20, 28, 40], "air": 1.0, "wing": [Vector3(1.20, 2.0, -0.90), Vector3(0.60, 4.60, -0.90), Vector3(0.50, -0.20, -0.60)], "cloak": [Vector3(1.10, -0.80, -0.20), Vector3(0.50, -2.80, -0.60), Vector3(0.10, -1.0, -0.30)], "right": Vector3(-0.70, 2.90, 1.30), "left": Vector3(0.90, 3.30, 0.90), "open": 0.15, "turn": -PI, "blade": Vector3(0.0, -1.0, 0.30)},
	"tuck1": {"hip": 2.05, "bend": [17, 25, 33, 47], "air": 1.0, "wing": [Vector3(1.10, 2.20, -1.0), Vector3(0.45, 4.95, -1.10), Vector3(0.50, -0.15, -0.65)], "cloak": [Vector3(1.05, -0.85, -0.25), Vector3(0.45, -2.90, -0.70), Vector3(0.10, -1.0, -0.35)], "right": Vector3(-0.65, 2.75, 1.45), "left": Vector3(0.85, 3.20, 1.0), "open": 0.15, "turn": -PI, "blade": Vector3(0.0, -1.0, 0.30)},
	"stoop": {"hip": 2.05, "bend": [30, 45, 60, 80], "air": 1.0, "wing": [Vector3(1.50, 0.80, -1.40), Vector3(1.20, 1.40, -3.20), Vector3(0.40, -0.20, -1.0)], "cloak": [Vector3(1.20, -0.80, -0.60), Vector3(1.00, -2.60, -1.40), Vector3(0.30, -0.60, -1.0)], "right": Vector3(-0.75, 2.70, 2.10), "left": Vector3(0.75, 2.70, 2.10), "open": 0.15, "turn": -PI},
	# The Eagle's run along its lane (+Z): crouched on its hooves like a runner set, the
	# wings shut flat down its back, the left hand on the stones and the sword trailed
	# low behind, its point at the street; held, lower and further wound.
	"dart0": {"hip": 1.40, "bend": [32, 46, 54, 34], "feet": [Vector3(0.55, 0.12, 0.95), Vector3(-0.50, 0.12, -1.35)], "wing": [Vector3(1.05, 0.95, -1.20), Vector3(0.65, 1.75, -3.35), Vector3(0.35, -0.30, -1.0)], "cloak": [Vector3(1.05, -0.95, 0.35), Vector3(0.35, -3.0, 0.30), Vector3(-0.10, -1.0, 0.20)], "right": Vector3(-1.15, 1.45, -1.10), "left": Vector3(0.95, 0.22, 2.05), "open": 0.8, "turn": 0.0, "blade": Vector3(-0.20, -0.42, -0.88)},
	"dart1": {"hip": 1.20, "bend": [38, 54, 62, 40], "feet": [Vector3(0.62, 0.12, 1.05), Vector3(-0.55, 0.12, -1.60)], "wing": [Vector3(0.95, 1.05, -1.25), Vector3(0.55, 2.05, -3.45), Vector3(0.30, -0.30, -1.0)], "cloak": [Vector3(1.0, -0.95, 0.30), Vector3(0.30, -2.90, 0.25), Vector3(-0.10, -1.0, 0.20)], "right": Vector3(-1.25, 1.30, -1.55), "left": Vector3(1.05, 0.20, 2.15), "open": 0.85, "turn": 0.0, "blade": Vector3(-0.18, -0.34, -0.92)},
	# Gone: the whole of it stretched along the lane, the hooves flung out behind, the
	# sword thrust out before it like a lance and every wing streaming back.
	"dash": {"hip": 2.0, "fore": -0.6, "bend": [64, 76, 82, 66], "feet": [Vector3(0.45, 1.05, -2.35), Vector3(-0.45, 0.30, -1.25)], "hooves": [Vector3(0, -0.7, -0.7), Vector3(0, -0.3, -0.95)], "wing": [Vector3(1.35, 0.55, -1.65), Vector3(1.05, 0.95, -4.25), Vector3(0.30, -0.20, -1.0)], "cloak": [Vector3(1.20, -1.10, -0.40), Vector3(0.85, -3.30, -0.90), Vector3(0.20, -1.0, -0.40)], "right": Vector3(-0.55, 2.55, 4.70), "left": Vector3(1.55, 3.05, -0.10), "open": 0.2, "turn": 0.0, "blade": Vector3(0.0, -0.06, 1.0)},
	# The far end: braking, the hooves dug in before it, thrown back on its heels, the
	# sword's point driven into the stones to stop it and the wings flung forward.
	"skid": {"hip": 1.35, "fore": -0.45, "bend": [-30, -22, -12, 6], "feet": [Vector3(0.55, 0.12, 2.05), Vector3(-0.55, 0.12, 1.10)], "hooves": [Vector3(0, 0.45, 0.9), Vector3(0, 0.3, 0.95)], "wing": [Vector3(2.0, 1.25, 0.55), Vector3(2.75, 3.15, 1.55), Vector3(0.65, -0.35, 0.65)], "cloak": [Vector3(1.75, -0.55, 0.95), Vector3(2.35, -2.05, 1.65), Vector3(0.45, -1.0, 0.55)], "right": Vector3(-1.30, 1.40, 1.55), "left": Vector3(1.75, 4.35, -0.85), "open": 0.9, "turn": 0.0, "blade": Vector3(-0.15, -0.80, 0.58)},
	# The Four Ways: reared up on its hooves, the sword raised over the four faces in both
	# hands, point to the sky, the upper wings standing up with it; held, higher, on the
	# tips of its hooves. Then driven down into the stones before it, every face
	# breathing out its way and the four wings flung out flat to the four quarters.
	"ways0": {"hip": 2.25, "bend": [-4, -8, -10, -8], "step": 0.35, "wing": [Vector3(1.30, 1.85, -0.75), Vector3(0.95, 4.35, -0.70), Vector3(0.60, -0.30, -0.45)], "cloak": [Vector3(1.35, -1.0, 0.45), Vector3(0.40, -3.30, 0.70), Vector3(-0.15, -1.0, 0.25)], "right": Vector3(-0.22, 6.45, 0.55), "left": Vector3(0.22, 6.35, 0.62), "open": 0.15, "blade": Vector3(0.0, 1.0, 0.06)},
	"ways1": {"hip": 2.42, "bend": [-8, -14, -17, -14], "step": 0.25, "feet": [Vector3(0.50, 0.30, 0.30), Vector3(-0.50, 0.30, -0.25)], "hooves": [Vector3(0, -0.8, 0.6), Vector3(0, -0.8, 0.6)], "wing": [Vector3(1.20, 2.05, -0.85), Vector3(0.80, 4.75, -0.95), Vector3(0.60, -0.25, -0.50)], "cloak": [Vector3(1.50, -0.95, 0.45), Vector3(0.85, -3.25, 0.65), Vector3(-0.05, -1.0, 0.25)], "right": Vector3(-0.20, 6.95, 0.20), "left": Vector3(0.20, 6.85, 0.28), "open": 0.1, "blade": Vector3(0.0, 1.0, -0.05)},
	"ways_hit": {"hip": 1.62, "bend": [16, 26, 30, 6], "step": 0.7, "wing": [Vector3(2.45, 1.65, -0.35), Vector3(4.35, 3.25, 0.0), Vector3(0.35, -0.45, -0.80)], "cloak": [Vector3(2.15, -0.55, 0.25), Vector3(3.55, -2.30, 0.40), Vector3(0.30, -0.55, -0.80)], "right": Vector3(-0.22, 2.95, 1.75), "left": Vector3(0.22, 3.05, 1.70), "open": 0.15, "blade": Vector3(0.0, -1.0, 0.14), "breath": true},
	# The Man's sweep: the sword taken back low round behind it, still, the other hand
	# out before it; held, further round and lower. Then the arm thrown straight out
	# after the blade, the wings streaming, the whole figure turning with it.
	"wind0": {"hip": 1.92, "bend": [10, 14, 18, 14], "step": -0.5, "wing": [Vector3(2.0, 1.20, -1.0), Vector3(2.30, 3.0, -1.20), Vector3(0.80, -0.40, -0.40)], "cloak": [Vector3(1.50, -0.90, 0.50), Vector3(1.20, -2.90, 0.60), Vector3(-0.10, -1.0, 0.30)], "right": Vector3(-2.30, 2.60, -1.60), "left": Vector3(1.60, 3.40, 1.45), "open": 0.6, "blade": Vector3(-0.50, -0.25, -0.83)},
	"wind1": {"hip": 1.76, "bend": [15, 19, 23, 18], "step": -0.62, "wing": [Vector3(2.10, 1.0, -1.20), Vector3(2.50, 2.70, -1.60), Vector3(0.80, -0.45, -0.45)], "cloak": [Vector3(1.55, -0.90, 0.50), Vector3(1.30, -2.80, 0.55), Vector3(-0.10, -1.0, 0.30)], "right": Vector3(-2.50, 2.25, -2.0), "left": Vector3(1.80, 3.20, 1.60), "open": 0.5, "blade": Vector3(-0.60, -0.30, -0.74)},
	"swing0": {"hip": 1.95, "bend": [6, 10, 14, 16], "step": 0.4, "wing": [Vector3(2.20, 1.0, -1.30), Vector3(2.40, 2.40, -2.40), Vector3(0.80, -0.40, -0.70)], "cloak": [Vector3(1.70, -0.70, -0.20), Vector3(1.80, -2.60, -0.90), Vector3(0.40, -1.0, -0.40)], "right": Vector3(-3.30, 3.40, 0.20), "left": Vector3(1.70, 3.10, -0.80), "open": 0.2},
	"swing1": {"hip": 2.02, "bend": [4, 8, 12, 14], "step": -0.4, "wing": [Vector3(2.30, 1.20, -1.10), Vector3(2.60, 2.70, -2.10), Vector3(0.80, -0.35, -0.65)], "cloak": [Vector3(1.80, -0.60, -0.10), Vector3(2.0, -2.50, -0.70), Vector3(0.40, -1.0, -0.35)], "right": Vector3(-3.35, 3.50, 0.0), "left": Vector3(1.80, 3.30, -0.60), "open": 0.2},
	# The Man names the Lead Rat: its left hand points, the sword is taken back over its
	# shoulder; held, further back. Then thrown: the arm whipped over and forward as the
	# sword leaves it, and through, pointing down at where it will stand.
	"aim0": {"hip": 2.10, "bend": [-4, -6, -6, -2], "step": -0.4, "wing": [Vector3(1.90, 1.60, -0.80), Vector3(1.60, 3.70, -0.60), Vector3(0.85, -0.40, -0.30)], "right": Vector3(-1.20, 5.20, -1.40), "left": Vector3(1.0, 4.20, 3.20), "open": 0.9, "blade": Vector3(0.15, 0.55, -0.82)},
	"aim1": {"hip": 2.16, "bend": [-9, -11, -11, -4], "step": -0.5, "wing": [Vector3(1.95, 1.70, -0.85), Vector3(1.70, 3.90, -0.70), Vector3(0.85, -0.40, -0.30)], "right": Vector3(-1.10, 5.40, -1.85), "left": Vector3(1.0, 4.30, 3.35), "open": 0.9, "blade": Vector3(0.20, 0.42, -0.88)},
	"throw0": {"hip": 2.0, "bend": [16, 26, 32, 30], "step": 0.8, "wing": [Vector3(2.10, 1.10, -1.20), Vector3(2.20, 2.80, -1.80), Vector3(0.80, -0.40, -0.60)], "right": Vector3(-0.60, 4.40, 3.30), "left": Vector3(1.60, 3.0, -0.60), "open": 1.0},
	"throw1": {"hip": 1.86, "bend": [24, 36, 44, 40], "step": 0.9, "wing": [Vector3(2.20, 1.0, -1.30), Vector3(2.40, 2.60, -2.0), Vector3(0.80, -0.40, -0.65)], "right": Vector3(0.60, 2.40, 2.80), "left": Vector3(1.80, 3.20, -0.90), "open": 1.0},
	# The Man names the Lead Rat.
	"name": {"hip": 2.05, "bend": [0, 4, 8, 10], "step": 0.3, "right": Vector3(-0.55, 4.55, 2.95), "left": Vector3(1.25, 3.60, 0.90), "open": 0.15},
	# The Wheel (beta 4): reared back over it, the sword drawn back low behind, the left hand
	# pointing down the lane it will roll (+Z), the wings raised to throw; held, further back.
	# Then flung down the lane after it, both hands and the sword's point thrust along it.
	"wheel0": {"hip": 1.82, "bend": [-6, -10, -14, -8], "step": -0.55, "wing": [Vector3(2.05, 1.75, -0.55), Vector3(2.30, 4.05, -0.20), Vector3(0.80, -0.35, -0.35)], "cloak": [Vector3(1.60, -0.80, 0.45), Vector3(1.55, -2.80, 0.55), Vector3(0.0, -1.0, 0.30)], "right": Vector3(-2.10, 2.30, -2.10), "left": Vector3(0.55, 3.45, 3.15), "open": 0.9, "blade": Vector3(-0.35, -0.55, -0.76)},
	"wheel1": {"hip": 1.68, "bend": [-10, -16, -20, -12], "step": -0.72, "wing": [Vector3(2.0, 1.95, -0.70), Vector3(2.10, 4.45, -0.50), Vector3(0.80, -0.30, -0.40)], "cloak": [Vector3(1.60, -0.85, 0.40), Vector3(1.50, -2.85, 0.50), Vector3(0.0, -1.0, 0.30)], "right": Vector3(-2.30, 2.05, -2.45), "left": Vector3(0.50, 3.30, 3.35), "open": 1.0, "blade": Vector3(-0.40, -0.50, -0.77)},
	"wheel_go": {"hip": 1.85, "bend": [20, 30, 38, 30], "step": 1.05, "wing": [Vector3(2.40, 1.0, -1.10), Vector3(3.70, 2.20, -1.60), Vector3(0.90, -0.30, -0.60)], "cloak": [Vector3(1.90, -0.50, 0.10), Vector3(2.50, -2.20, -0.30), Vector3(0.60, -1.0, -0.20)], "right": Vector3(-0.45, 2.20, 3.60), "left": Vector3(0.50, 2.35, 3.45), "open": 1.0, "blade": Vector3(0.0, -0.35, 0.94)},
	# Spent, every face on the ground.
	"spent0": {"hip": 0.95, "kneel": true, "bend": [30, 52, 74, 104], "wing": [Vector3(1.65, -0.45, -0.30), Vector3(2.05, -1.95, 0.60), Vector3(0.50, -1.0, 0.20)], "cloak": [Vector3(1.35, -0.80, 0.60), Vector3(1.85, -1.95, 1.0), Vector3(0.30, -1.0, 0.30)], "right": Vector3(-1.20, 0.16, 1.65), "left": Vector3(1.10, 0.16, 1.75), "open": 0.6},
	"spent1": {"hip": 0.90, "kneel": true, "bend": [34, 58, 82, 112], "wing": [Vector3(1.70, -0.60, -0.25), Vector3(2.15, -2.05, 0.70), Vector3(0.45, -1.0, 0.25)], "cloak": [Vector3(1.40, -0.85, 0.65), Vector3(1.90, -2.0, 1.05), Vector3(0.30, -1.0, 0.30)], "right": Vector3(-1.25, 0.16, 1.70), "left": Vector3(1.15, 0.16, 1.80), "open": 0.6},
	# The last fall: it rears, sinks, goes over, and lies with its wings out.
	"fall0": {"hip": 2.15, "bend": [-10, -18, -26, -34], "step": 0.4, "wing": [Vector3(2.0, 1.65, -0.40), Vector3(2.25, 3.65, -0.30), Vector3(0.80, -0.30, -0.30)], "cloak": [Vector3(1.75, -0.40, 0.30), Vector3(2.25, -2.10, 0.40), Vector3(0.60, -1.0, 0.0)], "right": Vector3(-1.85, 4.40, 0.40), "left": Vector3(1.85, 4.35, 0.35), "open": 1.0},
	"fall1": {"hip": 1.0, "kneel": true, "bend": [10, 20, 32, 52], "wing": [Vector3(2.05, 0.0, -0.30), Vector3(2.85, -1.05, 0.20), Vector3(0.60, -1.0, -0.10)], "cloak": [Vector3(1.55, -0.70, 0.50), Vector3(2.0, -2.20, 0.80), Vector3(0.40, -1.0, 0.20)], "right": Vector3(-1.60, 1.40, 0.90), "left": Vector3(1.60, 1.30, 0.95), "open": 0.9},
	"fall2": {"hip": 0.70, "kneel": true, "bend": [70, 95, 120, 150], "wing": [Vector3(2.30, -0.80, -0.20), Vector3(3.60, -1.45, 0.50), Vector3(0.70, -0.50, -0.30)], "cloak": [Vector3(1.60, -0.40, 0.40), Vector3(2.30, -1.60, 0.90), Vector3(0.50, -1.0, 0.20)], "right": Vector3(-1.50, 0.15, 2.10), "left": Vector3(1.55, 0.15, 2.0), "open": 1.0},
	"fall3": {"hip": 0.45, "kneel": true, "bend": [90, 95, 100, 104], "wing": [Vector3(2.45, -0.25, 0.0), Vector3(3.95, -0.22, 0.85), Vector3(0.70, -0.10, -0.70)], "cloak": [Vector3(1.70, -0.20, 0.30), Vector3(2.60, -1.40, 0.30), Vector3(0.60, -1.0, 0.0)], "right": Vector3(-1.70, 0.12, 2.60), "left": Vector3(1.75, 0.12, 2.50), "open": 1.0},
	# Half eaten (beta 4): as it fell (fall3), its back opened on the red, one great wing gnawed to its bones.
	"half_eaten": {"hip": 0.45, "kneel": true, "bend": [90, 95, 100, 104], "wing": [Vector3(2.45, -0.25, 0.0), Vector3(3.95, -0.22, 0.85), Vector3(0.70, -0.10, -0.70)], "cloak": [Vector3(1.70, -0.20, 0.30), Vector3(2.60, -1.40, 0.30), Vector3(0.60, -1.0, 0.0)], "right": Vector3(-1.70, 0.12, 2.60), "left": Vector3(1.75, 0.12, 2.50), "open": 1.0, "eaten": true},
	# For the contact sheet only: the faces, the sword and the kit, larger.
	"f_man": {"show": "face", "kind": "man"},
	"f_lion": {"show": "face", "kind": "lion"},
	"f_ox": {"show": "face", "kind": "ox"},
	"f_eagle": {"show": "face", "kind": "eagle"},
	"s_man": {"show": "face", "kind": "man", "yaw": 1.45},
	"s_lion": {"show": "face", "kind": "lion", "yaw": 1.45},
	"s_ox": {"show": "face", "kind": "ox", "yaw": 1.45},
	"s_eagle": {"show": "face", "kind": "eagle", "yaw": 1.45},
	"k_sword": {"show": "sword"},
	"k_sweep": {"show": "sweep"},
	"k_flame": {"show": "flame"},
	"k_shadow": {"show": "shadow"},
	"k_furrow": {"show": "furrow"},
}


## Which drawing, and how it is squashed, `since` seconds into `action` (`t` of it
## gone; church/cherub_sealed.gd `_drawing` names the action). Every blow opens on
## its gather and holds it, shaking; the strike drawing comes as the blow lands,
## jolted, and never before it.
static func drawing(action: String, t: float, since: float, clock: float, stride: float) -> Array:
	var f := maxi(0, floori(since * 12.0 + 0.0001))
	var still := UiKit.reduce_motion()
	var shiver := Vector3.ONE if still or f % 2 == 0 else Vector3(1.025, 0.975, 1.025)
	var jolt := Vector3.ONE if still else Vector3(1.12, 0.88, 1.12)
	match action:
		"walk":
			return _shown("walk%d" % posmod(floori(stride * 0.6), 2))
		"fly", "enter":
			return _shown("rise%d" % posmod(floori(clock * 8.0), 2))
		"rise":
			return _shown("rise%d" % posmod(floori(clock * 6.0), 2))
		"hunt":
			return _shown("rise%d" % posmod(floori(clock * 4.0), 2))
		"land":
			# The street struck: squashed under it, then deeper, past it.
			if f < 2:
				return _shown("land0", Vector3(1.16, 0.84, 1.16) if f == 0 and not still else Vector3(1.05, 0.95, 1.05))
			return _shown("land1")
		"yoke":
			# Down at the furrow's end, the point set in it, then held and straining.
			if f < 2:
				return _shown("land0", jolt if f == 0 else Vector3.ONE)
			if f < 5:
				return _shown("yoke0")
			return _shown("yoke1", shiver)
		"plough":
			if f < 2:
				return _shown("plough0", jolt if f == 0 else Vector3(1.05, 0.95, 1.05))
			return _shown("plough%d" % posmod(floori(stride * 0.45), 2))
		"roar_warn":
			if f < 3:
				return _shown("inhale0")
			# Held, swelling as the breath comes.
			var swell := 1.0 + 0.06 * clampf(t, 0.0, 1.0)
			return _shown("inhale1", Vector3(swell, swell, swell) * shiver)
		"roar_gap":
			return _shown("inhale1", shiver)
		"roar":
			if f < 2:
				return _shown("roar", jolt if f == 0 else Vector3(1.05, 0.95, 1.05))
			return _shown("roar" if (f / 3) % 2 == 0 else "roar1")
		"tuck":
			if f < 2:
				return _shown("tuck0")
			return _shown("tuck1", shiver)
		"stoop":
			return _shown("stoop", Vector3.ONE if still else Vector3(0.9, 1.14, 0.9))
		"wind":
			if f < 3:
				return _shown("wind0")
			return _shown("wind1", shiver)
		"sweep":
			if f < 1:
				return _shown("swing0", jolt)
			return _shown("swing%d" % ((f / 2) % 2))
		"aim":
			if f < 3:
				return _shown("aim0")
			return _shown("aim1", shiver)
		"throw":
			if f < 2:
				return _shown("throw0", jolt if f == 0 else Vector3.ONE)
			return _shown("throw1")
		"name":
			return _shown("throw1" if f < 2 else "name")
		"lowered":
			return _shown("bow")
		"spent":
			return _shown("spent%d" % posmod(floori(clock * 2.0), 2))
		"fall":
			return _shown("fall%d" % clampi(int(since / 0.55), 0, 3))
		"half_eaten":
			# The feast's swap (beta 4): drawn where and as fall3 was.
			return _shown("half_eaten")
		"dart_warn":
			# Set like a runner, then held lower, shaking.
			if f < 3:
				return _shown("dart0")
			return _shown("dart1", shiver)
		"dart":
			# Gone down the lane: drawn out along it as it goes, then as long as it is.
			if f < 2 and not still:
				return _shown("dash", Vector3(0.86, 0.92, 1.24) if f == 0 else Vector3(0.94, 0.97, 1.1))
			return _shown("dash")
		"skid":
			# Brought up short at the far end: squashed back on its heels.
			return _shown("skid", Vector3(1.1, 0.9, 0.84) if f == 0 and not still else Vector3.ONE)
		"wheel_warn":
			if f < 3:
				return _shown("wheel0")
			return _shown("wheel1", shiver)
		"wheel":
			if f < 2:
				return _shown("wheel_go", jolt if f == 0 else Vector3(1.05, 0.95, 1.05))
			return _shown("wheel_go")
		"ways_warn":
			if f < 3:
				return _shown("ways0")
			# Held over the four faces, swelling as the breath comes.
			var rise := 1.0 + 0.05 * clampf(t, 0.0, 1.0)
			return _shown("ways1", Vector3(rise, rise, rise) * shiver)
		"ways":
			# Driven down; it shudders with the breath while the four ways burn.
			if f < 2:
				return _shown("ways_hit", jolt if f == 0 else Vector3(1.05, 0.95, 1.05))
			return _shown("ways_hit", shiver)
	return _shown("stand%d" % posmod(floori(clock * 2.0), 2))


## A drawing by name, or the one it falls back to until it is cut.
static func _shown(name: String, squash := Vector3.ONE) -> Array:
	return [name if POSES.has(name) else String(FALLBACK.get(name, "stand0")), squash]


# ------------------------------------------------------------------ frames
static func spine_of(p: Dictionary) -> Array:
	return Knife.spine(Vector3(0, float(p.get("hip", 2.05)), float(p.get("fore", 0.0))), LENS, p.bend)


static func _fwd(d: Vector3) -> Vector3:
	var f := Vector3.BACK - d * d.z
	if f.length_squared() < 0.01:
		f = Vector3.UP - d * d.y
	return f.normalized()


## The body's own frame at the chest: x left, y up the body, z ahead of it.
static func _torso(pts: Array) -> Basis:
	var low: Vector3 = pts[1]
	var high: Vector3 = pts[3]
	var up := (high - low).normalized()
	var f := _fwd(up)
	return Basis(up.cross(f), up, f)


## The cluster's frame: origin in the middle of the neck's top, y up the neck, z
## where the face set ahead looks.
static func anchor(name: String) -> Transform3D:
	return anchor_of(POSES[name])


static func anchor_of(p: Dictionary) -> Transform3D:
	var pts: Array = spine_of(p)
	var top: Vector3 = pts[4]
	var sh: Vector3 = pts[3]
	var d := (top - sh).normalized()
	var f := _fwd(d)
	return Transform3D(Basis(d.cross(f), d, f), top + d * 0.22)


## Where a face sits on the cluster, turned `turn` round the neck, `droop` when it
## has been put out and hangs.
static func face_at(cluster: Transform3D, turn: float, tilt: float, droop: float) -> Transform3D:
	var spin := Basis(Vector3.UP, turn)
	var b: Basis = cluster.basis * spin * Basis(Vector3.RIGHT, droop - tilt)
	return Transform3D(Basis(b.x * FACE, b.y * FACE, b.z * FACE), cluster.origin + cluster.basis * (spin * Vector3(0.0, 0.12 - 0.60 * droop, 0.46 + 0.10 * droop)))


## The poses whose neck is bowed to the street: there the faces lie on the stones,
## for hung from the neck they would be upside down and under the street.
const ON_STONES := ["bow", "spent0", "spent1", "fall2", "fall3"]
## How high a face on the stones lies, in its own size: its back clear of the street.
const LAID := 0.7
## How far a face set down to be bitten is drawn down the page from where it hangs, in
## its own size, so that its biters stand at its brow and not on its eyes, and the Lead
## Rat's crown and count, printed over the Lead Rat's head, stand above it.
const PULL := 0.9


## A face on the stones in a bowed pose, from where face_at() hangs it (`xf`): under
## it, LAID over the street, looking up at the page, its crown out the way it looked and
## turned most of the way to the page's top, so that it is never printed upside down;
## the eagle on its cheek, so that its bill is seen whole. `pull`: the one set down to
## be bitten. `stack`: its place among the four, so that none is printed into another.
static func on_stones(kind: String, xf: Transform3D, pull: bool, stack: int) -> Transform3D:
	var s := xf.basis.get_scale().x
	var out := Vector3(xf.basis.z.x, 0.0, xf.basis.z.z)
	out = out.normalized() if out.length() > 0.001 else Vector3.FORWARD
	var a := atan2(out.x, -out.z) * 0.25
	var crown := Vector3(sin(a), 0.0, -cos(a))
	var b := Basis(crown.cross(Vector3.UP), crown, Vector3.UP)
	if kind == "eagle":
		b = Basis(Vector3.DOWN, crown, crown.cross(Vector3.UP))
	var at := Vector3(xf.origin.x, (LAID + 0.05 * float(stack)) * s, xf.origin.z)
	if pull:
		at += Vector3.BACK * PULL * s
	return Transform3D(Basis(b.x * s, b.y * s, b.z * s), at)


static func _even(n: int, w: float) -> Array:
	var out := []
	for i in n:
		out.append(w)
	return out


static func _along(path: Array, t: float) -> Vector3:
	var v := clampf(t, 0.0, 1.0) * float(path.size() - 1)
	var i := mini(int(v), path.size() - 2)
	var a: Vector3 = path[i]
	var b: Vector3 = path[i + 1]
	return a.lerp(b, v - float(i))


# ------------------------------------------------------------------ the body
static func body(name: String) -> Knife:
	var k := Knife.new()
	_body(k, POSES[name])
	return k


static func _body(k: Knife, p: Dictionary) -> void:
	var pts: Array = spine_of(p)
	var hip: Vector3 = pts[0]
	var sh: Vector3 = pts[3]
	var top: Vector3 = pts[4]
	var kneel: bool = p.get("kneel", false)
	var tf := _torso(pts)
	var hem := hip + Vector3(0, -minf(1.05, hip.y - 0.40), -0.12)
	if kneel:
		hem = hip + Vector3(0, -0.45, -0.40)
	var h := Knife.Hide.new([hem, hip, pts[1], pts[2], sh, top], [Vector2(0.80, 0.62), Vector2(0.72, 0.56), Vector2(0.80, 0.60), Vector2(1.04, 0.70), Vector2(1.20, 0.74), Vector2(0.46, 0.42)], 0.0, 3)
	k.skin(k.dark, h, 18, INK)
	# Lit by its own light (beta 4): the faces and the sword burn over it, so the front of
	# the body catches one great plane of bone from the breast to the hem, broad under
	# the faces and narrowing down the robe, its edges black where the cloth turns away.
	k.crest(h, 4.35, 0.35, 0.18, 0.02, 1.02, BONE)
	k.crest(h, 4.25, 2.35, -1.05, -1.25, 0.34, BONE)
	k.crest(h, 4.15, 2.6, 1.15, 1.32, 0.30, BONE)
	# And over its shoulders behind, under the faces, where a bowed or stooping body is
	# seen from above.
	k.crest(h, 4.55, 2.85, PI - 0.25, PI + 0.10, 0.80, BONE)
	# Folds cut back into the light: a family of black wedges down from the breast, none
	# as long as the next, and two across the belly where the robe is girt.
	for c: Array in [[3.95, 0.42, 1.55, 0.30, 0.11], [3.70, -0.20, 2.10, -0.34, 0.09], [3.25, 0.72, 0.85, 0.66, 0.10], [2.60, 0.05, 0.70, 0.12, 0.08], [3.10, -0.62, 2.35, -0.70, 0.07]]:
		k.gouge(h, Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], INK, 0.0, 0.045)
	k.gouge(h, Vector2(2.25, -0.70), Vector2(2.40, 0.85), 0.07, INK, 0.12, 0.045)
	# What light the body has is high on the chest, under the wings.
	k.gouge(h, Vector2(3.45, 0.95), Vector2(4.40, 0.55), 0.14, BONE)
	k.gouge(h, Vector2(3.30, -0.85), Vector2(4.25, -0.45), 0.12, BONE)
	_legs(k, p, hip)
	# The neck, and the capital the faces are set round, with its torc.
	var d := (top - sh).normalized()
	var f := _fwd(d)
	var x := d.cross(f)
	k.dark.tube([sh + d * 0.25, top, top + d * 0.44], [0.50, 0.44, 0.40], INK, 10)
	var ring: Array = []
	for i in 13:
		var a := TAU * float(i) / 12.0
		ring.append(top + d * 0.04 + (x * cos(a) + f * sin(a)) * 0.50)
	k.pale.tube(ring, _even(13, 0.075), BONE, 5)
	k.marks.gem(top + d * 0.04 + f * 0.57, f, 0.17, TRIM)
	_arms(k, p, sh, tf)
	var wing: Array = p.get("wing", WING)
	var cloak: Array = p.get("cloak", CLOAK)
	for s: float in [-1.0, 1.0]:
		var m := Vector3(s, 1.0, 1.0)
		var cw: Vector3 = cloak[0]
		var ct: Vector3 = cloak[1]
		var ctr: Vector3 = cloak[2]
		_wing(k, sh + tf * Vector3(s * 0.72, -0.28, 0.22), sh + tf * (cw * m), sh + tf * (ct * m + Vector3(0, 0, 0.07 * s)), (tf * (ctr * m)).normalized(), 1.55, 8, 0.4)
		var w1: Vector3 = wing[0]
		var w2: Vector3 = wing[1]
		var wtr: Vector3 = wing[2]
		if s > 0.0 and p.get("eaten", false):
			# Gnawed to its bones: the arm of the wing bare, three feathers left at its root.
			var root := sh + Vector3(s * 0.52, -0.05, -0.42)
			_wing(k, root, root.lerp(sh + w1 * m, 0.55), root.lerp(sh + w2 * m, 0.40), (wtr * m).normalized(), 1.1, 3, 1.0)
			k.pale.tube([root, sh + w1 * m, sh + w2 * m], [0.10, 0.09, 0.05], BONE, 6)
			for along: float in [0.35, 0.7]:
				var at: Vector3 = (sh + w1 * m).lerp(sh + w2 * m, along)
				k.pale.tube([at, at + (wtr * m).normalized() * 0.9 + Vector3(0, 0, 0.1)], [0.05, 0.015], BONE, 5)
			continue
		_wing(k, sh + Vector3(s * 0.52, -0.05, -0.42), sh + w1 * m, sh + w2 * m, (wtr * m).normalized(), 2.0, 9, 1.0)
	if p.get("eaten", false):
		# Its back, which is uppermost as it lies, opened from the girdle to the shoulders; a
		# bone of it dragged out on to the stones beside it.
		bitten(k, h, 1.3, 3.9, PI, 0.85, 5)
		bitten(k, h, 0.35, 1.0, PI + 0.9, 0.35, 2)
		_gnawed_bone(k, Vector3(2.3, 0.14, 1.9), Vector3(2.9, 0.14, 0.7), 0.13)
		_gnawed_bone(k, Vector3(-2.7, 0.12, 0.7), Vector3(-2.1, 0.12, 0.0), 0.10)


## Half eaten (beta 4; church/eaten.gd cuts the street's figures the same way): the black opened
## on a raw bed of red from `u0` to `u1` round `a`, `half` radians to either side at its widest,
## the ribs across it in bone, bowed up out of it, and its lip bitten black all round. Red is
## the rats': the only red on a Church figure.
static func bitten(k: Knife, h: Knife.Hide, u0: float, u1: float, a: float, half: float, ribs := 4) -> void:
	k.crest(h, u0, u1, a - 0.03, a + 0.03, half, Knife.RED, 0.05, k.pale)
	for j in ribs:
		var t := (j + 0.7) / (ribs + 0.6)
		var u := lerpf(u0, u1, t)
		var w := half * sin(PI * pow(t, 0.62)) * (1.12 - 0.35 * t) * 0.85
		# A rib across it, bowed up out of the red: a flat bar of bone, thick in its middle
		# (eight triangles, where a tube was forty-eight).
		var last := []
		for q in 5:
			var s := q / 4.0
			var at := u + 0.05 * s * signf(u1 - u0)
			var across := a + w * (2.0 * s - 1.0)
			var grow := 0.07 + 0.09 * sin(PI * s)
			var thick: float = [0.05, 0.085, 0.10, 0.085, 0.05][q]
			var now := [h.at(at - thick, across, grow), h.at(at + thick, across, grow)]
			if q:
				k.pale.quad(last[0], last[1], now[1], now[0], BONE, h.middle(at))
			last = now
	for j in 9:
		var t := (j + 0.5) / 9.0
		var u := lerpf(u0, u1, t)
		var w := half * sin(PI * pow(t, 0.62)) * (1.12 - 0.35 * t)
		for s: float in [-1.0, 1.0]:
			if (j + (1 if s > 0.0 else 0)) % 3 == 0:
				continue
			k.sliver(h.at(u, a + s * (w + 0.10), 0.075), h.at(u + 0.03, a + s * maxf(0.0, w - 0.18 - 0.08 * (j % 2)), 0.075), 0.06, h.out(u, a + s * w), INK)


static func _legs(k: Knife, p: Dictionary, hip: Vector3) -> void:
	var kneel: bool = p.get("kneel", false)
	var air: float = p.get("air", 0.0)
	var step: float = p.get("step", 0.1)
	var feet: Array = p.get("feet", [])
	var hooves: Array = p.get("hooves", [Vector3.BACK, Vector3.BACK])
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.36, -0.10, 0.0)
		var foot := Vector3(s * 0.46, 0.12, hip.z * 0.4 + step * s)
		if feet.size() == 2:
			# Set where the drawing puts them (the left first): braced, or flung out behind.
			foot = feet[0 if s > 0.0 else 1]
		var knee := top.lerp(foot, 0.5)
		if kneel:
			knee = Vector3(s * 0.52, 0.30, hip.z + 0.80)
			foot = Vector3(s * 0.56, 0.16, hip.z - 0.60)
			k.dark.tube([top, knee], [0.38, 0.32], INK, 8)
			k.dark.tube([knee, foot], [0.30, 0.20], INK, 8)
			_hoof(k, foot, s, Vector3(0, 0.3, -1.0).normalized())
			continue
		if air > 0.0:
			foot = top + Vector3(s * 0.14, -1.55, -0.45 + 0.30 * s * step)
			knee = top.lerp(foot, 0.5) + Vector3(0, 0, 0.10)
		# Their legs were straight.
		k.dark.tube([top, knee, foot + Vector3(0, 0.14, 0)], [0.38, 0.30, 0.22], INK, 8)
		var ahead: Vector3 = hooves[0 if s > 0.0 else 1]
		_hoof(k, foot, s, ahead.normalized())


## A calf's hoof, cloven, its horn burnished.
static func _hoof(k: Knife, at: Vector3, s: float, ahead: Vector3) -> void:
	for t: float in [-1.0, 1.0]:
		var toe := at + Vector3(t * 0.11, -0.03, 0.0)
		k.dark.tube([toe - ahead * 0.12 + Vector3(0, 0.12, 0), toe + ahead * 0.10 + Vector3(0, 0.02, 0), toe + ahead * 0.30 + Vector3(t * 0.03, -0.05, 0)], [0.15, 0.13, 0.04], DARK, 6)
	k.sliver(at + Vector3(s * 0.13, 0.16, 0.0), at + ahead * 0.26 + Vector3(s * 0.10, -0.02, 0.0), 0.09, Vector3(s * 0.6, 0.6, 0.5).normalized())


## The hands of a man, under the wings.
static func _arms(k: Knife, p: Dictionary, sh: Vector3, tf: Basis) -> void:
	for s: float in [-1.0, 1.0]:
		var from_at := sh + tf * Vector3(s * 0.88, -0.22, 0.05)
		var to: Vector3 = p.get("left" if s > 0.0 else "right", Vector3(s * 1.2, 3.6, 1.0))
		var bend := (tf * Vector3(s * 0.8, -0.5, -0.3)).normalized()
		var elbow := k.limb(k.dark, from_at, to, Vector2(1.25, 1.2), bend, [0.32, 0.28, 0.24, 0.22, 0.16], INK, 8)
		var way := (to - elbow).normalized()
		var up := Vector3.UP - way * way.y
		if up.length_squared() < 0.01:
			up = Vector3.BACK
		up = up.normalized()
		var top := Vector3.UP - (elbow - from_at).normalized() * (elbow - from_at).normalized().y
		if top.length_squared() < 0.01:
			top = Vector3.BACK
		top = top.normalized()
		k.sliver(from_at.lerp(elbow, 0.15) + top * 0.27, from_at.lerp(elbow, 0.92) + top * 0.21, 0.09, top)
		k.hand(k.pale, to, way, up, 0.95, float(p.get("open", 0.7)), LINEN, 0.45, s)


## A wing: its arm from `root` by `wrist` to `tip`; the feathers fall from it the
## way `trail` goes at the root and run on past the tip at the end. Two rows, the
## coverts over the flights; the light on some of their upper edges.
static func _wing(k: Knife, root: Vector3, wrist: Vector3, tip: Vector3, trail: Vector3, long: float, n: int, lit: float) -> void:
	var arm: Array = Knife.curve([root, wrist, tip], 4)
	k.dark.tube(arm, Knife.taper(0.22, 0.06, arm.size(), 0.05), INK, 6)
	var beyond := (tip - wrist).normalized()
	var plane := (wrist - root).cross(tip - wrist)
	if plane.length_squared() < 0.0001:
		plane = trail.cross(beyond)
	plane = plane.normalized()
	# The vane: one black sheet from the arm out to where the flights part, so the
	# wing is one mass with a torn edge, not a fan of sticks.
	var last_a := Vector3.ZERO
	var last_b := Vector3.ZERO
	for i in 13:
		var t := float(i) / 12.0
		var at := _along(arm, t)
		var way := trail.lerp(beyond, pow(t, 1.7)).normalized()
		var reach := long * (0.48 + 0.52 * t) * 0.72 * (1.0 - 0.6 * smoothstep(0.86, 1.0, t))
		var out_at := at + way * reach
		if i > 0:
			for side: float in [-1.0, 1.0]:
				k.dark.quad(last_a, at, out_at, last_b, INK, (last_a + out_at) * 0.5 - plane * (0.3 * side))
		last_a = at
		last_b = out_at
	for row in 2:
		var count := n if row == 0 else n - 2
		for i in count:
			var t := (float(i) + 0.35 + 0.5 * float(row)) / float(count)
			t = minf(t, 0.98)
			var at := _along(arm, t)
			var way := trail.lerp(beyond, pow(t, 1.7)).normalized()
			var across := plane.cross(way)
			if across.length_squared() < 0.01:
				across = _along(arm, minf(1.0, t + 0.05)) - _along(arm, maxf(0.0, t - 0.05))
			var length := long * (0.48 + 0.52 * t) * (1.0 - 0.12 * float((i * 5) % 3)) * (1.0 if row == 0 else 0.55)
			var width := (0.40 if row == 0 else 0.36) * (0.8 + 0.4 * t)
			var shine := (row == 0 and (i % 2 == 0 or t > 0.8) and lit > 0.5) or (row == 1 and i % 3 == 1)
			_feather(k, at + plane * (0.05 * float(row)), way, across.normalized(), length, width, shine)
	_wing_light(k, arm, trail, beyond, long, plane, lit)
	# The leading edge catches the light: a long cut of bone along the arm, broken at the
	# wrist, fat where it turns and gone at the tip, so the wing holds its edge in the swarm.
	var face := (plane * signf(plane.y + plane.z + 0.001) + Vector3(0, 0.6, 0.6)).normalized()
	var top := Vector3(0, 0.10, 0.04)
	k.sliver(_along(arm, 0.06) + top, _along(arm, 0.50) + top, 0.11 + 0.05 * lit, face)
	k.sliver(_along(arm, 0.54) + top, _along(arm, 0.97) + top * 0.6, 0.08 + 0.05 * lit, face)


## How far a wing's light runs out from its arm, and the rays that run on from it: each
## [share of the vane, length of the ray beyond it], none as long as the next.
const GLOW := [[0.50, 0.0], [0.56, 0.55], [0.48, 0.20], [0.62, 0.80], [0.52, 0.0], [0.58, 0.45], [0.66, 0.95], [0.50, 0.25], [0.60, 0.70], [0.54, 0.0], [0.64, 0.50], [0.46, 0.30], [0.40, 0.0]]


## The near side of a wing lit by the Cherub's own fire (beta 4): one sheet of bone from
## the arm out over the roots of the feathers, printed flat on both faces of the wing,
## its far edge torn, and rays of uneven length run on from it along the flights and die
## in their black. The arm itself and the feathers' ends stay black, so the wing is still
## one black shape with its light inside it.
static func _wing_light(k: Knife, arm: Array, trail: Vector3, beyond: Vector3, long: float, plane: Vector3, lit: float) -> void:
	var n := GLOW.size() - 1
	var share := 0.78 + 0.22 * lit
	var last_in := Vector3.ZERO
	var last_out := Vector3.ZERO
	for i in n + 1:
		var t := float(i) / float(n)
		var at := _along(arm, t)
		var way := trail.lerp(beyond, pow(t, 1.7)).normalized()
		var reach := long * (0.48 + 0.52 * t) * 0.72 * (1.0 - 0.6 * smoothstep(0.86, 1.0, t))
		var g: Array = GLOW[i]
		var start := at + way * 0.16
		var edge := at + way * maxf(0.2, reach * float(g[0]) * share)
		if i > 0:
			for side: float in [-1.0, 1.0]:
				var o := plane * (0.085 if side > 0.0 else -0.035)
				var mid := (last_in + edge) * 0.5 + o
				k.marks.quad(last_in + o, start + o, edge + o, last_out + o, BONE, mid - plane * side)
		if float(g[1]) > 0.0:
			var ray := long * float(g[1]) * (0.30 + 0.25 * lit) * (0.6 + 0.4 * t)
			for side: float in [-1.0, 1.0]:
				var o := plane * (0.09 if side > 0.0 else -0.04)
				k.sliver(edge - way * 0.25 + o, edge + way * ray + o, 0.13 + 0.05 * lit, plane * side)
		last_in = start
		last_out = edge


static func _feather(k: Knife, root: Vector3, way: Vector3, across: Vector3, length: float, width: float, lit: bool) -> void:
	var xf := Knife.set_to(root, way, across)
	var w := width
	var line := [Vector2(-0.45 * w, -0.05), Vector2(0.42 * w, -0.05), Vector2(0.62 * w, 0.42 * length), Vector2(0.38 * w, 0.84 * length), Vector2(0.06 * w, length), Vector2(-0.30 * w, 0.80 * length), Vector2(-0.52 * w, 0.36 * length)]
	k.plate(k.dark, line, xf, 0.05, INK)
	if lit:
		for z: float in [0.035, -0.035]:
			k.sliver(xf * Vector3(0.40 * w, 0.10 * length, z), xf * Vector3(0.20 * w, 0.84 * length, z), 0.10, xf.basis.z * signf(z))


# ------------------------------------------------------------------ the four faces
## One face at `xf` (origin on the capital, +Z where it looks). state: "up" (lit: the
## light cut on its one great feature, the eyes narrow), "low" (set down to be bitten:
## cut LOW_GROW larger and turned the other way round, a face of bone in its black
## mane, horns or hair, the eyes wide), "out" (bitten out: no light left in it, the
## sockets ash), and "roar": the lion's roar, and every face's breath down its way in
## the Four Ways, the mouth open on the enemy's ink. Every size is cut at the scale of `xf`, so
## the contact sheet is the face the game sets on the neck.
static func face(k: Knife, kind: String, state: String, xf: Transform3D) -> void:
	if state == "low":
		xf = Transform3D(xf.basis * LOW_GROW, xf.origin)
	if kind == "ox":
		_ox(k, state, xf)
	elif kind == "lion":
		_lion(k, state, xf)
	elif kind == "eagle":
		_eagle(k, state, xf)
	else:
		_man(k, state, xf)


## A number between  and  that is never the same twice running.
static func _vary(seed: float, a: float, b: float) -> float:
	return lerpf(a, b, 0.5 + 0.5 * sin(seed * 2.399 + 0.7))


static func _m(xf: Transform3D) -> float:
	return xf.basis.get_scale().x


static func _skull(k: Knife, xf: Transform3D, pts: Array, sizes: Array, pale := false) -> Knife.Hide:
	var m := _m(xf)
	var at: Array = []
	for q: Vector3 in pts:
		at.append(xf * q)
	var big: Array = []
	for s: Vector2 in sizes:
		big.append(s * m)
	var h := Knife.Hide.new(at, big, 0.0, 3, Callable(), xf.basis * Vector3.UP)
	k.skin(k.pale if pale else k.dark, h, 14, BONE if pale else INK)
	return h


## A small lump on the face (a pad, a chin, a nose): an egg from `a` to `b`.
static func _lump(k: Knife, xf: Transform3D, a: Vector3, b: Vector3, size: Vector2, tone: Color) -> void:
	var m := _m(xf)
	var h := Knife.Hide.new([xf * a, xf * a.lerp(b, 0.5), xf * b], [size * m * 0.8, size * m, size * m * 0.55], 0.0, 2, Callable(), xf.basis * Vector3.UP)
	k.skin(k.dark if tone != BONE else k.pale, h, 9, tone)


## A cut laid on the face, in face space.
static func _slit(k: Knife, xf: Transform3D, from: Vector3, to: Vector3, width: float, out: Vector3, ink := BONE) -> void:
	k.sliver(xf * from, xf * to, width * _m(xf), (xf.basis * out).normalized(), ink)


static func _eyes(k: Knife, xf: Transform3D, state: String, at: Vector3, out_dir: Vector3, size: float, slant := 0.25) -> void:
	var m := _m(xf)
	if state in ["up", "roar"]:
		# A face lit by its own light (beta 4): the eyes are narrow black slits in the bone,
		# a socket of shadow over each and the light caught on the lower lid.
		for s: float in [-1.0, 1.0]:
			var c: Vector3 = xf * Vector3(at.x * s, at.y, at.z)
			var n: Vector3 = (xf.basis * Vector3(out_dir.x * s, out_dir.y, out_dir.z)).normalized()
			var across: Vector3 = (xf.basis * Vector3(1.0, slant * s, 0.0)).normalized()
			var up: Vector3 = (xf.basis * Vector3.UP).normalized()
			k.sliver(c - across * size * 1.35 * m + up * size * 0.55 * m + n * 0.03 * m, c + across * size * 1.25 * m + up * size * 0.35 * m + n * 0.03 * m, size * 0.85 * m, n, INK)
			k.sliver(c - across * size * 1.05 * m + n * 0.05 * m, c + across * size * 1.15 * m + n * 0.05 * m, size * 0.62 * m, n, INK)
		return
	for s: float in [-1.0, 1.0]:
		var c: Vector3 = xf * Vector3(at.x * s, at.y, at.z)
		var n: Vector3 = (xf.basis * Vector3(out_dir.x * s, out_dir.y, out_dir.z)).normalized()
		var across: Vector3 = (xf.basis * Vector3(1.0, slant * s, 0.0)).normalized()
		if state == "out":
			# Bitten out: the socket gone to ash, a black hole in it.
			k.marks.gem(c + n * 0.03 * m, n, size * 1.4 * m, GREY)
			k.marks.gem(c + n * 0.08 * m, n, size * 0.8 * m, INK)
		elif state == "low":
			# Set down and staring: a black almond, the enemy's ink in it, a spark of bone.
			k.sliver(c - across * size * 1.55 * m + n * 0.03 * m, c + across * size * 1.55 * m + n * 0.03 * m, size * 0.95 * m, n, INK)
			k.marks.gem(c + n * 0.09 * m, n, size * 0.66 * m, TRIM)
			k.marks.gem(c + n * 0.13 * m + across * size * 0.22 * m, n, size * 0.24 * m, BONE)
		else:
			k.sliver(c - across * size * 1.1 * m + n * 0.02 * m, c + across * size * 1.1 * m + n * 0.02 * m, size * 0.8 * m, n)


## A lock of hair, a tongue of beard or forelock: a black blade, its light on one edge.
static func _lock(k: Knife, xf: Transform3D, root: Vector3, way: Vector3, length: float, width: float, lit: bool) -> void:
	var m := _m(xf)
	length *= m
	width *= m
	var across := way.cross(Vector3.BACK)
	if across.length_squared() < 0.01:
		across = Vector3.RIGHT
	var txf := Knife.set_to(xf * root, xf.basis * way, xf.basis * across.normalized())
	k.plate(k.dark, [Vector2(-width, 0.0), Vector2(width, 0.0), Vector2(width * 0.5, length * 0.6), Vector2(0.02 * m, length), Vector2(-width * 0.6, length * 0.55)], txf, 0.05 * m, INK)
	if lit:
		k.sliver(txf * Vector3(width * 0.3, 0.06 * m, 0.035 * m), txf * Vector3(0.0, length * 0.8, 0.035 * m), 0.09 * m, txf.basis.z)


## A lock of mane, curled like a flame: a tapering black tube in face space.
static func _flame_lock(k: Knife, xf: Transform3D, root: Vector3, way: Vector3, side: Vector3, long: float, wide: float, lit: bool) -> void:
	var m := _m(xf)
	var path := [root, root + way * long * 0.5 + side * long * 0.10, root + way * long * 0.92 + side * long * 0.36, root + way * long * 1.10 + side * long * 0.78]
	var pts: Array = []
	for p: Vector3 in path:
		pts.append(xf * p)
	k.dark.tube(pts, [wide * m, wide * 0.82 * m, wide * 0.46 * m, 0.012 * m], INK, 5)
	if lit:
		var on := (Vector3(0.0, 0.45, 1.0) + way * 0.2).normalized()
		k.sliver(xf * (path[0] + way * long * 0.12 + on * wide * 0.85), xf * (path[2] + on * wide * 0.4), wide * 0.36 * m, (xf.basis * on).normalized())


## An upright face: the hide runs down it from the crown to the chin with its front
## where the face looks (+Z), so the page sees a face and not a snout end on.
static func _mask(k: Knife, xf: Transform3D, pts: Array, sizes: Array, pale := false) -> Knife.Hide:
	var m := _m(xf)
	var at: Array = []
	for q: Vector3 in pts:
		at.append(xf * q)
	var big: Array = []
	for s: Vector2 in sizes:
		big.append(s * m)
	var h := Knife.Hide.new(at, big, 0.0, 3, Callable(), xf.basis * Vector3.BACK)
	k.skin(k.pale if pale else k.dark, h, 14, BONE if pale else INK)
	return h


## The ox: a brow as broad as a door with the forelock curled on it, the long face
## narrowing to a square muzzle, the nostrils cut in it, and the horns, which are
## what is seen of it first.
static func _ox(k: Knife, state: String, xf: Transform3D) -> void:
	var m := _m(xf)
	var dead := state == "out"
	var low := state == "low"
	var lit := not dead and not low
	var h := _mask(k, xf, [Vector3(0, 0.38, 0.04), Vector3(0, 0.22, 0.12), Vector3(0, -0.02, 0.18), Vector3(0, -0.28, 0.22), Vector3(0, -0.46, 0.24)],
		[Vector2(0.30, 0.16), Vector2(0.43, 0.22), Vector2(0.31, 0.20), Vector2(0.23, 0.18), Vector2(0.25, 0.15)], not dead)
	# The muzzle, broad and square: bone on the lit face, black on the bone one.
	var snout := Knife.Hide.new([xf * Vector3(0, -0.28, 0.25), xf * Vector3(0, -0.43, 0.28), xf * Vector3(0, -0.57, 0.25)],
		[Vector2(0.27, 0.18) * m, Vector2(0.31, 0.20) * m, Vector2(0.27, 0.13) * m], 0.0, 2, Callable(), xf.basis * Vector3.BACK)
	k.skin(k.pale if lit else k.dark, snout, 12, BONE if lit else (DARK if dead else INK))
	if state == "roar":
		# Its breath: the jaw dropped under the muzzle, the enemy's inside it.
		k.dark.tube([xf * Vector3(0, -0.50, 0.22), xf * Vector3(0, -0.74, 0.34), xf * Vector3(0, -0.86, 0.40)], [0.20 * m, 0.16 * m, 0.08 * m], INK, 7)
		k.plate(k.pale, [Vector2(-0.18 * m, 0.0), Vector2(0.18 * m, 0.0), Vector2(0.13 * m, 0.30 * m), Vector2(-0.13 * m, 0.30 * m)], Knife.set_to(xf * Vector3(0, -0.56, 0.47), (xf.basis * Vector3(0, -0.8, 0.6)).normalized(), xf.basis * Vector3.RIGHT), 0.04 * m, TRIM)
	if not dead:
		var cut := INK if lit else BONE
		for s: float in [-1.0, 1.0]:
			# The nostrils, commas turned out: black in bone, bone in black.
			_slit(k, xf, Vector3(0.06 * s, -0.40, 0.49), Vector3(0.20 * s, -0.48, 0.44), 0.05, Vector3(0.3 * s, 0.1, 1.0), cut)
		_slit(k, xf, Vector3(-0.17, -0.56, 0.40), Vector3(0.17, -0.57, 0.40), 0.03, Vector3(0, -0.2, 1.0), cut)
	if lit:
		# Lit from within: the long face is bone, the shadow of the brow falls on the eyes
		# and one side of the face turns away into black.
		for s: float in [-1.0, 1.0]:
			_slit(k, xf, Vector3(0.10 * s, 0.28, 0.33), Vector3(0.38 * s, 0.21, 0.24), 0.075, Vector3(0.3 * s, 0.5, 0.8), INK)
		_slit(k, xf, Vector3(-0.22, 0.12, 0.27), Vector3(-0.18, -0.30, 0.30), 0.10, Vector3(-0.6, 0.0, 0.8), INK)
		_slit(k, xf, Vector3(-0.15, -0.06, 0.34), Vector3(-0.10, -0.26, 0.36), 0.05, Vector3(-0.4, 0.0, 0.9), INK)
	elif low:
		# Set down: the brow throws its shadow on the eyes.
		for s: float in [-1.0, 1.0]:
			_slit(k, xf, Vector3(0.10 * s, 0.27, 0.33), Vector3(0.38 * s, 0.20, 0.24), 0.07, Vector3(0.3 * s, 0.5, 0.8), INK)
	for s: float in [-1.0, 1.0]:
		var horn: Array = []
		for q: Vector3 in [Vector3(0.24, 0.36, 0.06), Vector3(0.56, 0.40, 0.02), Vector3(0.80, 0.58, 0.07), Vector3(0.85, 0.86, 0.17), Vector3(0.69, 1.04, 0.29)]:
			horn.append(xf * Vector3(q.x * s, q.y, q.z))
		k.whip(k.dark if dead else k.pale, horn, 0.15 * m, 0.016 * m, GREY if dead else BONE, 6)
		# An ear out to the side under the horn, like a leaf.
		var exf := Knife.set_to(xf * Vector3(0.36 * s, 0.24, 0.06), xf.basis * Vector3(s, -0.40, -0.15).normalized(), xf.basis * Vector3(0, 0.3, 1.0))
		k.plate(k.dark, [Vector2(0.0, 0.0), Vector2(0.11 * m, 0.10 * m), Vector2(0.10 * m, 0.30 * m), Vector2(0.0, 0.40 * m), Vector2(-0.08 * m, 0.24 * m), Vector2(-0.09 * m, 0.08 * m)], exf, 0.05 * m, INK)
		if lit:
			k.sliver(exf * Vector3(0.0, 0.08 * m, 0.04 * m), exf * Vector3(0.01 * m, 0.33 * m, 0.04 * m), 0.04 * m, exf.basis.z)
	# The forelock: curls tumbling from the poll on to the brow.
	for i in 5:
		var x := (float(i) - 2.0) * 0.085
		_lock(k, xf, Vector3(x, 0.40, 0.14 + 0.03 * float(i % 2)), Vector3(x * 0.6, -1.0, 0.45).normalized(), 0.24 + 0.07 * float((i * 3) % 2), 0.085, lit and i == 3)
	_eyes(k, xf, state, Vector3(0.33, 0.14, 0.25), Vector3(1.0, 0.15, 0.7), 0.11)


## The lion: a short, broad muzzle of bone with the black nose on it, the face in a
## great ruff of mane like flames, swept back and none the length of the next.
static func _lion(k: Knife, state: String, xf: Transform3D) -> void:
	var m := _m(xf)
	var dead := state == "out"
	var low := state == "low"
	var roar := state == "roar"
	var lit := not dead and not low
	# The ruff behind the face: short broad locks curled like flames all round it,
	# longest at the cheeks and under the jaw.
	for ring in 2:
		var n := 11 if ring == 0 else 9
		for i in n:
			var a := TAU * (float(i) + _vary(float(i * 3 + ring), 0.2, 0.8)) / float(n) + 0.3 * float(ring)
			var radial := Vector3(cos(a), sin(a), 0.0)
			var root := Vector3(cos(a) * 0.26, sin(a) * 0.30 - 0.03, 0.04 - 0.12 * float(ring))
			var long := (0.30 + 0.17 * float(ring)) * _vary(float(i * 7 + ring * 5) + 0.5, 0.75, 1.25) * (1.25 if sin(a) < -0.3 else 1.0)
			var way := (radial + Vector3(0.0, 0.0, -0.30 - 0.30 * float(ring))).normalized()
			var side := Vector3(-sin(a), cos(a), 0.0) * (1.0 if cos(a) > 0.0 else -1.0)
			# Set down, the inner ruff is lit on every other lock: a ring of flames round
			# the bone, so that the mane is told from the black body it lies on.
			_flame_lock(k, xf, root, way, side, long, 0.21 - 0.02 * float(ring), ring == 0 and (i % 3 != 0 if lit else low and i % 2 == 0))
	var h := _mask(k, xf, [Vector3(0, 0.30, 0.04), Vector3(0, 0.16, 0.13), Vector3(0, -0.02, 0.19), Vector3(0, -0.18, 0.21), Vector3(0, -0.32, 0.15)],
		[Vector2(0.21, 0.14), Vector2(0.30, 0.20), Vector2(0.27, 0.22), Vector2(0.22, 0.24), Vector2(0.13, 0.12)], not dead)
	# The muzzle: two pads of bone under a broad black nose, and the chin.
	var pad := DARK if dead else BONE
	for s: float in [-1.0, 1.0]:
		_lump(k, xf, Vector3(0.07 * s, -0.13, 0.41), Vector3(0.11 * s, -0.21, 0.44), Vector2(0.10, 0.09), pad)
		if not dead:
			for j in 3:
				k.marks.gem(xf * Vector3((0.08 + 0.045 * float(j)) * s, -0.17 - 0.03 * float(j % 2), 0.51 - 0.03 * float(j)), (xf.basis * Vector3(0.4 * s, 0.0, 1.0)).normalized(), 0.022 * m, INK)
	if not roar:
		_lump(k, xf, Vector3(0, -0.29, 0.31), Vector3(0, -0.35, 0.35), Vector2(0.08, 0.07), pad)
	k.dark.tube([xf * Vector3(-0.085, -0.05, 0.47), xf * Vector3(0, -0.08, 0.51), xf * Vector3(0.085, -0.05, 0.47)], [0.04 * m, 0.065 * m, 0.04 * m], INK, 6)
	k.dark.tube([xf * Vector3(0, -0.08, 0.50), xf * Vector3(0, -0.15, 0.51)], [0.03 * m, 0.02 * m], INK, 5)
	for s: float in [-1.0, 1.0]:
		if low:
			break
		# The brows, heavy black ridges.
		k.dark.tube([xf * Vector3(0.04 * s, 0.17, 0.35), xf * Vector3(0.18 * s, 0.19, 0.31), xf * Vector3(0.27 * s, 0.13, 0.21)], [0.05 * m, 0.065 * m, 0.035 * m], INK, 5)
	if lit:
		# Lit from within: a face of bone in the black ruff, the frown and the lines of the
		# mouth cut black into it, and the cheek away from the light in shadow.
		for s: float in [-1.0, 1.0]:
			_slit(k, xf, Vector3(0.03 * s, 0.23, 0.33), Vector3(0.20 * s, 0.27, 0.27), 0.045, Vector3(0.3 * s, 0.5, 0.8), INK)
			_slit(k, xf, Vector3(0.02 * s, -0.16, 0.49), Vector3(0.16 * s, -0.26, 0.43), 0.035, Vector3(0.3 * s, 0.0, 1.0), INK)
		_slit(k, xf, Vector3(-0.24, 0.10, 0.22), Vector3(-0.18, -0.22, 0.28), 0.09, Vector3(-0.6, 0.0, 0.8), INK)
	elif low:
		for s: float in [-1.0, 1.0]:
			# A frown, and the lines of the mouth from the nose.
			_slit(k, xf, Vector3(0.03 * s, 0.23, 0.33), Vector3(0.20 * s, 0.27, 0.27), 0.04, Vector3(0.3 * s, 0.5, 0.8), INK)
			_slit(k, xf, Vector3(0.02 * s, -0.16, 0.49), Vector3(0.15 * s, -0.25, 0.43), 0.03, Vector3(0.3 * s, 0.0, 1.0), INK)
	if roar:
		# The jaw down; inside it is the enemy's, the fangs bone.
		k.dark.tube([xf * Vector3(0, -0.22, 0.28), xf * Vector3(0, -0.44, 0.38), xf * Vector3(0, -0.57, 0.42)], [0.17 * m, 0.14 * m, 0.08 * m], INK, 7)
		k.plate(k.pale, [Vector2(-0.16 * m, 0.0), Vector2(0.16 * m, 0.0), Vector2(0.12 * m, 0.34 * m), Vector2(-0.12 * m, 0.34 * m)], Knife.set_to(xf * Vector3(0, -0.20, 0.42), (xf.basis * Vector3(0, -0.75, 0.66)).normalized(), xf.basis * Vector3.RIGHT), 0.04 * m, TRIM)
		for s: float in [-1.0, 1.0]:
			k.plate(k.pale, [Vector2(-0.05 * m, 0.0), Vector2(0.05 * m, 0.0), Vector2(0.0, 0.19 * m)], Knife.set_to(xf * Vector3(0.10 * s, -0.20, 0.49), (xf.basis * Vector3(0, -1.0, 0.1)).normalized(), xf.basis * Vector3.RIGHT), 0.03 * m, BONE)
			k.plate(k.pale, [Vector2(-0.04 * m, 0.0), Vector2(0.04 * m, 0.0), Vector2(0.0, 0.15 * m)], Knife.set_to(xf * Vector3(0.08 * s, -0.50, 0.46), (xf.basis * Vector3(0, 1.0, 0.25)).normalized(), xf.basis * Vector3.RIGHT), 0.03 * m, BONE)
	_eyes(k, xf, state if not roar else "up", Vector3(0.13, 0.08, 0.36), Vector3(0.3, 0.2, 1.0), 0.085 if low else 0.10, 0.3)


## The eagle: a great hooked bill of bone under a heavy black brow, and a crest that
## stands up off the crown and is swept back.
static func _eagle(k: Knife, state: String, xf: Transform3D) -> void:
	var m := _m(xf)
	var dead := state == "out"
	var low := state == "low"
	var lit := not dead and not low
	var h := _skull(k, xf, [Vector3(0, -0.02, -0.10), Vector3(0, 0.04, 0.12), Vector3(0, 0.03, 0.30), Vector3(0, 0.0, 0.38)],
		[Vector2(0.25, 0.27), Vector2(0.27, 0.28), Vector2(0.21, 0.20), Vector2(0.15, 0.13)], not dead)
	var beak: Array = []
	for q: Vector3 in [Vector3(0, 0.07, 0.26), Vector3(0, 0.10, 0.56), Vector3(0, 0.04, 0.86), Vector3(0, -0.16, 1.02), Vector3(0, -0.40, 0.97)]:
		beak.append(xf * q)
	# The bill black on the bone head (lit from within, beta 4), its ridge lit.
	k.whip(k.dark, beak, 0.21 * m, 0.02 * m, DARK if dead else INK, 7)
	if state == "roar":
		# Its breath: the lower bill dropped wide, the enemy's tongue up out of it.
		k.dark.tube([xf * Vector3(0, -0.10, 0.30), xf * Vector3(0, -0.34, 0.56), xf * Vector3(0, -0.46, 0.70)], [0.12 * m, 0.08 * m, 0.02 * m], INK, 5)
		k.plate(k.pale, [Vector2(-0.12 * m, 0.0), Vector2(0.12 * m, 0.0), Vector2(0.07 * m, 0.30 * m), Vector2(0.0, 0.42 * m), Vector2(-0.07 * m, 0.30 * m)], Knife.set_to(xf * Vector3(0, -0.08, 0.40), (xf.basis * Vector3(0, -0.55, 0.85)).normalized(), xf.basis * Vector3.RIGHT), 0.04 * m, TRIM)
	else:
		k.dark.tube([xf * Vector3(0, -0.07, 0.34), xf * Vector3(0, -0.13, 0.58), xf * Vector3(0, -0.17, 0.70)], [0.11 * m, 0.08 * m, 0.02 * m], INK, 5)
	if not dead:
		_slit(k, xf, Vector3(0, 0.28, 0.40), Vector3(0, 0.14, 0.92), 0.09 if lit else 0.08, Vector3(0, 1.0, 0.3))
		if lit:
			_slit(k, xf, Vector3(0.10, 0.10, 0.62), Vector3(0.04, -0.22, 0.96), 0.05, Vector3(1.0, 0.3, 0.3))
	for i in 5:
		var x := (float(i) - 2.0) / 2.0
		_feather(k, xf * Vector3(x * 0.16, 0.16 - 0.04 * absf(x), -0.06 - 0.06 * absf(x)), (xf.basis * Vector3(x * 0.6, 0.40, -1.0)).normalized(), (xf.basis * Vector3(1.0, -x * 0.6, 0.0)).normalized(), (0.38 + 0.10 * float(i % 2) - 0.08 * absf(x)) * m, 0.22 * m, lit and i % 2 == 1)
	for i in 4:
		var x := (float(i) - 1.5) * 0.14
		_lock(k, xf, Vector3(x, -0.16, 0.02), Vector3(x * 0.9, -1.0, -0.40).normalized(), 0.40 + 0.06 * float(i % 2), 0.10, false)
	for s: float in [-1.0, 1.0]:
		# The brow: a black shelf jutting over the eye.
		var brow := 0.6 if low else 1.0
		k.dark.tube([xf * Vector3(0.04 * s, 0.22, 0.40), xf * Vector3(0.20 * s, 0.22, 0.33), xf * Vector3(0.30 * s, 0.12, 0.18)], [0.08 * m * brow, 0.10 * m * brow, 0.03 * m], INK, 5)
		if lit:
			# Lit from within: the bone head, the brow's shadow down the cheek behind the eye.
			k.sliver(xf * Vector3(0.22 * s, -0.02, 0.32), xf * Vector3(0.27 * s, -0.14, 0.06), 0.08 * m, (xf.basis * Vector3(s, 0.0, 0.5)).normalized(), INK)
	if lit:
		k.gouge(h, Vector2(0.3, -1.9), Vector2(2.2, -2.2), 0.09 * m, INK)
	_eyes(k, xf, state, Vector3(0.17, 0.08, 0.31), Vector3(1.0, 0.20, 0.50), 0.11)


## The man: grave, the hair long and straight, the beard forked; the face in the
## dark with the light cut down one side of it, brow, cheek and the bridge of the nose.
static func _man(k: Knife, state: String, xf: Transform3D) -> void:
	var m := _m(xf)
	var dead := state == "out"
	var low := state == "low"
	var lit := not dead and not low
	# Set down, the face is broader than the hair round it: the bone is what is found
	# under the swarm, and a man's face is narrower than a beast's.
	var w := 1.3 if low else 1.0
	var roar := state == "roar"
	_skull(k, xf, [Vector3(0, -0.06, -0.05), Vector3(0, 0.02, 0.16), Vector3(0, 0.0, 0.34), Vector3(0, -0.05, 0.42)],
		[Vector2(0.26 * w, 0.36), Vector2(0.28 * w, 0.38 + 0.2 * (w - 1.0)), Vector2(0.24 * w, 0.33), Vector2(0.15 * w, 0.20)], not dead)
	if roar:
		# Its breath: the mouth thrown open under the nose, the enemy's inside it.
		k.plate(k.pale, [Vector2(-0.15 * m, 0.0), Vector2(0.15 * m, 0.0), Vector2(0.11 * m, 0.30 * m), Vector2(-0.11 * m, 0.30 * m)], Knife.set_to(xf * Vector3(0, -0.14, 0.55), (xf.basis * Vector3(0, -1.0, 0.30)).normalized(), xf.basis * Vector3.RIGHT), 0.04 * m, TRIM)
	k.dark.tube([xf * Vector3(0, 0.12, -0.16), xf * Vector3(0, 0.30, 0.02), xf * Vector3(0, 0.31, 0.22)], [0.31 * m * w, 0.28 * m * w, 0.12 * m * w], INK, 8)
	if not dead:
		# Seen from the brow as it lies, the hair comes down over the forehead, parted
		# off the middle, so that the bone is a face and not a bare skull.
		for s: float in [-1.0, 1.0]:
			k.dark.tube([xf * Vector3(0.03 * s, 0.44, 0.30), xf * Vector3(0.20 * s, 0.38 - 0.03 * s, 0.33), xf * Vector3(0.36 * s, 0.18, 0.22)], [0.07 * m, 0.10 * m, 0.05 * m], INK, 6)
	for i in 7:
		var x := (float(i) - 3.0) / 3.0
		_lock(k, xf, Vector3(x * 0.28 * w, 0.26 - 0.10 * absf(x), 0.10 - 0.15 * absf(x)), Vector3(x * 0.24, -1.0, -0.28).normalized(), (0.80 + 0.16 * float(i % 2)) / w, 0.13, lit and i in [1, 4, 6])
	# The beard: one long blade, forked at the end.
	var bxf := Knife.set_to(xf * Vector3(0, -0.40 if roar else -0.22, 0.40), (xf.basis * Vector3(0, -1.0, 0.18)).normalized(), xf.basis * Vector3.RIGHT)
	k.plate(k.dark, [Vector2(-0.22 * m, 0.0), Vector2(0.22 * m, 0.0), Vector2(0.17 * m, 0.40 * m), Vector2(0.11 * m, 0.66 * m), Vector2(0.03 * m, 0.48 * m), Vector2(-0.05 * m, 0.64 * m), Vector2(-0.14 * m, 0.40 * m)], bxf, 0.08 * m, INK)
	if lit:
		k.sliver(bxf * Vector3(0.15 * m, 0.06 * m, 0.05 * m), bxf * Vector3(0.09 * m, 0.58 * m, 0.05 * m), 0.11 * m, bxf.basis.z)
		k.sliver(bxf * Vector3(-0.02 * m, 0.10 * m, 0.05 * m), bxf * Vector3(-0.04 * m, 0.40 * m, 0.05 * m), 0.08 * m, bxf.basis.z)
		# Lit from within (beta 4): a grave face of bone, the brows and the shadow of the
		# nose cut black, and the cheek turned from the light dying into the black hair.
		for s: float in [-1.0, 1.0]:
			_slit(k, xf, Vector3(0.02 * s, 0.17, 0.46), Vector3(0.25 * s, 0.12, 0.37), 0.065, Vector3(0.3 * s, 0.3, 1.0), INK)
		_slit(k, xf, Vector3(-0.05, 0.08, 0.50), Vector3(-0.08, -0.12, 0.50), 0.05, Vector3(0, 0, 1), INK)
		_slit(k, xf, Vector3(-0.24, 0.04, 0.38), Vector3(-0.19, -0.26, 0.38), 0.10, Vector3(-0.7, 0.0, 1.0), INK)
		_slit(k, xf, Vector3(-0.11, -0.19, 0.46), Vector3(0.11, -0.20, 0.46), 0.04, Vector3(0, 0, 1), INK)
	elif low:
		# Bone: the brows and the shadow of the nose black on it, the mouth a slit.
		for s: float in [-1.0, 1.0]:
			_slit(k, xf, Vector3(0.02 * s, 0.17, 0.46), Vector3(0.24 * s, 0.13, 0.38), 0.07, Vector3(0.3 * s, 0.3, 1.0), INK)
		_slit(k, xf, Vector3(-0.05, 0.08, 0.50), Vector3(-0.07, -0.12, 0.50), 0.05, Vector3(0, 0, 1), INK)
		_slit(k, xf, Vector3(-0.12, -0.20, 0.45), Vector3(0.12, -0.21, 0.45), 0.045, Vector3(0, 0, 1), INK)
	_eyes(k, xf, state, Vector3(0.11, 0.06, 0.44), Vector3(0.45, 0.15, 1.0), 0.10)

# ------------------------------------------------------------------ the sword and its fire
## A tongue of the enemy's fire: its ink with a bone heart, a black line round it.
static func _tongue(k: Knife, root: Vector3, along: Vector3, toward: Vector3, length: float, width: float, bend: float) -> void:
	var xf := Knife.set_to(root, along, toward)
	k.plate(k.pale, [Vector2(-width, 0.0), Vector2(width, 0.0), Vector2(width * 0.8 + bend * 0.2, length * 0.35), Vector2(width * 0.3 + bend * 0.6, length * 0.7), Vector2(bend, length), Vector2(-width * 0.2 + bend * 0.4, length * 0.6), Vector2(-width * 0.7 + bend * 0.1, length * 0.3)], xf, 0.05, TRIM)
	for z: float in [0.04, -0.04]:
		var heart := Knife.set_to(root + xf.basis.z * z, along, toward)
		k.plate(k.marks, [Vector2(-width * 0.38, length * 0.06), Vector2(width * 0.34, length * 0.06), Vector2(width * 0.14 + bend * 0.3, length * 0.38), Vector2(bend * 0.45, length * 0.56), Vector2(-width * 0.24 + bend * 0.15, length * 0.3)], heart, 0.02, BONE)


## The sword: grip at `xf`, the blade up its y, flat in its x. A broad black blade
## with a fuller of bone cut down it, the enemy's fire off both edges, never the
## same twice (`frame`). `sweep`: as it turns every way out to the ring, laid flat
## and moving to its +x, the fire torn off its trailing edge and streaming back,
## longest at the point, which goes fastest.
static func sword(k: Knife, xf: Transform3D, frame: int, sweep := false) -> void:
	k.dark.tube([xf * Vector3(0, -0.55, 0), xf * Vector3(0, -0.42, 0), xf * Vector3(0, 0.0, 0)], [0.15, 0.09, 0.085], INK, 6)
	k.dark.tube([xf * Vector3(-0.66, 0.02, 0), xf * Vector3(0, 0.12, 0), xf * Vector3(0.66, 0.02, 0)], [0.06, 0.12, 0.06], INK, 6)
	k.plate(k.dark, [Vector2(-0.30, 0.10), Vector2(0.30, 0.10), Vector2(0.28, 2.30), Vector2(0.21, 3.05), Vector2(0.0, 3.70), Vector2(-0.21, 3.05), Vector2(-0.28, 2.30)], xf, 0.09, INK)
	for z: float in [0.056, -0.056]:
		var side := Transform3D(xf.basis, xf * Vector3(0, 0, z))
		k.plate(k.marks, [Vector2(-0.085, 0.32), Vector2(0.085, 0.32), Vector2(0.075, 2.35), Vector2(0.0, 3.15), Vector2(-0.065, 2.35)], side, 0.01, BONE, BONE)
	if sweep:
		var ys := [0.42, 0.95, 1.22, 1.80, 2.30, 2.58, 3.10]
		for i in ys.size():
			var y: float = ys[i]
			var share: float = [1.0, 0.62, 1.18, 0.8, 1.3, 0.7, 1.12][(i + frame * 2) % 7]
			var reach := (0.45 + 1.35 * y / 3.6) * share
			var lean := 0.10 * float((i + frame) % 3 - 1)
			_tongue(k, xf * Vector3(-0.26, y, 0), (xf.basis * Vector3(-1.0, 0.18 + lean, 0)).normalized(), xf.basis * Vector3.UP, reach, 0.16, 0.12 * reach)
			# The leading edge only smoulders: short tongues laid back over the blade.
			if i % 2 == frame % 2:
				_tongue(k, xf * Vector3(0.26, y + 0.1, 0), (xf.basis * Vector3(0.35, 1.0, 0)).normalized(), xf.basis * Vector3(-1, 0.35, 0), 0.30, 0.09, -0.04)
		_tongue(k, xf * Vector3(0, 3.55, 0), (xf.basis * Vector3(-0.8, 1.0, 0)).normalized(), xf.basis * Vector3.RIGHT, 1.2 + 0.2 * float(frame), 0.17, 0.25)
		return
	var at := [0.45, 0.82, 1.30, 1.58, 2.10, 2.52, 2.98]
	for i in at.size():
		var y: float = at[i]
		for s: float in [-1.0, 1.0]:
			var length := 0.40 + 0.34 * float((i * 3 + frame * 2 + (1 if s > 0.0 else 0)) % 4) / 3.0
			_tongue(k, xf * Vector3(0.26 * s, y, 0), (xf.basis * Vector3(0.75 * s, 1.0, 0)).normalized(), xf.basis * Vector3(1, -0.75 * s, 0).normalized(), length, 0.14, 0.05 * s * float(frame - 1))
	_tongue(k, xf * Vector3(0, 3.6, 0), xf.basis * Vector3.UP, xf.basis * Vector3.RIGHT, 0.8 + 0.15 * float(frame), 0.16, 0.06 * float(frame - 1))

## Three tongues of it, standing on a black root: the ring of flame is made of these.
static func flame(k: Knife, frame: int, xf := Transform3D.IDENTITY) -> void:
	var lean: float = [0.0, 0.12, -0.10][frame % 3]
	var tall: Array = [[1.0, 1.45, 0.85], [1.2, 1.15, 1.0], [0.85, 1.35, 1.15]][frame % 3]
	for i in 3:
		var x := (float(i) - 1.0) * 0.32
		var h: float = tall[i]
		_tongue(k, xf * Vector3(x, 0.0, 0.0), (xf.basis * Vector3(x * 0.25 + lean, 1.0, 0.0)).normalized(), xf.basis * Vector3.RIGHT, h, 0.20 - 0.04 * absf(float(i) - 1.0), (0.12 if i == 1 else -0.08) + lean * 0.4)
	k.dark.tube([xf * Vector3(-0.52, 0.05, 0), xf * Vector3(0, 0.10, 0.05), xf * Vector3(0.52, 0.05, 0)], [0.10, 0.16, 0.10], INK, 5)


## The eagle's shadow, flat on the street where it will stoop: black, its edge and
## its flight feathers in the enemy's ink.
static func shadow(k: Knife) -> void:
	var half := [Vector2(0.0, 1.75), Vector2(0.22, 1.40), Vector2(0.42, 1.00), Vector2(1.30, 1.05), Vector2(2.30, 0.95), Vector2(3.15, 0.70), Vector2(3.30, 0.42), Vector2(2.95, 0.30), Vector2(3.10, 0.05), Vector2(2.70, -0.05), Vector2(2.80, -0.32), Vector2(2.30, -0.30), Vector2(2.25, -0.58), Vector2(1.70, -0.42), Vector2(1.20, -0.55), Vector2(0.55, -0.45), Vector2(0.62, -1.05), Vector2(0.48, -1.55), Vector2(0.18, -1.35), Vector2(0.0, -1.62)]
	var line := []
	for v: Vector2 in half:
		line.append(v)
	for i in range(half.size() - 2, 0, -1):
		var v: Vector2 = half[i]
		line.append(Vector2(-v.x, v.y))
	var flat := Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)), Vector3(0, 0.03, 0))
	k.plate(k.marks, line, flat, 0.02, TRIM, TRIM)
	var inner := []
	for v: Vector2 in line:
		inner.append(v * 0.86 + Vector2(0, 0.06))
	k.plate(k.marks, inner, Transform3D(flat.basis, Vector3(0, 0.06, 0)), 0.02, INK, INK)
	# The flight feathers, cut in the same ink.
	for s: float in [-1.0, 1.0]:
		for c: Array in [[2.55, 0.62, 2.95, 0.30], [2.25, 0.55, 2.55, -0.05], [1.90, 0.50, 2.05, -0.30], [1.45, 0.45, 1.45, -0.30]]:
			k.sliver(Vector3(float(c[0]) * s, 0.09, float(c[1])), Vector3(float(c[2]) * s, 0.09, float(c[3])), 0.12, Vector3.UP, TRIM)


## A stretch of furrow the ox has cut: the turned earth thrown up either side.
static func furrow(k: Knife) -> void:
	for s: float in [-1.0, 1.0]:
		var ridge: Array = []
		for i in 7:
			var z := -1.05 + 0.35 * float(i)
			ridge.append(Vector3(s * (0.48 + 0.05 * sin(float(i) * 2.1 + s)), 0.10 + 0.04 * float(i % 2), z))
		k.dark.tube(ridge, [0.16, 0.22, 0.18, 0.24, 0.17, 0.22, 0.16], DARK, 6)
		for i in 3:
			var z := -0.75 + 0.62 * float(i) + 0.1 * s
			k.dark.box(Vector3(s * (0.62 + 0.08 * float(i % 2)), 0.14, z), Vector3(0.22, 0.16, 0.26), Basis(Vector3.UP, 0.5 * s + float(i)), INK)
		k.sliver(Vector3(s * 0.42, 0.30, -0.85), Vector3(s * 0.46, 0.32, 0.55), 0.09, Vector3(s * 0.3, 1.0, 0.4).normalized())
	k.dark.tube([Vector3(0, 0.02, -1.05), Vector3(0, 0.0, 1.05)], [0.20, 0.20], INK, 4)


# ------------------------------------------------------------------ the contact sheet
## The whole figure in a pose, its faces turned as the pose says, for preview.py.
static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	var p: Dictionary = POSES[name]
	var show: String = p.get("show", "")
	if show == "face":
		var kind: String = p.get("kind", "man")
		# Tilted up as they sit on the neck, a little turned, as the game shows them.
		var sit := Basis(Vector3.UP, float(p.get("yaw", 0.35))) * Basis(Vector3.RIGHT, -TILT)
		for i in 3:
			face(k, kind, ["up", "low", "out"][i], Transform3D(sit, Vector3(-2.6 + 2.6 * float(i), 1.2, 0.0)))
		if kind == "lion":
			face(k, kind, "roar", Transform3D(sit, Vector3(0.0, 3.2, 0.0)))
		return k
	if show == "sword":
		sword(k, Transform3D(Basis.IDENTITY, Vector3(-1.5, 0.6, 0.0)), 0)
		sword(k, Transform3D(Basis(Vector3.BACK, -0.9), Vector3(1.2, 0.8, 0.0)), 2)
		return k
	if show == "sweep":
		for i in 3:
			sword(k, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.46), Vector3(-3.2 + 3.2 * float(i), 0.3, 0.0)), i, true)
		return k
	if show == "flame":
		for i in 3:
			flame(k, i, Transform3D(Basis.IDENTITY, Vector3(-2.0 + 2.0 * float(i), 0.0, 0.0)))
		return k
	if show == "shadow":
		shadow(k)
		return k
	if show == "furrow":
		furrow(k)
		return k
	_body(k, p)
	var c := anchor_of(p)
	var turn: float = p.get("turn", 0.0)
	for i in FACES.size():
		var kind: String = FACES[i]
		var state := "up"
		if p.get("low", "") == kind:
			state = "low"
		if p.get("roar", false) and kind == "lion" or p.get("breath", false):
			state = "roar"
		var xf := face_at(c, float(TURN[kind]) + turn, TILT, 0.0)
		if name in ON_STONES:
			xf = on_stones(kind, xf, state == "low", i)
		face(k, kind, state, xf)
	if p.get("sword", false):
		sword(k, Transform3D(Basis(Vector3.BACK, 0.5), Vector3(0.0, 2.55, 1.85)), 0)
	return k

## A bone dragged out on to the stones: a long shaft knobbed at both ends, `thick` across.
static func _gnawed_bone(k: Knife, from: Vector3, to: Vector3, thick: float) -> void:
	var along := (to - from).normalized()
	var side := along.cross(Vector3.UP).normalized()
	k.pale.tube([from, from.lerp(to, 0.18), from.lerp(to, 0.5), from.lerp(to, 0.82), to], [thick * 1.1, thick * 0.7, thick * 0.55, thick * 0.7, thick * 1.1], BONE, 6)
	for end: Vector3 in [from, to]:
		for f: float in [-1.0, 1.0]:
			k.pale.gem(end + side * f * thick * 0.7, (end - from.lerp(to, 0.5)).normalized(), thick * 0.85, BONE)
