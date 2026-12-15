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


## Measure from the blow, not the caster. A close miss has weight too.
static func shake(lead: Node3D, at: Vector3, strength: float) -> void:
	if not is_instance_valid(lead) or DisplayServer.get_name() == "headless":
		return
	var gap := lead.global_position - at
	gap.y = 0.0
	var near := 1.0 - smoothstep(1.0, 18.0, gap.length())
	if near > 0.0:
		# FollowCamera applies the player's shake setting and reduced motion.
		GameFeel.shake_camera(lead.get_tree(), strength * near)


## Lunge independently of damage. FollowCamera applies the motion settings.
static func jolt(lead: Node3D, at: Vector3, strength: float) -> void:
	if not is_instance_valid(lead) or DisplayServer.get_name() == "headless":
		return
	var view := lead.get_viewport()
	var cam := view.get_camera_3d() if view else null
	if cam and cam.has_method("lunge"):
		var gap := lead.global_position - at
		cam.call("lunge", strength * (1.0 - smoothstep(2.0, 20.0, Vector2(gap.x, gap.z).length())))


## One contact per blow, even for a volley of simultaneous impacts. Reuse
## the sideways dust and stone chips without printing another danger area.
static func land(lead: Node3D, at: Vector3, strength: float, ahead := Vector3.ZERO) -> void:
	if not is_instance_valid(lead) or DisplayServer.get_name() == "headless":
		return
	shake(lead, at, strength)
	if lead.global_position.distance_squared_to(at) <= SEEN * SEEN:
		InkEffects.play(lead.get_tree(), &"giant_land", at, ahead, 1.1 + strength * 3.0)


## Of the Colony, at the most, for a blow `core` metres wide.
static func share(core: float) -> float:
	return clampf(0.03 + 0.025 * core, LEAST, MOST)


## `core` and `ring` in metres; the rats next to the core fly `strength` metres.
## `lead_damage` is only dealt inside the core. `most` bounds the dead instead of
## share(). When `lethal` is true, every follower in `core` dies immediately.
## A lethal mark replaces the round core and its print, keeping the outer shove.
static func boom(colony: Node, at: Vector3, core: float, ring: float, strength := 9.0, lead_damage := 1.0, most := -1, lethal := false, cause := "impact", source: Variant = null, mark: DangerZone = null) -> int:
	return _blow(colony, at, core, ring, strength, lead_damage, most, Vector3.ZERO, 0.0, lethal, cause, source, mark)


## A capped blow with no outward throw. A native blast would catch the safe
## middle of an annulus and launch survivors away from a pulling blow.
## Return whether the Lead Rat spent the one wound of a sequence.
static func marked_boom(colony: Node, mark: DangerZone, lead_damage: float, most: int, kick: float) -> bool:
	var sim: ColonySim = colony.sim
	var lead: Node3D = colony.lead
	if sim and most > 0:
		var dead := 0
		for id in sim.rat_ids():
			if sim.rat_state(id) >= ColonySim.STATE_FUNNEL_IN or sim.rat_is_pup(id):
				continue
			if mark.danger_contains(sim.rat_position(id)):
				sim.kill_rat(id)
				dead += 1
				if dead >= most:
					break
		if dead:
			colony.settle()
	var wounded := false
	if lead and lead_damage > 0.0 and mark.danger_contains(lead.global_position):
		var before: float = lead.health
		lead.hit(lead_damage, mark.danger_center, "impact")
		wounded = lead.health < before
	land(lead, mark.danger_center, kick, mark.arc_dir)
	jolt(lead, mark.danger_center, 2.0 * kick)
	return wounded


## The same for a sweep: only within `half` radians of `ahead`.
static func sweep(colony: Node, at: Vector3, core: float, ring: float, strength: float, lead_damage: float, ahead: Vector3, half: float, lethal := false, cause := "impact", source: Variant = null) -> int:
	return _blow(colony, at, core, ring, strength, lead_damage, -1, ahead, half, lethal, cause, source)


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


static func _blow(colony: Node, at: Vector3, core: float, ring: float, strength: float, lead_damage: float, most: int, ahead: Vector3, half: float, lethal: bool, cause := "impact", source: Variant = null, mark: DangerZone = null) -> int:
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
			if mark:
				dead = colony.kill_followers_where(mark.danger_contains)
			elif half > 0.0:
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
	var wounded := false
	var caught := mark.danger_contains(lead.global_position) if mark and is_instance_valid(lead) else within and away <= core
	if caught and lead_damage > 0.0 and not lead.is_dead and not lead.is_hidden:
		var health: float = lead.health
		if source == null:
			lead.call("hit", lead_damage, at, cause)
		else:
			lead.call("hit", lead_damage, at, cause, source)
		wounded = lead.health < health
		if wounded and not lead.is_dead:
			lead.call("knockback", at, 3.0 if cause == "rage_sweep" else minf(strength * 0.25, LEAD_THROW))
	if core <= 0.0 or away > SEEN + ring or DisplayServer.get_name() == "headless":
		return dead.size()
	# How heavy it was, from a swing (0) to an engine's stone (1).
	var weight := clampf((ring - 1.6) / 4.2, 0.0, 1.0)
	if not mark:
		InkEffects.play(tree, &"foe_blow", at, ahead, core, dead.size())
	if weight > 0.05:
		var kick := 0.10 + 0.48 * weight
		var contact := at
		if mark:
			land(lead, contact, kick)
		elif half > 0.0 and weight > 0.3:
			contact += ahead * core * 0.7
			land(lead, contact, kick, ahead)
		else:
			shake(lead, at, kick)
		# The Executioner already lunges and shoves the view on this frame.
		if not (source is Node and source.has_method("_jolt")):
			jolt(lead, contact, kick * 2.0)
	if weight > 0.3 and wounded:
		GameFeel.hitstop(tree, 0.03 + 0.06 * weight, 0.15, 1, GameFeel.Stop.WOUND)
	return dead.size()
