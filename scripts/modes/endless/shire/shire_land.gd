extends RefCounted
## Where everything lies on the Shire's scroll (docs/adr/0011, docs/plan/shire.md):
## each Area's landmark, its door and its patch, the Nest's burrow, the Starstone,
## and the roads, river and woods printed between them (shire_scroll.gd prints
## them). Hand-set, the same every visit. What an Area is called, its step, its
## Exterminators and its order on the road all come from the Areas table (areas.gd
## ROAD); this table only says where it lies.
##
## Lengths are metres on the ground: x east, z south (toward the camera). A
## landmark is printed standing up from its `base` toward the north; its door is
## on that foot, and the Lead Rat bites it from the road in front.

const Areas := preload("res://scripts/modes/endless/areas.gd")

## The paper between the rolls, and the part of it that can be walked.
const PAPER := Rect2(-56.0, -27.0, 112.0, 54.0)
const LAND := Rect2(-55.0, -25.0, 110.0, 50.0)

## The places, by id (an Area's id, "nest", "starstone", "night"):
## - `base`: the foot of the landmark's picture.
## - `door`: the foot of the thing bitten.
## - `foot`: the ground the picture covers. The Lead Rat walks onto it: standing on
##   it, or on the ground just before the door (zone()), it stands on the landmark.
## - `patch`: for an Area, the land that lies under ink until a run reaches it (an
##   empty Rect2 for the Town, which is always reached).
## - `waste`: for an Area, the land laid waste with it once a run has passed it
##   (Run.is_ravaged()): its woods stand dead, its fields lie cracked, its ground is
##   scorched. The four do not overlap.
## The Abbey has a patch and its ruins, but no door until its streets exist.
const PLACES := {
	"town": {"base": Vector2(38.0, 10.0), "door": Vector2(38.0, 10.2), "foot": Rect2(25.6, -1.0, 23.6, 11.0), "patch": Rect2(),
		"waste": Rect2(10.0, -6.0, 46.0, 32.0)},
	"harbour": {"base": Vector2(-7.0, -11.0), "door": Vector2(-6.2, -11.0), "foot": Rect2(-15.0, -17.5, 12.0, 6.5), "patch": Rect2(-16.0, -21.0, 18.0, 14.5),
		"waste": Rect2(-32.0, -26.0, 38.0, 20.0)},
	"pits": {"base": Vector2(22.0, -12.0), "door": Vector2(22.0, -12.0), "foot": Rect2(15.0, -21.0, 15.0, 9.0), "patch": Rect2(13.0, -25.0, 19.0, 17.0),
		"waste": Rect2(6.0, -26.0, 50.0, 20.0)},
	"countryside": {"base": Vector2(-42.0, -9.0), "door": Vector2(-42.4, -10.4), "foot": Rect2(-49.0, -15.0, 13.0, 4.6), "patch": Rect2(-51.0, -18.0, 17.0, 12.5),
		"waste": Rect2(-56.0, -26.0, 24.0, 36.0)},
	"abbey": {"base": Vector2(-24.0, 18.0), "foot": Rect2(-29.0, 12.0, 10.5, 6.5), "patch": Rect2(-31.0, 9.0, 15.0, 11.5)},
	"nest": {"base": Vector2(-46.0, 17.0), "door": Vector2(-46.0, 17.0), "foot": Rect2(-51.0, 14.0, 10.0, 2.6)},
	"starstone": {"base": Vector2(6.0, 15.0), "door": Vector2(6.0, 14.4), "foot": Rect2(2.0, 11.6, 8.0, 2.6)},
	# The First Night's tree (docs/adr/0013): a small dead tree by the road out of
	# the Town's gate; bitten, the night begins again.
	"night": {"base": Vector2(35.0, 18.8), "door": Vector2(35.0, 18.4), "foot": Rect2(32.6, 15.6, 5.0, 3.2)},
}
## The Area thresholds in road order, then the two places that are not Areas.
const OTHERS: Array[String] = ["nest", "starstone", "night"]
## How far in front of its door the Lead Rat lands after a run.
const STAND := 2.8
## Where the Lead Rat stands when it has left from nowhere yet: on the Town's road.
const START := Vector2(30.0, 15.0)
## The ground before a door that counts as standing on its landmark (metres): to
## either side of the door, and out in front of it. Standing on a landmark, its
## plate is up and Surge gnaws its door (the plan's 6 m plate and bite reach gave
## way to this on 2026-12-10, when the user asked for the rat to walk on the
## landmarks).
const ZONE_SIDE := 3.5
const ZONE_FRONT := 4.0

