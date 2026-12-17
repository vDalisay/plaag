## A townsperson of the District: wanders inside wander_bounds, catches the
## plague from Bites (child InfectionComponent "Infection"), reddens, staggers,
## coughs ink and finally falls over as a corpse that stays in the world.
## Rats nearby (child FearComponent "Fear") change what they do: FIGHT walks at
## the nearest rat and stomps (child WeaponComponent "Weapon"), UNEASY keeps its
## distance, FLEE runs away with the arms up for at least FLEE_MIN seconds.
## A corpse holds `meals_left` meals for the Colony and flattens as it is eaten.
## Houses: a person may have a `home` and spends time indoors (hidden, out of
## group "townsfolk", in group "indoors"; the Infection keeps ticking). Now and
## then they walk home, and in FLEE they run into a nearby door. Someone who
## dies indoors stays hidden inside and never joins "corpses".
## M5: the spawner may call setup(def) before add_child to give the person a
## TownsfolkDef type (look, weapon, speed, Guards' always_fight, Infection
## gain). Without it they are a plain stomper.
## M7: with Contagion unlocked, the first person in a scene adds the scene's
## Contagion node (scripts/components/contagion.gd), which spreads the plague
## between outdoor townsfolk.
## VFX pass (scripts/vfx/vfx.gd): a Bite makes the person shiver; the first
## infection puffs a soft red ring at the chest; above FLIES_AT % flies orbit
## the head; above COUGH_AT % a cough cloud (a pale puff with a red fleck)
## every few seconds. A death outdoors raises ground dust as the body lands,
## spreads a sepia blot under it and the flies settle on the corpse; eaten
## clean, it leaves a splat. All pooled: no nodes per event.
class_name Townsperson
extends CharacterBody3D

