extends "res://scripts/modes/endless/church/encounter.gd"
## The Reliquary, sealed (docs/plan/contrast-and-pressure.md, Decisions 14 and 15):
## the town's Area end boss, fought in two Wards inside a ring sealed by its own
## escort and candles in the enemy ink.
##   Ward I, the Procession: carried round the ring by four bearers; it stops,
##     its doors open and three arms of light turn out to the seal, while the
##     seal's candles cast rays inward. Task: bite the four bearers, and it falls
##     on its side, exhausted and open to be bitten until Ward I empties.
##   Lull (~10 s): the pilgrims who walk behind relics flee across the ring as food.
##   Ward II, the Relic bared: set down at the middle of the ring, the saint's
##     bones rise and burn; five arms of light turn one way, then the other, out
##     to the seal, while the escort's lit candles flare around themselves. Task:
##     snuff the candles the escort holds in the ring. Each one out narrows the
##     arms; with the last, the shrine goes dark and falls.
## Every pattern is made of the Reliquary and its kit, reaches only to the seal's
## edge (never off the screen), and routes Lead Rat hits through church/shield.gd.

const Shield := preload("res://scripts/modes/endless/church/shield.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")

# ------------------------------------------------------------------ tuning
## Shrine & bearer layout (matches open-street church/reliquary.gd).
const BEARERS: Array[Vector3] = [
	Vector3(1.28, 0.0, 3.35),
	Vector3(-1.28, 0.0, 3.35),
	Vector3(1.28, 0.0, -3.35),
	Vector3(-1.28, 0.0, -3.35),
]
const POLE := 1.98
const BIG := 1.72
const BARE_SCALE := 1.86

## Seal geometry & arrival.
const ENTER_TIME := 2.0
const RING_MIN := 17.0
const RING_MAX := 24.0
const RING_CAM_FRAC := 0.42
const RING_ESCORT := 24           # 12 candle + 12 censer around the seal (<= 3 per pose slot)
const RING_DROP_TIME := 2.4
## The view frames the ring with this much room round it (times its width), easing
## over VIEW_EASE seconds.
const VIEW_ROOM := 1.16
const VIEW_EASE := 1.2

## Ward I: the Procession.
const WARD1_ORBIT_FRAC := 0.34    # procession orbit radius as fraction of ring_r
const WARD1_PACE := 3.1
const WARD1_WALK_TIME := 2.8
const WARD1_ARMS := 3
const WARD1_ARM_HALF := 0.34
const WARD1_HOLE := 1.8
const WARD1_WARN := 1.9
const WARD1_BLAZE := 5.2
const WARD1_SHUT_TIME := 0.5
const WARD1_TURN := 0.48
const WARD1_TURN_STEP := 0.05     # extra rad/s per fallen bearer
const BEARER_CAP := 14.0
const BEARER_HALF := 35.0
const BEARER_CLEANSE := 2.0
const WARD1_BEARER_SHARE := 8.0   # % of boss bar drained per bearer (4 * 8 = 32%; last 18% while exhausted)
const WARD1_EXHAUSTED_TIME := 14.0
const WARD1_IDLE_RAY_GAP := 4.5
const RAY_COUNT := 3              # inward rays from the seal's candles
const RAY_HALF := 0.85
const RAY_WARN := 1.95
const RAY_BURN := 0.45
const RAY_COOLDOWN := 5.8

## Lull: pilgrims fleeing across the ring.
const LULL_TIME := 10.0
const LULL_PILGRIMS_EACH := 16    # two bands -> 32 pilgrims
const PILGRIMS_FROM := 12.0
const PILGRIMS_PASS := 1.5
const PILGRIMS_RUN := 5.5
const PILGRIMS_SLOW := 1.2
const PILGRIMS_AMONG := 4.0

## Ward II: the Relic bared.
const WARD2_INTRO := 1.4
const WARD2_ARMS := 5
const WARD2_ARM_HALF := 0.28
const WARD2_ARM_NARROW := 0.044   # rad shaved off half-angle per snuffed candle
const WARD2_ARM_MIN := 0.08
const WARD2_HOLE := 2.2
const WARD2_WARN := 1.9
const WARD2_BLAZE_TIME := 7.0          # turns one way for half, then reverses
const WARD2_TURN := 0.36
const WARD2_REST := 1.8
const CANDLE_COUNT := 5
const CANDLE_RING_FRAC := 0.68
const CANDLE_SIZE := 1.48
const CANDLE_CAP := 13.0
const CANDLE_HALF := 40.0
const CANDLE_CLEANSE := 2.0
const CANDLE_MARK_R := 1.55
const CANDLE_FLARE_R := 3.8
const CANDLE_FLARE_WARN := 1.85
const CANDLE_FLARE_BURN := 0.50
const CANDLE_FLARE_EVERY := 6.0
const CANDLE_FLARE_COUNT := 1

## Damage & Colony attrition (wounds are shares of Lead Rat max_health, shielded by church/shield.gd).
const WOUND := {"arms3": 0.45, "arms5": 0.48, "ray": 0.40, "flare": 0.45}
const WOUND_REST := 0.42
const CEILING := {"arms3": 0.09, "arms5": 0.07, "ray": 0.05, "flare": 0.05}
const CEILING_REST := 0.08
const LEAD_HIT_REST := 0.9

## Fall & dev bot.
const DYING := 4.8
const COLONY_PACE := 3.0
const BOT_SEES := 2.5

enum {
	ENTER,
	WARD1_WALK,
	WARD1_OPENING,
	WARD1_BLAZING,
	WARD1_SHUT,
	WARD1_EXHAUSTED,
	LULL,
	WARD2_INTRO_STATE,
	WARD2_BLAZE,
	WARD2_REST_STATE,
	DIE,
}


## One telegraphed blow of the Reliquary or its candles.
class Blow extends RefCounted:
	var name := ""             # arms3, arms5, ray, flare
	var kind := ""             # arms, ray, flare
	var t := 0.0
	var warn := 1.8
	var burn := 0.5
	var at := Vector3.ZERO
	var angle := 0.0
	var half := 0.3
	var reach := 20.0
	var hole := 1.8
	var count := 3
	var spin := 0.0
	var reverse := false
	var reversed := false
	var radius := 3.8
	## ray: [[from: Vector3, dir: Vector3, length: float], ...]
	var lanes: Array = []
	var patches: Array = []
	var owner_soul: Node3D
	var struck := false
	var taken := 0
	var before := 0
	var sear_left := 0.0
	var done := false

	func live() -> bool:
		return t >= warn

	func until() -> float:
		return maxf(0.0, warn - t)


var heart: Soul
var state := ENTER
var ward := 1
var left := ENTER_TIME
var spin := 1.0
var orbit_angle := 0.0
var arm_half := WARD1_ARM_HALF
var poles: Array = [null, null, null, null]
var candles: Array[Soul] = []
var candle_marks := {}            # Soul -> Light.Patch
var tilt := Vector2.ZERO
var blows: Array[Blow] = []
var square := Vector3.ZERO

## The seal.
var ring_at := Vector3.ZERO
var ring_r := 21.0
var ring_w := 0.0
var sealed := false
var sealed_at := -1.0
var ring_falls := -1.0
## Perimeter kit: [at: Vector3, angle: float, kind: String ("candle"|"censer"), lands_at: float]
var ring_kit: Array = []

## The lull.
var lull_time := LULL_TIME
var lull_bands: Array = []
var lull_heads := 0
var lull_eaten := 0

