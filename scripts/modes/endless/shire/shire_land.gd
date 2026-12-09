extends RefCounted
## Where everything stands on the Shire (docs/adr/0011, docs/plan/shire.md): the
## land's field streets, each Area's patch and threshold, the Nest's burrow and the
## Starstone. Hand-set, the same every visit. What an Area is called, its step, its
## Exterminators and its order on the road all come from the Areas table
## (areas.gd ROAD); this table only says where its threshold stands.
##
## The land is the Countryside's own streets (field_chunk.gd) laid five by three
## round the middle, 140 by 84 metres: hedged fields, the lane between the middle
## and the south rows, the mill's pond. A street marked open is laid as its ground
## alone (stubble, ploughland, the road, the pond), with no hedge, tree or stook,
## so a threshold can stand there in the open. Every threshold faces south, toward
## the camera, so its door is seen.
##
## Lengths are metres on the ground: x east, z south (toward the camera).

const FieldChunk := preload("res://scripts/town/field_chunk.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")

## The land: what can be walked on (the edge is black page).
const LAND := Rect2(-70.0, -42.0, 140.0, 84.0)
## The world seed every field street is cut with (the Shire is the same each visit).
const SEED := 1351
## The streets, by cell (x -2..2, z -1..1): [kind, open]. An open street is its
## ground alone.
const CELLS := {
	Vector2i(-2, -1): ["ploughed", true], Vector2i(-1, -1): ["stubble", true], Vector2i(0, -1): ["ploughed", true],
	Vector2i(1, -1): ["stubble", true], Vector2i(2, -1): ["ploughed", true],
	Vector2i(-2, 0): ["sheepfold", false], Vector2i(-1, 0): ["stubble", false], Vector2i(0, 0): ["ploughed", true],
	Vector2i(1, 0): ["orchard", false], Vector2i(2, 0): ["stubble", true],
	Vector2i(-2, 1): ["ploughed", true], Vector2i(-1, 1): ["sheepfold", false], Vector2i(0, 1): ["mill", false],
	Vector2i(1, 1): ["stubble", false], Vector2i(2, 1): ["orchard", false],
}

## The places, by id (an Area's id, "nest", "starstone"): where the bitten thing
## stands (`at`, the middle of its door on the ground), where the Lead Rat lands in
## front of it after a run (`stand`), and for an Area the patch of land that lies
## under black page until a run reaches it (`patch`; an empty Rect2 for the Town,
## which is always reached). The Abbey has a patch and no threshold until its
## streets exist.
const PLACES := {
	"town": {"at": Vector2(-50.0, -33.6), "stand": Vector2(-50.0, -27.0), "patch": Rect2()},
	"harbour": {"at": Vector2(-8.0, -33.2), "stand": Vector2(-8.0, -26.5), "patch": Rect2(-30.0, -42.0, 42.0, 22.0)},
	"pits": {"at": Vector2(40.0, -31.0), "stand": Vector2(40.0, -24.5), "patch": Rect2(22.0, -42.0, 48.0, 22.0)},
	"countryside": {"at": Vector2(58.0, 2.4), "stand": Vector2(58.0, 9.0), "patch": Rect2(44.0, -16.0, 26.0, 21.0)},
	"abbey": {"patch": Rect2(24.0, 26.0, 46.0, 16.0)},
	"nest": {"at": Vector2(-44.0, 20.4), "stand": Vector2(-44.0, 26.5)},
	"starstone": {"at": Vector2(6.0, -6.0), "stand": Vector2(6.0, 0.5)},
}
## The Area thresholds in road order, then the two places that are not Areas.
const OTHERS: Array[String] = ["nest", "starstone"]
## Where the Lead Rat stands when it has left from nowhere yet (on the lane).
const START := Vector2(-20.0, 14.0)
## A threshold's plate rises this near (metres; the plan's default 6).
const PLATE_NEAR := 6.0
## The Lead Rat bites a threshold this near its door.
const BITE_NEAR := 3.4


## The Areas the Shire shows a threshold for: every Area on the road that has a
## place with a door here (the Abbey has none until its streets exist).
static func threshold_areas() -> Array[String]:
	var out: Array[String] = []
	for id: String in Areas.ids():
		if PLACES.has(id) and (PLACES[id] as Dictionary).has("at"):
			out.append(id)
	return out


## Every bitten place, in order: the Areas' thresholds, the Nest, the Starstone.
static func places() -> Array[String]:
	var out := threshold_areas()
	out.append_array(OTHERS)
	return out


static func door(id: String) -> Vector3:
	var at: Vector2 = (PLACES.get(id, {}) as Dictionary).get("at", START)
	return Vector3(at.x, 0.0, at.y)


## Where the Lead Rat lands for `id` (the start of the lane for an unknown one).
static func stand(id: String) -> Vector3:
	if PLACES.has(id) and (PLACES[id] as Dictionary).has("stand"):
		var s: Vector2 = PLACES[id]["stand"]
		return Vector3(s.x, 0.0, s.y)
	return Vector3(START.x, 0.0, START.y)


## The patch an Area's land lies on (an empty Rect2 for the Town).
static func patch(id: String) -> Rect2:
	return (PLACES.get(id, {}) as Dictionary).get("patch", Rect2())


## Whether `id` is one of the Areas on the road (not the Nest or the Starstone).
static func is_area(id: String) -> bool:
	return Areas.has_id(id)


## The places whose plate and bite are open for a Run: the reached Areas'
## thresholds, the Nest and the Starstone.
static func open_places(run: Node) -> Array[String]:
	var out: Array[String] = []
	for id: String in places():
		if not is_area(id) or bool(run.call("is_reached", id)):
			out.append(id)
	return out


## The patches still under black page for a Run: every Area not reached (the
## Abbey's too). A reached Area waiting for its reveal is listed in `pending` and
## is still covered until the reveal cuts it away.
static func covered(run: Node, pending: Array) -> Array[String]:
	var out: Array[String] = []
	for id: String in Areas.ids():
		if patch(id).has_area() and (not bool(run.call("is_reached", id)) or id in pending):
			out.append(id)
	return out