const Props := preload("res://scripts/town_props.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Contact := preload("res://scripts/components/contact.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
## Infection (%) above which flies circle the head, and the coughing starts.
const FLIES_AT := 75.0
const COUGH_AT := 65.0
## Seconds a Bite's shiver/recoil lasts.
const SHIVER_TIME := 0.20
## Uneaten corpse decays cleanly after this many seconds; max active corpses in street.
## Flat on the street, so a rat on top is always in front of it.
const CORPSE_SCALE := Vector3(0.78, 0.46, 0.84)
const SINK_TIME := 1.6
const BLOOD_LIFE := 150.0
const CORPSE_DECAY := 90.0
const MAX_CORPSES := 144
## The fallen body's middle, in the person's own frame (x flipped by the side it fell to).
const BODY_MID := Vector3(-0.75, 0.0, 0.0)
## Cloak colour of a corpse: a dark sepia that the shader draws as heavy hatching,
## so corpses stay distinct from the solid-ink rats Feeding on them.
## Ink blotch coverage of a Corpse: dead of the plague.
const CORPSE_PLAGUE := 0.9
const FIGHT_SPEED := 2.75
const UNEASY_SPEED := 1.85
const FLEE_SPEED := 3.25
const FLEEING_SPEED := 3.75
## Seconds a person keeps running once they break.
const FLEE_MIN := 2.0
const FLEEING_MIN := 3.5
const FLEEING_FEAR_RADIUS := 10.5
## Villager roles whose hands are full: they never fight and instead flee sooner, farther
## and faster. They keep their hands on their load as they run, as their own run clip has
## them, without the flee pose's flung-up arms, which threw it about: the water carrier's
## yoke and buckets went over her head (the owner saw it, 2026-12-16), the baker's peel
## went up over hers, and the washerwoman's and the market seller's baskets, held across
## the front in both hands, were wrenched out to arm's length, 1.4 m off them, hanging
## from one hand (carrier_film.gd measures it). The Crowd's baked run keeps its load too.
const FLEEING_ROLES := ["baker", "water_carrier", "washerwoman", "market_seller"]
## Distance an UNEASY person tries to keep from the nearest rat.
const UNEASY_KEEP := 5.0
const INFECTED_SPEED := 0.55
const INFECTED_WINDUP := 1.5
## One meal per corpse: each body makes one Pup (2026-11-28 design).
const MEALS := 1
## Routine: seconds outdoors between trips home, and how long a trip home lasts.
const ROUTINE_GAP := Vector2(20.0, 40.0)
const ROUTINE_STAY := Vector2(10.0, 25.0)
## Seconds before someone who spawned indoors comes out.
const START_STAY := Vector2(5.0, 30.0)
## FLEE runs into a door this close, and stays in this long.
const FLEE_DOOR_RANGE := 10.0
const FLEE_STAY := Vector2(8.0, 15.0)
## Giving up on a door that can't be reached.
const DOOR_TIMEOUT := 8.0
## Close enough to the door to step in.
const DOOR_REACH := 0.6
## Distance outside the door a person reappears at.
const DOOR_STEP_OUT := 0.8
## Seconds after coming out before FLEE may send them back in.
const REENTER_COOLDOWN := 4.0
## Through the door: walking in, the look round it, and walking out.
const STEP_IN := 0.45
const PEEK := 0.75
const STEP_OUT := 0.5
## Rats this close to the door send whoever looks out straight back in.
const PEEK_RATS := 4.0
## How often someone running or fighting looks where they are going.
const LOOK_AHEAD := 0.15
## Physics layer of houses and bounds, used by the door steering.
const WORLD_MASK := 1

enum Mode { WANDER, FIGHT, UNEASY, FLEE }

## XZ rectangle the person wanders in (x -> X, y -> Z). Set by the spawner.
@export var wander_bounds := Rect2(-8.0, -8.0, 16.0, 16.0)
## Seed for the look and the wandering; 0 picks a random one.
@export var rng_seed := 0
@export var walk_speed := 1.6
## Chance of the red-cloaked variant.
@export var red_chance := 0.15

## Cloak variant from the Props kit: "plain" or "red".
var kind := "plain"
## Visual type (TownsfolkDef.look): plain | red | broom | torch | club | guard.
var look := "plain"
## The type given by setup() (null for a plain stomper without data).
var def: TownsfolkDef
## Guards attack whatever their Fear: they never turn UNEASY or FLEE.
var always_fight := false
## Non-combatants (baker, water carrier, washerwoman, market seller) never attack and flee on sight.
var never_fight := true
var may_fight := false # house and gate residents, even in a guard uniform
## Concept-sheet trade picked for this resident (empty if fallback model).
var role := ""
## The house this person lives in (set by the spawner before add_child; may be null).
var home: House
var is_indoors := false
## The house the person is inside right now (null outdoors).
var current_house: House
## Meals the Colony can still take from this corpse (only meaningful once dead).
var meals_left := MEALS
var max_meals := MEALS

var _rng := RandomNumberGenerator.new()
const CharacterModel := preload("res://scripts/game/character_model.gd")
const MAN := preload("res://Assets/characters/peasant_man/peasant_man.glb")
const WOMAN := preload("res://Assets/characters/peasant_woman/peasant_woman.glb")
const GUARD := preload("res://Assets/characters/guard/guard.glb")
## Concept-sheet role models (docs/adr/0002), by what the person carries.
## Each carries its own tool and has an "attack" clip; missing files fall
## back to the old peasant models.
const HARBOUR_DOCKER_ROLES := ["baker", "water_carrier", "market_seller", "sweeper", "carpenter"]
const PITS_CORPSE_BEARER_ROLES := ["baker", "water_carrier", "market_seller", "washerwoman"]
const COUNTRYSIDE_PEASANT_ROLES := ["baker", "water_carrier", "market_seller", "sweeper", "carpenter"]
const ROLE_MODELS := {
	"plain": ["baker", "water_carrier", "washerwoman", "market_seller"],
	"broom": ["sweeper"],
	"club": ["carpenter"],
	"torch": ["lantern_watchman"],
	"guard_club": ["town_guard"],
	"guard_torch": ["lantern_watchman"],
}
## How long a Skeleton lies in the street before it fades, and how many may.
const SKELETON_TIME := 30.0
const MAX_SKELETONS := 24
const ITEMS := {
	"broom": preload("res://Assets/characters/broom/broom.glb"),
	"club": preload("res://Assets/characters/club/club.glb"),
	"torch": preload("res://Assets/characters/torch/torch.glb"),
}
var _flee_pose: FleePose
var _model: CharacterModel
var _attack_clip := &"club_overhead"
var _torch_light: FireLight  # the lit torch's glow, put out on death
var _torch_flame: Node3D
static var _HIDDEN_MAT: ShaderMaterial = _hidden_mat()
var _visual: Node3D          # pivot at the feet, tilted for gait / toppled on death
var _target := Vector3.ZERO
var _idle_left := 0.0
var _stuck_check := 0.0
var _stuck_from := Vector3.ZERO
var _gait_time := 0.0
var _cough_left := 0.0
var _wisp_left := 0.0
var _drip_left := 0.0
var _shiver_left := 0.0
var _flies := false
var _fall_side := 1.0
var _dead := false
var _down_left := 0.0
var _corpse_age := 0.0
var _dissolving := false
var _mode := Mode.WANDER
var _flee_left := 0.0
var _flee_dir := Vector3.ZERO
var _side := 1.0             # UNEASY sidestep direction
var _side_left := 0.0
var _slam_left := 0.0        # forward slam after a stomp lands
var _landed := false
var _stamped := false
var _feeding_colony: Colony
var _wear := 0.0
var _tear_left := 0.0
var _start_house: House      # start_indoors() before _ready
var _inside_left := 0.0      # seconds until coming back out
var _routine_left := 0.0     # seconds until the next trip home
var _reenter_left := 0.0
var _flee_scan := 0.0
var _going: House             # house being walked to (null when not)
var _going_flee := false
var _going_stay := 0.0
var _going_time := 0.0
var _waypoint := Vector3.ZERO
var _has_waypoint := false
var _replan_left := 0.0
var blind_left := 0.0
var _blind_dir := Vector3.ZERO
var _blind_turn := 0.0
var _dropped_grip: Array[Node3D] = []
var _layer := 0              # collision while outdoors (restored on coming out)
var _mask := 0
var _door_left := 0.0        # seconds of the doorway left (in or out)
var _door_in := false
var _door_from := Vector3.ZERO
var _look_left := 0.0
var _turned := Vector3.ZERO  # the way round what stood before them
var _contact: Contact        # Endless only
var _held := false           # the Hourglass holds them (Endless)
var _probe := SphereShape3D.new()   # body-sized probe for the door steering

@onready var _infection: InfectionComponent = $Infection
@onready var _fear: FearComponent = $Fear
@onready var _weapon: WeaponComponent = $Weapon
@onready var _shape: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	if rng_seed == 0:
		_rng.seed = randi()   # the common dice: random in play, a pinned check's own seed
	else:
		_rng.seed = rng_seed
	var woman := (_rng.randi() & 1) == 1
	# Red is an ordinary palette colour now (docs/adr/0002); Infection shows
	# as ink blotches instead, so there is no red-cloak variant any more.
	kind = "plain"
	if def == null or look == "red":
		look = "plain"
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)
	var item := String(def.weapon.kind) if def != null and def.weapon != null else look
	var role_scene := _role_scene(item)
	_model = CharacterModel.new(_visual, role_scene if role_scene else GUARD if look == "guard" else WOMAN if woman else MAN)
	_flee_pose = FleePose.new()
	_flee_pose.active = false
	_flee_pose.influence = 0.0
	_model.skeleton.add_child(_flee_pose)
	if role not in FLEEING_ROLES:
		_flee_pose.arms = [_model.skeleton.find_bone("Arm-1"), _model.skeleton.find_bone("Arm1")]
	if _model.player.has_animation(&"attack"):
		_attack_clip = &"attack"
	elif ITEMS.has(item):
		var held := (ITEMS[item] as PackedScene).instantiate() as Node3D
		_model.socket(&"Grip1").add_child(held)
		if item == "torch":
			_light_torch(held)
		_attack_clip = {"broom": &"broom_sweep", "club": &"club_overhead", "torch": &"torch_thrust"}[item]
	_weapon.windup_started.connect(_on_windup)
	_apply_setup()
	rotation.y = _rng.randf_range(-PI, PI)
	_gait_time = _rng.randf_range(0.0, 10.0)
	_idle_left = _rng.randf_range(0.0, 1.5)
	_side = 1.0 if _rng.randf() < 0.5 else -1.0
	_pick_target()
	_infection.value_changed.connect(_on_infection_changed)
	_infection.infected.connect(_on_infected)
	_infection.died.connect(_on_died)
	_infection.bitten.connect(_on_bitten)
	_fear.band_changed.connect(_on_band_changed)
	_weapon.struck.connect(_on_struck)
	_probe.radius = 0.35
	_layer = collision_layer
	_mask = collision_mask
	_routine_left = _rng.randf_range(ROUTINE_GAP.x, ROUTINE_GAP.y)
	if _start_house != null:
		var h := _start_house
		_start_house = null
		_enter(h, _rng.randf_range(START_STAY.x, START_STAY.y))
	if may_fight and Contact.applies(self) and not never_fight and (always_fight or def != null and def.weapon != null and def.weapon.kind != &"stomp"):
		_contact = Contact.new(self, 1.2, 0.85 if always_fight else 0.0)
	# M7: townsfolk pass the plague on once Contagion is unlocked.
	Contagion.ensure_for(self)


## Gives the person a type. Called by the spawner before add_child (safe after
## it too): look, weapon (null keeps the stomp), walk speed, always_fight and
## Infection gain. The look only applies before _ready.
func setup(type_def: TownsfolkDef) -> void:
	def = type_def
	if def == null:
		return
	look = def.look
	always_fight = may_fight and def.always_fight
	never_fight = not may_fight or def.never_fight
	walk_speed = def.walk_speed
	if is_node_ready():
		_apply_setup()


## Pushes the setup() numbers into the components (once they exist).
func _apply_setup() -> void:
	if def == null:
		never_fight = not may_fight or not always_fight and (role == "" or role in FLEEING_ROLES)
	else:
		never_fight = not may_fight or def.never_fight and not always_fight
		if def.weapon != null and not never_fight:
			_weapon.weapon = def.weapon
			if not always_fight:
				_fear.uneasy_at = 12
				_fear.flee_at = 26
		_infection.gain_multiplier = def.gain_multiplier
		preload("res://scripts/modes/endless/street_armour.gd").resident(self, _infection)
	var cur: Node = get_tree().current_scene if is_inside_tree() else null
	if cur != null:
		var hm: Variant = cur.get("area_health_mult")
		if (hm is float or hm is int) and float(hm) > 0.0:
			_infection.gain_multiplier /= float(hm)
	if never_fight:
		_weapon.cancel()
		_weapon.enabled = false
		_weapon.set_physics_process(false)
		_fear.radius = FLEEING_FEAR_RADIUS
		_fear.uneasy_at = 1
		_fear.flee_at = 1