## Progress & probe telemetry.
var wards_seen: Array[int] = []
var bearers_bitten := 0
var candles_snuffed := 0
var rec := {}
var naive := false
var dodging := false
var _refuge := Vector3.INF
var _refuge_told := -1
var _paced := 1.0
var _beat := 0.0
var _held := 0.0
var _ray_left := 2.4
var _flare_left := 2.6
var _fell := 0.0
var _down := false
var _lie := 1.0
var _active_arms: Blow
var _least_before := -1.0


func begin() -> void:
	heart = add_soul("reliquary", 1.0, "cowl", position)
	heart.infection.cleanse_rate = 0.0
	_set_heart_open(false)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(position.x, position.z))
	position = Vector3(free.x, 0.0, free.y)
	heart.global_position = position
	square = position
	ring_at = position
	naive = "--church-naive" in OS.get_cmdline_user_args()
	_spawn_bearers()
	rec = {
		"came": snappedf(_now(), 0.1),
		"sealed": -1.0,
		"fell": -1.0,
		"fight": -1.0,
		"wards": [],
		"lull": {},
		"bearers_bitten": 0,
		"candles_snuffed": 0,
		"lead_hits": 0,
		"shield_blows": 0,
		"shield_rats": 0,
		"wounds_through": 0.0,
		"colony_at_seal": 0,
		"colony_at_fall": 0,
		"taken": 0,
		"costs": {},
		"naive": naive,
	}
	church.set_meta(&"reliquary_end", rec)


func _now() -> float:
	return float(game.director.elapsed)


func _spawn_bearers() -> void:
	for k in 4:
		var spot := _out(BEARERS[k])
		var s := add_soul("bearer", BEARER_CAP, "bald", spot)
		s.post = BEARERS[k]
		s.infection.cleanse_rate = BEARER_CLEANSE
		s.infection.gain_half = BEARER_HALF
		s.add_to_group("raid_quarry")
		poles[k] = s


func _set_heart_open(open_now: bool) -> void:
	if heart == null or not is_instance_valid(heart):
		return
	if open_now and not over and heart.dead < 0.0:
		if not heart.is_in_group("townsfolk"):
			heart.add_to_group("townsfolk")
		if not heart.is_in_group("raid_quarry"):
			heart.add_to_group("raid_quarry")
	else:
		if heart.is_in_group("townsfolk"):
			heart.remove_from_group("townsfolk")
		if heart.is_in_group("raid_quarry"):
			heart.remove_from_group("raid_quarry")


func _out(p: Vector3) -> Vector3:
	var yaw := atan2(heading.x, heading.z)
	return position + Basis(Vector3.UP, yaw) * p


func _dir(a: float) -> Vector3:
	return Vector3(cos(a), 0.0, sin(a))


func _lead_angle(from := Vector3.INF) -> float:
	var origin := position if from == Vector3.INF else from
	var off: Vector3 = lead.global_position - origin
	return atan2(off.z, off.x)


func _inside_ring(at: Vector3, margin: float) -> bool:
	return Vector2(at.x - ring_at.x, at.z - ring_at.z).length() < ring_r - margin


func carried() -> int:
	var n := 0
	for s: Variant in poles:
		if s != null and is_instance_valid(s) and (s as Soul).dead < 0.0:
			n += 1
	return n


# ------------------------------------------------------------------ boss bar & Ward hooks
func raid_open() -> bool:
	return state == WARD1_EXHAUSTED


func raid_meter() -> InfectionComponent:
	return heart.infection


func raid_pose(warded: bool) -> void:
	if over:
		return
	if warded:
		_begin_lull()
	else:
		_begin_ward2()


func raid_resume() -> void:
	pass


## Used by ward.gd collect_bars() for the big boss bar's ward state & caption.
func bar_warded() -> bool:
	if over or state == WARD1_EXHAUSTED:
		return false
	return state != ENTER


func bar_caption() -> String:
	if over or state == ENTER or state == WARD1_EXHAUSTED:
		return ""
	if state == LULL:
		return "Pilgrims  %d/%d" % [lull_eaten, maxi(1, lull_heads)]
	if ward == 1:
		return "Bearers  %d/4" % bearers_bitten
	return "Candles  %d/%d" % [candles_snuffed, CANDLE_COUNT]


# ------------------------------------------------------------------ main tick
func step(delta: float) -> void:
	_beat += delta
	if ring_falls >= 0.0:
		ring_falls += delta
	if over or state == DIE:
		_step_blows(delta)
		_come_down(delta)
		return
	# Keep heart open only while Ward I is exhausted (ward.setup adds raid_quarry after begin()).
	_set_heart_open(state == WARD1_EXHAUSTED)
	left -= delta
	_step_blows(delta)
	if sealed:
		_hold_ring(delta)
	match state:
		ENTER:
			_step_enter(delta)
		WARD1_WALK:
			_step_ward1_walk(delta)
		WARD1_OPENING:
			_step_ward1_opening(delta)
		WARD1_BLAZING:
			_step_ward1_blazing(delta)
		WARD1_SHUT:
			if left <= 0.0:
				state = WARD1_WALK
				left = WARD1_WALK_TIME / haste()
		WARD1_EXHAUSTED:
			_step_ward1_exhausted(delta)
		LULL:
			_step_lull(delta)
		WARD2_INTRO_STATE:
			if left <= 0.0:
				_open_ward2_arms()
		WARD2_BLAZE:
			_step_ward2_blaze(delta)
		WARD2_REST_STATE:
			_step_ward2_rest(delta)
	heart.global_position = position
	if ward == 1 and state != WARD1_EXHAUSTED and state != LULL:
		_follow_bearers(delta)
		_sway(delta, carried())


# ------------------------------------------------------------------ arrival & seal
func _ring_aim() -> Vector3:
	var here: Vector3 = lead.global_position
	var off := square - here
	off.y = 0.0
	var far := off.length()
	var c := square
	if far > ring_r - 7.0:
		c = here + off / maxf(far, 0.01) * minf(far, 5.0)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(c.x, c.z))
	return Vector3(free.x, 0.0, free.y)


func _step_enter(delta: float) -> void:
	var waiting: bool = church.page.modal or game.announce.playing() or not game.announce._due.is_empty()
	if waiting and left < 1.2 and _held < 12.0:
		_held += delta
		left = 1.2
	if not sealed:
		var cam: Camera3D = game._camera
		ring_r = clampf((cam.size if cam else 50.0) * RING_CAM_FRAC, RING_MIN, RING_MAX)
		ring_at = ring_at.lerp(_ring_aim(), 1.0 - exp(-4.0 * delta))
		var target_pos := ring_at + _dir(orbit_angle) * (ring_r * WARD1_ORBIT_FRAC)
		var free: Vector2 = colony.nav.resolve_xy(Vector2(target_pos.x, target_pos.z))
		position = position.lerp(Vector3(free.x, 0.0, free.y), 1.0 - exp(-3.0 * delta))
	if left <= 0.0:
		_seal()


