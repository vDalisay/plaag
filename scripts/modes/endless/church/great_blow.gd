extends RefCounted
## Screen-wide charged blow shared by the three open-street Church foes
## (Reliquary, Inquisitor, Bell of Saint Roch; docs/plan/feel-and-telling.md,
## Decision 10). Owns the charge timer, cadence, shrug grace, Colony sear cap,
## view-derived reach and strike impact cue; each foe supplies only its shape,
## poses and existing cues.

const InkEffects := preload("res://scripts/vfx/vfx.gd")

## Charge telegraph duration (s) before the blow strikes.
const CHARGE_TIME := 2.2
## Seconds after arrival before the first great blow may be cast.
const FIRST_DELAY := 40.0
## Seconds between subsequent great blows while the foe lives.
const CADENCE := 45.0
## Minimum seconds after any boss shrug before a great blow may begin.
const SHRUG_GRACE := 6.0
## Arrival delay (s) under --church-great so films capture the blow cleanly.
const FILM_DELAY := 3.0
## Extra reach (m) past the farthest corner of the camera's view.
const REACH_MARGIN := 10.0
## Maximum share of the Colony seared by one great blow.
const COLONY_CAP := 0.12
## Multiplier applied to the foe's usual blow Lead Rat damage.
const LEAD_MULT := 1.5
## Lead Rat invulnerability rest (s) after being hit by a great blow.
const LEAD_REST := 0.9
## Seconds between sear passes while a great blow burns.
const SEAR_INTERVAL := 0.10
## Strike impact feel matching Exterminator._on_warded().
const SHAKE := 0.4
const HITSTOP_TIME := 0.06
const HITSTOP_SCALE := 0.10
const DISTURB_RADIUS := 14.0

enum Phase { IDLE, CHARGING, STRIKING }

var foe: Node3D
var phase: int = Phase.IDLE
var cool: float = FIRST_DELAY
var elapsed: float = 0.0
var burn_time: float = 0.0
var reach: float = 0.0
var origin: Vector3 = Vector3.ZERO
var usual_lead_damage: float = 1.0
var before: int = 0
var cap: int = 0
var seared: int = 0
var hit_lead: bool = false
var casts: int = 0
var strikes: int = 0
var last_seared: int = 0
var last_cap: int = 0
var last_reach: float = 0.0
var shrug_cool: float = 0.0
var film_fast: bool = false

var _sear_left: float = 0.0
var _shrug_strikes: int = 0


## Maximum followers one great blow may sear for a Colony of `colony_size`.
static func max_seared(colony_size: int) -> int:
	if colony_size <= 0:
		return 0
	return floori(COLONY_CAP * float(colony_size))


## Current camera view rect on the ground, from game.crowd.view (the view the
## encounters already read).
static func view_rect(game: Node) -> Rect2:
	if game != null and is_instance_valid(game):
		var cr: Variant = game.get("crowd")
		if cr != null and is_instance_valid(cr):
			var v: Variant = cr.get("view")
			if v is Rect2:
				var rect: Rect2 = v
				if rect.size.x > 0.0 and rect.size.y > 0.0:
					return rect
		if game.has_method("view_rect"):
			var fallback: Variant = game.call("view_rect")
			if fallback is Rect2:
				var rect2: Rect2 = fallback
				if rect2.size.x > 0.0 and rect2.size.y > 0.0:
					return rect2
	return Rect2(-25.0, -18.0, 50.0, 36.0)


## Half-diagonal (m) of the camera's ground view.
static func view_half_diagonal(game: Node) -> float:
	return view_rect(game).size.length() * 0.5


## Reach (m) from `at` so the shape runs past every edge and corner of the view,
## always at least the view's half-diagonal plus REACH_MARGIN.
static func reach_from(game: Node, at: Vector3) -> float:
	var v: Rect2 = view_rect(game)
	var half_diag: float = v.size.length() * 0.5
	var dx: float = maxf(absf(at.x - v.position.x), absf(at.x - v.end.x))
	var dz: float = maxf(absf(at.z - v.position.y), absf(at.z - v.end.y))
	var to_corner: float = sqrt(dx * dx + dz * dz)
	return maxf(half_diag, to_corner) + REACH_MARGIN