# Aggregate the streamed residents only during the street laps.
static var time_laps := false
static var lap_us := 0

func _physics_process(delta: float) -> void:
	if not time_laps:
		_step_resident(delta)
		return
	var started := Time.get_ticks_usec()
	_step_resident(delta)
	lap_us += Time.get_ticks_usec() - started


func _step_resident(delta: float) -> void:
	if _dead:
		if is_indoors or _dissolving:
			set_physics_process(false)
			return
		_corpse_age += delta
		_pose_corpse(delta)
		if _corpse_age >= CORPSE_DECAY:
			_remains_gone()
		return
	if Hourglass.held():
		_hold_still()
		return
	if _held:
		_held = false
		if _model != null:
			_model.player.speed_scale = 1.0
	if _down_left > 0.0:
		_down_left = maxf(0.0, _down_left - delta)
		if _down_left > 0.0:
			return
		_model.cancel_action(&"death")
	if is_indoors:
		_inside_left -= delta
		if _inside_left <= 0.0:
			come_outside()
		return
	if _door_left > 0.0:
		_cross_door(delta)
		return
	var sick := _infection.is_infected()
	var inf_val := _infection.value
	var slow := lerpf(0.82, INFECTED_SPEED, clampf(inf_val / 75.0, 0.0, 1.0)) if sick else 1.0
	if blind_left > 0.0:
		blind_left = maxf(0.0, blind_left - delta)
		_weapon.enabled = false
		if _weapon.is_winding_up():
			_weapon.cancel()
			_model.cancel_action(_attack_clip)
		if blind_left <= 0.0:
			_restore_dropped_weapon()
		else:
			_gait_time += delta * 2.2
			_blind_turn -= delta
			if _blind_turn <= 0.0 or _blind_dir.length_squared() < 0.01:
				_blind_turn = _rng.randf_range(0.35, 0.75)
				var turn := _rng.randf_range(-1.3, 1.3)
				var base_dir := _blind_dir if _blind_dir.length_squared() > 0.01 else global_basis.z
				_blind_dir = base_dir.rotated(Vector3.UP, turn).normalized()
			_walk(_way_round(_blind_dir, delta), walk_speed * 0.55 * slow, delta)
			_animate(delta, true, true)
			if sick:
				_update_sickness_fx(delta, inf_val)
			return
	_weapon.windup_multiplier = INFECTED_WINDUP if sick else 1.0
	_flee_left = maxf(0.0, _flee_left - delta)
	_slam_left = maxf(0.0, _slam_left - delta)
	_reenter_left = maxf(0.0, _reenter_left - delta)
	var prev := _mode
	if may_fight and always_fight:
		_mode = Mode.FIGHT if _fear.rats_near > 0 else Mode.WANDER
	elif not may_fight or never_fight:
		if _fear.rats_near > 0:
			_flee_left = maxf(_flee_left, FLEEING_MIN)
		_mode = Mode.FLEE if (_fear.rats_near > 0 or _flee_left > 0.0) else Mode.WANDER
	elif _fear.band == FearComponent.Band.FLEE or _flee_left > 0.0:
		_mode = Mode.FLEE
	elif _fear.rats_near > 0 and _fear.band == FearComponent.Band.UNEASY:
		_mode = Mode.UNEASY
	elif _fear.rats_near > 0:
		_mode = Mode.FIGHT
	else:
		_mode = Mode.WANDER
	_weapon.enabled = may_fight and _mode == Mode.FIGHT and not never_fight
	if _mode != Mode.FIGHT and _weapon.is_winding_up():
		_weapon.cancel()
		_model.cancel_action(_attack_clip)
	if may_fight and _contact != null and _contact.step(delta, _mode == Mode.FIGHT and not _weapon.is_winding_up()):
		_model.action(_attack_clip, Contact.WINDUP / 0.61)
	if prev != Mode.WANDER and _mode == Mode.WANDER:
		_pick_target()
		_idle_left = 0.0
	var gait_rate := 1.0
	if _mode == Mode.FLEE:
		gait_rate = 1.8
	elif _mode == Mode.FIGHT:
		gait_rate = 1.25
	_gait_time += delta * (2.2 if sick else 1.0) * gait_rate
	_plan_house(delta)
	if _going != null:
		var flee_speed := FLEEING_SPEED if never_fight else FLEE_SPEED
		var speed := (flee_speed * slow) if _going_flee else walk_speed * slow
		_walk_to_door(delta, speed, sick)
		if is_indoors:
			return
	else:
		_act(delta, slow, sick)
	if sick:
		_update_sickness_fx(delta, inf_val)


## The Hourglass holds the town: nobody walks, swings or reaches the Lead Rat,
## and the drawing stops where it was. The Infection runs on.
func _hold_still() -> void:
	_held = true
	velocity = Vector3.ZERO
	_weapon.enabled = false
	if _weapon.is_winding_up():
		_weapon.cancel()
		_model.cancel_action(_attack_clip)
	if _contact != null:
		_contact.cancel()
	if _model != null:
		_model.player.speed_scale = 0.0


## Escalating visual sickness cues across Tiers 2-3 (31..99%): pulsing crimson
## plague glow, rising fever wisps, heavier coughs and crimson ground drips.
func _update_sickness_fx(delta: float, val: float) -> void:
	if val >= 31.0:
		_wisp_left -= delta
		if _wisp_left <= 0.0:
			var intensity := clampf((val - 31.0) / 69.0, 0.15, 1.0)
			_wisp_left = lerpf(1.6, 0.45, intensity) * _rng.randf_range(0.75, 1.25)
			Vfx.play(get_tree(), &"fever_wisp", global_position, Vector3.ZERO, 0.7 + intensity * 0.6)
	if val >= COUGH_AT:
		_cough_left -= delta
		if _cough_left <= 0.0:
			_cough()
			_cough_left = _rng.randf_range(1.4, 2.8) if val >= 80.0 else _rng.randf_range(2.2, 3.8)
	if val >= 68.0 and velocity.length_squared() > 0.25:
		_drip_left -= delta
		if _drip_left <= 0.0:
			_drip_left = _rng.randf_range(0.9, 1.6)
			Vfx.mark(get_tree(), &"drop", global_position, 0.0, 0.16, 6.0)


## Starts, keeps or drops a walk to a door: FLEE runs into a nearby house, the
## routine sends a calm person home, and rats nearby call a routine walk off.
func _plan_house(delta: float) -> void:
	if _going != null:
		if not _going_flee and _mode != Mode.WANDER:
			_cancel_going()
			_routine_left = _rng.randf_range(ROUTINE_GAP.x, ROUTINE_GAP.y) * 0.5
		return
	if _mode == Mode.FLEE:
		_flee_scan -= delta
		if _flee_scan <= 0.0 and _reenter_left <= 0.0:
			_flee_scan = 0.5
			var h := _flee_house()
			if h != null:
				go_inside(h, _rng.randf_range(FLEE_STAY.x, FLEE_STAY.y), true)
		return
	_flee_scan = 0.0
	if _mode == Mode.WANDER and home != null and is_instance_valid(home):
		_routine_left -= delta
		if _routine_left <= 0.0 and not home.is_barred():
			go_inside(home, _rng.randf_range(ROUTINE_STAY.x, ROUTINE_STAY.y))


