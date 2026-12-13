extends RefCounted
## The Siege Cow: dead cows that fall on the street from beyond the page. Nobody
## aims them, but they fall where the street is fullest more often than not. Each has a shadow to run from, a crater, one bounce, and is dinner.

const FALL := 1.15
const EVERY := 9.0
const HEIGHT := 34.0
const RADIUS := 4.6
const LYING := 24.0
const CAP := 14
const MEALS := 6
const LEAD_DAMAGE := 0.5
## The sewn dead lie along +Y from the feet (shroud_meshes.gd): laid along -Z,
## the seam up, its middle on the origin, 3.3 m from feet to crown: larger
## than life, so it reads from the sky as the cow did.
## (A quarter turn about X, scaled 1.0: +Y to -Z, the seam's +Z to +Y.)
const BODY := Transform3D(Vector3(1.0, 0.0, 0.0), Vector3(0.0, 0.0, -1.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, 1.34))

var arms: Node
var cows: Array[Dictionary] = []
var left := 2.0
var fallen := 0
var _meals: Array[Node3D] = []


func _init(owner: Node) -> void:
	arms = owner


## A whole herd now and then, once it has found its range.
func tick(delta: float) -> void:
	var stacks := int(arms.effects.amount("cow"))
	if stacks == 0:
		return
	left -= delta
	if left <= 0.0:
		left = EVERY / (0.6 + 0.4 * stacks)
		fallen += 1
		for k in (2 + 2 * stacks if fallen % 5 == 0 else 1):
			_drop(0.22 * k)
	for i in range(cows.size() - 1, -1, -1):
		var cow := cows[i]
		var before: float = cow.t
		cow.t += delta
		if before < FALL and cow.t >= FALL:
			_land(cow)
		if cow.t < FALL and cow.zone:
			cow.zone.danger_time_left = FALL - float(cow.t)
		var meal := cow.get("meal") as Node3D
		if meal != null:
			if int(meal.get("generation")) != int(cow.get("generation", -1)) or int(meal.get("meals_left")) <= 0:
				cow.t = maxf(float(cow.t), FALL + LYING - 0.65)
				cow.meal = null
			else:
				meal.age += delta
		if cow.t > FALL + LYING:
			if meal != null and int(meal.get("generation")) == int(cow.get("generation", -1)) and int(meal.get("meals_left")) > 0:
				meal.meals_left = 0
				meal.eaten = true
				meal.remove_from_group("corpses")
			cows.remove_at(i)
			continue
		if arms.figures:
			_draw(cow)


func _drop(later: float) -> void:
	if cows.size() >= CAP:
		return
	var at := Vector3.ZERO
	var most := -1
	for k in 3:
		var dir := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		var spot: Vector3 = arms.lead.position + dir * randf_range(2.0, 12.0) + (arms.lead.velocity as Vector3) * 0.5
		spot.y = 0.0
		var there: int = arms.around(spot, RADIUS).size()
		if there > most:
			most = there
			at = spot
	var zone: DangerZone = arms.scene.crowd.new_zone(RADIUS * 0.5)
	zone.set_circle(at, RADIUS * 0.5, FALL + later)
	zone.position = at
	zone.activate()
	cows.append({"at": at, "t": -later, "zone": zone, "yaw": randf() * TAU, "spin": randf_range(3.0, 6.0), "from": Vector3(randf_range(-14, 14), HEIGHT, -18.0)})