func setup(owner_foe: Node3D, lead_damage: float) -> void:
	foe = owner_foe
	usual_lead_damage = lead_damage
	film_fast = "--church-great" in OS.get_cmdline_user_args()
	cool = FILM_DELAY if film_fast else FIRST_DELAY
	phase = Phase.IDLE
	elapsed = 0.0
	burn_time = 0.0
	reach = 0.0
	before = 0
	cap = 0
	seared = 0
	hit_lead = false
	casts = 0
	strikes = 0
	last_seared = 0
	last_cap = 0
	last_reach = 0.0
	_sear_left = 0.0
	_shrug_strikes = _total_shrugs()
	shrug_cool = 0.0


func active() -> bool:
	return phase != Phase.IDLE


func charging() -> bool:
	return phase == Phase.CHARGING


func striking() -> bool:
	return phase == Phase.STRIKING


func charge_progress() -> float:
	if phase == Phase.CHARGING:
		return clampf(elapsed / CHARGE_TIME, 0.0, 1.0)
	return 1.0 if phase == Phase.STRIKING else 0.0


func charge_left() -> float:
	if phase == Phase.CHARGING:
		return maxf(0.0, CHARGE_TIME - elapsed)
	return 0.0


## True when a great blow must not begin (dead, warded, exhausted, open to bites,
## shrugging, or within SHRUG_GRACE seconds after a shrug).
func blocked() -> bool:
	if foe == null or not is_instance_valid(foe):
		return true
	if foe.get("over") == true:
		return true
	var raid: Variant = foe.get("raid")
	if raid != null and is_instance_valid(raid):
		if raid.get("active") == true:
			return true
		if float(raid.get("exhausted")) > 0.0:
			return true
		var r_shrug: Variant = raid.get("shrug")
		if r_shrug != null and r_shrug.get("active") == true:
			return true
	if foe.has_method("raid_open") and bool(foe.call("raid_open")):
		return true
	var own_shrug: Variant = foe.get("shrug")
	if own_shrug != null and own_shrug.get("active") == true:
		return true
	if shrug_cool > 0.0:
		return true
	return false


func ready() -> bool:
	return phase == Phase.IDLE and cool <= 0.0 and not blocked()


## Advances cadence and shrug grace each encounter tick, even while a Ward or
## exhausted window holds step().
func sync_timers(delta: float) -> void:
	if foe == null or not is_instance_valid(foe) or foe.get("over") == true:
		return
	var shrugging := false
	var own_shrug: Variant = foe.get("shrug")
	if own_shrug != null and own_shrug.get("active") == true:
		shrugging = true
	var raid: Variant = foe.get("raid")
	if raid != null and is_instance_valid(raid):
		var r_shrug: Variant = raid.get("shrug")
		if r_shrug != null and r_shrug.get("active") == true:
			shrugging = true
	var total: int = _total_shrugs()
	if shrugging or total != _shrug_strikes:
		_shrug_strikes = total
		shrug_cool = SHRUG_GRACE
	else:
		shrug_cool = maxf(0.0, shrug_cool - delta)
	if phase == Phase.IDLE:
		cool = maxf(0.0, cool - delta)


## Begins the CHARGE_TIME telegraph anchored at `at`. `strike_duration` > 0 auto-ends
## the strike after that many seconds; 0.0 lets the foe call finish() when its shape
## clears the screen (e.g. the Bell's expanding ring).
func begin_charge(at: Vector3, strike_duration := 0.0) -> bool:
	if blocked():
		return false
	origin = Vector3(at.x, 0.0, at.z)
	var game_node: Node = foe.get("game") as Node
	reach = reach_from(game_node, origin) * foe.MARK
	last_reach = reach
	burn_time = strike_duration
	phase = Phase.CHARGING
	elapsed = 0.0
	before = 0
	cap = 0
	seared = 0
	hit_lead = false
	_sear_left = 0.0
	casts += 1
	return true


