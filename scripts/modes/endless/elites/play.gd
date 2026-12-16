extends RefCounted
## What each Elite does with its hands through every phase of its fight
## (elites.gd): [until this many seconds into the phase, the drawings, drawings a
## second]. The first drawing of `charge`, `wall`, `hazard` and `after` is the blow.
## An Anointed has its drawings again with its glory on ("+a") and flared ("+r",
## anoint.gd) and shows its own hands for the other kind's blow (borrowed()).

const KINDS := {
	"Butcher": preload("res://scripts/modes/endless/elites/butcher_meshes.gd"),
	"Leper": preload("res://scripts/modes/endless/elites/leper_meshes.gd"),
	"Sexton": preload("res://scripts/modes/endless/elites/sexton_meshes.gd"),
	"Midwife": preload("res://scripts/modes/endless/elites/midwife_meshes.gd"),
	"Miller": preload("res://scripts/modes/endless/elites/miller_meshes.gd"),
	"Knight": preload("res://scripts/modes/endless/elites/knight_meshes.gd"),
	"Houndmaster": preload("res://scripts/modes/endless/elites/houndmaster_meshes.gd"),
	"Torchbearer": preload("res://scripts/modes/endless/elites/torchbearer_meshes.gd"),
	"Bear": preload("res://scripts/modes/endless/elites/bear_meshes.gd"),
	"Manticore": preload("res://scripts/modes/endless/elites/manticore_meshes.gd"),
}
const Anoint := preload("res://scripts/modes/endless/elites/anoint.gd")
## Drawn this much larger than they were cut, so that all eight stand over the Crowd.
const SIZE := {"Butcher": 1.14, "Leper": 1.18, "Sexton": 1.12, "Midwife": 1.14, "Miller": 1.12, "Knight": 1.12, "Houndmaster": 1.12, "Torchbearer": 1.14,
	"Bear": 1.12, "Manticore": 1.12}
## Local top-of-head Y of each Elite before SIZE[kind], so numbers clear
## heads, hats, sacks and coifs without sitting inside the body. The Bear's is
## its hump on all fours; reared, its head is at 6.6. The Manticore's clears its
## face and mane; the tail stands higher, to 7.4.
const HEAD_HEIGHT := {"Butcher": 4.55, "Leper": 4.25, "Sexton": 5.05, "Midwife": 4.90, "Miller": 5.15, "Knight": 4.80, "Houndmaster": 4.95, "Torchbearer": 4.80,
	"Bear": 3.60, "Manticore": 5.10}
const LEAN := 0.46
## How far round each is ever seen: the blade or the face has to stay on the page.
## The Bear and the Manticore turn as far as the hound: the ribs, the length and the
## tail read side on.
const FAR := {"Butcher": 1.25, "Leper": 1.2, "Sexton": 1.35, "Midwife": 1.2, "Miller": 1.2, "Knight": 1.1, "Houndmaster": 1.4, "Torchbearer": 1.25,
	"Bear": 1.4, "Manticore": 1.4}


## World-space point directly above an Elite's leaned head (plus Anointed glory).
static func head_anchor(feet: Vector3, kind: String, anointed := false) -> Vector3:
	var scale_: float = float(SIZE.get(kind, 1.14))
	var h: float = float(HEAD_HEIGHT.get(kind, 4.7)) * scale_
	if anointed:
		h += 1.15 * float(Anoint.SIZE.get(kind, 1.0)) * scale_
	return feet + Vector3(0.0, h * cos(LEAN), -h * sin(LEAN))