func _act(delta: float, slow: float, sick: bool) -> void:
	match _mode:
		Mode.FIGHT:
			_fight(delta, slow, sick)
		Mode.UNEASY:
			_uneasy(delta, slow, sick)
		Mode.FLEE:
			_flee(delta, slow, sick)
		_:
			_wander(delta, sick)


func _wander(delta: float, sick: bool) -> void:
	if _idle_left > 0.0:
		_idle_left -= delta
		velocity = Vector3.ZERO
		_animate(delta, sick, false)
		if _idle_left <= 0.0:
			_pick_target()
		return
	var to_target := _target - global_position
	to_target.y = 0.0
	if to_target.length() < 0.3:
		_idle_left = _rng.randf_range(1.0, 3.0)
		velocity = Vector3.ZERO
		_animate(delta, sick, false)
		return
	var speed := walk_speed * (INFECTED_SPEED if sick else 1.0)
	_walk(to_target.normalized(), speed, delta)
	_animate(delta, sick, true)
	# Stuck against a wall or another person: give up on this point.
	_stuck_check -= delta
	if _stuck_check <= 0.0:
		if global_position.distance_to(_stuck_from) < speed * 0.6 * 0.4:
			_pick_target()
			_idle_left = _rng.randf_range(0.2, 0.8)
		_stuck_from = global_position
		_stuck_check = 0.6


## Walk at the nearest rat (a torch stops at throwing range); stand planted
## while an attack winds up.
func _fight(delta: float, slow: float, sick: bool) -> void:
	if _contact != null and _contact.winding():
		velocity = Vector3.ZERO
		var lead := get_tree().get_first_node_in_group("lead_rat") as Node3D
		if lead:
			_face(lead.global_position - global_position, delta * 14.0)
		_animate(delta, sick, false)
		return
	if _weapon.is_winding_up():
		velocity = Vector3.ZERO
		_face(_weapon.strike_point() - global_position, delta * 10.0)
		_animate(delta, sick, false)
		return
	var rpos := _fear.nearest_rat_pos()
	if rpos == Vector3.INF:
		velocity = Vector3.ZERO
		_animate(delta, sick, false)
		return
	var to := rpos - global_position
	to.y = 0.0
	if to.length() < _weapon.preferred_range():
		velocity = Vector3.ZERO
		_face(to, delta * 10.0)
		_animate(delta, sick, false)
		return
	_walk(_way_round(to.normalized(), delta), FIGHT_SPEED * slow, delta)
	_animate(delta, sick, true)


## Keep about UNEASY_KEEP from the nearest rat, sidestepping around it.
func _uneasy(delta: float, slow: float, sick: bool) -> void:
	var rpos := _fear.nearest_rat_pos()
	if rpos == Vector3.INF:
		velocity = Vector3.ZERO
		_animate(delta, sick, false)
		return
	_side_left -= delta
	if _side_left <= 0.0:
		_side_left = _rng.randf_range(1.5, 3.0)
		if _rng.randf() < 0.4:
			_side = -_side
	var away := rpos.direction_to(global_position)
	away.y = 0.0
	var d := Vector2(global_position.x - rpos.x, global_position.z - rpos.z).length()
	away = away.normalized() if away.length_squared() > 0.0001 else Vector3.FORWARD
	var radial := clampf((UNEASY_KEEP - d) / 1.5, -0.6, 1.0)
	var dir := away * radial + away.cross(Vector3.UP) * _side * 0.7
	var speed := UNEASY_SPEED * slow * clampf(dir.length(), 0.4, 1.0)
	var before := global_position
	velocity = dir.normalized() * speed
	move_and_slide()
	# Backed into a wall: sidestep the other way.
	if global_position.distance_to(before) < speed * delta * 0.2:
		_side = -_side
	_face(-away, delta * 6.0)   # keep an eye on the rats
	_animate(delta, sick, true)


## Run directly away from the rats.
func _flee(delta: float, slow: float, sick: bool) -> void:
	var away := _fear.away_direction()
	if away != Vector3.ZERO:
		_flee_dir = away
	elif _flee_dir == Vector3.ZERO:
		_flee_dir = global_basis.z
	if def != null and def.id == "harbour_fishwife":
		var host: Node = get_tree().get_first_node_in_group("crowd_host")
		if host != null and host.get("harbour") != null:
			var harbour_node: Node = host.get("harbour") as Node
			if harbour_node != null:
				harbour_node.call("try_fling_gut_resident", self, _flee_dir)
	elif def != null and def.id == "pits_corpse_bearer":
		var host: Node = get_tree().get_first_node_in_group("crowd_host")
		if host != null and host.get("pits") != null:
			var pits_node: Node = host.get("pits") as Node
			if pits_node != null:
				pits_node.call("try_drop_corpse_resident", self)
	_walk(_way_round(_flee_dir, delta), (FLEEING_SPEED if never_fight else FLEE_SPEED) * slow, delta)
	_animate(delta, sick, true)


## `dir`, turned along the wall when one stands before them. Looked at a few
## times a second and kept between.
func _way_round(dir: Vector3, delta: float) -> Vector3:
	_look_left -= delta
	if _look_left <= 0.0:
		_look_left = LOOK_AHEAD
		_turned = Vector3.ZERO
		if not _clear(global_position, global_position + dir * 1.3):
			_turned = _slide_dir(dir)
	return _turned if _turned != Vector3.ZERO else dir


func _walk(dir: Vector3, speed: float, delta: float) -> void:
	velocity = dir * speed
	move_and_slide()
	_face(dir, delta * 6.0)


func _face(dir: Vector3, weight: float) -> void:
	if Vector2(dir.x, dir.z).length_squared() < 0.0001:
		return
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), minf(1.0, weight))


