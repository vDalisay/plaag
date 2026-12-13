extends RefCounted
## The Colony shields its Lead Rat in an end boss's fight (docs/plan/contrast-and-pressure.md,
## Decision 14). A blow that catches the Lead Rat is taken first by the followers packed round
## him: a full pack absorbs the blow at a cost in rats; a thin one lets the rest of the wound
## through, and a bare Lead Rat takes the full wound.
##
## Reusable across all Area end bosses (Reliquary, Bell, Inquisitor, Cherub, Archangel).

const InkEffects := preload("res://scripts/vfx/vfx.gd")

## Radius (m, XZ) round the Lead Rat within which followers shield him from a boss blow.
const SHIELD_R := 5.0
## Exposed followers within SHIELD_R needed to absorb a blow completely (0 wound).
const SHIELD_FULL := 90
## Followers within SHIELD_R burned to ash when the shield takes all or part of a blow.
const SHIELD_COST := 6


## Counts exposed (outdoor) followers within `radius` (XZ) of `center`.
## Reads live `sim.rat_ids()` rather than `sim.query_crowd()` so the count always matches
## `colony.sear_followers()` even after same-tick kills or spawns (see SHIELD.md).
static func count_near(colony: Node, center: Vector3, radius := SHIELD_R) -> int:
	if colony == null or not is_instance_valid(colony):
		return 0
	var sim: ColonySim = colony.get("sim") as ColonySim
	if sim == null or sim.rat_count() <= 0:
		return 0
	var r2: float = radius * radius
	var cx: float = center.x
	var cz: float = center.z
	var ids: PackedInt32Array = sim.rat_ids()
	var count := 0
	for i in ids.size():
		var id: int = ids[i]
		if sim.rat_state(id) >= ColonySim.STATE_FUNNEL_IN:
			continue
		var p: Vector3 = sim.rat_position(id)
		var dx: float = p.x - cx
		var dz: float = p.z - cz
		if dx * dx + dz * dz <= r2:
			count += 1
	return count


## Resolves an end boss's blow of `damage` against `encounter.lead` from `origin`.
## Returns:
##   hit: bool       - true when the blow connected (Lead Rat was not dead, hidden, untouchable or invulnerable)
##   near: int       - exposed followers within SHIELD_R before the blow
##   spent: int      - followers burned to ash shielding him (up to SHIELD_COST)
##   wound: float    - wound delivered to lead.hit() (0.0 when fully absorbed)
##   shielded: bool  - true when at least one follower died shielding him
##   blocked: bool   - true when the shield absorbed the whole blow (wound == 0.0)
static func strike_lead(encounter: Node, damage: float, origin: Vector3, cause := "Church light") -> Dictionary:
	var result := {"hit": false, "near": 0, "spent": 0, "wound": 0.0, "shielded": false, "blocked": false}
	if encounter == null or not is_instance_valid(encounter) or damage <= 0.0:
		return result
	var raw_lead: Variant = encounter.get("lead")
	if raw_lead == null or not is_instance_valid(raw_lead):
		return result
	var lead: Node3D = raw_lead as Node3D
	if lead == null or lead.get("is_dead") == true or lead.get("is_hidden") == true:
		return result
	var mv: Variant = lead.get("movement")
	if mv != null and mv.has_method("untouchable") and bool(mv.call("untouchable")):
		return result
	var leap: Variant = lead.get("leap_left")
	if leap != null and float(leap) > 0.0:
		return result
	var invuln: Variant = lead.get("_invulnerable_left")
	if invuln != null and float(invuln) > 0.0:
		return result
	var raw_colony: Variant = encounter.get("colony")
	var colony: Node = raw_colony as Node if raw_colony != null and is_instance_valid(raw_colony) else null
	var at: Vector3 = lead.global_position
	var near: int = count_near(colony, at, SHIELD_R)
	var spent := 0
	if near > 0 and colony != null and colony.get("sim") != null:
		var r2: float = SHIELD_R * SHIELD_R
		var cx: float = at.x
		var cz: float = at.z
		var in_shield := func(p: Vector3) -> bool:
			var dx: float = p.x - cx
			var dz: float = p.z - cz
			return dx * dx + dz * dz <= r2
		var dice: RandomNumberGenerator = encounter.get("dice") as RandomNumberGenerator
		var ashes := Callable(encounter, &"ash")
		var seared: Vector2i = colony.call("sear_followers", in_shield, SHIELD_COST, dice, ashes)
		spent = seared.y
		encounter.set("taken", int(encounter.get("taken")) + spent)
	var share: float = clampf(float(near) / float(SHIELD_FULL), 0.0, 1.0)
	var wound: float = 0.0 if near >= SHIELD_FULL else damage * (1.0 - share)
	var shielded: bool = spent > 0
	var blocked: bool = shielded and wound <= 0.0
	if shielded:
		_show_shield(encounter, at, blocked)
	if wound > 0.0:
		lead.call("hit", wound, origin, cause, encounter)
	result["hit"] = true
	result["near"] = near
	result["spent"] = spent
	result["wound"] = wound
	result["shielded"] = shielded
	result["blocked"] = blocked
	return result


## Visual and feel cue when the Colony shields its Lead Rat, using existing effects only:
## sear_followers() has already tossed ash puffs and shards on each sacrificed rat; here
## we briefly flash the Lead Rat in bone and print the existing red tick ring at SHIELD_R.
static func _show_shield(encounter: Node, at: Vector3, blocked: bool) -> void:
	var tree: SceneTree = encounter.get_tree()
	if tree == null:
		return
	var raw_game: Variant = encounter.get("game")
	if raw_game != null and is_instance_valid(raw_game):
		var fig: Variant = (raw_game as Node).get("figure")
		if fig != null and is_instance_valid(fig) and fig.has_method("flash_shield"):
			fig.call("flash_shield")
	InkEffects.play(tree, &"endless_litter", at, Vector3.ZERO, SHIELD_R)
	if blocked:
		if encounter.has_method("shake"):
			encounter.call("shake", 0.22)
		GameFeel.hitstop(tree, 0.04, 0.14, 1, GameFeel.Stop.WOUND)
