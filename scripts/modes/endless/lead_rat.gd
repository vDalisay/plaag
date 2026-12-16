extends LeadRat

## It rose from death (the Nest's Revival).
signal risen

## What the Glutton (glutton.gd) makes of it: how big it is drawn and how big it
## counts. The shape it walks with stays an ordinary Lead Rat's.
var bulk := 1.0
## How much wider the page has to be for it; the camera reads this.
var girth := 1.0
var swallowed := 0.0
var movement: RefCounted
var glutton: RefCounted
var leap_velocity := Vector3.ZERO
var leap_left := 0.0
var pace := 1.0
var slow_ground: Array[DangerZone] = []
var quiet_time := 0.0
var stride := 0.0
var quiet_bonus := 0.0
var burst_bonus := 0.0
var burst_left := 0.0

func combat() -> void:
	quiet_time = 0.0

func fed_or_killed() -> void:
	if burst_bonus > 0.0:
		burst_left = 1.5

func ground_pace() -> float:
	var ground := 1.0
	for site in slow_ground:
		if site.danger_contains(global_position):
			ground = minf(ground, site.pace)
	return ground


func street_pace() -> float:
	# A fresh rat runs at the same pace on a quiet road and in a fight.
	var bonus := quiet_bonus if quiet_time >= 2.0 else 0.0
	return (1.0 + stride) * (1.0 + bonus) * (1.0 + (burst_bonus if burst_left > 0.0 else 0.0))

var incoming_damage_scale := 1.0
## The Nest's Armour: the share of every blow it shrugs off (0 to 0.3).
var armour := 0.0
## The Nest's Revival: deaths it rises from this Run, at half its wounds.
var revivals := 0

func _ready() -> void:
	var teeth := BiteComponent.new()
	teeth.name = "BiteComponent"
	add_child(teeth)
	_bite = teeth
	super()


## Once per successful Swipe, however many people were in either cut.
func _on_bit(target: Node3D) -> void:
	combat()
	if glutton:
		glutton.bite()
	else:
		super(target)


## How much of a Lead Rat it is yet, 0..1.
func grow(share: float) -> void:
	size_to(lerpf(0.74, 1.0, share))


## How big it is drawn, of a grown Lead Rat: a Run starts at 0.74; the First Night
## (docs/adr/0013) starts it smaller still.
var drawn_size := 1.0

func size_to(share: float) -> void:
	drawn_size = share
	_model.root.scale = Vector3.ONE * (visual_scale / MODEL_SCALE) * share

func set_bulk(value: float) -> void:
	var heavier := sqrt(value / bulk)
	bulk = value
	girth = 1.0 + (value - 1.0) * 0.43
	acceleration /= heavier
	deceleration /= heavier
	var colony := _get_colony()
	if colony:
		colony.configure_bite(_bite)


const MAX_STUN := 0.8
const STUN_REST := 3.0
const BLEED_TIME := 3.0
const BLEED_SHARE := 0.4
const BLEED_TICKS := 6

var stun_left := 0.0
var stun_rest := 0.0
const Slayer := preload("res://scripts/modes/endless/slayer.gd")
var last_hit := {}
var bleed_owner := {}
var slain_by := {}
var bleed_ticks := 0
var bleed_next := 0.0
var bleed_damage := 0.0
var gnawing := false
var bleed_tick := false


func wounds() -> Dictionary:
	return {"stun": stun_left, "rest": stun_rest, "ticks": bleed_ticks, "next": bleed_next, "damage": bleed_damage, "owner": bleed_owner.duplicate()}


func restore_wounds(data: Dictionary) -> void:
	stun_left = clampf(data.get("stun", 0.0), 0.0, MAX_STUN)
	stun_rest = data.get("rest", 0.0)
	bleed_ticks = data.get("ticks", 0)
	bleed_next = data.get("next", 0.0)
	bleed_damage = data.get("damage", 0.0)
	bleed_owner = data.get("owner", {}).duplicate()