func _seal() -> void:
	sealed = true
	sealed_at = _now()
	ring_at = _ring_aim()
	orbit_angle = _lead_angle(ring_at) + PI
	var start_pos := ring_at + _dir(orbit_angle) * (ring_r * WARD1_ORBIT_FRAC)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(start_pos.x, start_pos.z))
	position = Vector3(free.x, 0.0, free.y)
	heart.global_position = position
	for k in 4:
		var s: Variant = poles[k]
		if s != null and is_instance_valid(s) and (s as Soul).dead < 0.0:
			(s as Soul).global_position = _out((s as Soul).post)
	# Join the shared seal groups so Crowd, Vigilance clock, Pressure, Volleys, Trebuchets and Exterminators pause.
	add_to_group("archangel_seal")
	add_to_group("archangel")
	add_to_group("reliquary_end")
	_paced = float(game.director.pace)
	game.director.set_pace(0.01)
	shake(0.75)
	GameFeel.hitstop(get_tree(), 0.12, 0.08, 2)
	colony.knockback_rats_in_circle(position, 5.5, 7.5, false, 0.0)
	crowd.fling(ring_at, ring_r + 2.0, 9.0)
	crowd.rout(ring_r + 12.0)
	for k in 18:
		church.bits.spear(position + Vector3(0.0, 1.4, 0.0), TAU * float(k) / 18.0, dice.randf_range(5.0, 10.0), 0.32)
	# Seal the square with the Reliquary's own kit: its escort holding candles and censers.
	ring_kit.clear()
	var from := _lead_angle(ring_at)
	for k in RING_ESCORT:
		var a := TAU * float(k) / float(RING_ESCORT)
		var at := ring_at + _dir(a) * (ring_r + 0.55)
		if colony.nav.is_blocked_xy(at.x, at.z):
			continue
		var turn := fposmod(a - from, TAU) / TAU
		var role_kind := "candle" if k % 2 == 0 else "censer"
		ring_kit.append([at, a, role_kind, clock + 0.15 + 0.85 * minf(turn, 1.0 - turn) * 2.0])
	ward = 1
	wards_seen.append(1)
	(rec["wards"] as Array).append([1, snappedf(sealed_at, 0.1), -1.0])
	rec["sealed"] = snappedf(sealed_at, 0.1)
	rec["colony_at_seal"] = colony_size()
	state = WARD1_WALK
	left = 1.6
	_ray_left = 2.8


func _hold_ring(delta: float) -> void:
	if ring_falls >= 0.0:
		return
	var off: Vector3 = lead.global_position - ring_at
	off.y = 0.0
	var room := ring_r - 1.2
	if off.length() > room:
		var to := ring_at + off.normalized() * room
		lead.global_position = Vector3(to.x, lead.global_position.y, to.z)
	for p in crowd.people:
		if p.held or lull_bands.has(p.band):
			continue
		var away: Vector3 = p.position - ring_at
		away.y = 0.0
		var d := away.length()
		if d < ring_r + 0.8:
			var out := away / maxf(d, 0.01) if d > 0.01 else Vector3.RIGHT
			p.position += out * minf(ring_r + 0.8 - d, 9.0 * delta)


func _drop_ring() -> void:
	if ring_falls >= 0.0:
		return
	ring_falls = 0.0
	for grp: String in ["archangel_seal", "archangel", "reliquary_end"]:
		if is_in_group(grp):
			remove_from_group(grp)
	game.director.set_pace(_paced)


func _process(delta: float) -> void:
	if not sealed and ring_w <= 0.0:
		return
	if sealed and ring_falls < 0.0:
		ring_w = minf(1.0, ring_w + delta / 1.4)
	else:
		ring_w = maxf(0.0, ring_w - delta / 1.8)
	_frame_ring(delta)
	RenderingServer.global_shader_parameter_set(&"endless_ring", Vector4(ring_at.x, ring_at.z, ring_r, ring_w))
	if sealed and ring_falls < 0.0 and DisplayServer.get_name() != "headless":
		var vfx := InkEffects.get_vfx(get_tree())
		if vfx and vfx.areas:
			vfx.areas.hold(vfx.Areas.Kind.ENEMY_RIM, ring_at, ring_r, EnemyInk.mark_or(vfx.Areas.RED), -1.0)


## While the seal holds, the view frames the whole ring, so every pattern is seen to
## end at the seal; when it falls the view goes back to the Lead Rat.
func _frame_ring(delta: float) -> void:
	var cam: Camera3D = game._camera
	if cam == null or not is_instance_valid(cam) or cam.get("hold") == null:
		return
	var framing := sealed and ring_falls < 0.0 and not over
	if framing and _least_before < 0.0:
		_least_before = float(cam.get("least_view"))
	var hold := float(cam.get("hold"))
	cam.set("hold", move_toward(hold, 1.0 if framing else 0.0, delta / VIEW_EASE))
	if framing:
		cam.set("hold_at", ring_at)
		var pitch := deg_to_rad(float(cam.get("pitch_deg")))
		cam.set("least_view", maxf(_least_before, 2.0 * ring_r * VIEW_ROOM * sin(pitch)))
	elif _least_before >= 0.0:
		cam.set("least_view", _least_before)
		_least_before = -1.0


func _let_view_go() -> void:
	var cam: Camera3D = game._camera if game != null else null
	if cam == null or not is_instance_valid(cam) or cam.get("hold") == null:
		return
	cam.set("hold", 0.0)
	if _least_before >= 0.0:
		cam.set("least_view", _least_before)
		_least_before = -1.0


func _exit_tree() -> void:
	super._exit_tree()
	_let_view_go()
	if sealed:
		RenderingServer.global_shader_parameter_set(&"endless_ring", Vector4.ZERO)
		if ring_falls < 0.0:
			_drop_ring()


# ------------------------------------------------------------------ Ward I: the Procession
func _step_ward1_walk(delta: float) -> void:
	var held := carried()
	if held <= 0:
		_enter_ward1_exhausted()
		return
	var orbit_r := ring_r * WARD1_ORBIT_FRAC
	var pace := WARD1_PACE * haste() * (0.35 + 0.1625 * float(held))
	var push := 1.0 if fmod(_beat, 0.9) < 0.6 else 0.45
	orbit_angle += (pace * push * delta) / maxf(orbit_r, 3.0)
	var goal := ring_at + _dir(orbit_angle) * orbit_r
	var step_dir := goal - position
	step_dir.y = 0.0
	if step_dir.length_squared() > 0.02:
		var unit := step_dir.normalized()
		heading = heading.lerp(unit, 1.0 - exp(-4.0 * delta)).normalized()
		var next_pos := position + unit * minf(step_dir.length(), pace * push * delta)
		var free: Vector2 = colony.nav.resolve_xy(Vector2(next_pos.x, next_pos.z))
		position = Vector3(free.x, 0.0, free.y)
	_ray_left -= delta
	if _ray_left <= 0.0:
		_cast_seal_rays()
		_ray_left = RAY_COOLDOWN / haste()
	if left <= 0.0:
		_open_ward1_arms()


func _open_ward1_arms() -> void:
	state = WARD1_OPENING
	var w := WARD1_WARN / haste()
	left = w
	spin = -spin
	arm_half = WARD1_ARM_HALF
	var reach := _arm_reach(position)
	var b := _new_blow("arms3", "arms", w, WARD1_BLAZE)
	b.at = position
	b.count = WARD1_ARMS
	b.half = arm_half
	b.reach = reach
	b.hole = WARD1_HOLE
	# Lead Rat starts in the dark between two arms.
	b.angle = _lead_angle(position) + PI / float(WARD1_ARMS)
	b.spin = spin * (WARD1_TURN + WARD1_TURN_STEP * float(bearers_bitten)) * haste()
	b.reverse = false
	var cone := light.open(Light.CONE, b.at, _dir(b.angle), Vector2(b.reach, b.half), 4)
	cone.hole(b.hole)
	cone.gaps(b.count, [])
	b.patches.append(cone)
	_active_arms = b
	shake(0.18)


