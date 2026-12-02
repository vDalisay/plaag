extends RefCounted
## The Siege Cow: dead cows that fall on the street from beyond the page. Nobody
## aims them. Each has a shadow to run from, a crater, one bounce, and is dinner.

const FALL := 1.15
const EVERY := 9.0
const HEIGHT := 34.0
const RADIUS := 4.6
const LYING := 14.0
const CAP := 14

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
			var t := clampf(float(cow.t) / FALL, 0.0, 1.0)
			cow.zone.danger_time_left = FALL - float(cow.t)
			cow.zone.get_child(1).scale = Vector3(lerpf(0.08, 1.0, t * t), 1.0, lerpf(0.08, 1.0, t * t))
		if cow.t > FALL + LYING:
			cows.remove_at(i)
			continue
		if arms.figures:
			_draw(cow)


func _drop(later: float) -> void:
	if cows.size() >= CAP:
		return
	var dir := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
	var at: Vector3 = arms.lead.position + dir * randf_range(0.0, 11.0) + (arms.lead.velocity as Vector3) * 0.5
	at.y = 0.0
	var zone: DangerZone = arms.scene.crowd.new_zone(RADIUS * 0.5)
	zone.set_circle(at, RADIUS * 0.5, FALL + later)
	zone.position = at
	zone.activate()
	cows.append({"at": at, "t": -later, "zone": zone, "yaw": randf() * TAU, "spin": randf_range(3.0, 6.0), "from": Vector3(randf_range(-14, 14), HEIGHT, -18.0)})


func _land(cow: Dictionary) -> void:
	var at: Vector3 = cow.at
	if arms.lead.position.distance_to(at) < RADIUS * 0.5:
		arms.lead.hit(1.0)
	cow.zone.retire()
	cow.zone = null
	var wide: float = RADIUS * arms.reach()
	var struck: int = arms._sweep(at, wide, 220.0 * arms.scale_damage(), "cow", 0, 17.0)
	if arms.figures:
		arms.InkEffects.mark(arms.get_tree(), &"crack", at, float(cow.yaw), wide * 0.5, 6.0)
		arms.InkEffects.play(arms.get_tree(), &"endless_crater", at, Vector3.ZERO, wide)
		arms.InkEffects.play(arms.get_tree(), &"rat_splat", at, Vector3.ZERO, 2.4)
		GameFeel.shake_camera(arms.get_tree(), 0.34 + 0.004 * struck)
		GameFeel.hitstop(arms.get_tree(), 0.05, 0.2, 1)
	var meal: Node3D
	for old in _meals:
		if old.meals_left <= 0:
			meal = old
	if meal == null and _meals.size() < 4:
		meal = preload("res://scripts/modes/endless/prey.gd").Meal.new()
		arms.add_child(meal)
		_meals.append(meal)
	if meal:
		meal.max_meals = 6
		meal.meals_left = 6
		meal.position = at
		meal.add_to_group("corpses")


func _draw(cow: Dictionary) -> void:
	var t: float = cow.t
	if t < 0.0:
		return
	if t < FALL:
		var u := floorf(t * 12.0) / 12.0 / FALL
		var pos: Vector3 = cow.at + (cow.from as Vector3) * (1.0 - u)
		pos.y = HEIGHT * (1.0 - u * u)
		arms.figures.place("cow", Transform3D(Basis.from_euler(Vector3(float(cow.spin) * u * 2.0 + 0.4, cow.yaw, u * 3.0)).scaled(Vector3.ONE * 1.9), pos))
		return
	# One bounce, and then on its back for good.
	var b := floorf((t - FALL) * 12.0) / 12.0
	var hop := sin(minf(1.0, b / 0.42) * PI) * 2.4
	var lie := Basis(Vector3.RIGHT, -0.35) * Basis(Vector3.UP, float(cow.yaw)) * Basis(Vector3.BACK, PI + 0.5 * (1.0 - minf(1.0, b / 0.42)))
	var sink := minf(1.0, (FALL + LYING - t) * 1.5)
	arms.figures.place("cow", Transform3D(lie.scaled(Vector3.ONE * 1.9 * sink), cow.at + Vector3.UP * (hop + 2.6 * sink)))