## The rig supplies the gait. Sickness, impact recoil and fleeing shoulders
## are local offsets, independent of weapon and movement timing.
func _animate(delta: float, sick: bool, walking: bool) -> void:
	var lean := 0.0
	var sway := 0.0
	var lift := 0.0
	if sick:
		var sev := clampf(_infection.value / 100.0, 0.1, 1.0)
		sway = sin(_gait_time * (2.0 + sev * 1.4)) * (0.09 + 0.16 * sev)
		lean = 0.08 + 0.24 * sev
		lift = absf(sin(_gait_time * 2.0)) * 0.04 if walking else 0.0
	if _slam_left > 0.0 and _weapon.weapon.kind == &"stomp":
		lean += 0.35 * _slam_left / 0.25
	if walking and (_mode == Mode.FLEE or _going_flee):
		lean += 0.12
	var pose_rotation := Vector3(lean, 0.0, sway)
	if _visual.rotation != pose_rotation:
		_visual.rotation = pose_rotation
	if _visual.position.y != lift:
		_visual.position.y = lift
	if _shiver_left > 0.0:
		_shiver_left = maxf(_shiver_left - delta, 0.0)
		var f := ceilf(_shiver_left * InkStyle.POSE_RATE) / (InkStyle.POSE_RATE * SHIVER_TIME)
		_visual.position.x = 0.11 * f
		_visual.scale = Vector3(1.0 + 0.14 * f, 1.0 - 0.12 * f, 1.0 + 0.14 * f)
	else:
		if _visual.position.x != 0.0:
			_visual.position.x = 0.0
		if _visual.scale != Vector3.ONE:
			_visual.scale = Vector3.ONE
	var moving := walking and velocity.length_squared() > 0.01
	var fleeing := moving and (_mode == Mode.FLEE or _going_flee)
	var flee_speed := FLEEING_SPEED if never_fight else FLEE_SPEED
	var pace := clampf(velocity.length() / (flee_speed if fleeing else 1.6), 0.58, 1.48) if moving else 1.0
	_model.gait(&"run" if fleeing else &"walk" if moving else &"idle", pace)
	if not fleeing and not _flee_pose.active:
		return
	_flee_pose.influence = move_toward(_flee_pose.influence, 1.0 if fleeing and _model.player.current_animation == &"run" else 0.0, delta * 6.0)
	_flee_pose.active = _flee_pose.influence > 0.0
	_flee_pose.phase = floorf(_gait_time * 7.0) * 1.45


func _on_windup(_point: Vector3) -> void:
	_model.action(_attack_clip, _weapon.weapon.windup * _weapon.windup_multiplier / 0.61)


func _pick_target() -> void:
	var b := wander_bounds.abs()
	for attempt in 5:
		_target = Vector3(_rng.randf_range(b.position.x, b.end.x), global_position.y if is_inside_tree() else 0.0,
				_rng.randf_range(b.position.y, b.end.y))
		# Somewhere they can walk to: not in a house, nor beyond one.
		if not is_inside_tree() or not is_physics_processing() or _clear(global_position, _target):
			break
		if attempt == 4:
			_target = global_position
	_stuck_from = global_position if is_inside_tree() else position
	_stuck_check = 0.6


func _buried_by_boss() -> bool:
	return is_indoors and is_instance_valid(current_house) and current_house.get_meta(&"fell_by", &"") == &"town"


func _on_infection_changed(value: float) -> void:
	if _dead:
		return
	if _infection.has_meta("plated"):
		preload("res://scripts/modes/endless/street_armour.gd").shed(value, self, _infection)
	# A fatal hit inside a falling house leaves no visible figure. Avoid
	# duplicating every material and attaching flies during the strike.
	if value >= 100.0 and _buried_by_boss():
		return
	# Infection spreads over the person as ink blotches (docs/adr/0002).
	_model.set_plague(plague_amount(value))
	if value >= FLIES_AT and not _flies and is_inside_tree():
		_flies = true
		Vfx.attach_to(get_tree(), &"flies", self)


func _on_infected() -> void:
	_cough_left = _rng.randf_range(0.4, 1.5)
	_wisp_left = _rng.randf_range(0.2, 0.8)
	if not is_indoors and is_inside_tree():
		Vfx.play(get_tree(), &"infect", global_position)


func _on_bitten(_chunk: float) -> void:
	if not _dead and not is_indoors and _down_left <= 0.0:
		_model.action(&"hurt")
		_shiver_left = SHIVER_TIME
		GameFeel.flash(get_tree(), _visual, Color(1.0, 0.84, 0.78), 0.085)


func _on_band_changed(band: int) -> void:
	if band == FearComponent.Band.FLEE and not _dead and not always_fight:
		_flee_left = FLEEING_MIN if never_fight else FLEE_MIN


func _on_struck(_point: Vector3, _hits: int) -> void:
	_slam_left = 0.25


## Swaps the torch model's modelled flame (surface 1) for a flickering ink
## flame with its light.
func _light_torch(held: Node3D) -> void:
	for mi: MeshInstance3D in held.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh and mi.mesh.get_surface_count() > 2:
			mi.set_surface_override_material(1, _HIDDEN_MAT)
	_torch_flame = FireProps.flame(held, Vector3(0, 0.9, -0.13), Vector2(0.42, 0.7))
	_torch_light = FireLight.torch()
	_torch_light.position = Vector3(0, 1.3, -0.13)
	held.add_child(_torch_light)


static func _hidden_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = "shader_type spatial;
render_mode unshaded;
void fragment() { discard; }
"
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


func _on_died() -> void:
	_dead = true
	if is_instance_valid(_torch_light):
		_torch_light.queue_free()
	if is_instance_valid(_torch_flame):
		_torch_flame.queue_free()
	_flee_pose.active = false
	_corpse_age = 0.0
	_cancel_going()
	remove_from_group("townsfolk")
	remove_from_group("indoors")
	meals_left = MEALS
	max_meals = meals_left
	# Indoors the body stays hidden inside the house: no corpse to Feed on.
	if not is_indoors:
		add_to_group("corpses")
		_prune_old_corpses()
	_weapon.cancel()
	_weapon.enabled = false
	_weapon.set_physics_process(false)
	_fear.set_physics_process(false)
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	_shape.set_deferred("disabled", true)
	if _buried_by_boss():
		return
	_model.set_plague(CORPSE_PLAGUE)
	# Compact slumped fall (smaller horizontal footprint so streets stay clean).
	var side := 1.0 if _rng.randf() < 0.5 else -1.0
	_fall_side = side
	_visual.scale = Vector3.ONE
	_visual.rotation = Vector3.ZERO
	_visual.position = Vector3.ZERO
	_model.root.scale.x = 1.0 if side * BODY_MID.x >= 0 else -1.0
	_model.die(0.50)
	if is_indoors:
		return
	# Satisfying plague rupture burst on death + compact ground mark.
	Vfx.play(get_tree(), &"plague_death", global_position)
	_trigger_death_upgrades(get_node_or_null("/root/Run"))
	_feeding_colony = get_tree().get_first_node_in_group("colony") as Colony
	var mid := body_middle()
	var v := Vfx.get_vfx(get_tree())
	if v != null:
		v.call("decal", &"blood", mid, rotation.y, 0.62, BLOOD_LIFE)
		v.call("attach", &"corpse_flies", self, mid - global_position)


## Keystone hooks on outdoor death: Bubo Rupture and Carrion Tide.
func _trigger_death_upgrades(run: Node) -> void:
	if run == null or not run.has_method("stat"):
		return
	var burst_r := float(run.call("stat", "plague_burst_radius"))
	var burst_amt := float(run.call("stat", "plague_burst_amount"))
	if burst_r > 0.1:
		var r2 := burst_r * burst_r
		Vfx.play(get_tree(), &"bubo_burst", global_position, Vector3.ZERO, burst_r)
		for n: Node in get_tree().get_nodes_in_group("townsfolk"):
			var other := n as Node3D
			if other == null or other == self or other.is_in_group("exterminator"):
				continue
			var d := other.global_position - global_position
			if d.x * d.x + d.z * d.z <= r2:
				var inf := other.get_node_or_null("Infection") as InfectionComponent
				if inf != null and not inf.is_dead():
					inf.bite(burst_amt, 1.5)
	var death_pups := int(round(float(run.call("stat", "death_pups"))))
	if death_pups > 0:
		var col := get_tree().get_first_node_in_group("colony")
		if col != null and col.has_method("spawn_pup"):
			var lead_p := col.call("lead_position") as Vector3 if col.has_method("lead_position") else global_position
			if Vector2(global_position.x - lead_p.x, global_position.z - lead_p.z).length() <= 14.0:
				for i in death_pups:
					col.call("spawn_pup", global_position)