const END := 99.0
const Elite := preload("res://scripts/modes/endless/elites.gd")
const FIRST_RING: float = Elite.KINDS["Miller"][5]
const PLAY := {
	"Butcher": {
		"warning:chop": [[0.2, ["chop_raise"], 1.0], [END, ["chop_hold0", "chop_hold1"], 6.0]],
		"after:chop": [[0.12, ["chop"], 1.0], [0.52, ["chop_stuck"], 1.0], [1.6, ["chop_wrench0", "chop_wrench1"], 4.0]],
		"warning": [[0.17, ["gather"], 1.0], [0.45, ["hold0", "hold1"], 6.0], [0.75, ["hold2", "hold3"], 6.0], [END, ["spring"], 1.0]],
		"charge": [[0.09, ["charge0"], 1.0], [0.17, ["charge1"], 1.0], [0.25, ["charge2"], 1.0], [END, ["through"], 1.0]],
		"after": [[0.20, ["past"], 1.0], [0.75, ["haul0", "haul1"], 3.0], [1.5, ["blown0", "blown1"], 3.0]]},
	"Leper": {
		"warning:embrace": [[0.3, ["lurch_gather"], 1.0], [END, ["lurch_hold0", "lurch_hold1"], 6.0]],
		"charge:embrace": [[0.2, ["lurch_air"], 1.0], [END, ["lurch_land"], 1.0]],
		"after:embrace": [[0.35, ["lurch_land"], 1.0], [1.8, ["lurch_up0", "lurch_up1"], 3.0]],
		"warning": [[0.20, ["gather"], 1.0], [0.62, ["hold0", "hold1"], 6.0], [1.03, ["hold2", "hold3"], 6.0], [END, ["tense"], 1.0]],
		"hazard": [[0.25, ["release"], 1.0], [2.1, ["cloud0", "cloud1", "cloud2", "cloud1"], 6.0], [END, ["sag0"], 1.0]],
		"after": [[1.5, ["sag0", "sag1"], 3.0]]},
	"Sexton": {
		"warning:coffin": [[0.25, ["box_shrug"], 1.0], [END, ["box_hold0", "box_hold1"], 6.0]],
		"after:coffin": [[0.12, ["box_slam"], 1.0], [0.52, ["box_lid"], 1.0], [1.9, ["box_hoist0", "box_hoist1"], 3.0]],
		"warning": [[0.20, ["gather"], 1.0], [0.51, ["hold0", "hold1"], 4.0], [0.82, ["hold2", "hold3"], 4.0], [0.94, ["plant"], 1.0], [END, ["dig0", "dig1"], 6.0]],
		"after": [[0.17, ["raise"], 1.0], [0.5, ["raise1"], 1.0], [1.1, ["beckon"], 1.0], [1.9, ["lean0", "lean1"], 3.0]]},
	"Midwife": {
		"warning:cup": [[0.2, ["cup_lift"], 1.0], [0.5, ["cup_hold0"], 1.0], [END, ["cup_hold1"], 1.0]],
		"after:cup": [[0.2, ["cup"], 1.0], [1.2, ["cup_after"], 1.0]],
		"warning": [[0.20, ["gather"], 1.0], [0.42, ["beckon"], 1.0], [0.57, ["hold0"], 1.0], [END, ["hold1"], 1.0]],
		"after": [[0.20, ["ring"], 1.0], [0.9, ["call0", "call1"], 6.0], [1.5, ["lower"], 1.0]]},
	"Miller": {
		"warning:bowl": [[0.3, ["bowl_back"], 1.0], [END, ["bowl_hold0", "bowl_hold1"], 6.0]],
		"hazard:bowl": [[END, ["bowl"], 1.0]],
		"after:bowl": [[1.8, ["bowl_haul0", "bowl_haul1"], 4.0]],
		"warning": [[0.25, ["gather"], 1.0], [0.42, ["lift"], 1.0], [FIRST_RING, ["hold0", "hold1"], 6.0], [1.27, ["thump"], 1.0], [1.45, ["thump1"], 1.0], [1.62, ["hoist"], 1.0], [END, ["hold2", "hold3"], 6.0]],
		"after": [[0.12, ["slam"], 1.0], [0.42, ["slam1"], 1.0], [0.9, ["over0"], 1.0], [1.6, ["over1"], 1.0]]},
	"Knight": {
		"warning:thrust": [[0.2, ["thrust_couch"], 1.0], [END, ["thrust_hold0", "thrust_hold1"], 6.0]],
		# Two lunges down the street: the first, the blade pulled back with his weight
		# left forward, the second; then overreached and back behind the shield.
		"charge:thrust": [[0.20, ["thrust"], 1.0], [END, ["thrust_recoil"], 1.0]],
		"charge:thrust2": [[END, ["thrust2"], 1.0]],
		"after:thrust": [[0.30, ["thrust_over"], 1.0], [1.2, ["thrust_back"], 1.0]],
		"after:thrust2": [[0.30, ["thrust_over"], 1.0], [1.2, ["thrust_back"], 1.0]],
		"warning": [[0.20, ["gather"], 1.0], [0.45, ["hold0", "hold1"], 4.0], [END, ["hold2", "hold3"], 4.0]],
		"wall": [[0.12, ["strike"], 1.0], [0.25, ["past"], 1.0], [0.38, ["plant"], 1.0], [1.5, ["wall0", "wall1"], 4.0], [END, ["lift"], 1.0]],
		"after": [[0.5, ["lift"], 1.0]]},
	"Houndmaster": {
		# The heads swell a step a drawing, rear, and are thrown into the marks as
		# they fill; the bite shuts them there and they shrink home (the rest is unchanged).
		"warning:bite": [[0.17, ["gather"], 1.0], [0.30, ["snarl0", "snarl1"], 12.0], [0.40, ["swell0"], 1.0], [0.48, ["swell1"], 1.0], [0.58, ["swell2"], 1.0], [END, ["lunge"], 1.0]],
		"after:bite": [[0.17, ["snap"], 1.0], [0.34, ["shrink0"], 1.0], [0.5, ["shrink1"], 1.0], [1.6, ["coil0", "coil1"], 4.0]],
		"warning:fire": [[0.20, ["gather"], 1.0], [1.0, ["breathe0", "breathe1"], 6.0], [END, ["spit"], 1.0]],
		"hazard:fire": [[0.2, ["spit"], 1.0], [END, ["point"], 1.0]],
		"after:fire": [[0.8, ["point"], 1.0], [1.6, ["coil0", "coil1"], 4.0]],
		"after:dogs": [[0.4, ["bayed"], 1.0], [1.6, ["coil0", "coil1"], 4.0]],
		"warning": [[0.25, ["gather"], 1.0], [0.55, ["hold0", "hold1"], 6.0], [END, ["hold2", "hold3"], 6.0]],
		"after": [[0.25, ["loose"], 1.0], [0.8, ["point"], 1.0], [1.6, ["coil0", "coil1"], 4.0]]},
	"Torchbearer": {
		"warning:hurl": [[0.12, ["throw_pull"], 1.0], [0.24, ["throw_light"], 1.0], [0.40, ["throw_hold0", "throw_hold1"], 12.0], [0.58, ["throw"], 1.0], [END, ["throw_after"], 1.0]],
		"hazard:hurl": [[0.8, ["throw_after"], 1.0], [END, ["stoke0", "stoke1"], 6.0]],
		"after:hurl": [[1.0, ["throw_after"], 1.0]],
		"warning": [[0.20, ["gather"], 1.0], [0.60, ["hold0", "hold1"], 6.0], [END, ["hold2", "hold3"], 6.0]],
		"hazard": [[0.17, ["sweep"], 1.0], [0.8, ["run0", "run1"], 6.0], [2.25, ["stoke0", "stoke1"], 6.0], [END, ["sag0"], 1.0]],
		"after": [[1.5, ["sag0", "sag1"], 3.0]]},
	# The maul: up off its forefeet and reared, boiling, the whole warning; both
	# paws down, past, and the heaving after. The rush: down on its elbows, the
	# gallop, the bite at the end of it. It eats with its head down. A warning or
	# blow with no move is the maul's.
	"Bear": {
		"warning:maul": [[0.20, ["gather"], 1.0], [END, ["rear0", "rear1"], 6.0]],
		"after:maul": [[0.12, ["slam"], 1.0], [0.42, ["slam1"], 1.0], [1.8, ["slam_after0", "slam_after1"], 3.0]],
		"warning:rush": [[END, ["crouch0", "crouch1"], 6.0]],
		"charge:rush": [[END, ["rush0", "rush1", "rush2"], 9.0]],
		"after:rush": [[0.17, ["bite"], 1.0], [1.4, ["bite_after"], 1.0]],
		"eat": [[END, ["eat0", "eat1"], 3.0]],
		"warning": [[0.20, ["gather"], 1.0], [END, ["rear0", "rear1"], 6.0]],
		"after": [[0.12, ["slam"], 1.0], [0.42, ["slam1"], 1.0], [1.8, ["slam_after0", "slam_after1"], 3.0]]},
	# The spines: planted, the tail drawn back over the rump and boiling, every spine
	# up; then over, the fan gone off it, and the bare tail coming back. The pounce:
	# down on its elbows, then the leap held through the flight, then down on the
	# mark with the mouth wide. A warning or blow with no move is the spines'.
	"Manticore": {
		"warning:spines": [[0.20, ["gather"], 1.0], [END, ["tail_cock0", "tail_cock1"], 6.0]],
		"hazard:spines": [[0.17, ["tail_whip"], 1.0], [END, ["tail_after"], 1.0]],
		"after:spines": [[1.2, ["tail_after"], 1.0]],
		"warning:pounce": [[END, ["crouch0", "crouch1"], 6.0]],
		"charge:pounce": [[END, ["leap"], 1.0]],
		"after:pounce": [[0.17, ["land"], 1.0], [0.60, ["land_after0"], 1.0], [1.4, ["land_after1"], 1.0]],
		"warning": [[0.20, ["gather"], 1.0], [END, ["tail_cock0", "tail_cock1"], 6.0]],
		"hazard": [[0.17, ["tail_whip"], 1.0], [END, ["tail_after"], 1.0]],
		"after": [[1.2, ["tail_after"], 1.0]]},
}
## Seconds of the blow's follow-through that walking away may not cut short.
const KEEPS := 0.42
const FALL := [0.17, 0.33, 0.50, 1.15]
## The drawing of each one's blow, the moment it falls.
const STRIKE := {"Butcher": "charge0", "Leper": "release", "Sexton": "raise", "Midwife": "ring", "Miller": "slam", "Knight": "strike", "Houndmaster": "loose", "Torchbearer": "sweep",
	"Bear": "slam", "Manticore": "tail_whip"}