func _step_ward1_opening(_delta: float) -> void:
	if carried() <= 0:
		_enter_ward1_exhausted()
		return
	if left <= 0.0:
		state = WARD1_BLAZING
		left = WARD1_BLAZE
		shake(0.45)


func _step_ward1_blazing(delta: float) -> void:
	if carried() <= 0:
		_enter_ward1_exhausted()
		return
	_ray_left -= delta
	if _ray_left <= 0.0:
		_cast_seal_rays()
		_ray_left = RAY_COOLDOWN / haste()
	if left <= 0.0:
		state = WARD1_SHUT
		left = WARD1_SHUT_TIME
		_active_arms = null


func _arm_reach(from: Vector3) -> float:
	# Reaches out to the edge of the seal, never past the ring.
	var offset := Vector2(from.x - ring_at.x, from.z - ring_at.z).length()
	return clampf(ring_r - offset * 0.25, ring_r * 0.72, ring_r)


## Seal-candle rays: thin lanes of light cast inward from the escort's candles on the seal.
func _cast_seal_rays() -> void:
	var w := RAY_WARN / haste()
	var b := _new_blow("ray", "ray", w, RAY_BURN)
	b.at = ring_at
	b.half = RAY_HALF
	var lead_a := _lead_angle(ring_at)
	var target_at: Vector3 = lead.global_position
	target_at.y = 0.0
	for k in RAY_COUNT:
		var a := lead_a + (float(k) - 1.0) * (TAU / float(RAY_COUNT)) + dice.randf_range(-0.18, 0.18)
		var from := ring_at + _dir(a) * ring_r
		var aim_to := target_at if k == 1 else ring_at + _dir(a + PI + dice.randf_range(-0.35, 0.35)) * (ring_r * 0.3)
		var to := aim_to - from
		to.y = 0.0
		if to.length_squared() < 0.1:
			to = (ring_at - from)
			to.y = 0.0
		var d := to.normalized()
		# Stops cleanly at the opposite side of the seal (never off the screen).
		var length := _to_ring_edge(from + d * 0.2, d, ring_r) + 0.2
		length = clampf(length, ring_r * 0.7, ring_r * 2.0)
		b.lanes.append([from, d, length])
		b.patches.append(light.open(Light.LANE, from, d, Vector2(length, RAY_HALF), 4))


func _enter_ward1_exhausted() -> void:
	if state == WARD1_EXHAUSTED or state == LULL or ward > 1 or over:
		return
	hush()
	state = WARD1_EXHAUSTED
	left = WARD1_EXHAUSTED_TIME
	_lie = signf(tilt.y) if absf(tilt.y) > 0.05 else 1.0
	raid.exhausted = WARD1_EXHAUSTED_TIME
	raid.tune(true)
	_set_heart_open(true)
	_ray_left = WARD1_IDLE_RAY_GAP
	colony.knockback_rats_in_circle(position, 3.6, 5.5, false, 0.0)
	InkEffects.play(get_tree(), &"topple", position)
	InkEffects.mark(get_tree(), &"crack", position, 0.3, 4.5, 16.0)
	shake(0.55)


func _step_ward1_exhausted(delta: float) -> void:
	raid.exhausted = maxf(0.0, raid.exhausted - delta)
	raid.tune(true)
	if left <= 0.0:
		# Still open to be bitten if the player hung back; seal candles keep gentle pressure.
		_ray_left -= delta
		if _ray_left <= 0.0:
			_cast_seal_rays()
			_ray_left = WARD1_IDLE_RAY_GAP / haste()


func _follow_bearers(delta: float) -> void:
	var yaw := atan2(heading.x, heading.z)
	for k in 4:
		var s: Variant = poles[k]
		if s == null or not is_instance_valid(s) or (s as Soul).dead >= 0.0:
			continue
		var bearer := s as Soul
		var at := _out(bearer.post)
		var far := bearer.global_position.distance_to(at)
		walk(bearer, at, 3.6 + far * 1.5, delta, yaw if far < 1.2 else INF)


func _sway(delta: float, held: int) -> void:
	var want := Vector2.ZERO
	for k in 4:
		var s: Variant = poles[k]
		if s == null or not is_instance_valid(s) or (s as Soul).dead >= 0.0 or (s as Soul).global_position.distance_to(_out(BEARERS[k])) > 0.9:
			want.x += 0.16 * signf(BEARERS[k].z)
			want.y += 0.16 * signf(BEARERS[k].x)
	if held < 2:
		want *= 1.25
	tilt = tilt.lerp(want, 1.0 - exp(-5.0 * delta))


# ------------------------------------------------------------------ Lull: pilgrims
func _begin_lull() -> void:
	hush()
	_set_heart_open(false)
	var rows: Array = rec["wards"]
	if rows.size():
		rows[-1][2] = snappedf(_now(), 0.1)
	state = LULL
	left = lull_time
	raid.exhausted = 0.0
	colony.knockback_rats_in_circle(position, 4.5, 5.5, false, 0.0)
	shake(0.6)
	var pulse := light.open(Light.RING, position, Vector3.RIGHT, Vector2(1.0, 0.6), 4)
	pulse.gaps(0, [])
	pulse.burn()
	var from := position
	var tw := create_tween()
	tw.tween_method(func(r: float) -> void: pulse.put(from, Vector3.RIGHT, Vector2(r, 0.6)), 1.0, ring_r, 0.85)
	tw.tween_callback(pulse.close)
	_send_pilgrims()
	rec["lull"] = {
		"from": snappedf(_now(), 0.1),
		"to": -1.0,
		"sent": lull_heads,
		"eaten": 0,
		"colony": colony_size(),
	}


func _send_pilgrims() -> void:
	lull_bands.clear()
	lull_heads = 0
	lull_eaten = 0
	var each := LULL_PILGRIMS_EACH + 2 * pilgrimage
	var here: Vector3 = lead.global_position
	here.y = 0.0
	var ways := _pilgrim_ways(here)
	for k in 2:
		var u: Vector3 = ways[k] as Vector3
		var from := here + u * _to_ring_edge(here, u, ring_r + 2.5)
		var side := Vector3(-u.z, 0.0, u.x) * (1.0 if k == 0 else -1.0)
		var past := here + side * PILGRIMS_PASS
		var to := past - u * (2.0 * ring_r + 16.0)
		var band: RefCounted = crowd.new_band("pilgrims")
		band.speed = PILGRIMS_RUN
		band.gain = 1.3
		band.heading = (past - from).normalized()
		band.anchor = from
		band.home = from
		band.route.append(past)
		band.route.append(to)
		band.set_meta(&"lull_side", 1.0 if k == 0 else -1.0)
		band.roused = false
		band.waiting = each
		crowd.bands.append(band)
		var b_heading: Vector3 = band.heading
		for i in each:
			var cols: int = maxi(1, int(band.columns))
			var slot := Vector2(float(i % cols) - float(cols - 1) * 0.5, floorf(float(i) / float(cols)))
			var place := from + Vector3(-b_heading.z, 0.0, b_heading.x) * slot.x * 1.15 - b_heading * slot.y * 1.3
			var flat: Vector2 = colony.nav.resolve_xy(Vector2(place.x, place.z))
			crowd.recruit(band, Vector3(flat.x, 0.0, flat.y), slot)
		band.waiting = 0
		lull_bands.append(band)
		lull_heads += each