func begin_gnaw(at: Vector3) -> void:
	_stop_controls()
	gnawing = true
	is_feeding = true
	var to := (at - position).slide(Vector3.UP)
	if to.length_squared() > 0.01:
		_visual.rotation.y = atan2(to.x, to.z)
	trigger_violent_bite(at, -to)
	Vfx.play(get_tree(), &"gnawed", at)


func _stop_controls() -> void:
	surging = false
	wish = Vector3.ZERO
	velocity = Vector3.ZERO
	_knock_left = 0.0


func stun(seconds: float) -> void:
	# In the air it cannot be netted, as it cannot be hit (can_be_hit).
	if stun_left > 0.0 or stun_rest > 0.0 or is_dead or is_hidden or god_mode or leap_left > 0.0 or (movement and movement.untouchable()):
		return
	if movement and movement.left > 0.0:
		movement._finish()
	if movement:
		movement.cancel_press()    # a held Pounce or Sacrifice is let go, not fired on waking
	stun_left = clampf(seconds, 0.0, MAX_STUN)
	_stop_controls()


func _bleed(delta: float) -> void:
	if bleed_ticks == 0 or is_dead:
		return
	bleed_next -= delta
	while bleed_ticks > 0 and bleed_next <= 0.00001:
		bleed_ticks -= 1
		bleed_next += BLEED_TIME / BLEED_TICKS
		# The original wound already paid for armour and the Area multiplier.
		if god_mode or is_hidden or (movement and movement.untouchable()) or leap_left > 0.0:
			continue
		last_hit = bleed_owner.duplicate()
		last_hit["bleed"] = true
		health = maxf(0.0, health - bleed_damage)
		bleed_tick = true    # the HUD counts it, without a blow's cut, stop and shake
		hurt.emit(health)
		bleed_tick = false
		Vfx.play(get_tree(), &"lead_bleed", global_position, _visual.global_basis.z, clampf(visual_scale / MODEL_SCALE, 1.0, 3.0))
		if health <= 0.0:
			_die()
			return


func _physics_process(delta: float) -> void:
	_move_lead(delta)
	if not is_dead and not is_hidden and stun_left <= 0.0 and _bite.step_swipe(delta, heading):
		# The cooldown resets inside the same tick, even on a miss.
		_eye_flare = 0.28


func _move_lead(delta: float) -> void:
	_bleed(delta)
	stun_rest = maxf(0.0, stun_rest - delta)
	if not is_dead and (stun_left > 0.0 or gnawing):
		if stun_left > 0.0:
			stun_left = maxf(0.0, stun_left - delta)
			if stun_left <= 0.00001:
				stun_left = 0.0
				stun_rest = STUN_REST
		_stop_controls()
		if movement:
			movement.cooldown = maxf(0.0, movement.cooldown - delta)
			movement.pounce_left = maxf(0.0, movement.pounce_left - delta)
			movement.cancel_press()
		_update_invulnerable(delta)
		_update_surge_ring(delta)
		_flinch(delta)
		is_feeding = gnawing
		_model.gait(&"feed" if gnawing else &"idle")
		return
	quiet_time = 0.0 if surging or Input.is_action_pressed("surge") else minf(2.0, quiet_time + delta)
	burst_left = maxf(0.0, burst_left - delta)
	if movement and movement.step(delta):
		heading = movement.direction
		return
	var multiplier := pace * street_pace() * ground_pace()
	max_speed *= multiplier
	super._physics_process(delta)
	max_speed /= multiplier
	if leap_left > 0.0 and not is_dead and not is_hidden:
		heading = leap_velocity.normalized()
		move_and_collide(leap_velocity * minf(delta, leap_left))
		leap_left -= delta