## The roads, each a line through these points (they pass each door's landing).
const ROADS := [
	[Vector2(38.0, 13.0), Vector2(47.0, 9.0), Vector2(50.0, -1.0), Vector2(42.0, -8.0), Vector2(31.0, -8.6), Vector2(22.0, -9.2)],
	[Vector2(22.0, -9.2), Vector2(12.0, -7.2), Vector2(4.0, -7.4), Vector2(-1.0, -7.6), Vector2(-6.2, -8.2)],
	[Vector2(-6.2, -8.2), Vector2(-18.0, -5.4), Vector2(-30.0, -7.8), Vector2(-42.4, -7.6)],
	[Vector2(-42.4, -7.6), Vector2(-50.0, -2.0), Vector2(-51.0, 10.0), Vector2(-46.0, 19.8)],
	[Vector2(-46.0, 19.8), Vector2(-36.0, 21.2), Vector2(-24.0, 20.6)],
	[Vector2(-24.0, 20.6), Vector2(-12.0, 18.2), Vector2(-4.0, 17.3), Vector2(6.0, 17.2), Vector2(18.0, 18.0), Vector2(30.0, 15.4), Vector2(38.0, 13.0)],
]
## The river, from the head of the scroll to its foot, and its bridges.
const RIVER := [Vector2(3.0, -32.0), Vector2(5.0, -24.0), Vector2(0.0, -16.0), Vector2(-1.0, -7.0), Vector2(-6.0, 2.0),
		Vector2(-2.0, 10.0), Vector2(-4.0, 17.0), Vector2(-8.0, 24.0), Vector2(-5.0, 32.0)]
const BRIDGES := [Vector2(-1.0, -7.6), Vector2(-4.0, 17.3)]
## Where the river bleeds below a ravaged Area on its banks (the user's ask of
## 2026-12-10), down its course by z (metres): it comes in at x, runs whole to y,
## and thins and breaks up to z, by the paper's foot (as in the user's concept, the
## river runs red to the edge of the map).
const BLEEDS := {"harbour": Vector3(-12.0, 8.0, 25.0)}
## The blood's run off a ravaged Area into the river (x-z, from the ruin to the
## river's west bank where it comes in).
## It runs out from the hall's foot along the ground below the broken jetty and
## comes in above the bridge, where the river runs red out from under the burning boat.
const TRICKLES := {"harbour": [Vector2(-4.4, -10.3), Vector2(-3.3, -10.05), Vector2(-2.2, -10.0), Vector2(-1.3, -10.2)]}
## Ploughland [middle, size, lean], pine woods [middle, trees, spread], mountains
## [foot, size] and tufts of grass.
const FIELDS := [[Vector2(-26.0, 2.0), Vector2(12.0, 6.0), 0.3], [Vector2(24.0, 3.0), Vector2(10.0, 5.0), -0.3],
		[Vector2(39.0, 22.0), Vector2(8.0, 4.0), 0.2], [Vector2(-38.0, 6.0), Vector2(7.0, 4.0), -0.2]]
