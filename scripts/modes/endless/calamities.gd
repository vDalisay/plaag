extends RefCounted
## The calamities: rare Perks that send for something nobody aims. Each keeps its
## own clock, shows itself first when it can hurt the Lead Rat, and draws itself.

const Pool := preload("res://scripts/modes/endless/pool_figures.gd")
const Meshes := preload("res://scripts/modes/endless/calamity_meshes.gd")
const PARTS := {
	"star": preload("res://scripts/modes/endless/blazing_star.gd"), "locusts": preload("res://scripts/modes/endless/locusts.gd"),
	"vitus": preload("res://scripts/modes/endless/vitus.gd"), "hunt": preload("res://scripts/modes/endless/wild_hunt.gd"),
}

var arms: Node
var figures: Pool
var parts := {}
var held: Array[String] = []


func _init(owner: Node) -> void:
	arms = owner
	for key: String in PARTS:
		parts[key] = PARTS[key].new(self)
	arms.tree_exiting.connect(_let_go)


## They hold the one that holds them.
func _let_go() -> void:
	parts.clear()
	held.clear()


## Cut as the Round begins, so that nothing is cut while it runs.
func setup(ink: Node) -> void:
	figures = Pool.new()
	ink.add_child(figures)
	for key: String in parts:
		parts[key].cut(ink)


func gain(key: String) -> void:
	if parts.has(key) and not key in held:
		held.append(key)


func tick(delta: float) -> void:
	if held.is_empty():
		return
	if figures:
		figures.begin()
	for key in held:
		parts[key].tick(delta, int(arms.effects.amount(key)))
	if figures:
		figures.finish()


## The middle of the thickest part of the street within `span` of the Lead Rat.
func thick(span: float) -> Vector3:
	var best := Vector3.INF
	var most := 0
	for attempt in 6:
		var p: Node3D = arms.any(arms.lead.position, span)
		if p == null:
			break
		var near: int = arms.around(p.global_position, 4.0).size()
		if near > most:
			most = near
			best = p.global_position
	return Vector3(best.x, 0.0, best.z) if best.is_finite() else arms.lead.position + (arms.scene._colony.heading as Vector3) * 8.0


## Houses that stand within `span` of a place: [lot, house].
func houses(at: Vector3, span: float) -> Array:
	var out := []
	var cell: Vector2i = arms.scene.coordinate_at(at)
	for x in range(-1, 2):
		for z in range(-1, 2):
			var chunk: Variant = arms.scene.chunks.get(cell + Vector2i(x, z))
			if chunk == null:
				continue
			for lot: Dictionary in chunk._houses:
				var house: Variant = lot.get("house")
				if house != null and is_instance_valid(house) and house.visual != null and not house.has_meta("broken") and house.visual.visible:
					var off: Vector3 = (lot.root as Node3D).global_position - at
					if off.x * off.x + off.z * off.z < span * span:
						out.append([lot, house])
	return out


func crush(house: Node3D) -> void:
	for person in house.living_occupants():
		person.get_node("Infection").bite(1000.0, 0.0)
	arms.titan.break_house(house, true)