## How long an Anointed shows its own blow when it strikes with the other's.
const BORROWED := 0.25


## An Anointed's drawings, all but the falls (the glory goes when it goes down):
## each "+a", with the glory; its warnings and its blow again "+r", the glory flared.
static func anointed(kind: String) -> Array[String]:
	var out: Array[String] = []
	var flared: Array[String] = []
	flared.append(STRIKE[kind])
	for key: String in PLAY[kind]:
		if key.begins_with("warning"):
			for part: Array in PLAY[kind][key]:
				for drawing: String in part[1]:
					if KINDS[kind].POSES.has(drawing) and not flared.has(drawing):
						flared.append(drawing)
	for drawing: String in KINDS[kind].POSES.keys():
		if not drawing.begins_with("fall"):
			out.append(drawing + "+a")
	for drawing in flared:
		out.append(drawing + "+r")
	return out


## What an Anointed drawn as `kind` shows while it does `acting`'s blow (the kind
## whose warning it gave): `phase` `since` seconds in. Its own warning, flared; at
## the other's blow its own, flared, then its own follow-through. "" for its walk.
static func borrowed(kind: String, acting: String, phase: String, since: float, moving: bool, move := "") -> String:
	if phase == "warning":
		if acting == "Miller" and move == "" and since >= FIRST_RING and since < FIRST_RING + BORROWED:
			return STRIKE[kind] + "+r"
		var warn := pose(kind, "warning", since, moving, move)
		return warn + "+r" if warn != "" else ""
	var own: Dictionary = PLAY[acting]
	var suffix := ":" + move if move != "" else ""
	var prolonged := own.has("charge" + suffix) or own.has("wall" + suffix) or own.has("hazard" + suffix)
	var blow := phase in ["charge", "wall", "hazard"] or (phase == "after" and not prolonged)
	if blow and since < BORROWED:
		return STRIKE[kind] + "+r"
	var after := pose(kind, "after", since - (BORROWED if blow else 0.0), moving, move)
	return after + "+a" if after != "" else ""