## Where a blow from `origin` would meet it: the edge of a body longer than wide.
func damage_point(origin: Vector3) -> Vector3:
	if bulk <= 1.0:
		return global_position
	var off := Vector3(origin.x - global_position.x, 0.0, origin.z - global_position.z)
	var ahead := _visual.global_basis.z
	var along := off.dot(ahead) / (0.70 * (bulk - 1.0))
	var across := off.dot(ahead.cross(Vector3.UP)) / (0.40 * (bulk - 1.0))
	return global_position + off / maxf(1.0, sqrt(along * along + across * across))


func _update_feeding(speed: float, delta: float) -> void:
	var before := _breed_left
	super(speed, delta)
	if _breed_left > before:
		fed_or_killed()
		if glutton:
			glutton.fed_on_body()

# Later Vigilance makes a landed strike more dangerous. Dodges still avoid it.
var wound_origin := Vector3.INF
var wound_cause := ""

## Dodging one beat does not spend a whole volley. Padding, on the other
## hand, absorbs an actual blow and protects against the rest of that volley.
func can_take_hit() -> bool:
	return not (movement and movement.untouchable() or leap_left > 0.0 or god_mode or is_dead or is_hidden or _invulnerable_left > 0.0)


func hit(damage := 1.0, origin := Vector3.INF, cause := "", source: Variant = null) -> void:
	if not can_take_hit():
		return
	if glutton and glutton.padded():
		_invulnerable_left = invulnerable_time
		return
	var director := get_tree().get_first_node_in_group("round_director") as RoundDirector
	# Wounds deepen by whole steps of Vigilance, past the fourth.
	var pressure := clampf(floorf(director.vigilance) - 4, 0, 12) if director else 0.0
	var area_damage := 1.0
	var cur: Node = get_tree().current_scene if is_inside_tree() else null
	if cur != null:
		var dm: Variant = cur.get("area_damage_mult")
		if (dm is float or dm is int) and float(dm) > 0.0:
			area_damage = float(dm)
	wound_origin = origin
	wound_cause = cause
	combat()
	var wound := damage * (1.0 + 0.65 * pressure) * incoming_damage_scale * area_damage * (1.0 - armour)
	if wound <= 0.0:
		return
	last_hit = Slayer.record(cause, source)
	var survived := health > wound
	super(wound)
	if not survived:
		return
	match cause:
		"executioner_arc", "butcher_charge":
			# A bleed still running keeps the name of whoever opened it (D1).
			if bleed_ticks <= 0:
				bleed_owner = last_hit.duplicate()
			bleed_ticks = BLEED_TICKS
			bleed_next = BLEED_TIME / BLEED_TICKS
			bleed_damage = wound * BLEED_SHARE / BLEED_TICKS
		"cave_in":
			stun(0.6)
		"net":
			stun(MAX_STUN)
		"knight_arc":
			stun(0.5)
		"axe":
			knockback(origin, 5.0)
		"feral_cat":
			knockback(origin, 2.5)
	# Endless has no Hide. The shared bot otherwise suppresses Surge after a low-health hit.
	if bot_mode:
		_bot_want_hide = false


func knockback(from: Vector3, strength: float) -> void:
	if movement == null or not movement.untouchable():
		super(from, strength)


func _die() -> void:
	bleed_ticks = 0
	stun_left = 0.0
	var burst_node: Node = get_tree().get_first_node_in_group("rat_burst")
	if burst_node != null:
		burst_node.call("burst", global_position, 2.2)
	if revivals > 0:
		_rise()
		return
	slain_by = last_hit.duplicate()
	super()


## Revival: the blow that should have ended the Run is shaken off. It stands again
## at half its wounds, untouchable for a moment, and the street is thrown back.
func _rise() -> void:
	revivals -= 1
	health = maxf(1.0, ceilf(max_health * 0.5))
	_invulnerable_left = 2.5
	_model.action(&"hurt")
	GameFeel.hitstop(get_tree(), 0.12, 0.10, 2)
	GameFeel.shake_camera(get_tree(), 0.5)
	Vfx.play(get_tree(), &"endless_wave", global_position, Vector3.ZERO, 8.0)
	risen.emit()
