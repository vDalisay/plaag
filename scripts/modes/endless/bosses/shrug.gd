extends RefCounted
## A boss's shrug when its stun ends (Ward exhaustion or a Church boss's open
## window): warns round the boss in the enemy ink, then throws gnawers out of
## the circle, sears at most a small ceiling of the Colony inside it, and shoves
## and wounds the Lead Rat if caught.

const Light := preload("res://scripts/modes/endless/church/light.gd")
const Shield := preload("res://scripts/modes/endless/church/shield.gd")
const Figure := preload("res://scripts/modes/endless/bosses/figure.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")

## Base radius (m, XZ) round the boss, scaled by the boss's size where it has one.
const RADIUS := 6.5
## Bounds on the boss-size radius multiplier.
const SIZE_MIN := 0.85
const SIZE_MAX := 1.35
## Telegraph time (s) before the shrug strikes.
const WARN := 0.6
## Lit flash duration (s) after striking before the Light.RING patch closes.
const FLASH := 0.22
## Outward knockback strength (m) thrown onto rats inside the circle.
const FORCE := 10.0
## Shove (m) delivered to the Lead Rat when caught inside (modelled on exterminator.gd).
const LEAD_SHOVE := 3.0
## Maximum share of the Colony seared inside the circle on one shrug.
const CEILING := 0.06
## Share of the Lead Rat's max health dealt if caught inside.
const LEAD_WOUND_SHARE := 0.12
## Hitstop and camera shake on strike.
const HITSTOP_TIME := 0.06
const HITSTOP_SCALE := 0.10
const SHAKE := 0.4
## Reference Exterminator height factor (Figure.SCALE * Figure.SIZE) corresponding to 1.0x radius.
const EXT_SIZE_REF := 0.056
## Reference Church figure scale (encounter.gd SIZE) corresponding to 1.0x radius.
const CHURCH_SIZE_REF := 1.35

var active := false
var left := 0.0
var radius := RADIUS
var game: Node
var foe: Node3D
var encounter: Node
var sealed := false
var patch: Light.Patch
var zone: DangerZone
var strikes := 0
var last_seared := 0
var last_thrown := 0
## The most the last strike could sear: CEILING of the Colony as it stood then.
var last_ceiling := 0
var _on_done: Callable


static func max_seared(colony_size: int) -> int:
	if colony_size <= 0:
		return 0
	return floori(CEILING * float(colony_size))


static func radius_for(actor: Node, size_scale := -1.0) -> float:
	var mult := size_scale
	if mult <= 0.0 and actor != null:
		var kind_val: Variant = actor.get("kind")
		if kind_val is String and Figure.SCALE.has(kind_val):
			var k: String = kind_val
			mult = (float(Figure.SCALE[k]) * float(Figure.SIZE.get(k, 1.0))) / EXT_SIZE_REF
			var fig: Variant = actor.get("figure")
			if fig != null and is_instance_valid(fig) and fig.get("scale_by") != null:
				mult *= float(fig.get("scale_by"))
		else:
			var big_val: Variant = null
			var scr: Script = actor.get_script() as Script
			if scr != null:
				big_val = scr.get_script_constant_map().get("BIG")
			if big_val != null:
				mult = float(big_val) / CHURCH_SIZE_REF
			else:
				mult = 1.0
	return RADIUS * clampf(mult, SIZE_MIN, SIZE_MAX)


func start(scene: Node, actor: Node3D, enc: Node = null, is_sealed := false, size_scale := -1.0, on_done := Callable()) -> void:
	cancel()
	if scene == null or not is_instance_valid(scene) or actor == null or not is_instance_valid(actor):
		return
	if _is_dead(actor):
		return
	game = scene
	foe = actor
	encounter = enc
	sealed = is_sealed
	_on_done = on_done
	radius = radius_for(actor, size_scale)
	active = true
	left = WARN
	var at := _center()
	var church: Variant = game.get("church")
	if church != null and is_instance_valid(church) and church.get("light") != null:
		var light_mgr: Light = church.get("light") as Light
		if light_mgr != null:
			patch = light_mgr.open(Light.RING, at, Vector3.RIGHT, _ring_size(), 3)
			patch.gaps(0, [])
			patch.warn(0.0)
	zone = DangerZone.new()
	zone.top_level = true
	zone.set_meta(&"own_mark", true)
	zone.set_meta(&"priority_telegraph", true)
	foe.add_child(zone)
	zone.set_circle(at, radius, left)
	zone.activate()


## Advances the telegraph; returns true while warning, false once struck or idle.
func tick(delta: float) -> bool:
	if not active:
		return false
	if game == null or not is_instance_valid(game) or foe == null or not is_instance_valid(foe) or _is_dead(foe):
		cancel()
		return false
	left = maxf(0.0, left - delta)
	var at := _center()
	if patch != null:
		patch.put(at, Vector3.RIGHT, _ring_size())
		patch.warn(1.0 - left / WARN)
	if is_instance_valid(zone):
		zone.set_circle(at, radius, maxf(0.05, left))
	if left <= 0.0:
		_strike()
		var cb := _on_done
		_on_done = Callable()
		if cb.is_valid():
			cb.call()
		return false
	return true


func cancel() -> void:
	active = false
	left = 0.0
	_on_done = Callable()
	if patch != null:
		patch.close()
		patch = null
	if is_instance_valid(zone):
		zone.retire()
	zone = null


func contains(p: Vector3) -> bool:
	if not active or foe == null or not is_instance_valid(foe):
		return false
	var at := _center()
	var dx := p.x - at.x
	var dz := p.z - at.z
	return dx * dx + dz * dz <= radius * radius


