extends RefCounted
## What each Elite does with its hands through every phase of its fight
## (elites.gd): [until this many seconds into the phase, the drawings, drawings a
## second]. The first drawing of `charge`, `wall`, `hazard` and `after` is the blow.

const KINDS := {
	"Butcher": preload("res://scripts/modes/endless/elites/butcher_meshes.gd"),
	"Leper": preload("res://scripts/modes/endless/elites/leper_meshes.gd"),
	"Sexton": preload("res://scripts/modes/endless/elites/sexton_meshes.gd"),
	"Midwife": preload("res://scripts/modes/endless/elites/midwife_meshes.gd"),
	"Miller": preload("res://scripts/modes/endless/elites/miller_meshes.gd"),
	"Knight": preload("res://scripts/modes/endless/elites/knight_meshes.gd"),
	"Houndmaster": preload("res://scripts/modes/endless/elites/houndmaster_meshes.gd"),
	"Torchbearer": preload("res://scripts/modes/endless/elites/torchbearer_meshes.gd"),
}
## Drawn this much larger than they were cut, so that all eight stand over the Crowd.
const SIZE := {"Butcher": 1.14, "Leper": 1.18, "Sexton": 1.12, "Midwife": 1.14, "Miller": 1.12, "Knight": 1.12, "Houndmaster": 1.12, "Torchbearer": 1.14}
## How far round each is ever seen: the blade or the face has to stay on the page.
const FAR := {"Butcher": 1.25, "Leper": 1.2, "Sexton": 1.35, "Midwife": 1.2, "Miller": 1.2, "Knight": 1.1, "Houndmaster": 1.4, "Torchbearer": 1.25}
const END := 99.0
const PLAY := {
	"Butcher": {
		"warning": [[0.17, ["gather"], 1.0], [0.75, ["hold0", "hold1"], 6.0], [END, ["spring"], 1.0]],
		"charge": [[0.09, ["charge0"], 1.0], [0.17, ["charge1"], 1.0], [0.25, ["charge2"], 1.0], [END, ["through"], 1.0]],
		"after": [[0.20, ["past"], 1.0], [1.5, ["haul0", "haul1"], 3.0]]},
	"Leper": {
		"warning": [[0.20, ["gather"], 1.0], [1.03, ["hold0", "hold1"], 6.0], [END, ["tense"], 1.0]],
		"hazard": [[0.25, ["release"], 1.0], [2.1, ["cloud0", "cloud1", "cloud2", "cloud1"], 6.0], [END, ["sag0"], 1.0]],
		"after": [[1.5, ["sag0", "sag1"], 3.0]]},
	"Sexton": {
		"warning": [[0.20, ["gather"], 1.0], [0.82, ["hold0", "hold1"], 4.0], [0.94, ["plant"], 1.0], [END, ["dig0", "dig1"], 6.0]],
		"after": [[0.17, ["raise"], 1.0], [0.5, ["raise1"], 1.0], [1.5, ["beckon"], 1.0]]},
	"Midwife": {
		"warning": [[0.20, ["gather"], 1.0], [0.42, ["beckon"], 1.0], [END, ["hold0", "hold1"], 6.0]],
		"after": [[0.20, ["ring"], 1.0], [0.9, ["call0", "call1"], 6.0], [1.5, ["lower"], 1.0]]},
	"Miller": {
		"warning": [[0.25, ["gather"], 1.0], [0.42, ["lift"], 1.0], [END, ["hold0", "hold1"], 6.0]],
		"after": [[0.12, ["slam"], 1.0], [0.42, ["slam1"], 1.0], [0.9, ["over0"], 1.0], [1.6, ["over1"], 1.0]]},
	"Knight": {
		"warning": [[0.20, ["gather"], 1.0], [END, ["hold0", "hold1"], 4.0]],
		"wall": [[0.12, ["strike"], 1.0], [0.25, ["past"], 1.0], [0.38, ["plant"], 1.0], [1.5, ["wall0", "wall1"], 4.0], [END, ["lift"], 1.0]],
		"after": [[0.5, ["lift"], 1.0]]},
	"Houndmaster": {
		"warning": [[0.25, ["gather"], 1.0], [END, ["hold0", "hold1"], 6.0]],
		"after": [[0.25, ["loose"], 1.0], [0.8, ["point"], 1.0], [1.6, ["coil0", "coil1"], 4.0]]},
	"Torchbearer": {
		"warning": [[0.20, ["gather"], 1.0], [END, ["hold0", "hold1"], 6.0]],
		"hazard": [[0.17, ["sweep"], 1.0], [0.8, ["run0", "run1"], 6.0], [2.25, ["stoke0", "stoke1"], 6.0], [END, ["sag0"], 1.0]],
		"after": [[1.5, ["sag0", "sag1"], 3.0]]},
}
## Seconds of the blow's follow-through that walking away may not cut short.
const KEEPS := 0.42
const FALL := [0.17, 0.33, 0.50, 1.15]


## The drawing `since` seconds into a phase; "" once the phase has nothing left to show.
static func pose(kind: String, phase: String, since: float, moving: bool) -> String:
	var list: Array = PLAY[kind].get(phase, [])
	if phase == "after" and moving and since > KEEPS:
		return ""
	var from := 0.0
	for part: Array in list:
		if since < float(part[0]):
			var poses: Array = part[1]
			return poses[int((since - from) * float(part[2])) % poses.size()]
		from = part[0]
	return ""


## Between blows. `loosed`: the Houndmaster's leads are empty.
static func step(kind: String, moving: bool, clock: float, loosed: bool) -> String:
	if kind == "Houndmaster" and loosed:
		return "bare%d" % (int(clock * 8.0) % 4) if moving else "coil%d" % (int(clock * 2.0) % 2)
	return "walk%d" % (int(clock * 7.0) % 4) if moving else "idle%d" % (int(clock * 2.0) % 2)