## Keeps active outdoor corpses bounded so streets never turn into clutter.
func _prune_old_corpses() -> void:
	var all := get_tree().get_nodes_in_group("corpses")
	if all.size() <= MAX_CORPSES:
		return
	var oldest: Node = null
	var max_age := -1.0
	for n in all:
		if n == self or not is_instance_valid(n):
			continue
		var a: Variant = n.get("_corpse_age")
		var age := float(a) if (a is float or a is int) else 999.0
		if age > max_age:
			max_age = age
			oldest = n
	if oldest != null and oldest.has_method("_dissolve"):
		oldest.call("_dissolve")


## World point at the middle of the fallen body (the feet stay at the origin).
func body_middle() -> Vector3:
	var m := global_transform * Vector3(BODY_MID.x * _fall_side, 0.0, 0.0)
	return Vector3(m.x, 0.0, m.z)


func _pose_corpse(delta: float) -> void:
	var pose := floorf(_corpse_age * InkStyle.POSE_RATE) / InkStyle.POSE_RATE
	if not _landed:
		var fall := smoothstep(0.10, 0.42, pose)
		_visual.rotation.z = _fall_side * (1.0 - fall) * 0.16
		_visual.scale = Vector3.ONE.lerp(CORPSE_SCALE, fall)
		if pose < 0.42:
			return
		_land()
	if not is_instance_valid(_feeding_colony) or _feeding_colony.sim == null:
		return
	var progress := _feeding_colony.sim.feed_progress(get_instance_id())
	var lead := _feeding_colony.lead
	if is_instance_valid(lead) and lead.get("feeding_corpse") == self:
		progress = maxf(progress, float(lead.call("meal_progress")))
	if progress <= 0.0:
		_visual.position.x = 0.0
		return
	if _wear == 0.0:
		Vfx.mark(get_tree(), &"blood", body_middle(), 0.0, 0.78, BLOOD_LIFE)
	_wear = maxf(_wear, progress)
	_visual.scale = CORPSE_SCALE.lerp(Vector3(0.46, 0.22, 0.55), _wear)
	_visual.position.x = _fall_side * 0.085 * sin(pose * 16.0)
	_tear_left -= delta
	if _tear_left <= 0.0:
		_tear_left = 0.36
		Vfx.play(get_tree(), &"gore", body_middle(), Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU), 0.8)


func _land() -> void:
	_landed = true
	_visual.rotation.z = 0.0
	_stamp_body(1.0)
	Vfx.play(get_tree(), &"topple", body_middle())
	Vfx.play(get_tree(), &"nibble", body_middle(), global_basis.x * _fall_side)


func _exit_tree() -> void:
	_stamp_body(-1.0)


## Stands the body in, or takes it out of, the field the rats climb over.
func _stamp_body(amount: float) -> void:
	var lying := amount > 0.0
	if lying == _stamped or not is_instance_valid(_feeding_colony) or _feeding_colony.body_field == null:
		return
	_stamped = lying
	for half: float in [0.45, 1.35]:
		_feeding_colony.body_field.stamp(global_transform * Vector3(BODY_MID.x * _fall_side * half, 0.0, 0.0), amount)


func is_dead() -> bool:
	return _dead


## Residents have an individual rig. Play the existing fall as a temporary
## action, leaving the living person and their Infection in the street.
func knock_down(seconds: float) -> void:
	if _dead or is_indoors or _door_left > 0.0:
		return
	_down_left = seconds
	velocity = Vector3.ZERO
	_weapon.cancel()
	_weapon.enabled = false
	if _contact:
		_contact.cancel()
	_model.action(&"death", 0.25)


## Pecked by crows: drops any held tool for a while, cancels attacks and stumbles.
func blind(duration: float) -> bool:
	if _dead or is_indoors or duration <= 0.0:
		return false
	var fresh := blind_left <= 0.0
	blind_left = maxf(blind_left, duration * (0.65 if always_fight else 1.0))
	if _weapon:
		_weapon.cancel()
		_weapon.enabled = false
	if _model:
		_model.cancel_action(_attack_clip)
		if _dropped_grip.is_empty():
			var grip: Node3D = _model.socket(&"Grip1")
			if grip != null:
				for child in grip.get_children():
					if child is Node3D and (child as Node3D).visible:
						(child as Node3D).visible = false
						_dropped_grip.append(child as Node3D)
	if is_instance_valid(_torch_light):
		_torch_light.visible = false
	if is_instance_valid(_torch_flame):
		_torch_flame.visible = false
	_cancel_going()
	_blind_turn = 0.0
	return fresh


func _restore_dropped_weapon() -> void:
	for item in _dropped_grip:
		if is_instance_valid(item):
			item.visible = true
	_dropped_grip.clear()
	if not _dead:
		if is_instance_valid(_torch_light):
			_torch_light.visible = true
		if is_instance_valid(_torch_flame):
			_torch_flame.visible = true


## A rat Feeds on this corpse. Returns false if alive or already picked clean.
## Each meal shrinks the body; the last leaves a brief mark and frees the node.
func take_meal() -> bool:
	if not _dead or meals_left <= 0:
		return false
	meals_left -= 1
	if not _landed:
		_model.player.seek(_model.player.get_animation(&"death").length, true)
		_land()
	_wear = maxf(_wear, 1.0 - float(meals_left) / float(maxi(1, max_meals)))
	if meals_left == 0:
		var mid := body_middle()
		_smear()
		var col := get_tree().get_first_node_in_group("colony")
		if col != null and col.has_method("on_corpse_consumed"):
			col.call("on_corpse_consumed", mid)
		_remains_gone()
	return true


## Infection (0..100) to blotch coverage: a first speck at once, then spreading.
static func plague_amount(value: float) -> float:
	if value <= 0.0:
		return 0.0
	return lerpf(0.18, 0.85, smoothstep(0.0, 100.0, value))


## Eaten or rotted: the Corpse is gone. No bones are drawn any more
## (docs/adr/0004): what the town buries, it buries sewn in a Shroud.
func _remains_gone() -> void:
	remove_from_group("corpses")
	_stamp_body(-1.0)
	meals_left = 0
	Vfx.detach_from(get_tree(), &"corpse_flies", self)
	_dissolve()