func _pilgrim_ways(here: Vector3) -> Array:
	var scored: Array = []
	for k in 24:
		var a := TAU * float(k) / 24.0 + dice.randf_range(-0.1, 0.1)
		var u := _dir(a)
		var edge_d := _to_ring_edge(here, u, ring_r + 2.5)
		var at := here + u * edge_d
		var off := absf(edge_d - PILGRIMS_FROM)
		if colony.nav.is_blocked_xy(at.x, at.z):
			off += 30.0
		scored.append([off, a])
	scored.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var first: float = float(scored[0][1])
	var second := first + PI
	for row: Array in scored:
		if absf(angle_difference(first, float(row[1]))) > deg_to_rad(100.0):
			second = float(row[1])
			break
	return [_dir(first), _dir(second)]


func _to_ring_edge(here: Vector3, u: Vector3, r: float) -> float:
	var o := here - ring_at
	o.y = 0.0
	var b := o.dot(u)
	return -b + sqrt(maxf(0.0, b * b - (o.length_squared() - r * r)))


func _step_lull(delta: float) -> void:
	# Set the shrine down at the centre of the ring for Ward II.
	position = position.lerp(ring_at, 1.0 - exp(-2.2 * delta))
	var eaten := 0
	var here: Vector3 = lead.global_position
	here.y = 0.0
	var feast := _colony_middle(here)
	if Vector2(feast.x - here.x, feast.z - here.z).length() > 6.0:
		feast = here
	for band: RefCounted in lull_bands:
		eaten += int(band.dead)
		var away: Vector3 = band.anchor - feast
		away.y = 0.0
		band.speed = PILGRIMS_SLOW if away.length() < PILGRIMS_AMONG else PILGRIMS_RUN
		if band.route.size() == 2 and away.length() > 3.0:
			var u := away.normalized()
			var side := Vector3(-u.z, 0.0, u.x) * float(band.get_meta(&"lull_side", 1.0))
			band.route[0] = feast + side * PILGRIMS_PASS
			band.route[1] = feast + side * PILGRIMS_PASS - u * (2.0 * ring_r + 16.0)
	lull_eaten = eaten
	var lull_rec: Dictionary = rec["lull"]
	lull_rec["eaten"] = lull_eaten
	if left <= 0.0:
		lull_rec["to"] = snappedf(_now(), 0.1)
		raid.lift()


# ------------------------------------------------------------------ Ward II: the Relic bared
func _begin_ward2() -> void:
	ward = 2
	wards_seen.append(2)
	(rec["wards"] as Array).append([2, snappedf(_now(), 0.1), -1.0])
	position = ring_at
	heart.global_position = ring_at
	_set_heart_open(false)
	tilt = Vector2.ZERO
	arm_half = WARD2_ARM_HALF
	candles_snuffed = 0
	_spawn_candles()
	state = WARD2_INTRO_STATE
	left = WARD2_INTRO
	_flare_left = 2.6
	shake(0.7)
	for k in 16:
		church.bits.spear(position + Vector3(0.0, 2.2, 0.0), TAU * float(k) / 16.0, 7.0, 0.35)


func _spawn_candles() -> void:
	_clear_candle_marks()
	candles.clear()
	var start_a := _lead_angle(ring_at) + PI / float(CANDLE_COUNT)
	for k in CANDLE_COUNT:
		var a := start_a + TAU * float(k) / float(CANDLE_COUNT)
		var at := _candle_spot(a)
		var s := add_soul("ring_candle", CANDLE_CAP, "cowl", at)
		s.size = CANDLE_SIZE
		s.yaw = atan2(ring_at.x - at.x, ring_at.z - at.z)
		s.infection.cleanse_rate = CANDLE_CLEANSE
		s.infection.gain_half = CANDLE_HALF
		s.add_to_group("raid_quarry")
		candles.append(s)
		var mark := light.open(Light.RING, at, Vector3.RIGHT, Vector2(CANDLE_MARK_R, 0.20), 3)
		mark.gaps(0, [])
		mark.warn(1.0)
		candle_marks[s] = mark


func _candle_spot(angle: float) -> Vector3:
	for frac: float in [CANDLE_RING_FRAC, 0.56, 0.78, 0.44]:
		var raw := ring_at + _dir(angle) * (ring_r * frac)
		var flat: Vector2 = colony.nav.resolve_xy(Vector2(raw.x, raw.z))
		var cand := Vector3(flat.x, 0.0, flat.y)
		if _inside_ring(cand, 2.0) and not colony.nav.is_blocked_xy(cand.x, cand.z):
			return cand
	var fallback: Vector3 = crowd.free_spot(ring_at + _dir(angle) * (ring_r * CANDLE_RING_FRAC))
	var off := fallback - ring_at
	off.y = 0.0
	if off.length() > ring_r - 2.2:
		fallback = ring_at + off.normalized() * (ring_r - 2.2)
	return Vector3(fallback.x, 0.0, fallback.z)


func _open_ward2_arms() -> void:
	state = WARD2_BLAZE
	var w := WARD2_WARN / haste()
	var burn_t := WARD2_BLAZE_TIME
	left = w + burn_t
	spin = -spin
	var b := _new_blow("arms5", "arms", w, burn_t)
	b.at = ring_at
	b.count = WARD2_ARMS
	b.half = arm_half
	b.reach = ring_r
	b.hole = WARD2_HOLE
	b.angle = _lead_angle(ring_at) + PI / float(WARD2_ARMS)
	b.spin = spin * WARD2_TURN * haste()
	b.reverse = true
	var cone := light.open(Light.CONE, b.at, _dir(b.angle), Vector2(b.reach, b.half), 4)
	cone.hole(b.hole)
	cone.gaps(b.count, [])
	b.patches.append(cone)
	_active_arms = b
	shake(0.25)


func _step_ward2_blaze(delta: float) -> void:
	_flare_left -= delta
	if _flare_left <= 0.0:
		_cast_candle_flares()
		_flare_left = CANDLE_FLARE_EVERY / haste()
	if left <= 0.0:
		state = WARD2_REST_STATE
		left = WARD2_REST / haste()
		_active_arms = null


func _step_ward2_rest(delta: float) -> void:
	_flare_left -= delta
	if _flare_left <= 0.0:
		_cast_candle_flares()
		_flare_left = CANDLE_FLARE_EVERY / haste()
	if left <= 0.0:
		_open_ward2_arms()


## Lit candles flare around themselves, forcing the swarm to time its dive.
func _cast_candle_flares() -> void:
	var lit := living("ring_candle")
	if lit.is_empty():
		return
	var here: Vector3 = lead.global_position
	lit.sort_custom(func(a: Soul, b: Soul) -> bool: return a.global_position.distance_squared_to(here) < b.global_position.distance_squared_to(here))
	var n := mini(CANDLE_FLARE_COUNT, lit.size())
	var w := CANDLE_FLARE_WARN / haste()
	for k in n:
		var c := lit[k]
		var already := false
		for b in blows:
			if b.kind == "flare" and b.owner_soul == c:
				already = true
				break
		if already:
			continue
		var b := _new_blow("flare", "flare", w, CANDLE_FLARE_BURN)
		b.at = c.global_position
		b.radius = CANDLE_FLARE_R
		b.owner_soul = c
		b.patches.append(light.open(Light.ROUND, b.at, Vector3.RIGHT, Vector2(b.radius, 0.0), 4))