## Steps the active great blow; returns "strike" on the tick charging finishes,
## "done" when a timed burn ends, "aborted" if interrupted, or "" otherwise.
func advance(delta: float) -> String:
	if phase == Phase.IDLE:
		return ""
	if foe == null or not is_instance_valid(foe) or foe.get("over") == true:
		cancel()
		return "aborted"
	if phase == Phase.CHARGING:
		if blocked():
			cancel()
			return "aborted"
		elapsed += delta
		if elapsed >= CHARGE_TIME:
			phase = Phase.STRIKING
			elapsed = 0.0
			before = int(foe.call("colony_size")) if foe.has_method("colony_size") else 0
			cap = max_seared(before)
			last_cap = cap
			seared = 0
			last_seared = 0
			hit_lead = false
			_sear_left = 0.0
			strikes += 1
			impact_cue()
			return "strike"
		return ""
	elapsed += delta
	if burn_time > 0.0 and elapsed >= burn_time:
		finish()
		return "done"
	return ""


## Periodically sears followers and checks Lead Rat damage while striking.
func sear_step(delta: float, inside: Callable, interval := SEAR_INTERVAL, lead_knockback := 0.0, knock_from := Vector3.ZERO) -> int:
	if phase != Phase.STRIKING:
		return 0
	_sear_left -= delta
	if _sear_left > 0.0:
		return 0
	_sear_left = interval
	return burn(inside, lead_knockback, knock_from)


## Applies one sear pass on `inside(pos: Vector3) -> bool`, capped at COLONY_CAP
## of the Colony as it stood at the strike.
func burn(inside: Callable, lead_knockback := 0.0, knock_from := Vector3.ZERO) -> int:
	if phase != Phase.STRIKING or foe == null or not is_instance_valid(foe):
		return 0
	foe.game.squares.fell(foe.game, inside, foe.position, reach + 3.0)
	var lead_node: Node3D = foe.get("lead") as Node3D
	var rest_left: float = float(foe.get("_lead_rest"))
	if not hit_lead and rest_left <= 0.0 and lead_node != null and is_instance_valid(lead_node) \
			and lead_node.get("is_dead") != true and lead_node.get("is_hidden") != true \
			and bool(inside.call(lead_node.global_position)):
		hit_lead = true
		foe.set("_lead_rest", LEAD_REST)
		var from_pos: Vector3 = knock_from if knock_from != Vector3.ZERO else foe.global_position
		var health: float = lead_node.health
		lead_node.call("hit", usual_lead_damage * LEAD_MULT, from_pos, "Church light", foe)
		if lead_node.health < health:
			GameFeel.hitstop(foe.get_tree(), HITSTOP_TIME, HITSTOP_SCALE, 2, GameFeel.Stop.WOUND)
		if lead_knockback > 0.0:
			lead_node.call("knockback", from_pos, lead_knockback)
	var col: Node = foe.get("colony") as Node
	if col == null or not is_instance_valid(col) or col.get("sim") == null:
		return 0
	var room: int = maxi(0, cap - seared)
	if room <= 0:
		return 0
	var rng: RandomNumberGenerator = foe.get("dice") as RandomNumberGenerator
	var ashes := Callable(foe, &"ash")
	var result: Vector2i = col.call("sear_followers", inside, room, rng, ashes)
	seared += result.y
	last_seared = seared
	foe.set("taken", int(foe.get("taken")) + result.y)
	return result.y


## The blow lands even on a miss. A moving ring can wound much later.
func impact_cue() -> void:
	if foe == null or not is_instance_valid(foe):
		return
	var tree: SceneTree = foe.get_tree()
	if tree == null:
		return
	foe.impact(origin, SHAKE)
	InkEffects.disturb_at(tree, origin, DISTURB_RADIUS)


func finish() -> void:
	if phase == Phase.STRIKING:
		last_seared = seared
		last_cap = cap
	phase = Phase.IDLE
	elapsed = 0.0
	cool = CADENCE


func cancel() -> void:
	if phase == Phase.STRIKING:
		last_seared = seared
		last_cap = cap
		cool = CADENCE
	phase = Phase.IDLE
	elapsed = 0.0


func _total_shrugs() -> int:
	var total := 0
	if foe == null or not is_instance_valid(foe):
		return 0
	var own_shrug: Variant = foe.get("shrug")
	if own_shrug != null:
		total += int(own_shrug.get("strikes"))
	var raid: Variant = foe.get("raid")
	if raid != null and is_instance_valid(raid):
		var r_shrug: Variant = raid.get("shrug")
		if r_shrug != null:
			total += int(r_shrug.get("strikes"))
	return total