## The concept-sheet model for what this person carries, or null.
func _role_scene(item: String) -> PackedScene:
	if def != null and def.id.begins_with("harbour_"):
		var h_pick := ""
		match def.id:
			"harbour_docker":
				h_pick = String(HARBOUR_DOCKER_ROLES[_rng.randi() % HARBOUR_DOCKER_ROLES.size()])
			"harbour_fishwife":
				h_pick = "washerwoman"
			"harbour_sailor":
				h_pick = "carpenter"
			"harbour_watch_pike":
				h_pick = "town_guard"
			"harbour_watch_lantern":
				h_pick = "lantern_watchman"
		if h_pick != "":
			role = h_pick
			var h_path := "res://Assets/characters/%s/%s.glb" % [h_pick, h_pick]
			return load(h_path) as PackedScene if ResourceLoader.exists(h_path) else null
	if def != null and def.id.begins_with("pits_"):
		var p_pick := ""
		match def.id:
			"pits_corpse_bearer":
				p_pick = String(PITS_CORPSE_BEARER_ROLES[_rng.randi() % PITS_CORPSE_BEARER_ROLES.size()])
			"pits_flagellant":
				p_pick = "washerwoman"
			"pits_gravedigger":
				p_pick = "carpenter" if (_rng.randi() & 1) == 0 else "sweeper"
			"pits_watch":
				p_pick = "lantern_watchman"
			"pits_pyre_keeper":
				p_pick = "town_guard" if (_rng.randi() & 1) == 0 else "lantern_watchman"
		if p_pick != "":
			role = p_pick
			var p_path := "res://Assets/characters/%s/%s.glb" % [p_pick, p_pick]
			return load(p_path) as PackedScene if ResourceLoader.exists(p_path) else null
	if def != null and def.id.begins_with("countryside_"):
		var c_pick := ""
		match def.id:
			"countryside_peasant":
				c_pick = String(COUNTRYSIDE_PEASANT_ROLES[_rng.randi() % COUNTRYSIDE_PEASANT_ROLES.size()])
			"countryside_pilgrim":
				c_pick = "water_carrier"
			"countryside_shepherd":
				c_pick = "water_carrier"
			"countryside_reaper":
				c_pick = "carpenter" if (_rng.randi() & 1) == 0 else "sweeper"
			"countryside_levy":
				c_pick = "carpenter" if (_rng.randi() & 1) == 0 else "sweeper"
		if c_pick != "":
			role = c_pick
			var c_path := "res://Assets/characters/%s/%s.glb" % [c_pick, c_pick]
			return load(c_path) as PackedScene if ResourceLoader.exists(c_path) else null
	var key := item
	if look == "guard":
		key = "guard_torch" if item == "torch" else "guard_club"
	if not ROLE_MODELS.has(key):
		return null
	var names: Array = ROLE_MODELS[key]
	var pick := String(names[_rng.randi() % names.size()])
	role = pick
	var path := "res://Assets/characters/%s/%s.glb" % [pick, pick]
	return load(path) as PackedScene if ResourceLoader.exists(path) else null


func _dissolve() -> void:
	if _dissolving:
		return
	_dissolving = true
	remove_from_group("corpses")
	_stamp_body(-1.0)
	Vfx.detach_from(get_tree(), &"corpse_flies", self)
	if is_inside_tree() and not is_indoors:
		Vfx.mark(get_tree(), &"blood", body_middle(), rotation.y, 0.55, BLOOD_LIFE)
	# It goes under in cut steps and leaves its blood.
	var whole := _visual.scale
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		var k := floorf(t * SINK_TIME * InkStyle.POSE_RATE) / (SINK_TIME * InkStyle.POSE_RATE)
		_visual.scale = whole * Vector3(1.0 - 0.45 * k, maxf(0.02, 1.0 - k), 1.0 - 0.45 * k)
		_visual.position.y = -0.1 * k, 0.0, 1.0, SINK_TIME)
	tw.tween_callback(queue_free)


## Eaten clean: a splat of remains (irregular blob and satellite drops).
func _smear() -> void:
	Vfx.play(get_tree(), &"gnawed", body_middle(), Vector3.ZERO, 1.4)


## A cough cloud from the mouth: a pale puff with a red fleck, drifting forward.
func _cough() -> void:
	var fwd := global_basis.z
	Vfx.play(get_tree(), &"cough", global_transform * Vector3(0.0, 2.05, 0.35), fwd)


# ------------------------------------------------------------------------ houses
## Spawns already inside `house` (no walking). Safe before or after add_child.
func start_indoors(house: House) -> void:
	if house == null:
		return
	if not is_node_ready():
		_start_house = house
		return
	_enter(house, _rng.randf_range(START_STAY.x, START_STAY.y))


## Walks to the house's door (steering around walls) and vanishes inside.
## Stays `stay` seconds (a routine trip home when negative); `flee` runs.
## Gives up after DOOR_TIMEOUT if the door can't be reached.
func go_inside(house: House, stay := -1.0, flee := false) -> void:
	if house == null or _dead or is_indoors or _door_left > 0.0:
		return
	_going = house
	_going_flee = flee
	_going_stay = stay if stay >= 0.0 else _rng.randf_range(ROUTINE_STAY.x, ROUTINE_STAY.y)
	_going_time = 0.0
	_has_waypoint = false
	_replan_left = 0.0
	_stuck_from = global_position if is_inside_tree() else position
	_stuck_check = 0.6


## Comes to the door, looks round it, and steps out. The dead stay inside.
func come_outside() -> void:
	if not is_indoors or _dead:
		return
	var house := current_house
	is_indoors = false
	remove_from_group("indoors")
	add_to_group("townsfolk")
	visible = true
	if house != null and is_instance_valid(house):
		house.leave(self)
		var n := _door_normal(house)
		rotation.y = atan2(n.x, n.z)
		if house.visual != null:
			_door_in = false
			_door_left = PEEK + STEP_OUT
			_door_from = house.inside_position()
			global_position = _door_from
			house.open_door(_door_left + 0.1)
			return
		global_position = _door_of(house) + n * DOOR_STEP_OUT
	_outside()


## Into the doorway: the door swings, they walk through the front of the house.
func _step_in(house: House) -> void:
	if house.visual == null:
		_enter(house, _going_stay)
		return
	current_house = house
	_door_in = true
	_door_left = STEP_IN
	_door_from = global_position
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	_weapon.cancel()
	_weapon.enabled = false
	house.open_door(STEP_IN + 0.15)


func _cross_door(delta: float) -> void:
	_door_left -= delta
	var house := current_house
	if house == null or not is_instance_valid(house):
		_door_left = 0.0
		current_house = null
		_outside()
		return
	var n := _door_normal(house)
	var within := house.inside_position()
	var out := _door_of(house) + n * DOOR_STEP_OUT
	_gait_time += delta
	if _door_in:
		var t := clampf(1.0 - _door_left / STEP_IN, 0.0, 1.0)
		global_position = _door_from.lerp(within, t)
		velocity = -n * ((FLEEING_SPEED if never_fight else FLEE_SPEED) if _going_flee else walk_speed)
		_face(-n, delta * 12.0)
		_animate(delta, false, true)
		velocity = Vector3.ZERO
		if _door_left > 0.0:
			return
		_door_left = 0.0
		var flee := _going_flee
		_enter(house, _going_stay)
		house.shut_door(flee)
		if flee and _contact_mode() and _rats_at(_door_of(house)) > 0:
			house.bar_door(10.0)
			_inside_left = maxf(_inside_left, 10.0)
		return
	if _door_left > STEP_OUT:
		# Half out, looking one way and the other.
		global_position = within.lerp(out, 0.42 * smoothstep(0.2, 0.36, PEEK + STEP_OUT - _door_left))
		rotation.y = atan2(n.x, n.z) + (0.65 if int(_door_left * 5.0) % 2 else -0.65)
		_animate(delta, false, false)
		if not always_fight and _rats_at(_door_of(house)) >= (1 if never_fight else 3):
			_door_left = 0.0
			_enter(house, _rng.randf_range(4.0, 8.0))
			house.shut_door(true)
		return
	global_position = within.lerp(out, lerpf(1.0, 0.42, clampf(_door_left / STEP_OUT, 0.0, 1.0)))
	velocity = n * walk_speed
	_face(n, delta * 12.0)
	_animate(delta, false, true)
	velocity = Vector3.ZERO
	if _door_left <= 0.0:
		_door_left = 0.0
		current_house = null
		house.shut_door()
		_outside()