func _candle_snuffed(s: Soul) -> void:
	candles_snuffed += 1
	rec["candles_snuffed"] = candles_snuffed
	if candle_marks.has(s):
		var m: Light.Patch = candle_marks[s] as Light.Patch
		m.close()
		candle_marks.erase(s)
	for b in blows:
		if b.owner_soul == s and not b.done:
			_end_blow(b)
	# Each snuffed candle narrows the five arms of light.
	arm_half = maxf(WARD2_ARM_MIN, WARD2_ARM_HALF - float(candles_snuffed) * WARD2_ARM_NARROW)
	for b in blows:
		if b.kind == "arms" and not b.done:
			b.half = arm_half
			for p: Light.Patch in b.patches:
				p.put(b.at, _dir(b.angle), Vector2(b.reach, b.half))
	shake(0.38)
	for k in 8:
		var a := TAU * float(k) / 8.0
		church.bits.toss("puff%d" % (k % 4), s.global_position + Vector3(0.0, 0.9, 0.0), Vector3(cos(a), 0.7, sin(a)) * 2.2, 0.8, 1.3, 0.0)
	var remaining := 0
	for other in candles:
		if is_instance_valid(other) and other.dead < 0.0 and other != s:
			remaining += 1
	var meter := heart.infection
	if remaining == 0:
		# With the last candle out, the shrine goes dark and falls.
		hush()
		meter.apply_direct(maxf(0.5, 100.0 - meter.value))
	else:
		meter.apply_direct((100.0 - meter.value) / float(remaining + 1))


func _clear_candle_marks() -> void:
	for p: Variant in candle_marks.values():
		if p != null:
			(p as Light.Patch).close()
	candle_marks.clear()


# ------------------------------------------------------------------ blows, hits & shield
func _new_blow(label: String, kind: String, warn: float, burn: float) -> Blow:
	var b := Blow.new()
	b.name = label
	b.kind = kind
	b.warn = warn
	b.burn = burn
	blows.append(b)
	return b


func _wound(b: Blow) -> float:
	return float(WOUND.get(b.name, WOUND_REST)) * maxf(1.0, float(lead.max_health))


## Resolves Lead Rat hits through church/shield.gd BEFORE searing followers in the blow,
## matching church/archangel.gd so packed followers shield the Lead Rat without double-kills.
func _burn(b: Blow, inside: Callable, rest := LEAD_HIT_REST) -> int:
	if _lead_rest <= 0.0 and not lead.is_dead and not lead.is_hidden and inside.call(lead.global_position):
		var origin := b.at if b.at != Vector3.ZERO else global_position
		var hit_res: Dictionary = Shield.strike_lead(self, _wound(b), origin, "Church light")
		if bool(hit_res["hit"]):
			_lead_rest = rest
			rec["lead_hits"] = int(rec["lead_hits"]) + 1
			if bool(hit_res["shielded"]):
				rec["shield_blows"] = int(rec["shield_blows"]) + 1
				rec["shield_rats"] = int(rec["shield_rats"]) + int(hit_res["spent"])
			var got_through: float = float(hit_res["wound"])
			if got_through > 0.0:
				rec["wounds_through"] = snappedf(float(rec["wounds_through"]) + got_through, 0.01)
	if colony.sim == null:
		return 0
	var most := maxi(3, roundi(float(CEILING.get(b.name, CEILING_REST)) * maxf(float(b.before), float(colony_size())))) - b.taken
	if most <= 0:
		return 0
	var result: Vector2i = colony.sear_followers(inside, most, dice, ash)
	taken += result.y
	return result.x


func _hits(b: Blow, p: Vector3, ahead := 0.0) -> bool:
	# Nothing hits outside the seal.
	if sealed and Vector2(p.x - ring_at.x, p.z - ring_at.z).length() > ring_r + 0.5:
		return false
	match b.kind:
		"arms":
			var off := p - b.at
			off.y = 0.0
			var r := off.length()
			if r < b.hole or r > b.reach:
				return false
			var a := atan2(off.z, off.x)
			var step_a := TAU / float(b.count)
			var span := maxf(ahead, 0.0) if b.live() else maxf(0.0, ahead - b.until())
			var turn := b.angle + b.spin * span * 0.5
			var near := absf(fposmod(a - turn + step_a * 0.5, step_a) - step_a * 0.5)
			return near < b.half + absf(b.spin) * span * 0.5 + 0.7 / maxf(r, 1.0)
		"ray":
			for lane: Array in b.lanes:
				var from: Vector3 = lane[0] as Vector3
				var d: Vector3 = lane[1] as Vector3
				var length: float = float(lane[2])
				var o := p - from
				var u := o.x * d.x + o.z * d.z
				if u < -0.4 or u > length + 0.4:
					continue
				var v := absf(o.x * -d.z + o.z * d.x)
				if v < b.half + (0.2 if ahead > 0.0 else 0.0):
					return true
			return false
		"flare":
			var dx := p.x - b.at.x
			var dz := p.z - b.at.z
			var r := b.radius + (0.25 if ahead > 0.0 else 0.0)
			return dx * dx + dz * dz <= r * r
	return false


func _step_blows(delta: float) -> void:
	_zone_round_lead()
	for i in range(blows.size() - 1, -1, -1):
		var b := blows[i]
		if not b.done:
			_step_blow(b, delta)
		if b.done:
			blows.remove_at(i)


func _step_blow(b: Blow, delta: float) -> void:
	b.t += delta
	if not b.live():
		var f := b.t / maxf(b.warn, 0.01)
		for p: Light.Patch in b.patches:
			p.warn(f)
		return
	if not b.struck:
		b.struck = true
		b.before = colony_size()
		for p: Light.Patch in b.patches:
			p.burn()
		shake(0.32 if b.kind != "arms" else 0.42)
	var into := b.t - b.warn
	if b.kind == "arms":
		if b.reverse and not b.reversed and into >= b.burn * 0.5:
			b.reversed = true
			b.spin = -b.spin
			shake(0.26)
			for k in 5:
				church.bits.spear(b.at + Vector3(0.0, 2.2, 0.0), b.angle + TAU * float(k) / 5.0, 5.0, 0.25)
		b.angle += b.spin * delta
		for p: Light.Patch in b.patches:
			p.put(b.at, _dir(b.angle), Vector2(b.reach, b.half))
	b.sear_left -= delta
	if b.sear_left <= 0.0:
		b.sear_left = 0.14 if b.kind == "arms" else 0.10
		var inside := func(q: Vector3) -> bool: return _hits(b, q, 0.0)
		b.taken += _burn(b, inside, LEAD_HIT_REST)
		bless(inside, 10.0, 8)
	if into >= b.burn:
		_end_blow(b)


func _end_blow(b: Blow) -> void:
	if b.done:
		return
	b.done = true
	if _active_arms == b:
		_active_arms = null
	for p: Light.Patch in b.patches:
		p.close()
	var costs: Dictionary = rec["costs"]
	var row: Array = costs.get(b.name, [0, 0, 0])
	costs[b.name] = [int(row[0]) + 1, int(row[1]) + b.taken, int(row[2]) + b.before]
	rec["taken"] = int(rec["taken"]) + b.taken


func _zone_round_lead() -> void:
	if blows.is_empty():
		return
	var here: Vector3 = lead.global_position
	_zone_round(here)
	var mid := _colony_middle(here)
	if Vector2(mid.x - here.x, mid.z - here.z).length() > 3.0:
		_zone_round(mid)