const PINES := [[Vector2(-27.0, -19.0), 7, 4.0], [Vector2(14.0, 4.0), 8, 4.5], [Vector2(26.0, 24.0), 6, 4.0],
		[Vector2(-14.0, 25.0), 6, 3.5], [Vector2(51.0, 22.0), 5, 3.0], [Vector2(-51.0, -20.0), 5, 3.0], [Vector2(32.0, -21.0), 3, 2.0]]
const MOUNTAINS := [[Vector2(46.0, -20.5), 5.5], [Vector2(-39.0, -20.5), 3.6]]
const TUFTS := [Vector2(-34.0, -2.0), Vector2(8.0, -1.0), Vector2(32.0, 5.0), Vector2(-14.0, 8.0), Vector2(50.0, 14.0),
		Vector2(-40.0, 24.0), Vector2(16.0, 23.0), Vector2(-20.0, -12.0)]


## The Areas the Shire shows a door for (the Abbey has none until its streets exist).
static func threshold_areas() -> Array[String]:
	var out: Array[String] = []
	for id: String in Areas.ids():
		if PLACES.has(id) and (PLACES[id] as Dictionary).has("door"):
			out.append(id)
	return out


## Every place with a door: the Areas' in road order, then the Nest, the Starstone
## and the First Night's tree.
static func places() -> Array[String]:
	var out := threshold_areas()
	out.append_array(OTHERS)
	return out


## Where a landmark's picture stands.
static func base(id: String) -> Vector2:
	return (PLACES.get(id, {}) as Dictionary).get("base", START)


## The foot of the door of `id`, on the ground.
static func door(id: String) -> Vector3:
	var at: Vector2 = (PLACES.get(id, {}) as Dictionary).get("door", START)
	return Vector3(at.x, 0.0, at.y)


## Where the Lead Rat lands for `id` (on the Town's road for an unknown one).
static func stand(id: String) -> Vector3:
	if PLACES.has(id) and (PLACES[id] as Dictionary).has("door"):
		return door(id) + Vector3(0.0, 0.0, STAND)
	return Vector3(START.x, 0.0, START.y)


## The ground a landmark's picture covers.
static func foot(id: String) -> Rect2:
	return (PLACES.get(id, {}) as Dictionary).get("foot", Rect2())


## Where the Lead Rat stands on the landmark of `id`: its picture's foot and the
## ground before its door (an empty Rect2 for a place without a door).
static func zone(id: String) -> Rect2:
	if not PLACES.has(id) or not (PLACES[id] as Dictionary).has("door"):
		return Rect2()
	var d := door(id)
	var front := Rect2(d.x - ZONE_SIDE, d.z - 1.0, ZONE_SIDE * 2.0, ZONE_FRONT + 1.0)
	var f := foot(id)
	return f.merge(front) if f.has_area() else front


## The patch an Area's land lies on (an empty Rect2 for the Town).
static func patch(id: String) -> Rect2:
	return (PLACES.get(id, {}) as Dictionary).get("patch", Rect2())


## The land laid waste with the Area `id` (an empty Rect2 for anything else).
static func waste(id: String) -> Rect2:
	return (PLACES.get(id, {}) as Dictionary).get("waste", Rect2())


## Whether `id` is one of the Areas on the road (not the Nest or the Starstone).
static func is_area(id: String) -> bool:
	return Areas.has_id(id)


## The places whose plate and bite are open for a Run: the reached Areas' doors,
## the Nest and the Starstone.
static func open_places(run: Node) -> Array[String]:
	var out: Array[String] = []
	for id: String in places():
		if not is_area(id) or bool(run.call("is_reached", id)):
			out.append(id)
	return out


## The patches still under ink for a Run: every Area not reached (the Abbey's
## too). A reached Area waiting for its reveal is listed in `pending` and is still
## covered until the reveal cuts it away.
static func covered(run: Node, pending: Array) -> Array[String]:
	var out: Array[String] = []
	for id: String in Areas.ids():
		if patch(id).has_area() and (not bool(run.call("is_reached", id)) or id in pending):
			out.append(id)
	return out
