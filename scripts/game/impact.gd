## A heavy blow of the enemy's on the Colony: the core dies, the ring is thrown.
## Every enemy ability that lands with weight goes through here, so that they
## all shove, kill and shake by one rule. A full hit takes 5 to 15 % of the
## Colony, by how wide it is (share); in a small Colony at least somebody.
extends RefCounted

const Fallen := preload("res://scripts/game/fallen_rats.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const LEAST := 0.05
const MOST := 0.15
const LEAD_THROW := 1.1         # metres, however hard
const SEEN := 26.0              # from the Lead Rat


## Of the Colony, at the most, for a blow `core` metres wide.
static func share(core: float) -> float:
	return clampf(0.03 + 0.025 * core, LEAST, MOST)


## `core` and `ring` in metres; the rats next to the core fly `strength` metres.
## `lead_damage` is only dealt inside the core. `most` bounds the dead instead of
## share(). Returns how many rats died.
static func boom(colony: Node, at: Vector3, core: float, ring: float, strength := 9.0, lead_damage := 1.0, most := -1) -> int:
	return _blow(colony, at, core, ring, strength, lead_damage, most, Vector3.ZERO, 0.0)


## The same for a sweep: only within `half` radians of `ahead`.
static func sweep(colony: Node, at: Vector3, core: float, ring: float, strength: float, lead_damage: float, ahead: Vector3, half: float) -> int:
	return _blow(colony, at, core, ring, strength, lead_damage, -1, ahead, half)


## An arrow, a trap, a single claw: the nearest rat within `reach` is nailed to
## the ground there and stays for `keep` seconds. The Lead Rat is not its business.
static func pin(colony: Node, at: Vector3, reach: float, keep: float) -> bool:
	var before: int = colony.sim.rat_count() if colony.sim else 0
	if before == 0 or not colony.sim.hit_one_near(at, reach, 99.0):
		return false
	colony.settle()
	if colony.sim.rat_count() < before:
		_fallen(colony).pin(at, keep)
	return true


static func _blow(colony: Node, at: Vector3, core: float, ring: float, strength: float, lead_damage: float, most: int, ahead: Vector3, half: float) -> int:
	at = Vector3(at.x, 0.0, at.z)
	var tree := colony.get_tree()
	var lead: Node3D = colony.get("lead")
	var away := INF
	var within := false
	if is_instance_valid(lead):
		var off := Vector3(lead.global_position.x - at.x, 0.0, lead.global_position.z - at.z)
		away = off.length()
		within = half <= 0.0 or DangerZone.arc_contains(at, ahead, ring, half, 0.5, lead.global_position)
	var dead := PackedVector3Array()
	if colony.get("sim"):
		if most < 0:
			most = maxi(1, roundi(share(core) * colony.sim.rat_count()))
		dead = colony.sim.blast(at, core, most, ring, strength, ahead, half)
		colony.settle()
	# The ring throws followers. Only a damaging hit inside the advertised
	# core can take the controls away from the Lead Rat.
	if within and away <= core and lead_damage > 0.0 and not lead.is_dead and not lead.is_hidden:
		var health: float = lead.health
		lead.call("hit", lead_damage, at, "impact")
		if lead.health < health and not lead.is_dead:
			lead.call("knockback", at, minf(strength * 0.25, LEAD_THROW))
	if core <= 0.0 or away > SEEN + ring or DisplayServer.get_name() == "headless":
		return dead.size()
	if not dead.is_empty():
		_fallen(colony).scatter(at, dead, strength)
	# How heavy it was, from a swing (0) to an engine's stone (1).
	var weight := clampf((ring - 1.6) / 4.2, 0.0, 1.0)
	InkEffects.play(tree, &"foe_blow", at, ahead, core, dead.size())
	if weight > 0.05:
		GameFeel.shake_camera(tree, 0.10 + 0.42 * weight)
	if weight > 0.3:
		GameFeel.hitstop(tree, 0.03 + 0.06 * weight, 0.15, 1)
	return dead.size()


static func _fallen(colony: Node) -> Node3D:
	var node: Node3D = colony.get_node_or_null("Fallen")
	if node == null:
		node = Fallen.new()
		node.name = "Fallen"
		colony.add_child(node)
		node.call("setup", colony)
	return node