func _zone_round(here: Vector3) -> void:
	var cell := 2.0
	var lead_at: Vector3 = lead.global_position
	for x in range(-3, 4):
		for z in range(-3, 4):
			if x * x + z * z > 10:
				continue
			var p := here + Vector3(float(x) * cell, 0.0, float(z) * cell)
			for b in blows:
				var soon := b.until() if not b.live() else 0.3
				if soon < 1.4 and _hits(b, p, soon + 0.2) and not _hits(b, lead_at, soon + 0.2):
					danger(p, 1.9, maxf(0.05, soon), false)
					break


func burns(p: Vector3) -> bool:
	for b in blows:
		if b.live() and _hits(b, p, 0.0):
			return true
	return false


func hush() -> void:
	for b in blows:
		for p: Light.Patch in b.patches:
			p.close()
	blows.clear()
	_active_arms = null


# ------------------------------------------------------------------ losses & fall
func lost(s: Soul) -> void:
	if s == heart:
		_on_shrine_fell()
		return
	var k := poles.find(s)
	if k >= 0:
		poles[k] = null
		bearers_bitten += 1
		rec["bearers_bitten"] = bearers_bitten
		shake(0.28)
		InkEffects.play(get_tree(), &"stomp", s.global_position)
		if not over and ward == 1:
			heart.infection.apply_direct(WARD1_BEARER_SHARE)
			if carried() <= 0:
				_enter_ward1_exhausted()
		return
	if candles.has(s):
		_candle_snuffed(s)


func _on_shrine_fell() -> void:
	souls.erase(heart)
	hush()
	_clear_candle_marks()
	for s in living():
		if s.role in ["bearer", "ring_candle"]:
			s.remove_from_group("townsfolk")
	state = DIE
	left = DYING
	fall()
	_drop_ring()
	var rows: Array = rec["wards"]
	if rows.size() and float(rows[-1][2]) < 0.0:
		rows[-1][2] = snappedf(_now(), 0.1)
	rec["fell"] = snappedf(_now(), 0.1)
	rec["fight"] = snappedf(_now() - sealed_at, 0.1) if sealed_at >= 0.0 else -1.0
	rec["colony_at_fall"] = colony_size()
	GameFeel.hitstop(get_tree(), 0.18, 0.08, 2)
	shake(0.85)


func _come_down(delta: float) -> void:
	_fell += delta
	if not _down and _fell > 0.75:
		_down = true
		_lie = signf(tilt.y) if absf(tilt.y) > 0.05 else 1.0
		hush()
		burst(position, 7.5, 28, 20)
		colony.knockback_rats_in_circle(position, 4.8, 8.0, false, 0.0)
		InkEffects.play(get_tree(), &"topple", position)
		InkEffects.mark(get_tree(), &"crack", position, 0.4, 6.5, 22.0)
		crowd.rout(22.0)
	scatter(delta, position, _fell)
	done = _fell > DYING


# ------------------------------------------------------------------ dev bot (--church-bot)
func bait() -> Vector3:
	var here: Vector3 = lead.global_position
	here.y = 0.0
	var goal := position
	match state:
		ENTER, DIE:
			dodging = false
			return here
		WARD1_WALK, WARD1_OPENING, WARD1_BLAZING, WARD1_SHUT:
			var bearer := nearest(here, "bearer")
			goal = bearer.global_position if bearer != null else position
		WARD1_EXHAUSTED:
			goal = position
		LULL:
			goal = here
			var least := 8.0
			for p in crowd.people:
				if lull_bands.has(p.band) and p.position.distance_to(ring_at) < ring_r - 1.0:
					var d: float = p.position.distance_to(here)
					if d < least:
						least = d
						goal = p.position
		WARD2_INTRO_STATE, WARD2_BLAZE, WARD2_REST_STATE:
			var candle := nearest(here, "ring_candle")
			goal = candle.global_position if candle != null else ring_at
	goal.y = 0.0
	dodging = false
	if naive:
		return goal
	var soon := false
	for b in blows:
		soon = soon or b.until() <= BOT_SEES
	if not soon and not _threatened(goal):
		_refuge = Vector3.INF
		return goal
	dodging = true
	var told := 0
	var soonest := INF
	for b in blows:
		told += b.get_instance_id() % 100003
		soonest = minf(soonest, b.until())
	var mid := _colony_middle(here)
	var flock := _colony_sample(mid)
	var follows := maxf(0.0, soonest * COLONY_PACE - 0.3)
	if _refuge != Vector3.INF and not _threatened(_refuge):
		if told == _refuge_told or _flock_hit(_refuge, mid, flock, follows) <= 0.0:
			_refuge_told = told
			dodging = _hold_surge(here, goal)
			return _refuge
	var best := here
	var best_score := INF
	var all := _candidates(here, goal)
	if _refuge != Vector3.INF:
		all.append(_refuge)
	for c in all:
		var score := c.distance_to(here) + c.distance_to(goal) * 0.25 + 28.0 * _flock_hit(c, mid, flock, follows)
		if _threatened(c):
			score += 60.0
		if c == _refuge:
			score -= 1.0
		if score < best_score:
			best_score = score
			best = c
	_refuge = best
	_refuge_told = told
	dodging = _hold_surge(here, goal)
	return best


func _hold_surge(here: Vector3, goal: Vector3) -> bool:
	if here.distance_to(_refuge) > 2.5:
		return true
	return _threatened(goal) or _threatened(here.lerp(goal, 0.5)) or burns(here.lerp(goal, 0.5))


func _flock_hit(c: Vector3, mid: Vector3, flock: Array[Vector3], follows: float) -> float:
	if flock.is_empty():
		return 0.0
	var n := 0
	for o in flock:
		var now_p := mid + o
		var to := now_p.move_toward(c + o * 0.6, follows)
		if _threatened(to) or burns(now_p.lerp(to, 0.33)) or burns(now_p.lerp(to, 0.67)):
			n += 1
	return float(n) / float(flock.size())


func _colony_sample(mid: Vector3) -> Array[Vector3]:
	var out: Array[Vector3] = []
	if colony.sim == null:
		return out
	var ps: PackedVector3Array = colony.sim.rat_positions(false)
	var every := maxi(1, ps.size() / 16)
	for i in range(0, ps.size(), every):
		var o: Vector3 = ps[i] - mid
		o.y = 0.0
		out.append(o)
	return out


func _colony_middle(here: Vector3) -> Vector3:
	if colony.sim == null:
		return here
	var ps: PackedVector3Array = colony.sim.rat_positions(false)
	if ps.is_empty():
		return here
	var mid := Vector3.ZERO
	for p in ps:
		mid += p
	mid /= float(ps.size())
	mid.y = 0.0
	return mid


