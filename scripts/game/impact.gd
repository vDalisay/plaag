## A heavy blow of the enemy's on the Colony: the core dies, the ring is thrown.
## Every enemy ability that lands with weight goes through here, so that they
## all shove, kill and shake by one rule. Ordinary blows wound up to `most` (or
## share()); big boss/Elite/Volley/Trebuchet hits pass `lethal = true` and kill
## every follower caught in `core` at once. Dying rats burst and leave no body.
extends RefCounted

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
## share(). When `lethal` is true, every follower in `core` dies immediately.
static func boom(colony: Node, at: Vector3, core: float, ring: float, strength := 9.0, lead_damage := 1.0, most := -1, lethal := false) -> int:
	return _blow(colony, at, core, ring, strength, lead_damage, most, Vector3.ZERO, 0.0, lethal)


## The same for a sweep: only within `half` radians of `ahead`.
static func sweep(colony: Node, at: Vector3, core: float, ring: float, strength: float, lead_damage: float, ahead: Vector3, half: float, lethal := false) -> int:
	return _blow(colony, at, core, ring, strength, lead_damage, -1, ahead, half, lethal)


## An arrow, a trap, a single claw: the nearest follower within `reach` dies at
## once (and bursts, leaving no body). The Lead Rat is not its business.
static func pin(colony: Node, at: Vector3, reach: float, _keep: float) -> bool:
	if colony == null or not colony.get("sim"):
		return false
	if colony.has_method("kill_one_follower_near"):
		return bool(colony.call("kill_one_follower_near", at, reach))
	if colony.sim.rat_count() == 0 or not colony.sim.hit_one_near(at, reach, 99.0):
		return false
	colony.settle()
	return true


static func _blow(colony: Node, at: Vector3, core: float, ring: float, strength: float, lead_damage: float, most: int, ahead: Vector3, half: float, lethal: bool) -> int:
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
		if lethal and core > 0.0 and colony.has_method("kill_followers_in_circle"):
			if half > 0.0:
				dead = colony.call("kill_followers_in_arc", at, ahead, core, half, 0.5)
			else:
				dead = colony.call("kill_followers_in_circle", at, core)
			if ring > core:
				colony.sim.blast(at, 0.0, 0, ring, strength, ahead, half)
		else:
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
	# How heavy it was, from a swing (0) to an engine's stone (1).
	var weight := clampf((ring - 1.6) / 4.2, 0.0, 1.0)
	InkEffects.play(tree, &"foe_blow", at, ahead, core, dead.size())
	if weight > 0.05:
		GameFeel.shake_camera(tree, 0.10 + 0.42 * weight)
	if weight > 0.3:
		GameFeel.hitstop(tree, 0.03 + 0.06 * weight, 0.15, 1)
	return dead.size()