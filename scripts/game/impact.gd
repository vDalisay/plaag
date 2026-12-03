## A heavy blow of the enemy's on the Colony: the core dies, the ring is thrown.
## Every enemy ability that lands with weight goes through here, so that they
## all shove, kill and shake by one rule.
extends RefCounted


## `core` and `ring` in metres. `lead_damage` is only dealt inside the core.
## Returns how many rats the core held.
static func boom(colony: Node, at: Vector3, core: float, ring: float, strength := 9.0, lead_damage := 1.0) -> int:
	var lead: Node3D = colony.get("lead")
	var away := Vector2(lead.global_position.x - at.x, lead.global_position.z - at.z).length() if is_instance_valid(lead) else INF
	var dead: int = colony.hit_followers_in_circle(at, core, false, 99.0)
	colony.knockback_rats_in_circle(at, ring, strength, false, 0.0)
	if away <= core and not lead.get("is_dead") and not lead.get("is_hidden"):
		lead.call("hit", lead_damage)
	GameFeel.shake_camera(colony.get_tree(), clampf(0.15 + ring * 0.05, 0.2, 0.7))
	return dead