func _strike() -> void:
	active = false
	left = 0.0
	if is_instance_valid(zone):
		zone.retire()
	zone = null
	var at := _center()
	var tree := foe.get_tree()
	var lit_patch := patch
	patch = null
	if lit_patch != null:
		lit_patch.put(at, Vector3.RIGHT, _ring_size())
		lit_patch.burn()
		if tree != null:
			tree.create_timer(FLASH, false).timeout.connect(lit_patch.close)
		else:
			lit_patch.close()
	strikes += 1
	game.squares.crush(game, at, radius)
	last_seared = 0
	last_thrown = 0
	var colony: Node = game.get("_colony") as Node
	var lead: Node3D = game.get("_rat") as Node3D
	var r2 := radius * radius
	var cx := at.x
	var cz := at.z
	var inside := func(p: Vector3) -> bool:
		var dx := p.x - cx
		var dz := p.z - cz
		return dx * dx + dz * dz <= r2
	var before := 0
	if colony != null and is_instance_valid(colony):
		before = int(colony.get("adult_count")) + int(colony.get("pup_count"))
	last_ceiling = max_seared(before)
	var shield_spent := 0
	var lead_in: bool = lead != null and is_instance_valid(lead) and lead.get("is_dead") != true and lead.get("is_hidden") != true and inside.call(lead.global_position)
	if lead_in:
		var wound := LEAD_WOUND_SHARE * maxf(1.0, float(lead.get("max_health")))
		if sealed and encounter != null and is_instance_valid(encounter):
			var hit_res: Dictionary = Shield.strike_lead(encounter, wound, at, "Boss shrug")
			if bool(hit_res["hit"]):
				shield_spent = int(hit_res["spent"])
				var rec_val: Variant = encounter.get("rec")
				if rec_val is Dictionary:
					var rec_dict: Dictionary = rec_val
					if rec_dict.has("lead_hits"):
						rec_dict["lead_hits"] = int(rec_dict["lead_hits"]) + 1
					if bool(hit_res["shielded"]):
						if rec_dict.has("shield_blows"):
							rec_dict["shield_blows"] = int(rec_dict["shield_blows"]) + 1
						if rec_dict.has("shield_rats"):
							rec_dict["shield_rats"] = int(rec_dict["shield_rats"]) + shield_spent
					var got_through: float = float(hit_res["wound"])
					if got_through > 0.0 and rec_dict.has("wounds_through"):
						rec_dict["wounds_through"] = snappedf(float(rec_dict["wounds_through"]) + got_through, 0.01)
		else:
			lead.call("hit", wound, at, "boss_shrug", foe)
	if colony != null and is_instance_valid(colony):
		var most := maxi(0, max_seared(before) - shield_spent)
		if most > 0 and colony.get("sim") != null and colony.has_method("sear_followers"):
			var rng: RandomNumberGenerator = _rng()
			var ashes: Callable = Callable(encounter, &"ash") if (encounter != null and is_instance_valid(encounter) and encounter.has_method("ash")) else func(_p: Vector3) -> void: pass
			var seared: Vector2i = colony.call("sear_followers", inside, most, rng, ashes)
			last_seared = seared.y
			if encounter != null and is_instance_valid(encounter) and encounter.get("taken") != null:
				encounter.set("taken", int(encounter.get("taken")) + seared.y)
		if colony.has_method("knockback_rats_in_circle"):
			last_thrown = int(colony.call("knockback_rats_in_circle", at, radius, FORCE, false, 0.0))
	if lead_in and is_instance_valid(lead) and lead.get("is_dead") != true and lead.get("is_hidden") != true:
		lead.call("knockback", at, LEAD_SHOVE)
	if tree != null:
		GameFeel.hitstop(tree, HITSTOP_TIME, HITSTOP_SCALE, 2)
		var near := 1.0
		if lead != null and is_instance_valid(lead):
			near = clampf(1.0 - (at.distance_to(lead.global_position) - 14.0) / 30.0, 0.0, 1.0)
		if near > 0.0:
			GameFeel.shake_camera(tree, SHAKE * near)
		Vfx.play(tree, &"foe_ward", at, Vector3.ZERO, radius * 0.6)
		Vfx.disturb_at(tree, at, radius)
	if encounter != null and is_instance_valid(encounter) and encounter.get("church") != null:
		var ch: Variant = encounter.get("church")
		if ch != null and ch.get("bits") != null:
			var bits: Node = ch.get("bits") as Node
			if bits != null and bits.has_method("spear"):
				for k in 10:
					bits.call("spear", at + Vector3(0.0, 0.4, 0.0), TAU * float(k) / 10.0, radius * 0.85, 0.26)


func _center() -> Vector3:
	return Vector3(foe.global_position.x, 0.0, foe.global_position.z)


func _ring_size() -> Vector2:
	var half_band := maxf(0.5, radius * 0.5 - 0.35)
	return Vector2(radius - half_band, half_band)


func _rng() -> RandomNumberGenerator:
	if encounter != null and is_instance_valid(encounter) and encounter.get("dice") is RandomNumberGenerator:
		return encounter.get("dice") as RandomNumberGenerator
	if game != null and is_instance_valid(game) and game.get("dice") is RandomNumberGenerator:
		return game.get("dice") as RandomNumberGenerator
	return RandomNumberGenerator.new()


static func _is_dead(actor: Node) -> bool:
	if actor.get("is_beaten") == true or actor.get("over") == true:
		return true
	var inf: Variant = actor.get("infection")
	if inf is InfectionComponent and (inf as InfectionComponent).is_dead():
		return true
	return false