static func rows(kind: String, phase: String, move: String) -> Array:
	var play: Dictionary = PLAY[kind]
	return play.get(phase + ":" + move, play.get(phase, []))


## Until the new blocks are cut, borrow the old tell, blow or recovery.
## Keep this list explicit so an unrelated missing drawing still fails review.
const FALLBACK := {
	"chop_raise": "gather", "chop_hold0": "hold0", "chop_hold1": "hold1",
	"chop": "charge0", "chop_stuck": "through", "chop_wrench0": "haul0", "chop_wrench1": "haul1",
	"lurch_gather": "gather", "lurch_hold0": "hold0", "lurch_hold1": "hold1",
	"lurch_air": "release", "lurch_land": "sag0", "lurch_up0": "sag0", "lurch_up1": "sag1",
	"box_shrug": "gather", "box_hold0": "hold0", "box_hold1": "hold1",
	"box_slam": "raise", "box_lid": "raise1", "box_hoist0": "lean0", "box_hoist1": "lean1",
	"cup_lift": "gather", "cup_hold0": "hold0", "cup_hold1": "hold1", "cup": "ring", "cup_after": "lower",
	"bowl_back": "lift", "bowl_hold0": "hold0", "bowl_hold1": "hold1",
	"bowl": "slam", "bowl_haul0": "over0", "bowl_haul1": "over1",
	"thrust_couch": "gather", "thrust_hold0": "hold0", "thrust_hold1": "hold1",
	"thrust": "strike", "thrust_over": "past", "thrust_back": "lift",
	"throw_pull": "gather", "throw_light": "hold0", "throw_hold0": "hold2", "throw_hold1": "hold3",
	"throw": "sweep", "throw_after": "sag0",
	"snarl0": "hold0", "snarl1": "hold1", "breathe0": "hold2", "breathe1": "hold3",
	"spit": "loose", "bayed": "point",
}


## The drawing `since` seconds into a phase; "" once the phase has nothing left to show.
static func pose(kind: String, phase: String, since: float, moving: bool, move := "") -> String:
	var list := rows(kind, phase, move)
	if phase == "after" and moving and since > KEEPS:
		return ""
	var from := 0.0
	for part: Array in list:
		if since < float(part[0]):
			var poses: Array = part[1]
			var key: String = poses[int((since - from) * float(part[2])) % poses.size()]
			return key if KINDS[kind].POSES.has(key) else FALLBACK.get(key, key)
		from = part[0]
	return ""


## Between blows. `loosed`: the Houndmaster's leads are empty.
static func step(kind: String, moving: bool, clock: float, loosed: bool) -> String:
	if kind == "Houndmaster" and loosed:
		return "bare%d" % (int(clock * 8.0) % 4) if moving else "coil%d" % (int(clock * 2.0) % 2)
	return "walk%d" % (int(clock * 7.0) % 4) if moving else "idle%d" % (int(clock * 2.0) % 2)