func _candidates(here: Vector3, goal: Vector3) -> Array[Vector3]:
	var out: Array[Vector3] = [here, goal]
	for r: float in [2.0, 4.0, 6.5, 9.5, 13.0]:
		for k in 12:
			out.append(here + _dir(TAU * float(k) / 12.0 + r * 0.3) * r)
	for k in 8:
		out.append(goal + _dir(TAU * float(k) / 8.0) * 3.0)
	# Midpoints of the dark wedges between active turning arms.
	for b in blows:
		if b.kind == "arms":
			var goal_r := clampf(goal.distance_to(b.at), b.hole + 2.0, ring_r - 2.5)
			var step_a := TAU / float(b.count)
			for k in b.count:
				var a := b.angle + (float(k) + 0.5) * step_a + b.spin * 0.6
				out.append(b.at + _dir(a) * goal_r)
				out.append(b.at + _dir(a) * maxf(b.hole + 2.2, goal_r * 0.6))
		elif b.kind == "flare":
			for k in 6:
				var a := TAU * float(k) / 6.0
				out.append(b.at + _dir(a) * (b.radius + 1.8))
	var kept: Array[Vector3] = []
	for c in out:
		c.y = 0.0
		if sealed and not _inside_ring(c, 1.8):
			continue
		if colony.nav.is_blocked_xy(c.x, c.z):
			continue
		kept.append(c)
	return kept


func _threatened(p: Vector3) -> bool:
	for b in blows:
		var soon := b.until()
		if soon > BOT_SEES:
			continue
		var ahead := soon + 0.5 if not b.live() else 0.9
		if _hits(b, p, ahead):
			return true
	return false


# ------------------------------------------------------------------ films (--church-film)
func film_key() -> Array:
	match state:
		ENTER:
			return ["enter", 0.6]
		WARD1_WALK:
			return ["w1-walk", 0.8]
		WARD1_OPENING:
			return ["w1-blaze-warn", 0.9]
		WARD1_BLAZING:
			return ["w1-blaze-strike", 1.0]
		WARD1_SHUT:
			return ["w1-shut", 0.25]
		WARD1_EXHAUSTED:
			return ["w1-exhausted", 0.8]
		LULL:
			return ["lull", 3.5]
		WARD2_INTRO_STATE:
			return ["w2-bared", 0.6]
		WARD2_BLAZE:
			if _active_arms != null and not _active_arms.live():
				return ["w2-blaze-warn", 1.0]
			return ["w2-blaze-strike", 1.2]
		WARD2_REST_STATE:
			return ["w2-rest", 0.6]
		DIE:
			return ["fall", 1.0]
	return ["idle", 1.0]


# ------------------------------------------------------------------ drawn (existing art stand-ins)
func draw() -> void:
	_draw_ring_kit()
	_draw_shrine()
	_draw_souls()


func _draw_ring_kit() -> void:
	if ring_kit.is_empty():
		return
	var f_step := frame(clock, 6.0)
	for k in ring_kit.size():
		var row: Array = ring_kit[k]
		var lands: float = float(row[3])
		if ring_falls < 0.0 and clock < lands - 0.15:
			continue
		var at: Vector3 = row[0] as Vector3
		var a: float = float(row[1])
		var role_kind: String = String(row[2])
		var yaw := atan2(-cos(a), -sin(a))
		var pos := at
		var lean_extra := 0.0
		if ring_falls >= 0.0:
			if ring_falls > RING_DROP_TIME:
				continue
			var u := clampf(ring_falls / RING_DROP_TIME, 0.0, 1.0)
			pos = at + _dir(a) * (u * 7.5)
			yaw = atan2(cos(a), sin(a))
			lean_extra = u * 0.25
		var pose := "%s%d" % [role_kind, (f_step + k) % 4]
		cast.place(pose, stand(pos, yaw, SIZE, LEAN + lean_extra))


func _draw_shrine() -> void:
	var yaw := atan2(heading.x, heading.z)
	var beat := frame(_beat)
	var turn := Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, yaw)
	var hit_flash := heart != null and is_instance_valid(heart) and heart.infection.flashing(Time.get_ticks_msec())
	if over or state == DIE:
		var t := floorf(minf(_fell, 1.05) * 12.0) / 12.0
		var down := clampf(t / 0.75, 0.0, 1.0)
		var angle := down * down * 1.75
		if _down:
			angle = 1.75 - (0.16 if t < 0.95 else 0.0)
		var pos := position + Vector3(0.0, lerpf(0.35, 0.95, down * down), 0.0)
		cast.place("shrine_exhausted", Transform3D(Basis(Vector3.RIGHT, -LEAN * (1.0 - down)) * Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, -angle * _lie) * Basis.from_scale(Vector3.ONE * BIG), pos))
		return
	if state == WARD1_EXHAUSTED:
		# Fallen on its side after the four bearers are bitten (stand-in: rotated shrine_exhausted).
		var pos := position + Vector3(0.0, 0.95, 0.0)
		cast.place("shrine_exhausted", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, -1.62 * _lie) * Basis.from_scale(Vector3.ONE * BIG), pos), hit_flash)
		return
	if state == LULL:
		# Being set down at the centre of the ring for Ward II.
		cast.place("shrine_ward", Transform3D(turn * Basis.from_scale(Vector3.ONE * BIG), position + Vector3(0.0, 0.25, 0.0)))
		return
	if ward == 2:
		# Ward II: set down on the stones, the saint's bones rise and burn (stand-in: shrine2 + rising spears).
		var rock := 0.025 * (1.0 if beat % 2 else -1.0) if not UiKit.reduce_motion() else 0.0
		cast.place("shrine2", Transform3D(turn * Basis(Vector3.BACK, rock) * Basis.from_scale(Vector3.ONE * BARE_SCALE), position + Vector3(0.0, 0.18, 0.0)))
		if state == WARD2_BLAZE and church.bits.all.size() < 60 and dice.randf() < 0.35:
			church.bits.spear(position + Vector3(0.0, 3.0, -0.8), dice.randf() * TAU, dice.randf_range(2.2, 4.2), 0.22)
		return
	# Ward I: carried on poles by the four bearers.
	var key := "shrine0"
	if state == WARD1_OPENING:
		key = "shrine0" if left > 0.45 else "shrine1"
	elif state == WARD1_BLAZING:
		key = "shrine2"
	elif state == WARD1_SHUT:
		key = "shrine1"
	var bob := (0.07 if beat % 2 else 0.0) if state == WARD1_WALK else 0.0
	var rock := 0.035 * (1.0 if beat < 2 else -1.0) if state == WARD1_WALK else 0.0
	if state == WARD1_BLAZING and not UiKit.reduce_motion():
		rock = 0.02 * (1.0 if beat % 2 else -1.0)
	var sag := (absf(tilt.x) + absf(tilt.y)) * 0.9
	cast.place(key, Transform3D(turn * Basis(Vector3.RIGHT, tilt.x) * Basis(Vector3.BACK, -tilt.y + rock) * Basis.from_scale(Vector3.ONE * BIG), position + Vector3(0.0, POLE + bob - sag, 0.0)))
	if state == WARD1_BLAZING and church.bits.all.size() < 60 and dice.randf() < 0.3:
		church.bits.spear(position + Vector3(0.0, 2.6, -1.0), dice.randf() * TAU, dice.randf_range(2.0, 3.6), 0.20)


func _draw_souls() -> void:
	var c_idx := 0
	for s in souls:
		if s == heart:
			continue
		var n := frame(clock + s.post.x * 0.13, 6.0)
		match s.role:
			"bearer":
				var straining := state == WARD1_OPENING or state == WARD1_BLAZING
				var pose := ("heave%d" % (frame(clock, 2.0, 2) * 2 + 1)) if straining else (("heave%d" if s.moving and state == WARD1_WALK and carried() == 4 else "bear%d") % (n if s.moving else 1))
				put(s, pose)
			"ring_candle":
				var pose := "candle%d" % ((frame(clock, 6.0) + c_idx) % 4)
				c_idx += 1
				put(s, pose)