func _contact_mode() -> bool:
	return Contact.applies(self)


func _rats_at(at: Vector3) -> int:
	var colony := get_tree().get_first_node_in_group("colony")
	return int(colony.call("query_crowd", at, PEEK_RATS).count) if colony != null and colony.has_method("query_crowd") else 0


func _outside() -> void:
	current_house = null
	collision_layer = _layer
	collision_mask = _mask
	_shape.set_deferred("disabled", false)
	_fear.set_physics_process(true)
	_fear.update_now()
	_weapon.set_physics_process(not never_fight)
	_mode = Mode.WANDER
	_flee_left = 0.0
	_reenter_left = REENTER_COOLDOWN
	_routine_left = _rng.randf_range(ROUTINE_GAP.x, ROUTINE_GAP.y)
	_idle_left = _rng.randf_range(0.3, 1.2)
	_pick_target()


func _enter(house: House, stay: float) -> void:
	_cancel_going()
	is_indoors = true
	current_house = house
	_door_left = 0.0
	_inside_left = stay
	visible = false
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	_shape.set_deferred("disabled", true)
	_weapon.cancel()
	_weapon.enabled = false
	_weapon.set_physics_process(false)
	_fear.set_physics_process(false)
	_flee_left = 0.0
	remove_from_group("townsfolk")
	add_to_group("indoors")
	# Wait just inside the door (nothing outdoors looks at the indoors).
	var at := _door_of(house) - _door_normal(house)
	if is_inside_tree():
		global_position = at
	else:
		position = at
	house.enter(self)


func _cancel_going() -> void:
	_going = null
	_going_flee = false
	_has_waypoint = false


## Heads for the door of `_going`. A clear straight line walks straight; a
## blocked one goes via a waypoint that sees both us and the door, or failing
## that slides along the wall. Gives up after DOOR_TIMEOUT.
func _walk_to_door(delta: float, speed: float, sick: bool) -> void:
	if not is_instance_valid(_going):
		_cancel_going()
		return
	_going_time += delta
	if _going_time > DOOR_TIMEOUT:
		_cancel_going()
		_routine_left = _rng.randf_range(ROUTINE_GAP.x, ROUTINE_GAP.y)
		_reenter_left = REENTER_COOLDOWN
		_pick_target()
		return
	var door := _door_of(_going)
	var to_door := door - global_position
	to_door.y = 0.0
	if _going.is_barred():
		# Too late. They beat on the planks and run on.
		if to_door.length() < 1.6:
			_going.rattle_door()
		_cancel_going()
		_reenter_left = REENTER_COOLDOWN
		return
	if to_door.length() <= DOOR_REACH:
		_step_in(_going)
		return
	_replan_left -= delta
	if _replan_left <= 0.0:
		_replan_left = 0.4
		if _clear(global_position, door):
			_has_waypoint = false
		elif not _has_waypoint or not _clear(global_position, _waypoint):
			_has_waypoint = _find_waypoint(door)
	var goal := _waypoint if _has_waypoint else door
	var to_goal := goal - global_position
	to_goal.y = 0.0
	if _has_waypoint and to_goal.length() < 0.5:
		_has_waypoint = false
		_replan_left = 0.0
		to_goal = to_door
	var dir := to_goal.normalized()
	if not _has_waypoint and not _clear(global_position, global_position + dir * 1.2):
		dir = _slide_dir(dir)
	_walk(dir, speed, delta)
	_animate(delta, sick, true)
	# Pinned in place: plan afresh and try the other side.
	_stuck_check -= delta
	if _stuck_check <= 0.0:
		if global_position.distance_to(_stuck_from) < speed * 0.6 * 0.2:
			_has_waypoint = false
			_replan_left = 0.0
			_side = -_side
		_stuck_from = global_position
		_stuck_check = 0.6


## A point near us with a clear line from here and a clear line to the door,
## preferring the shortest detour. Returns false if there is none.
func _find_waypoint(door: Vector3) -> bool:
	var best := INF
	var here := global_position
	for r: float in [2.5, 5.0, 8.0]:
		for i in 12:
			var a := TAU * float(i) / 12.0
			var p := here + Vector3(cos(a), 0.0, sin(a)) * r
			var cost := r + Vector2(p.x - door.x, p.z - door.z).length()
			if cost >= best:
				continue
			if _clear(here, p) and _clear(p, door):
				best = cost
				_waypoint = p
	return best < INF


## Turns `dir` left or right (keeping the side we turned last) until the way is
## open, so a person slides along a wall instead of pushing into it.
func _slide_dir(dir: Vector3) -> Vector3:
	for step in range(1, 7):
		for s: float in [_side, -_side]:
			var d := dir.rotated(Vector3.UP, s * step * PI / 7.0)
			if _clear(global_position, global_position + d * 1.2):
				_side = s
				return d
	return dir


## True when a body-sized sphere can travel from a to b without hitting the world.
func _clear(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _probe
	q.collision_mask = WORLD_MASK
	var from := Vector3(a.x, 0.7, a.z)
	q.transform = Transform3D(Basis.IDENTITY, from)
	q.motion = Vector3(b.x, 0.7, b.z) - from
	var hit := get_world_3d().direct_space_state.cast_motion(q)
	return hit.is_empty() or hit[0] >= 1.0


## Home if its door is close, else the nearest house door within FLEE_DOOR_RANGE.
func _flee_house() -> House:
	var here := global_position
	var r2 := FLEE_DOOR_RANGE * FLEE_DOOR_RANGE
	if home != null and is_instance_valid(home) and _flat_d2(_door_of(home), here) <= r2:
		return home
	var best: House = null
	var best_d := r2
	for n: Node in get_tree().get_nodes_in_group("houses"):
		var h := n as House
		if h == null or h.is_barred():
			continue
		var d := _flat_d2(_door_of(h), here)
		if d <= best_d:
			best_d = d
			best = h
	return best


func _flat_d2(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length_squared()


func _door_of(house: House) -> Vector3:
	return house.door_position


## The door normal, flattened; +Z if the house has none set.
func _door_normal(house: House) -> Vector3:
	var n := house.door_normal
	n.y = 0.0
	return n.normalized() if n.length_squared() > 0.0001 else Vector3.BACK

## Add fear to the running pose after AnimationPlayer samples the shoulders.
class FleePose extends SkeletonModifier3D:
	var arms: Array[int] = []
	var phase := 0.0

	func _process_modification() -> void:
		var rig := get_skeleton()
		for i in arms.size():
			var side := -1.0 if i == 0 else 1.0
			var lift := side * (1.47 + 0.35 * sin(phase + i * PI))
			rig.set_bone_pose_rotation(arms[i], Quaternion(Vector3.BACK, lift) * rig.get_bone_pose_rotation(arms[i]))