func _land(cow: Dictionary) -> void:
	var at: Vector3 = cow.at
	if arms.lead.position.distance_to(at) < RADIUS * 0.5:
		arms.lead.hit(LEAD_DAMAGE, at, "the Siege of Caffa")
	cow.zone.retire()
	cow.zone = null
	var wide: float = RADIUS * arms.reach()
	# Nobody lives under half a ton of cow; those round it are thrown clear.
	var struck: int = arms._sweep(at, wide * 0.6, 4000.0, "cow", 0, 13.0)
	struck += arms._sweep(at, wide, 320.0 * arms.scale_damage(), "cow", 0, 18.0)
	for p in arms.around(at, wide * 1.25):
		if not is_instance_valid(p) or not p.is_in_group("crowd"):
			continue
		var off: Vector3 = p.position - at
		off.y = 0.0
		if off.length() < wide * 1.25 and off.length() > 0.1:
			var goal: Vector3 = p.position + off.normalized() * (wide * 1.5 - off.length()) * 0.6
			var flat: Vector2 = arms.scene._colony.nav.resolve_xy(Vector2(goal.x, goal.z))
			p.position.x = flat.x
			p.position.z = flat.y
	if arms.figures:
		arms.InkEffects.mark(arms.get_tree(), &"crack", at, float(cow.yaw), wide * 0.5, 6.0)
		arms.InkEffects.play(arms.get_tree(), &"endless_cow", at, Vector3.ZERO, wide)
		for k in 5:
			var out := Vector3.RIGHT.rotated(Vector3.UP, float(cow.yaw) + k * 1.3) * wide * (0.35 + 0.1 * (k % 3))
			arms.InkEffects.mark(arms.get_tree(), &"blood", at + out, k * 2.1, 0.5 + 0.13 * (k % 3), 16.0)
		GameFeel.shake_camera(arms.get_tree(), 0.34 + 0.004 * struck)
		GameFeel.hitstop(arms.get_tree(), 0.05, 0.2, 1)
	var meal: Node3D = null
	var oldest: Node3D = null
	for old in _meals:
		if int(old.get("meals_left")) <= 0:
			meal = old
			break
		if oldest == null or float(old.get("age")) > float(oldest.get("age")):
			oldest = old
	if meal == null and _meals.size() < CAP:
		meal = preload("res://scripts/modes/endless/prey.gd").Meal.new()
		arms.add_child(meal)
		_meals.append(meal)
	elif meal == null:
		meal = oldest
	if meal:
		var flat: Vector2 = arms.scene._colony.nav.resolve_xy(Vector2(at.x, at.z))
		meal.generation += 1
		meal.max_meals = MEALS
		meal.meals_left = MEALS
		meal.eaten = false
		meal.age = 0.0
		meal.kind = "cow"
		meal.position = Vector3(flat.x, 0.0, flat.y)
		if not meal.is_in_group("corpses"):
			meal.add_to_group("corpses")
		cow["meal"] = meal
		cow["generation"] = meal.generation


func _draw(cow: Dictionary) -> void:
	var drawn := pose(cow)
	if not drawn.is_empty():
		arms.figures.place(drawn[0], drawn[1])


## [the drawing, where it is] of a cow at its time, or nothing before it falls.
func pose(cow: Dictionary) -> Array:
	var t: float = cow.t
	if t < 0.0:
		return []
	if t < FALL:
		# Thrown, end over end about the middle of the body.
		var u := floorf(t * 12.0) / 12.0 / FALL
		var pos: Vector3 = cow.at + (cow.from as Vector3) * (1.0 - u)
		pos.y = HEIGHT * (1.0 - u * u) + 1.3
		return ["cow_fall", Transform3D(Basis.from_euler(Vector3(float(cow.spin) * u * 2.0 + 0.4, cow.yaw, u * 3.0)), pos) * BODY]
	# One bounce, and then on its back in the crater for good.
	var b := floorf((t - FALL) * 12.0) / 12.0
	var settle := minf(1.0, b / 0.42)
	var hop := sin(settle * PI) * 2.4
	var lie := Basis(Vector3.UP, float(cow.yaw)) * Basis(Vector3.BACK, 0.4 * (1.0 - settle))
	var sink := minf(1.0, (FALL + LYING - t) * 1.5)
	return ["cow_lying", Transform3D(lie.scaled(Vector3.ONE * sink), cow.at + Vector3.UP * (hop + 0.32 * sink)) * BODY]
