extends "res://scripts/modes/endless/church/encounter.gd"
## The Archangel, sealed (docs/plan/contrast-and-pressure.md, Decision 6). It comes
## down over a square and its feathers drive into the street in a ring round it, in the
## Church's ink: lantern's pool closes on the ring, the Crowd and the year stop, and the
## swarm cannot leave until it falls. Four phases; between each two it rises out of
## reach for a lull while pilgrims and penitents flee across the ring (food: the Colony
## rebuilds and Rage fills). Its Wards (bosses/ward.gd) are those lulls.
## Everything it does is made of itself: its sword, its feathers, its eyes, its wheel,
## the shadow of its wings.
##   I   the sword across the whole page; feathers thrown from a wing in a fan that
##       runs off the page; feathers driven into the street in a cross whose arms run
##       off every edge, and in lanes, and called back to it, cutting on the way
##   II  the wheel of eyes turning through the ring; eyes cut shut into the street round
##       the Lead Rat, and in lines through it, that open and burn; the judgement that
##       whitens the page but for the shadows of its wings
##   III its halo breaks: a field of eyes over the whole ring with one lane left shut,
##       two fans, the cross and the saltire at once, all of it faster
##   IV  the Last Light: it rises above the page, out of reach; its eyes sweep bars
##       of light full of eyes across the ring, and it calls the Church's dead back,
##       the Reliquary, the Inquisitor and the Bell, shades printed in paper, each with
##       its own blow. Each shade eaten takes a share of what is left of it; with the
##       last it falls for good, and the ring with it.
## Every blow crosses the whole page and runs off its edges. Every one is told first by
## a thin line of the Church's ink, or by eyes shut in the street, and every one leaves
## a way out that a moving swarm can find: a gap, a quarter, a lane, a beat.

const Seraph := preload("res://scripts/modes/endless/church/seraph.gd")
const Wings := preload("res://scripts/modes/endless/church/wings.gd")
const Shield := preload("res://scripts/modes/endless/church/shield.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const REACH := 110.0 * MARK            # every blow runs this far: past the page's edges
const HOLE := 5.5 * MARK               # close in under it nothing of its own burns
const ARM_HOLE := 8.0 * MARK           # under its sword arm, its sword and its wheel cut nothing
const GUARD := 0.15
const PACE := 3.4
const DYING := 7.0
const TICK := 1.0 / 12.0
const HALO := 3.4
const LULL_TIME := 10.0         # out of reach between two phases
const LULL_CALL := 1.2          # of it, its call to the pilgrims as it rises
const PILGRIMS_FROM := 12.0     # how far from the Lead Rat a lull's pilgrims come in
const PILGRIMS_PASS := 1.5      # how close beside the Colony's middle they run through it
const PILGRIMS_RUN := 5.5       # how fast they come: in among the Colony with most of the lull left
const PILGRIMS_SLOW := 1.2      # and how fast once they are in among it
const PILGRIMS_AMONG := 4.0     # how near its middle they slow
const COLONY_PACE := 3.0        # how fast the dev bot reckons the middle of its Colony follows
const BOT_SEES := 3.2           # how far ahead (s) the dev bot reads what is told
const SHIFT_TIME := 1.8
const RING_MOST := 64
const QUILLS_MOST := 220
const SHADE_CAP := 6.0          # %/s a shade's Infection climbs at most
const SHADES := ["reliquary", "inquisitor", "bell"]
const EYE_BURN := 0.85          # how long an eye stays open
const FLY := 30.0               # a thrown feather, metres a second
const QUILL_HALF := 0.6 * MARK         # half the width a thrown feather cuts
const CASCADE := 70.0 * MARK           # how fast feathers drive in along a cross's arms
const CLOSE_WARN := 3.2
const CLEAVE_WARN := 2.1
const RECALL_WARN := 1.35
## What each phase does, in turn, over and over until its Ward closes.
const PLANS := [
	["sweep", "fan", "seals", "cross", "sweep", "rain", "fan"],
	["wheel", "eyes", "seals", "close", "fan", "judge", "rain", "eyeline", "cross"],
	["field", "fan2", "seals", "close", "star", "sweep2", "wheel_eyes", "cleave", "eyeline", "tempest"],
]
## What each blow takes off a bare Lead Rat, as a share of his greatest health (he grows
## in the fight by eating its pilgrims, so a flat wound would come to nothing). A packed
## Colony takes the blow in rats instead; a bare Lead Rat dies in a few.
const WOUND := {"judge": 0.3}
const WOUND_REST := 0.2
## A blow takes every rat that stands in it when it strikes, tested against where each
## one is: a Colony led out of it loses nothing. This is only the ceiling, the most of
## the Colony one blow can take (a share of it when the blow fell), for the worst case:
## one that stands where it was aimed and does not move (it should not bind sooner).
const CEILING := {"judge": 0.40, "field": 0.40, "cross": 0.40, "sweep": 0.25, "landing": 0.12, "fan": 0.15, "recall": 0.10, "eyes": 0.30, "eyeline": 0.25}
const CEILING_REST := 0.18

enum { DESCEND, IDLE, SWEEP_WARN, SWEEP, STRIKE_WARN, STRIKE, RAIN, RECALL, WHEEL_WARN, WHEEL, JUDGE_WARN, JUDGE, OPEN, SHIFT, DIE, LULL, LAST }


## One blow: told for `warn` seconds, then it burns for `burn`. Several stand at once.
class Blow extends RefCounted:
	var arcs: Holy
	var name := ""            # what the probe counts it as
	var kind := ""            # sweep, lanes, cross, wheel, blaze, judge, beam, toll, eyes, field, fly
	var t := 0.0
	var warn := 1.5
	var burn := 0.5
	var at := Vector3.ZERO
	var angle := 0.0
	var half := 1.0           # a cone's or spoke's half angle; a lane's or arm's half width
	var spin := 0.0
	var flank := 1.0
	var count := 1
	var shelters: Array = []
	var gap := 0.0            # a toll's open angle; where along a bar its gap is
	var speed := 0.0
	var offsets: Array = []   # lanes: across the way they run
	var patches: Array = []
	## eyes: [at, opens, half length, half height, patch, 0 shut 1 open 2 gone, yaw]
	var eyes: Array = []
	## fly: [from, dir, length, run, patch, was, gone, delay, standing, yaw, size, off]
	var fly: Array = []
	var rows := Vector2(1e3, -1e3)  # field: the rows left shut
	var cell := Vector2(7.0, 4.2) * MARK
	var eye := Vector2(2.9, 1.5) * MARK
	var reach := 0.0
	var group := -1
	var struck := false
	var swept := 0.0
	var was := 0.0
	var taken := 0
	var before := 0
	var sear_left := 0.0
	var shade: Node3D         # cast by one of the Church's dead
	var done := false

	func live() -> bool:
		return t >= warn

	func until() -> float:
		return maxf(0.0, warn - t)


var heart: Soul
var state := DESCEND
var left := 4.4
var phase := 0
var plan: Array = []
var openings := 0
var strokes := 0
var base_at := Vector3.ZERO     # the street under it
var hover := 16.0               # how far up the page it hangs, metres
var want_hover := 2.0
var body := "hover0"
var wide: Array = Wings.WIDE.fold.duplicate()
var wide_left: Array = Wings.WIDE.fold.duplicate()
var upper: Array = Wings.UPPER.veil.duplicate()
var lower: Array = Wings.LOWER.veil.duplicate()
var want_wide := "fold"
var want_upper := "veil"
var want_lower := "veil"
var eyes := 0.0                 # how many of them are open, 0..1
var shed := 0.0
var sword_out := true
var halo_broken := -1.0
var plane: Node                 # its own cast, flat to the page
var blaze: Light.Patch          # the light it comes down in
var patch: Light.Patch          # the light breaking out of it as it dies
var blows: Array[Blow] = []
var square := Vector3.ZERO      # where it was sent
## The seal.
var ring_at := Vector3.ZERO
var ring_r := 22.0
var ring_w := 0.0               # how far lantern's pool has closed on the ring
var sealed := false
var sealed_at := -1.0
var ring_falls := -1.0          # seconds since the ring began to fall
var stakes: Array = []          # the ring's feathers: [at, yaw, lean, size, lands at, angle]
var quills: Array = []          # feathers driven in: [at, yaw, lean, size, lands at, group]
var recalls: Array = []         # [seconds, group]: feathers to be called back
## The lulls.
var lull_time := LULL_TIME
var lull_bands: Array = []
var lull_heads := 0
var lull_eaten := 0
var landing := Vector3.INF
var land_patch: Light.Patch
## The Last Light.
var shades: Array[Soul] = []
var next_beam := 0.0
var beams := 0
## What the probe and the checks read.
var phases_seen: Array = []
var rec := {}
var naive := false              # the dev bot that does not dodge (--church-naive)
var dodging := false            # the dev bot is leading its Colony out of something told (it holds back its surge)
var _refuge := Vector3.INF      # where the dev bot has led the Colony to wait out a blow
var _refuge_told := -1          # for what it chose it
var _paced := 1.0
var _strike_left := 0.0
var _then_open := false
var _tick := -1.0
var _ticks := 0
var _struck := 0.0
var _announced := false
var _stood := false
var _sunk := 0.0
var _held := 0.0
## Only for the drawing (seraph.gd drawing): what the stroke draws (its first `body`, or
## a name a cast gives it), when it was cast, when it last struck, what is drawn.
var _cast_body := ""
var _cast_clock := 0.0
var _hit_stroke := -1
var _hit_clock := 0.0
var _hit_back := false
var _key := "hover0"
var _jolt := Vector2.ZERO


func begin() -> void:
	add_to_group("archangel")
	heart = add_soul("archangel", GUARD)
	heart.infection.cleanse_rate = 0.4
	heart.infection.bitten.connect(func(_c: float) -> void: _struck = 0.1)
	plane = church.seraph
	var free: Vector2 = colony.nav.resolve_xy(Vector2(position.x, position.z))
	position = Vector3(free.x, 0, free.y)
	base_at = position
	square = position
	ring_at = position
	plan = PLANS[0].duplicate()
	naive = "--church-naive" in OS.get_cmdline_user_args()
	if church.get("archangel_heralded") == true:
		# The clock has told its landing already: it comes straight down into the seal.
		left = 1.8
	else:
		blaze = light.open_holy(Light.ROUND, position, Vector3.RIGHT, Vector2(0.6 * MARK, 0))
		blaze.burn()
	rec = {"came": _now(), "sealed": -1.0, "fell": -1.0, "fight": -1.0, "phases": [], "lulls": [], "costs": {}, "lead_hits": 0, "shield_blows": 0, "shield_rats": 0, "wounds_through": 0.0, "colony_at_seal": 0, "colony_at_fall": 0, "taken": 0, "shades": [], "naive": naive}
	church.set_meta(&"archangel", rec)


func _now() -> float:
	return float(game.director.elapsed)


func step(delta: float) -> void:
	left -= delta
	_struck = maxf(0.0, _struck - delta)
	if halo_broken >= 0.0:
		halo_broken += delta
	_step_blows(delta)
	if _seals_left:
		_step_seals(delta)
	_step_feathers(delta)
	if sealed:
		_hold_ring(delta)
	if state == DIE:
		_die(delta)
		return
	match state:
		DESCEND:
			_descend(delta)
		IDLE:
			_drift(delta)
			if left <= 0.0:
				_next()
		SWEEP_WARN, STRIKE_WARN, WHEEL_WARN, JUDGE_WARN:
			if left <= _strike_left:
				state += 1
				_pose_strike()
			if left <= 0.0:
				_cast_done()
		SWEEP, STRIKE, RAIN, WHEEL, JUDGE:
			if left <= 0.0:
				_cast_done()
		OPEN:
			if left <= 0.0 and not shrug.active:
				if not begin_shrug(true, 1.25, func() -> void:
					if not over and state == OPEN:
						_rise()):
					_rise()
		SHIFT:
			if left <= 0.0:
				_rest(0.6)
		LULL:
			_lull(delta)
		LAST:
			_last(delta)
	hover = lerpf(hover, want_hover, 1.0 - exp(-3.2 * delta))
	heart.global_position = base_at


# ------------------------------------------------------------------ the seal
## Where the ring goes: round the square, or round as much of it as keeps the Lead
## Rat well inside.
func _ring_aim() -> Vector3:
	var here: Vector3 = lead.global_position
	var off := square - here
	off.y = 0.0
	var far := off.length()
	var c := square
	if far > ring_r - 8.0:
		c = here + off / maxf(far, 0.01) * minf(far, 6.0)
	var free: Vector2 = colony.nav.resolve_xy(Vector2(c.x, c.z))
	return Vector3(free.x, 0, free.y)


func _descend(delta: float) -> void:
	# The plates go first: it hangs over the square until the page is the town's again.
	var waiting: bool = church.page.waiting() or game.announce.playing() or not game.announce._due.is_empty()
	if waiting and left < 3.2 and _held < 12.0:
		_held += delta
		left = 3.2
	if not sealed:
		var cam: Camera3D = game._camera
		ring_r = clampf((cam.size if cam else 50.0) * 0.42, 17.0, 26.0)
		ring_at = ring_at.lerp(_ring_aim(), 1.0 - exp(-4.0 * delta))
		position = position.lerp(ring_at, 1.0 - exp(-2.5 * delta))
		base_at = position
	want_hover = 13.0 if left > 3.4 else 2.4
	want_wide = "fold" if left > 1.7 else "spread"
	want_upper = "veil"
	want_lower = "veil"
	var open := 4.4 - left
	if blaze:
		blaze.put(position, Vector3.RIGHT, Vector2(minf(5.5, 0.6 + open * 2.0) * MARK, 0))
	if fmod(clock, 0.12) < 0.02:
		church.bits.toss("feather", position + Vector3(dice.randf_range(-9, 9), 8.0, dice.randf_range(-8, 2)), Vector3(dice.randf_range(-1, 1), -2.4, dice.randf_range(-0.6, 0.6)), 2.6, dice.randf_range(1.4, 2.8), dice.randf_range(-1.4, 1.4), 0.0)
	if not _announced and left < 1.6:
		_announced = true
		body = "call"
		_seal()
	eyes = clampf((1.5 - left) / 1.2, 0.0, 1.0)
	if left <= 0.0:
		if blaze:
			blaze.close()
		blaze = null
		phases_seen.append(1)
		(rec.phases as Array).append([1, snappedf(_now(), 0.1), -1.0])
		# Long enough for the Colony it threw off to gather before the first blow.
		_rest(2.4)


## The wings open; the feathers drive into the street all round, one after another
## from where it faces; the light closes on them, and nobody comes in or goes out.
func _seal() -> void:
	sealed = true
	sealed_at = _now()
	ring_at = _ring_aim()
	position = ring_at
	base_at = ring_at
	add_to_group("archangel_seal")
	_paced = float(game.director.pace)
	game.director.set_pace(0.01)
	impact(position, 0.9)
	colony.knockback_rats_in_circle(position, 7.0, 9.0, false, 0.0)
	crowd.fling(ring_at, ring_r + 2.0, 9.0)
	crowd.rout(ring_r + 12.0)
	for k in 26:
		church.bits.spear(position + Vector3(0, 0.5, 0), TAU * k / 26, dice.randf_range(8.0, 15.0), dice.randf_range(0.3, 0.55))
	var n := clampi(int(TAU * ring_r / 2.2), 30, RING_MOST)
	var from := _lead_angle(ring_at)
	for k in n:
		var a := TAU * k / n + dice.randf_range(-0.03, 0.03)
		var at := ring_at + _dir(a) * (ring_r + dice.randf_range(-0.3, 0.5))
		if colony.nav.is_blocked_xy(at.x, at.z):
			continue
		var turn := fposmod(a - from, TAU) / TAU
		stakes.append([at, dice.randf_range(-0.55, 0.55), dice.randf_range(0.18, 0.40), dice.randf_range(0.85, 1.3), clock + 0.2 + 1.1 * minf(turn, 1.0 - turn) * 2.0, a])
	rec.sealed = snappedf(sealed_at, 0.1)
	rec.colony_at_seal = colony_size()


## Every step while the ring stands: the Lead Rat stays in it, the Crowd stays out of
## it (but for those who flee through it in a lull).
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


## It is down: the feathers of the ring fall outwards, the light opens again, and
## the town comes back.
func _drop_ring() -> void:
	if ring_falls >= 0.0:
		return
	ring_falls = 0.0
	if is_in_group("archangel_seal"):
		remove_from_group("archangel_seal")
	game.director.set_pace(_paced)
	for s in stakes:
		s[4] = minf(float(s[4]), clock)


func _process(delta: float) -> void:
	if not sealed and ring_w <= 0.0:
		return
	if sealed and ring_falls < 0.0:
		ring_w = minf(1.0, ring_w + delta / 1.4)
	else:
		ring_w = maxf(0.0, ring_w - delta / 1.8)
	RenderingServer.global_shader_parameter_set(&"endless_ring", Vector4(ring_at.x, ring_at.z, ring_r, ring_w))
	if sealed and ring_falls < 0.0 and DisplayServer.get_name() != "headless":
		var vfx := InkEffects.get_vfx(get_tree())
		if vfx and vfx.areas:
			vfx.areas.hold(vfx.Areas.Kind.ENEMY_RIM, ring_at, ring_r, EnemyInk.mark_or(vfx.Areas.RED), -1.0)


func _exit_tree() -> void:
	super._exit_tree()
	if sealed:
		RenderingServer.global_shader_parameter_set(&"endless_ring", Vector4.ZERO)
		if ring_falls < 0.0:
			_drop_ring()


func _step_feathers(delta: float) -> void:
	if ring_falls >= 0.0:
		ring_falls += delta
	for s in stakes:
		var lands: float = s[4]
		if lands > 0.0 and clock >= lands and clock - delta < lands:
			church.bits.toss("puff%d" % (2 + dice.randi() % 2), s[0], Vector3(0, 0.5, 0), 0.6, 1.5, 0.0)
			if dice.randf() < 0.2:
				shake(0.15)
	for i in range(quills.size() - 1, -1, -1):
		var q: Array = quills[i]
		var lands: float = q[4]
		if clock >= lands and clock - delta < lands and crowd.in_sight(q[0], 1.0):
			church.bits.toss("puff2", q[0], Vector3(0, 0.4, 0), 0.5, 1.3, 0.0)
		if clock > lands + 9.0 or clock < lands - 30.0:
			quills.remove_at(i)
	for i in range(recalls.size() - 1, -1, -1):
		recalls[i][0] -= delta
		if recalls[i][0] <= 0.0:
			var group: int = recalls[i][1]
			recalls.remove_at(i)
			if state != DIE and state != LULL:
				_cast_recall(group)


# ------------------------------------------------------------------ how it moves
## It keeps over the swarm, inside its ring, where all of it can be seen.
func _drift(delta: float) -> void:
	var to: Vector3 = lead.global_position + Vector3(2.5 * sin(clock * 0.5), 0, -1.0)
	var off := to - position
	off.y = 0.0
	var far := off.length()
	if far > 3.2:
		var step_to := position + off / far * minf(far - 2.4, (PACE + maxf(0.0, far - 8.0)) * haste() * delta)
		var walkable: Vector2 = colony.nav.resolve_xy(Vector2(step_to.x, step_to.z))
		position = Vector3(walkable.x, 0, walkable.y)
	var out := position - ring_at
	out.y = 0.0
	if out.length() > ring_r - 3.0:
		position = ring_at + out.normalized() * (ring_r - 3.0)
	base_at = position
	want_hover = 1.4 + 0.22 * sin(clock * 1.6)
	body = "hover0" if frame(clock, 2.0, 2) else "hover1"
	want_wide = "high" if frame(clock, 0.9, 2) else "half"
	want_upper = "veil"
	want_lower = "veil"
	eyes = minf(1.0, eyes + delta * 1.4)


func _rest(time: float) -> void:
	state = IDLE
	left = time / haste() * (0.7 if phase >= 2 else 1.0)
	sword_out = true


func _hastes() -> float:
	return haste() * [1.0, 1.12, 1.35, 1.2][mini(phase, 3)]


func _warn_time() -> float:
	# Long enough for a Colony, not only its Lead Rat, to get out of the way.
	return [2.4, 2.1, 1.8, 1.7][mini(phase, 3)] / haste()


const SEAL_GAP := 0.45
const SEAL_RADIUS := 2.2
const SEAL_BURN := 0.32
var _seals_left := 0
var _seal_in := 0.0


func _cast_seals() -> void:
	state = RAIN
	body = "call"
	want_wide = "spread"
	_seals_left = 7
	_seal_in = 0.0
	left = _warn_time() + 6.0 * SEAL_GAP + SEAL_BURN + 0.2
	_strike_left = left
	_step_seals(0.0)


func _step_seals(delta: float) -> void:
	_seal_in -= delta
	while _seals_left > 0 and _seal_in <= 0.0:
		_seals_left -= 1
		_seal_in += SEAL_GAP
		var b := _blow("seals", "seal", _warn_time(), SEAL_BURN)
		var ahead: Vector3 = lead.global_position + lead.velocity.limit_length(7.0) * 0.55
		ahead.y = 0.0
		b.at = ring_at + (ahead - ring_at).limit_length(ring_r - SEAL_RADIUS)
		b.patches.append(light.open_holy(Light.ROUND, b.at, Vector3.RIGHT, Vector2(SEAL_RADIUS, 0)))


func _next() -> void:
	if plan.is_empty():
		plan = PLANS[mini(phase, 2)].duplicate()
	strokes += 1
	var what := String(plan.pop_front())
	_then_open = false
	_cast_body = ""
	_cast_clock = clock
	match what:
		"seals":
			_cast_seals()
		"sweep":
			_cast_sweep(false)
		"sweep2":
			_cast_sweep(true)
		"fan":
			_cast_fan(1)
		"fan2":
			_cast_fan(2)
		"rain":
			_cast_rain(1 if phase == 0 else 2)
		"tempest":
			_cast_rain(3, PI / 3.0)
		"cross":
			_cast_cross(false)
		"star":
			_cast_cross(true)
		"close":
			_cast_close()
		"cleave":
			_cast_cleave()
		"wheel":
			_cast_wheel(false)
		"wheel_eyes":
			_cast_wheel(true)
		"judge":
			_cast_judge()
		"eyes":
			_cast_eyes()
		"eyeline":
			_cast_eyeline(3 if phase < 2 else 5)
		"field":
			_cast_field()
	if _cast_body == "":
		_cast_body = body


## What is drawn this drawing (seraph.gd drawing): [drawing, how far the page of it is
## thrown]. A cast gathers, holds and strikes; the rest is its `body`.
func _drawn() -> Array:
	if not state in [SWEEP_WARN, SWEEP, STRIKE_WARN, STRIKE, RAIN, WHEEL_WARN, WHEEL, JUDGE_WARN, JUDGE] or _cast_body == "":
		return [body, Vector2.ZERO]
	var until := INF
	var into := INF
	var back := false
	for b in blows:
		if b.group != strokes or b.name == "recall":
			continue
		if b.live():
			if b.t - b.warn < into:
				into = b.t - b.warn
				back = b.kind == "sweep" and (b.flank > 0.0) != (_cast_body == "right")
		else:
			until = minf(until, b.until())
	if into < INF:
		_hit_stroke = strokes
		_hit_clock = clock - into
		_hit_back = back
	if _hit_stroke == strokes:
		return Seraph.drawing(_cast_body + ("_back" if _hit_back else "_hit"), 1.0, clock - _hit_clock, clock, 0.0)
	var since := clock - _cast_clock
	var whole := since + (until if until < INF else 0.0)
	return Seraph.drawing(_cast_body + "_warn", since / maxf(0.01, whole), since, clock, 0.0)


func _cast_done() -> void:
	if _then_open:
		_open(4.6)
	else:
		_rest(0.9)


func _lead_angle(from := Vector3.INF) -> float:
	var off := attack_point() - (position if from == Vector3.INF else from)
	return atan2(off.z, off.x)


func _dir(a: float) -> Vector3:
	return Vector3(cos(a), 0, sin(a))


## Where the Lead Rat will be, a little on.
func _lead_soon(t: float) -> Vector3:
	var at := defence.target(lead.global_position + (lead.velocity as Vector3).limit_length(7.0) * t * 0.5)
	at.y = 0.0
	return at


func _inside_ring(at: Vector3, margin: float) -> bool:
	return Vector2(at.x - ring_at.x, at.z - ring_at.z).length() < ring_r - margin


func _pose_strike() -> void:
	match state:
		SWEEP:
			want_wide = "low"
		STRIKE:
			body = "down"
			want_wide = "spread"
		WHEEL:
			want_wide = "spread"
		JUDGE:
			want_wide = "low"


# ------------------------------------------------------------------ the blows
func _blow(name: String, kind: String, warn: float, burn: float) -> Blow:
	var b := Blow.new()
	b.name = name
	b.kind = kind
	b.warn = warn
	b.burn = burn
	b.group = strokes
	blows.append(b)
	return b


func _wound(b: Blow) -> float:
	return float(WOUND.get(b.name, WOUND_REST)) * maxf(1.0, float(lead.max_health))


## Like sear(): every rat in it, but never more of the Colony than the blow's ceiling.
func _burn(b: Blow, inside: Callable, rest := 0.9) -> int:
	# The long strokes can cross lots well beyond the seal. Flying
	# feathers and individual eyes test their own small footprints.
	match b.kind:
		"fly", "eyes":
			pass
		"sweep", "wheel", "blaze", "lanes", "cleave", "beam":
			game.squares.fell(game, inside, b.at, REACH + ring_r)
		"cross":
			game.squares.fell(game, inside, b.at, b.reach + MARK)
		"toll":
			game.squares.fell(game, inside, b.at, b.swept + b.half)
		"arcs", "seal":
			game.squares.fell(game, inside, b.at, Holy.ARC.x if b.arcs else SEAL_RADIUS)
		_:
			game.squares.fell(game, inside, ring_at, maxf(42.0, (ring_r + 2.0) * MARK))
	if _lead_rest <= 0.0 and not lead.is_dead and not lead.is_hidden and inside.call(lead.global_position):
		var hit_res: Dictionary = Shield.strike_lead(self, _wound(b), global_position, "Church light")
		if bool(hit_res["hit"]):
			_lead_rest = rest
			rec.lead_hits = int(rec.lead_hits) + 1
			if bool(hit_res["shielded"]):
				rec.shield_blows = int(rec.shield_blows) + 1
				rec.shield_rats = int(rec.shield_rats) + int(hit_res["spent"])
			var got_through: float = float(hit_res["wound"])
			if got_through > 0.0:
				rec.wounds_through = snappedf(float(rec.wounds_through) + got_through, 0.01)
	if colony.sim == null:
		return 0
	var most := maxi(3, roundi(float(CEILING.get(b.name, CEILING_REST)) * maxf(b.before, colony_size()))) - b.taken
	if most <= 0:
		return 0
	var result: Vector2i = colony.sear_followers(inside, most, dice, ash)
	taken += result.y
	return result.x


## Its sword across the whole page: a sector from it to past the edge, told, then
## swept by the blade from one side to the other. Behind it, or close in under its
## arm, nothing burns.
func _sweep_blow(at: Vector3, aim: float, flank: float, warn: float) -> Blow:
	var b := _blow("sweep", "sweep", warn, 0.75 / _hastes())
	b.at = at
	b.angle = aim
	b.flank = flank
	b.half = (0.8 if phase == 0 else 0.95) * MARK
	var cone := light.open_holy(Light.CONE, at, _dir(aim), Vector2(REACH, b.half), 4)
	cone.hole(ARM_HOLE)
	b.patches.append(cone)
	return b


func _cast_sweep(twice: bool) -> void:
	var w := _warn_time() + 0.5
	var aim := _lead_angle()
	var flank := 1.0 if dice.randf() < 0.5 else -1.0
	_sweep_blow(position, aim, flank, w)
	var total := w + 0.75 / _hastes()
	if twice:
		# And back: the second one is told while the first one cuts.
		_sweep_blow(position, aim + flank * 0.35, -flank, w + 0.75 / _hastes() + 0.25)
		total += 0.75 / _hastes() + 0.25
	state = SWEEP_WARN
	left = total + 0.25
	_strike_left = left - w
	body = "right" if flank > 0.0 else "left"
	want_wide = "high"


## Feathers thrown from a wing in a fan, along lines that run off the page; the one
## in the middle at the Lead Rat. Between two lines, or behind the wing. A second
## volley comes from the other wing a beat later.
func _cast_fan(volleys: int) -> void:
	var w := _warn_time() * 1.05
	var to_lead := _lead_angle()
	var side := 1.0 if dice.randf() < 0.5 else -1.0
	var total := 0.0
	for v in volleys:
		var s := side if v == 0 else -side
		var from := base_at + _dir(to_lead + PI * 0.5) * s * 5.0
		var here := _lead_soon(w)
		var aim := atan2(here.z - from.z, here.x - from.x)
		var n := 5
		var step_a := deg_to_rad(38.0 if phase == 0 else 34.0)
		var b := _blow("fan", "fly", w + v * 0.6 / _hastes(), 0.0)
		b.at = from
		b.speed = FLY * haste()
		var longest := 0.0
		for k in n:
			var a := aim + (k - (n - 1) * 0.5) * step_a
			var d := _dir(a)
			# They leave the wing high and come down to cut beyond the swarm at its feet.
			var start := from + d * 6.0
			var p := light.open_holy(Light.LANE, start, d, Vector2(REACH, QUILL_HALF), 4)
			b.patches.append(p)
			b.fly.append([start, d, REACH, 0.0, p, 0.0, false, absf(k - (n - 1) * 0.5) * 0.03, false, 0.0, 1.9, false])
			longest = maxf(longest, REACH / b.speed + absf(k - (n - 1) * 0.5) * 0.03)
		b.burn = longest + 0.05
		total = maxf(total, b.warn + 0.7)
	state = RAIN
	left = total + 0.2
	_strike_left = left
	body = "right" if side > 0.0 else "left"
	want_wide = "spread"


## Feathers drive into the street in lanes over the whole ring and past it: every
## other strip, then the strips between, a beat later. Then they are called back.
func _cast_rain(waves: int, turn := 0.0) -> void:
	var w := 1.9 / haste()
	var a := dice.randf() * PI
	# Wide enough between two for a whole Colony to stand.
	var period := 11.5
	var half := 0.9 * MARK
	var start := dice.randf() * period
	for k in waves:
		# They strike as they drive in; then they only stand there.
		var b := _blow("lanes", "lanes", w + k * 0.95 / _hastes(), 0.2)
		b.at = ring_at
		b.angle = a + k * turn
		b.half = half
		var shift := start + (period * 0.5 if k % 2 else 0.0)
		var d := _dir(b.angle)
		var n := Vector3(-d.z, 0, d.x)
		for i in range(-6, 7):
			var o := shift + i * period - period * 0.5
			if absf(o) > ring_r + 10.0:
				continue
			b.offsets.append(o)
			b.patches.append(light.open_holy(Light.LANE, ring_at + n * o - d * REACH, d, Vector2(REACH * 2.0, half), 4))
	recalls.append([w + (waves - 1) * 0.95 / _hastes() + 1.8, strokes])
	state = RAIN
	left = w + (waves - 1) * 0.95 / _hastes() + 0.5 + 0.4
	_strike_left = left
	body = "call"
	want_wide = "spread"


## Feathers driven into the street in a cross on the Lead Rat, from the middle out
## along four arms that run off every edge; the saltire with it in phase III. The
## quarters between the arms are where nothing falls. Then they are called back.
func _cross_blow(at: Vector3, angle: float, warn: float, half: float, name := "cross") -> Blow:
	var b := _blow(name, "cross", warn, 0.65)
	b.at = at
	b.angle = angle
	b.half = half * MARK
	b.speed = CASCADE * haste()
	b.patches.append(light.open_holy(Light.CROSS, at, _dir(angle), Vector2(REACH, b.half), 4))
	return b


func _cast_cross(star: bool) -> void:
	var w := _warn_time() * (1.3 if star else 1.15)
	var at := _lead_soon(w)
	var turn := 0.0 if strokes % 2 else PI * 0.25
	var half := 1.0 if phase == 0 else 0.95
	if star:
		_cross_blow(at, turn, w, 0.9)
		_cross_blow(at, turn + PI * 0.25, w, 0.9)
	else:
		_cross_blow(at, turn, w, half)
		_then_open = phase < 2
	recalls.append([w + 1.6, strokes])
	state = STRIKE_WARN
	left = w + 0.65 + 0.2
	_strike_left = left - w
	body = "raise"
	want_wide = "high"
	want_upper = "open"


## Two vertical slabs leave the middle third of the seal bare.
func _cast_close() -> void:
	# Grow about the old centres, retaining a central aisle. Even the
	# farthest edge has a walk to the aisle at the Lead Rat's current pace.
	var walk := (ring_r * 5.0 / 6.0) / maxf(1.0, lead.max_speed) + 0.4
	var b := _blow("close", "close", maxf(CLOSE_WARN / haste(), walk), 0.3)
	b.at = ring_at
	b.half = ring_r / 3.0 * MARK
	for side: float in [-1.0, 1.0]:
		var start := b.at + Vector3(side * 2.0 * ring_r / 3.0, 0.0, -ring_r * MARK)
		b.patches.append(light.open_holy(Light.LANE, start, Vector3.BACK, Vector2(2.0 * ring_r * MARK, b.half), 4))
	# Keep the sword suspended as for judgement. Only the wings strike.
	state = JUDGE_WARN
	left = b.warn + b.burn + 0.8
	_strike_left = left - b.warn
	body = "call"
	_cast_body = "close"
	want_wide = "high"


## The cross's feathers down one line, burning for the whole second.
func _cast_cleave() -> void:
	var b := _blow("cleave", "cleave", CLEAVE_WARN / haste(), 1.0)
	b.at = attack_point()
	b.at.y = 0.0
	b.angle = PI * 0.5
	b.half = 1.5 * MARK
	b.speed = CASCADE * haste()
	b.patches.append(light.open_holy(Light.LANE, b.at - Vector3.BACK * REACH, Vector3.BACK, Vector2(REACH * 2.0, b.half), 4))
	recalls.append([b.warn + 1.6, strokes])
	state = STRIKE_WARN
	left = b.warn + b.burn + 0.2
	_strike_left = left - b.warn
	body = "raise"
	_cast_body = "cleave"
	want_wide = "high"
	want_upper = "open"


## The feathers it laid come back to it, each along a line to its wing, cutting what
## stands in the way. They stop short of it: close in under it nothing is cut.
func _cast_recall(group: int) -> void:
	var mine: Array = []
	for i in range(quills.size() - 1, -1, -1):
		if int(quills[i][5]) == group:
			mine.append(quills[i])
			quills.remove_at(i)
	if mine.is_empty():
		return
	var here: Vector3 = lead.global_position
	mine.sort_custom(func(x: Array, y: Array) -> bool: return (x[0] as Vector3).distance_to(here) < (y[0] as Vector3).distance_to(here))
	var to := base_at
	var b := _blow("recall", "fly", RECALL_WARN / haste(), 0.0)
	b.group = group
	b.speed = FLY * 0.9 * haste()
	var longest := 0.0
	for k in mine.size():
		var q: Array = mine[k]
		var at: Vector3 = q[0]
		var off := to - at
		off.y = 0.0
		var far := off.length()
		if b.fly.size() >= 14 or far < HOLE + 1.5 or not _inside_ring(at, -1.0):
			if crowd.in_sight(at, 2.0) and k < 60:
				church.bits.toss("feather", at + Vector3(0, 1.2, 0), Vector3(0, 9.0, 0) + off.normalized() * 3.0, 0.6, 2.0, 0.0, 0.0)
			continue
		var d := off / far
		# Extend the light outwards. It picks up the planted quill on its
		# way back, leaving the full enlarged refuge under the wings.
		var start := -far * (MARK - 1.0)
		var length := far - HOLE - start
		var p := light.open_holy(Light.LANE, at + d * start, d, Vector2(length, QUILL_HALF), 4)
		b.patches.append(p)
		var delay := b.fly.size() * 0.03
		b.fly.append([at, d, far - HOLE, start, p, start, false, delay, true, float(q[1]), float(q[3]), false])
		longest = maxf(longest, length / b.speed + delay)
	if b.fly.is_empty():
		b.done = true
		return
	b.burn = longest + 0.05


## Its wheel of eyes: spokes of light full of open eyes, from it to past the page,
## turning one way and then the other. Between two spokes, walking with them, or
## close in under it. In phase III eyes open in the street while it turns.
func _cast_wheel(with_eyes: bool) -> void:
	var w := 2.0 / haste()
	var b := _blow("wheel", "wheel", w, 6.0 if phase < 2 else 5.2)
	b.at = position
	b.count = 5 if phase < 2 else 6
	b.half = 0.13 * MARK
	b.angle = _lead_angle() + PI / b.count
	b.spin = (0.27 if phase < 2 else 0.34) * (1.0 if dice.randf() < 0.5 else -1.0) * haste()
	var cone := light.open_holy(Light.CONE, position, _dir(b.angle), Vector2(REACH, b.half), 4)
	cone.hole(ARM_HOLE)
	cone.gaps(b.count, [])
	cone.stare(lead.global_position)
	b.patches.append(cone)
	state = WHEEL_WARN
	left = w + b.burn + 0.3
	_strike_left = left - w
	body = "curse"
	want_wide = "spread"
	if with_eyes:
		var e := _cast_eyes(false)
		for row: Array in e.eyes:
			row[1] = float(row[1]) + w + 2.4
		_seal_eyes(e)


## The judgement: the page goes white and full of its eyes, but for the shadows of
## its wings, two or three, in the ring; one is always within reach.
func _cast_judge() -> void:
	var w := (3.4 if phase == 1 else 2.9) / (1.0 + 0.07 * pilgrimage)
	var b := _blow("judge", "judge", w, 1.4)
	b.at = position
	var here: Vector3 = lead.global_position
	var n := 3 if phase == 1 else 2
	var spin := dice.randf() * TAU
	var shelters: Array = []
	for k in 60:
		if shelters.size() >= n:
			break
		var a := spin + TAU * k / 7.3
		var at: Vector3 = ring_at + _dir(a) * dice.randf_range(4.0, ring_r - 5.0)
		if colony.nav.is_blocked_xy(at.x, at.z) or at.distance_to(position) < 4.0:
			continue
		var ok := true
		for s: Vector4 in shelters:
			ok = ok and Vector2(s.x - at.x, s.y - at.z).length() > 14.0
		if ok:
			shelters.append(Vector4(at.x, at.z, 7.0 * MARK, 5.4 * MARK))
	# The near one: where the Lead Rat can get to in time, never under it.
	var refuge := raid.Cast.reachable(game, here, spin, 6.0)
	var inside := refuge - ring_at
	inside.y = 0.0
	if inside.length() > ring_r - 5.0:
		refuge = ring_at + inside.normalized() * (ring_r - 5.0)
	shelters.push_front(Vector4(refuge.x, refuge.z, 7.0 * MARK, 5.4 * MARK))
	shelters.resize(mini(shelters.size(), 4))
	b.shelters = shelters
	var judge := light.open_holy(Light.JUDGE, position, Vector3.RIGHT, Vector2(60 * MARK, 0), 4)
	judge.gaps(shelters.size(), shelters)
	judge.cover(crowd.view)
	judge.stare(here)
	b.patches.append(judge)
	state = JUDGE_WARN
	left = w + 1.4 + 0.2
	_strike_left = left - w
	body = "call"
	want_wide = "high"
	want_upper = "veil"


func _add_eye(b: Blow, at: Vector3, yaw: float, opens: float, a: float, h: float) -> void:
	a *= MARK
	h *= MARK
	var p := light.open_holy(Light.EYE, at, _dir(yaw), Vector2(a, h), 4)
	p.stare(lead.global_position, false)
	b.patches.append(p)
	b.eyes.append([at, opens, a, h, p, 0, yaw])


func _seal_eyes(b: Blow) -> void:
	var first := INF
	var last := 0.0
	for e: Array in b.eyes:
		first = minf(first, float(e[1]))
		last = maxf(last, float(e[1]))
	b.warn = first if first < INF else 0.0
	b.burn = last + EYE_BURN - b.warn + 0.05


## Its eyes cut shut into the street round the Lead Rat, one under it: they open
## together after a breath and burn what stands on them. Between them.
func _cast_eyes(as_cast := true) -> Blow:
	var b := _blow("eyes", "eyes", 0.0, 0.0)
	var here := _lead_soon(0.6)
	var opens := (2.1 if phase < 2 else 1.8) / haste()
	var spots: Array[Vector3] = [here]
	var want := 9 if phase < 2 else 11
	for k in 90:
		if spots.size() >= want:
			break
		var at := here + _dir(dice.randf() * TAU) * dice.randf_range(5.0, 15.0)
		if not _inside_ring(at, 2.0) or colony.nav.is_blocked_xy(at.x, at.z):
			continue
		var ok := true
		for s in spots:
			ok = ok and Vector2(s.x - at.x, (s.z - at.z) * 1.6).length() > 7.4
		if ok:
			spots.append(at)
	for s in spots:
		_add_eye(b, s, dice.randf_range(-0.12, 0.12), opens + dice.randf_range(0.0, 0.22), 2.8 * dice.randf_range(0.92, 1.1), 1.45)
	_seal_eyes(b)
	if as_cast:
		state = JUDGE_WARN
		left = b.warn + b.burn + 0.2
		_strike_left = left - b.warn
		body = "call"
		want_wide = "spread"
		want_upper = "open"
	return b


## Lines of its eyes from it out past the page, one through the Lead Rat, opening one
## after another outwards. Step off the line.
func _cast_eyeline(lines: int) -> void:
	var b := _blow("eyeline", "eyes", 0.0, 0.0)
	var aim := _lead_angle()
	var each := 0.11 / haste()
	var first := 1.9 / haste()
	var spread := 0.55 if lines <= 3 else 0.42
	for li in lines:
		var a := aim + (li - (lines - 1) * 0.5) * spread
		var d := _dir(a)
		for k in 10:
			var at := base_at + d * (4.0 + k * 5.2)
			if colony.nav.is_blocked_xy(at.x, at.z):
				continue
			_add_eye(b, at, a, first + k * each, 2.5, 1.3)
	_seal_eyes(b)
	state = JUDGE_WARN
	left = b.warn + b.burn + 0.2
	_strike_left = left - b.warn
	body = "raise"
	want_wide = "high"


## A field of its eyes over the whole ring, shut, and one lane across it left bare:
## the eyes open together and burn everything but the lane.
func _cast_field() -> void:
	var b := _blow("field", "field", 3.4 / haste(), 1.0)
	b.at = ring_at
	b.angle = dice.randf() * PI
	var d := _dir(b.angle)
	var off: Vector3 = lead.global_position - ring_at
	var across := off.x * -d.z + off.z * d.x
	var row := floorf(across / b.cell.y + 0.5)
	var lane := row + (2.0 + float(dice.randi() % 2)) * (1.0 if dice.randf() < 0.5 else -1.0)
	var most := floorf((ring_r - 5.0) / b.cell.y)
	if absf(lane) > most:
		lane = row - signf(lane - row) * absf(lane - row)
	lane = clampf(lane, -most, most)
	var lane_to := lane + (1.0 if lane < most else -1.0)
	b.rows = Vector2(minf(lane, lane_to), maxf(lane, lane_to))
	var p := light.open_holy(Light.EYES, ring_at, d, Vector2((ring_r + 2.0) * MARK, 0), 4)
	p.gaps(1, [Vector4(b.cell.x, b.cell.y, b.rows.x, b.rows.y), Vector4(b.eye.x, b.eye.y, 0, 0)])
	p.stare(lead.global_position, false)
	b.patches.append(p)
	state = JUDGE_WARN
	left = b.warn + b.burn + 0.2
	_strike_left = left - b.warn
	body = "curse"
	want_wide = "spread"
	want_upper = "open"


## The Last Light's bars: its eyes' light across the whole page and past it, full of
## eyes, sliding over the ring, each with one gap in it to stand in as it passes.
func _cast_beam() -> void:
	var a := dice.randf() * PI
	var d := _dir(a)
	var side := 1.0 if dice.randf() < 0.5 else -1.0
	var b := _blow("beam", "beam", 1.5, 0.0)
	b.at = ring_at
	b.angle = a
	b.half = 1.7 * MARK
	b.speed = 4.6 * haste() * -side
	b.swept = side * (ring_r + 3.0)
	b.burn = (2.0 * ring_r + 6.0) / absf(b.speed)
	# The gap: across from where the Lead Rat is along it, but never just there.
	var here: Vector3 = lead.global_position - ring_at
	b.gap = clampf(here.x * d.x + here.z * d.z + dice.randf_range(-9.0, 9.0), -ring_r + 4.0, ring_r - 4.0)
	for k in 2:
		var p := light.open_holy(Light.LANE, ring_at, d, Vector2(1, b.half), 4)
		p.stare(lead.global_position)
		b.patches.append(p)
	_put_beam(b)
	beams += 1


func _put_beam(b: Blow) -> void:
	var d := _dir(b.angle)
	var n := Vector3(-d.z, 0, d.x)
	var mid := b.at + n * b.swept
	var g := 3.3 * MARK
	(b.patches[0] as Light.Patch).put(mid - d * REACH, d, Vector2(REACH + b.gap - g, b.half))
	(b.patches[1] as Light.Patch).put(mid + d * (b.gap + g), d, Vector2(REACH - b.gap - g, b.half))


func _in_lens(lx: float, ly: float, a: float, h: float, m: float) -> bool:
	var u := lx / (a + m)
	if absf(u) >= 1.0:
		return false
	var bow := 1.0 - u * u
	return ly < h * bow * 0.92 + m and ly > -0.70 * h * bow - m


func _in_eye(e: Array, p: Vector3, m: float) -> bool:
	var d := _dir(float(e[6]))
	var off: Vector3 = p - (e[0] as Vector3)
	return _in_lens(off.x * d.x + off.z * d.z, -(off.x * -d.z + off.z * d.x), float(e[2]), float(e[3]), m)


## Whether `p` stands on one of the field's eyes (shaders/church/light.gdshader, EYES).
func _in_field(b: Blow, p: Vector3, m: float) -> bool:
	var d := _dir(b.angle)
	var off := p - b.at
	var qx := off.x * d.x + off.z * d.z
	var qy := off.x * -d.z + off.z * d.x
	var j := floorf(qy / b.cell.y + 0.5)
	if j >= b.rows.x and j <= b.rows.y:
		return false
	var shift := fposmod(j, 2.0) * 0.5 * b.cell.x
	var i := floorf((qx - shift) / b.cell.x + 0.5)
	var cc := Vector2(i * b.cell.x + shift, j * b.cell.y)
	if cc.length() >= (ring_r + 2.0) * MARK:
		return false
	var size := 0.86 + 0.07 * fposmod(i * 7.0 + j * 13.0, 4.0)
	return _in_lens(qx - cc.x, -(qy - cc.y), b.eye.x * size, b.eye.y * size, m)


## Whether `p` is in what `b` burns, `ahead` seconds from now: a moving blow counts
## all it will cross meanwhile (for the warnings on the ground and for the bot).
func _hits(b: Blow, p: Vector3, ahead := 0.0) -> bool:
	if b.arcs:
		return b.arcs.hits(p, ahead)
	var off := p - b.at
	off.y = 0.0
	var r := off.length()
	match b.kind:
		"seal":
			return r <= SEAL_RADIUS
		"sweep":
			if r < ARM_HOLE or r > REACH:
				return false
			var a := atan2(off.z, off.x)
			if not b.live():
				return absf(angle_difference(b.angle, a)) < b.half + 0.08
			var from := b.angle + b.flank * b.half * (2.0 * (b.was if ahead < 0.0 else b.swept) - 1.0)
			var later := b.swept if ahead < 0.0 else clampf(b.swept + ahead / b.burn, 0.0, 1.0)
			var to := b.angle + b.flank * b.half * (2.0 * later - 1.0)
			return absf(angle_difference((from + to) * 0.5, a)) < absf(to - from) * 0.5 + asin(1.4 * MARK / r)
		"close":
			return absf(absf(off.x) - 2.0 * ring_r / 3.0) <= b.half and absf(off.z) <= ring_r * MARK
		"cleave":
			return absf(off.x) <= b.half and absf(off.z) <= REACH
		"lanes":
			var d := _dir(b.angle)
			var across := off.x * -d.z + off.z * d.x
			for o: float in b.offsets:
				if absf(across - o) < b.half and absf(off.dot(d)) <= REACH:
					return true
			return false
		"cross":
			# Struck, it takes only where the feathers drive in now: behind them they
			# stand in the street and burn nothing.
			if b.live() and ahead <= 0.0 and (r > b.reach + MARK or r < b.was - MARK):
				return false
			var d := _dir(b.angle)
			var u := absf(off.x * d.x + off.z * d.z)
			var v := absf(off.x * -d.z + off.z * d.x)
			return (v < b.half and u <= REACH) or (u < b.half and v <= REACH)
		"wheel", "blaze":
			if r < (ARM_HOLE if b.kind == "wheel" else 1.2 * MARK) or r > REACH:
				return false
			var a := atan2(off.z, off.x)
			var step_a := TAU / b.count
			var reach := maxf(ahead, 0.0) if b.live() else maxf(0.0, ahead - b.until())
			var turn := b.angle + b.spin * reach * 0.5
			var near := absf(fposmod(a - turn + step_a * 0.5, step_a) - step_a * 0.5)
			return near < b.half + absf(b.spin) * reach * 0.5 + (0.9 / maxf(r, 1.0) if ahead > 0.0 else 0.0)
		"judge":
			for s: Vector4 in b.shelters:
				var x := (p.x - s.x) / s.z
				var z := (p.z - s.y) / s.w
				if x * x + z * z < 1.0:
					return false
			return true
		"beam":
			var d := _dir(b.angle)
			var n := Vector3(-d.z, 0, d.x)
			var u := off.x * d.x + off.z * d.z
			var v := off.x * n.x + off.z * n.z
			var s1 := b.swept + b.speed * maxf(ahead, 0.0) * (1.0 if b.live() else maxf(0.0, ahead - b.until()) / maxf(ahead, 0.01))
			if v < minf(b.swept, s1) - b.half or v > maxf(b.swept, s1) + b.half:
				return false
			return absf(u - b.gap) > 3.3 * MARK and absf(u) <= REACH
		"toll":
			var a := atan2(off.z, off.x)
			if absf(angle_difference(b.gap, a)) < 0.40:
				return false
			var run := maxf(ahead, 0.0) if b.live() else maxf(0.0, ahead - b.until())
			var r1 := b.swept + b.speed * run
			return r > b.swept - b.half and r < r1 + b.half
		"eyes":
			for e: Array in b.eyes:
				if int(e[5]) == 2 or float(e[1]) - b.t > maxf(ahead, 0.0) + 0.01:
					continue
				if _in_eye(e, p, 0.0 if ahead <= 0.0 else 0.6):
					return true
			return false
		"field":
			if b.until() > maxf(ahead, 0.0) + 0.01:
				return false
			return _in_field(b, p, 0.0 if ahead <= 0.0 else 0.6)
		"fly":
			for f: Array in b.fly:
				if f[6]:
					continue
				var d: Vector3 = f[1]
				var o: Vector3 = p - (f[0] as Vector3)
				var u := o.x * d.x + o.z * d.z
				if u < float(f[5]) or u > float(f[2]):
					continue
				if absf(o.x * -d.z + o.z * d.x) > QUILL_HALF + (0.35 if ahead > 0.0 else 0.0):
					continue
				var wait := maxf(0.0, b.warn + float(f[7]) - b.t)
				if wait <= ahead and u <= float(f[3]) + (ahead - wait) * b.speed:
					return true
			return false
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
	if b.arcs:
		b.arcs.advance(b.t)
		if b.live() and not b.struck:
			b.struck = true
			b.before = colony_size()
		if b.live() and b.t >= b.arcs.next_hit:
			b.arcs.next_hit = b.t + 0.05
			_sear(b, b.arcs.hits)
		if b.t >= b.warn + b.burn:
			_end_blow(b)
		return
	if b.kind in ["wheel", "judge", "beam", "eyes", "field"]:
		var eyed := b.kind in ["wheel", "judge", "beam"]
		for p: Light.Patch in b.patches:
			p.stare(lead.global_position, eyed)
	if b.kind == "eyes":
		_step_eyes(b, delta)
		return
	if not b.live():
		var f := b.t / maxf(b.warn, 0.01)
		for p: Light.Patch in b.patches:
			p.warn(f)
		match b.kind:
			"judge":
				(b.patches[0] as Light.Patch).cover(crowd.view)
		return
	if not b.struck:
		_land(b)
	var into := b.t - b.warn
	match b.kind:
		"sweep":
			b.was = b.swept
			b.swept = clampf(into / b.burn, 0.0, 1.0)
			var a := b.angle + b.flank * b.half * (2.0 * b.swept - 1.0)
			(b.patches[1] as Light.Patch).put(b.at + _dir(a) * ARM_HOLE, _dir(a), Vector2(REACH - ARM_HOLE, 1.4 * MARK))
			var rest := b.half * (1.0 - b.swept)
			(b.patches[0] as Light.Patch).put(b.at, _dir(a + b.flank * rest), Vector2(REACH, maxf(0.02, rest)))
			# Only what the blade crosses (it throws nobody: under its arm stays safe).
			var crossed := func(p: Vector3) -> bool: return _hits(b, p, -1.0)
			b.taken += _burn(b, crossed)
			if fmod(clock, 0.05) < delta:
				church.bits.spear(b.at + _dir(a) * dice.randf_range(5, 16), a + b.flank * 1.2, 3.0, 0.2)
		"wheel", "blaze":
			if b.kind == "wheel" and into > b.burn * 0.5 and not b.has_meta(&"turned"):
				b.set_meta(&"turned", true)
				b.spin = -b.spin
			b.angle += b.spin * delta
			(b.patches[0] as Light.Patch).put(b.at, _dir(b.angle))
		"beam":
			b.swept += b.speed * delta
			_put_beam(b)
		"toll":
			b.swept += b.speed * delta
			(b.patches[0] as Light.Patch).put(b.at, Vector3.RIGHT, Vector2(b.swept, b.half))
		"judge":
			(b.patches[0] as Light.Patch).cover(crowd.view)
		"cross":
			b.was = b.reach
			b.reach += b.speed * delta
		"fly":
			_step_fly(b, delta, into)
	if b.kind != "sweep" and b.kind != "fly":
		b.sear_left -= delta
		if b.sear_left <= 0.0:
			# A cross strikes where its feathers are driving in now, every step.
			b.sear_left = 0.0 if b.kind == "cross" else 0.05 if b.kind == "toll" else 0.1
			var inside := func(p: Vector3) -> bool: return _hits(b, p, 0.0)
			_sear(b, inside)
	if into >= b.burn:
		_end_blow(b)


func _sear(b: Blow, inside: Callable) -> void:
	b.taken += _burn(b, inside, 1.1 if b.kind in ["wheel", "cleave"] else 0.9)
	bless(inside, 10.0, 8)


## Each eye opens in its turn, burns, and shuts.
func _step_eyes(b: Blow, delta: float) -> void:
	var nearest := Vector3.INF
	for e: Array in b.eyes:
		var p: Light.Patch = e[4]
		match int(e[5]):
			0:
				if b.t >= float(e[1]):
					e[5] = 1
					p.burn()
					game.squares.fell(game, func(q: Vector3) -> bool: return _in_eye(e, q, 0.0), e[0], float(e[2]))
					if lead.global_position.distance_squared_to(e[0]) < lead.global_position.distance_squared_to(nearest):
						nearest = e[0]
					if crowd.in_sight(e[0], 2.0) and dice.randf() < 0.5:
						church.bits.spear((e[0] as Vector3) + Vector3(0, 0.3, 0), dice.randf() * TAU, 4.0, 0.25)
				else:
					p.warn(b.t / maxf(float(e[1]), 0.01))
			1:
				if b.t >= float(e[1]) + EYE_BURN:
					e[5] = 2
					p.close()
	if nearest.is_finite() and not b.struck:
		b.struck = true
		b.before = colony_size()
		impact(nearest, 0.45)
	if b.struck:
		b.sear_left -= delta
		if b.sear_left <= 0.0:
			b.sear_left = 0.1
			var inside := func(q: Vector3) -> bool:
				for e: Array in b.eyes:
					if int(e[5]) == 1 and _in_eye(e, q, 0.0):
						return true
				return false
			_sear(b, inside)
	if b.t >= b.warn + b.burn:
		_end_blow(b)


## Feathers in flight: each leaves when its turn comes, cuts a streak along its line,
## and is gone off the page, or into the wing it was called back to.
func _step_fly(b: Blow, delta: float, into: float) -> void:
	var cuts: Array = []
	for f: Array in b.fly:
		if f[6] or into < float(f[7]):
			continue
		var p: Light.Patch = f[4]
		var d: Vector3 = f[1]
		if not f[11]:
			f[11] = true
			if p:
				p.burn()
		var previous := float(f[3])
		f[3] = minf(float(f[2]), previous + b.speed * delta)
		var start := -(float(f[2]) + HOLE) * (MARK - 1.0) if f[8] else 0.0
		f[5] = maxf(start, minf(previous, float(f[3]) - 9.0 * MARK))
		if p:
			p.put((f[0] as Vector3) + d * float(f[5]), d, Vector2(float(f[3]) - float(f[5]), QUILL_HALF))
		var origin: Vector3 = f[0]
		game.squares.lane(game, origin + d * float(f[5]), origin + d * float(f[3]), QUILL_HALF)
		cuts.append([origin, d, f[5], f[3]])
		if float(f[3]) >= float(f[2]):
			f[6] = true
			if p:
				p.close()
			if f[8]:
				church.bits.toss("feather", (f[0] as Vector3) + d * float(f[2]) + Vector3(0, 1.0, 0), Vector3(0, 8.0, 0), 0.7, 1.2, 0.0, 0.0)
	if cuts.is_empty():
		return
	var inside := func(q: Vector3) -> bool:
		for c: Array in cuts:
			var o: Vector3 = q - (c[0] as Vector3)
			var d: Vector3 = c[1]
			var u := o.x * d.x + o.z * d.z
			if u >= float(c[2]) and u <= float(c[3]) and absf(o.x * -d.z + o.z * d.x) < QUILL_HALF:
				return true
		return false
	b.taken += _burn(b, inside, 0.6)


## The moment it falls.
func _land(b: Blow) -> void:
	b.struck = true
	b.before = colony_size()
	match b.kind:
		"fly":
			impact(b.fly[0][0] if b.name == "recall" else b.at, 0.3)
			return
		"sweep":
			for p: Light.Patch in b.patches:
				p.burn()
			var edge := _dir(b.angle - b.flank * b.half)
			var blade := light.open_holy(Light.LANE, b.at + edge * ARM_HOLE, edge, Vector2(REACH - ARM_HOLE, 1.4 * MARK), 4)
			blade.burn()
			b.patches.append(blade)
			impact(b.at, 0.5)
			return
		"lanes":
			_flash(b)
			impact(b.at, 0.35)
			var d := _dir(b.angle)
			var n := Vector3(-d.z, 0, d.x)
			for o: float in b.offsets:
				# The feathers that drove it in stand along the middle of each lane.
				for k in range(-8, 9):
					var at := b.at + n * o + d * (k * 3.6 + dice.randf_range(-0.5, 0.5))
					if not _inside_ring(at, 0.5) or colony.nav.is_blocked_xy(at.x, at.z) or quills.size() >= QUILLS_MOST:
						continue
					quills.append([at, dice.randf_range(-0.5, 0.5), dice.randf_range(-0.2, 0.2), dice.randf_range(0.9, 1.2), clock + 0.03 * (k + 8), b.group])
			return
		"cross", "cleave":
			var cleave := b.kind == "cleave"
			if cleave:
				(b.patches[0] as Light.Patch).burn()
			else:
				_flash(b)
			b.reach = 0.0
			var d := _dir(b.angle)
			for k in range(0, 4, 2 if cleave else 1):
				var way := d.rotated(Vector3.UP, k * PI * 0.5)
				var side := Vector3(-way.z, 0, way.x)
				if not cleave:
					for j in 3:
						colony.knockback_rats_in_circle(b.at + way * (2.5 + 4.0 * j), 2.2, 7.0, false, 0.0)
				var r := 1.2
				while r < ring_r * 2.0 + 24.0 and quills.size() < QUILLS_MOST:
					var at := b.at + way * r + side * dice.randf_range(-0.5, 0.5) * b.half
					if not colony.nav.is_blocked_xy(at.x, at.z):
						quills.append([at, dice.randf_range(-0.6, 0.6), dice.randf_range(-0.22, 0.22), dice.randf_range(1.05, 1.45), clock + r / b.speed, b.group])
					r += dice.randf_range(1.9, 2.7)
			if crowd.in_sight(b.at, 0.0):
				InkEffects.mark(get_tree(), &"crack", b.at, b.angle, 4.0, 20.0)
			impact(b.at, 1.0)
			return
	for p: Light.Patch in b.patches:
		p.burn()
	match b.kind:
		"close":
			var off := lead.global_position - b.at
			var side := 1.0 if off.x >= 0.0 else -1.0
			impact(b.at + Vector3(side * maxf(ring_r / 6.0, absf(off.x)), 0.0, off.z), 0.7)
		"judge":
			if UiKit.reduce_motion() or Settings.effects_level == 0:
				(b.patches[0] as Light.Patch).warn(1.0)
			impact(b.at, 1.0)
		"field":
			impact(b.at, 0.8)
		"toll":
			var origin: Vector3 = b.shade.global_position
			var h := Holy.new(light, "arcs", origin, lead.global_position - origin)
			var waves := _blow("arcs", "arcs", h.warn, h.burn)
			waves.arcs = h
			waves.patches = h.patches
			waves.shade = b.shade
			waves.at = h.at
			impact(b.at, 0.6)
		"beam", "wheel", "blaze", "seal":
			impact(b.at, 0.3)


## The light where feathers drive in: a flash, gone at once, and the feathers stay.
func _flash(b: Blow) -> void:
	for p: Light.Patch in b.patches:
		p.burn()
		get_tree().create_timer(0.14, false).timeout.connect(p.close)


func _end_blow(b: Blow) -> void:
	if b.done:
		return
	b.done = true
	for p: Light.Patch in b.patches:
		p.close()
	var costs: Dictionary = rec.costs
	var row: Array = costs.get(b.name, [0, 0, 0])
	costs[b.name] = [int(row[0]) + 1, int(row[1]) + b.taken, int(row[2]) + b.before]
	rec.taken = int(rec.taken) + b.taken


## The ground round the Lead Rat that something is about to take, as plain danger
## circles: the Colony steps out of them by itself, and the dev bot reads them. When
## the Colony trails behind a running Lead Rat, round its middle too.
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
			var p := here + Vector3(x * cell, 0, z * cell)
			for b in blows:
				var soon := b.until() if not b.live() else 0.3
				# The Colony steps out of what is coming only after its Lead Rat: where
				# the Lead Rat stands in it, they crowd round it there.
				if soon < 1.4 and _hits(b, p, soon + 0.2) and not _hits(b, lead_at, soon + 0.2):
					danger(p, 1.9, maxf(0.05, soon), false)
					break


func hush() -> void:
	_seals_left = 0
	shrug.cancel()
	for b in blows:
		for p: Light.Patch in b.patches:
			p.close()
	blows.clear()
	recalls.clear()
	if land_patch:
		land_patch.close()
		land_patch = null


## For the street study's picture (street_study.gd): its cross, struck at once and
## the feathers all in.
func _aim_strike() -> void:
	_cast_cross(false)


func _strike() -> void:
	for b in blows:
		if b.kind == "cross" and not b.struck:
			b.t = b.warn
			_land(b)
			b.reach = REACH
	for q in quills:
		q[4] = minf(float(q[4]), clock - 0.4)


func burns(p: Vector3) -> bool:
	for b in blows:
		if b.live() and _hits(b, p, 0.0):
			return true
	return false


# ------------------------------------------------------------------ open
func _open(time: float) -> void:
	state = OPEN
	left = time
	openings += 1
	eyes = 0.0
	want_hover = 0.5
	body = "kneel0"
	# Thrown down: a wing laid along the street, the other broken, the small ones
	# over its back and flat in the dirt.
	want_wide = "fallen"
	want_upper = "fallen"
	want_lower = "fallen"
	sword_out = false
	var free: Vector2 = colony.nav.resolve_xy(Vector2(position.x, position.z))
	base_at = Vector3(free.x, 0, free.y)
	position = base_at
	shake(0.5)


func _rise() -> void:
	for k in 14:
		church.bits.spear(base_at + Vector3(0, 0.4, 0), TAU * k / 14, 5.5, 0.3)
	shake(0.4)
	_rest(0.8)


func raid_open() -> bool:
	return state == OPEN and not shrug.active


func raid_meter() -> InfectionComponent:
	return heart.infection


## Its Ward closes (a lull) or opens again (the next phase).
func raid_pose(warded: bool) -> void:
	if over:
		return
	if warded:
		_begin_lull()
	else:
		_end_lull()


func raid_resume() -> void:
	pass


# ------------------------------------------------------------------ the lulls
## It rises out of reach, and the pilgrims and the penitents run across the ring.
func _begin_lull() -> void:
	hush()
	for q in quills:
		if crowd.in_sight(q[0], 1.0) and dice.randf() < 0.3:
			church.bits.toss("feather", (q[0] as Vector3) + Vector3(0, 1.2, 0), Vector3(0, 9.0, 0), 0.6, 2.0, 0.0, 0.0)
	quills.clear()
	var rows: Array = rec.phases
	if rows.size():
		rows[-1][2] = snappedf(_now(), 0.1)
	state = LULL
	left = lull_time
	landing = Vector3.INF
	want_hover = 15.0
	eyes = 0.0
	body = "call"
	want_wide = "fold"
	want_upper = "veil"
	want_lower = "veil"
	# It shakes them off as it rises, but not apart: the pilgrims are coming.
	colony.knockback_rats_in_circle(base_at, 5.0, 6.0, false, 0.0)
	shake(0.8)
	_feathers_off(22)
	var ring := light.open_holy(Light.RING, base_at, Vector3.RIGHT, Vector2(1, 0.7) * MARK, 4)
	ring.gaps(0, [])
	ring.burn()
	var from := base_at
	var tw := create_tween()
	tw.tween_method(func(r: float) -> void: ring.put(from, Vector3.RIGHT, Vector2(r, 0.7) * MARK), 1.0, ring_r, 0.9)
	tw.tween_callback(ring.close)
	_send_pilgrims()
	# [phase, from, to, pilgrims sent, eaten, the Colony when it began]
	(rec.lulls as Array).append([phase + 1, snappedf(_now(), 0.1), -1.0, lull_heads, 0, colony_size()])


func _send_pilgrims() -> void:
	lull_bands.clear()
	lull_heads = 0
	lull_eaten = 0
	var each := 12 + 4 * phase + 2 * pilgrimage
	var here: Vector3 = lead.global_position
	here.y = 0.0
	var ways := _pilgrim_ways(here)
	for k in 2:
		# Pilgrims both ways: they come in over the ring, run through the Colony on
		# either side of its middle, and out across the ring (_lull() steers them).
		var kind := "pilgrims"
		var u: Vector3 = ways[k]
		var from := here + u * _to_ring_edge(here, u, ring_r + 2.5)
		var side := Vector3(-u.z, 0, u.x) * (1.0 if k == 0 else -1.0)
		var past := here + side * PILGRIMS_PASS
		var to := past - u * (2.0 * ring_r + 16.0)
		var band: RefCounted = crowd.new_band(kind)
		band.speed = PILGRIMS_RUN
		band.gain = 1.3
		band.heading = (past - from).normalized()
		band.anchor = from
		band.home = from
		band.route.append(past)
		band.route.append(to)
		band.set_meta(&"lull_side", (1.0 if k == 0 else -1.0))
		band.roused = false
		band.waiting = each
		crowd.bands.append(band)
		var heading: Vector3 = band.heading
		for i in each:
			var cols: int = maxi(1, int(band.columns))
			var slot := Vector2(i % cols - (cols - 1) * 0.5, floorf(i / float(cols)))
			var place := from + Vector3(-heading.z, 0, heading.x) * slot.x * 1.15 - heading * slot.y * 1.3
			var flat: Vector2 = colony.nav.resolve_xy(Vector2(place.x, place.z))
			crowd.recruit(band, Vector3(flat.x, 0, flat.y), slot)
		band.waiting = 0
		lull_bands.append(band)
		lull_heads += each


## Two ways in for a lull's pilgrims, from the Lead Rat towards the ring: where they
## come in about PILGRIMS_FROM from it, through the open street, far apart.
func _pilgrim_ways(here: Vector3) -> Array:
	var scored: Array = []
	for k in 24:
		var a := TAU * k / 24.0 + dice.randf_range(-0.1, 0.1)
		var u := _dir(a)
		var at := here + u * _to_ring_edge(here, u, ring_r + 2.5)
		var off := absf(_to_ring_edge(here, u, ring_r + 2.5) - PILGRIMS_FROM)
		if colony.nav.is_blocked_xy(at.x, at.z):
			off += 30.0
		scored.append([off, a])
	scored.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var first: float = scored[0][1]
	var second := first + PI
	for s: Array in scored:
		if absf(angle_difference(first, float(s[1]))) > deg_to_rad(100.0):
			second = s[1]
			break
	return [_dir(first), _dir(second)]


## How far from `here` along `u` the circle of radius `r` round the ring is.
func _to_ring_edge(here: Vector3, u: Vector3, r: float) -> float:
	var o := here - ring_at
	o.y = 0.0
	var b := o.dot(u)
	return -b + sqrt(maxf(0.0, b * b - (o.length_squared() - r * r)))


func _lull(delta: float) -> void:
	var eaten := 0
	var here: Vector3 = lead.global_position
	here.y = 0.0
	# They run at the Colony where it is gathered round the Lead Rat, else at the Lead
	# Rat, and slow as they come into it, so a Colony that waits for them can eat them.
	var feast := _colony_middle(here)
	if Vector2(feast.x - here.x, feast.z - here.z).length() > 6.0:
		feast = here
	for band: RefCounted in lull_bands:
		eaten += int(band.dead)
		var away: Vector3 = band.anchor - feast
		away.y = 0.0
		band.speed = PILGRIMS_SLOW if away.length() < PILGRIMS_AMONG else PILGRIMS_RUN
		# Until they are on it, they keep running at it.
		if band.route.size() == 2 and away.length() > 3.0:
			var u := away.normalized()
			var side := Vector3(-u.z, 0, u.x) * float(band.get_meta(&"lull_side", 1.0))
			band.route[0] = feast + side * PILGRIMS_PASS
			band.route[1] = feast + side * PILGRIMS_PASS - u * (2.0 * ring_r + 16.0)
	lull_eaten = eaten
	var rows: Array = rec.lulls
	if rows.size():
		rows[-1][4] = lull_eaten
	# High over the ring, out of reach, looking down.
	var over_ring := ring_at.lerp(lead.global_position, 0.4)
	position = position.lerp(over_ring, 1.0 - exp(-0.8 * delta))
	base_at = position
	want_hover = 15.0 + 0.6 * sin(clock * 0.9)
	# It calls them in as it rises, then hangs closed in its Ward, still: a call every
	# other beat, the arms thrown up and down again, read as wings flapping.
	body = "call" if lull_time - left < LULL_CALL else "ward"
	if left < 1.7 and landing == Vector3.INF:
		# Where it will come down is told: out of it.
		var at := _lead_soon(1.7) + _dir(dice.randf() * TAU) * 6.0
		var inside := at - ring_at
		if inside.length() > ring_r - 4.0:
			at = ring_at + inside.normalized() * (ring_r - 4.0)
		var free: Vector2 = colony.nav.resolve_xy(Vector2(at.x, at.z))
		landing = Vector3(free.x, 0, free.y)
		land_patch = light.open_holy(Light.ROUND, landing, Vector3.RIGHT, Vector2(4.6 * MARK, 0), 4)
	if landing != Vector3.INF:
		# Bowed down onto where it lands, as it first came down (DESCEND).
		body = "down"
		position = position.lerp(landing, 1.0 - exp(-4.0 * delta))
		base_at = position
		if land_patch:
			land_patch.warn(1.0 - left / 1.7)
		danger(landing, 4.6 * MARK, maxf(0.05, left), false)
		want_hover = lerpf(15.0, 1.6, clampf(1.0 - left / 1.7, 0.0, 1.0))
	if left <= 0.0:
		position = landing if landing != Vector3.INF else position
		base_at = position
		var at := position
		var hit := func(p: Vector3) -> bool: return Vector2(p.x - at.x, p.z - at.z).length() < 4.6 * MARK
		var down := Blow.new()
		down.name = "landing"
		down.before = colony_size()
		var n := _burn(down, hit)
		var costs: Dictionary = rec.costs
		var row: Array = costs.get("landing", [0, 0, 0])
		costs["landing"] = [int(row[0]) + 1, int(row[1]) + n, int(row[2]) + colony_size() + n]
		colony.knockback_rats_in_circle(at, 7.0, 10.0, false, 0.0)
		shake(0.9)
		if land_patch:
			land_patch.burn()
			var gone := land_patch
			get_tree().create_timer(0.3, false).timeout.connect(gone.close)
			land_patch = null
		if rows.size():
			rows[-1][2] = snappedf(_now(), 0.1)
		raid.lift()


func _end_lull() -> void:
	phase = mini(phase + 1, 3)
	phases_seen.append(phase + 1)
	(rec.phases as Array).append([phase + 1, snappedf(_now(), 0.1), -1.0])
	plan = PLANS[mini(phase, 2)].duplicate()
	want_hover = 1.6
	if phase == 3:
		_begin_last()
		return
	if phase == 2:
		# Its halo breaks.
		halo_broken = 0.0
		state = SHIFT
		left = SHIFT_TIME
		body = "struck0"
		want_wide = "spread"
		want_upper = "open"
		want_lower = "open"
		shake(1.0)
		GameFeel.hitstop(get_tree(), 0.14, 0.08, 2)
		for k in 18:
			church.bits.spear(position + Vector3(0, 6.0, -2.0), TAU * k / 18, 9.0, 0.4)
		return
	# Its landing threw the Colony off: time to gather before the next blow.
	_rest(2.2)


# ------------------------------------------------------------------ the Last Light
## It goes up above the page and calls the Church's dead back: the three beaten
## before it, shades in paper, each doing again what it did.
func _begin_last() -> void:
	state = LAST
	left = INF
	want_hover = 11.0
	body = "call"
	want_wide = "high"
	want_upper = "open"
	want_lower = "open"
	eyes = 1.0
	# Out of the swarm's reach now: only the shades are.
	if heart.is_in_group("townsfolk"):
		heart.remove_from_group("townsfolk")
	next_beam = 3.0
	var around := _lead_angle(ring_at) + PI
	for k in SHADES.size():
		var a := around + (k - 1) * 1.6
		var at := ring_at + _dir(a) * ring_r * 0.6
		var free: Vector2 = colony.nav.resolve_xy(Vector2(at.x, at.z))
		var s := add_soul("shade", SHADE_CAP, "cowl", Vector3(free.x, 0, free.y))
		s.set_meta(&"shade", SHADES[k])
		s.set_meta(&"next", 2.5 + 1.7 * k)
		s.infection.cleanse_rate = 0.6
		s.add_to_group("raid_quarry")
		shades.append(s)
		church.bits.spear(s.global_position + Vector3(0, 0.4, 0), -PI * 0.5, 8.0, 0.5)
	shake(0.8)


func _last(delta: float) -> void:
	var over_ring := ring_at + Vector3(0, 0, -2.0)
	position = position.lerp(over_ring, 1.0 - exp(-0.7 * delta))
	base_at = position
	want_hover = 11.0 + 0.5 * sin(clock * 0.8)
	body = "call" if frame(clock, 0.7, 2) else "raise"
	eyes = 1.0
	next_beam -= delta
	if next_beam <= 0.0:
		_cast_beam()
		next_beam = (6.5 if beams < 3 else 4.6) / haste()
	for i in range(shades.size() - 1, -1, -1):
		if not is_instance_valid(shades[i]):
			shades.remove_at(i)
	for s in shades:
		if s.dead >= 0.0:
			continue
		_step_shade(s, delta)


func _step_shade(s: Soul, delta: float) -> void:
	var kind := String(s.get_meta(&"shade"))
	var here: Vector3 = lead.global_position
	var off := here - s.global_position
	off.y = 0.0
	var keep := 4.0 if kind != "bell" else 6.0
	if off.length() > keep:
		walk(s, s.global_position + off.normalized() * 2.0, 1.7 * haste(), delta)
	else:
		s.moving = false
		s.yaw = lerp_angle(s.yaw, atan2(off.x, off.z), 1.0 - exp(-6.0 * delta))
	var out := s.global_position - ring_at
	out.y = 0.0
	if out.length() > ring_r - 2.0:
		s.global_position = ring_at + out.normalized() * (ring_r - 2.0)
	var next := float(s.get_meta(&"next")) - delta
	if next > 0.0:
		s.set_meta(&"next", next)
		return
	match kind:
		"reliquary":
			# Its blaze: three arms off its shrine, turning.
			var b := _blow("blaze", "blaze", 1.3 / haste(), 2.4)
			b.at = s.global_position
			b.count = 3
			b.half = 0.24 * MARK
			b.angle = atan2(off.z, off.x) + PI / 3.0
			b.spin = 0.4 * (1.0 if dice.randf() < 0.5 else -1.0)
			b.shade = s
			var cone := light.open_holy(Light.CONE, b.at, _dir(b.angle), Vector2(REACH, b.half), 4)
			cone.hole(1.2 * MARK)
			cone.gaps(3, [])
			b.patches.append(cone)
			s.set_meta(&"next", 7.0)
		"inquisitor":
			# A cross through where he stands, and through the Lead Rat's way.
			var b := _blow("shade_cross", "cross", 1.4 / haste(), 0.45)
			b.at = s.global_position
			b.angle = atan2(off.z, off.x)
			b.half = 1.8 * MARK
			b.speed = REACH / 0.2
			b.shade = s
			b.patches.append(light.open_holy(Light.CROSS, b.at, _dir(b.angle), Vector2(REACH, b.half), 4))
			s.set_meta(&"next", 6.0)
		"bell":
			# Its toll: a ring of light that runs out from it over the whole page, one
			# gap in it, towards the Lead Rat's left or right.
			var b := _blow("toll", "toll", 1.25 / haste(), 4.6)
			b.at = s.global_position
			b.half = 1.3 * MARK
			b.speed = 11.0 * MARK
			b.swept = 2.0 * MARK
			b.gap = atan2(off.z, off.x) + (0.9 if dice.randf() < 0.5 else -0.9)
			b.shade = s
			var toll := light.open_holy(Light.RING, b.at, Vector3.RIGHT, Vector2(b.swept, b.half), 4)
			toll.gaps(1, [Vector4(b.gap, 0.40, 0, 0)])
			b.patches.append(toll)
			s.set_meta(&"next", 8.0)


# ------------------------------------------------------------------ for the bot
func bait() -> Vector3:
	var here: Vector3 = lead.global_position
	var goal := base_at
	match state:
		DESCEND, DIE:
			return here
		LULL:
			# They run at the Colony: it waits for them, and goes into them only when
			# they are close, so it comes along whole instead of strung out behind it.
			goal = here
			var least := 8.0
			for p in crowd.people:
				if lull_bands.has(p.band) and p.position.distance_to(ring_at) < ring_r - 1.0:
					var d: float = p.position.distance_to(here)
					if d < least:
						least = d
						goal = p.position
		LAST:
			goal = here
			var least := INF
			for s in shades:
				if is_instance_valid(s) and s.dead < 0.0 and s.global_position.distance_to(here) < least:
					least = s.global_position.distance_to(here)
					goal = s.global_position
	dodging = false
	if naive:
		return goal
	var soon := false
	for b in blows:
		soon = soon or b.until() <= BOT_SEES
	if not soon and not _threatened(goal):
		# Nothing coming: straight at it, as a player would.
		_refuge = Vector3.INF
		return goal
	# Something is told: the Colony is kept with the Lead Rat, not let loose to hunt,
	# unless what it would hunt and the way to it are clear (see _hold_surge()).
	dodging = true
	# A player leads the whole Colony out, not only the Lead Rat. When something is
	# told he picks once: the nearest place where his Colony, as far as it can follow
	# him before it falls, would stand clear; he goes and waits there, and only
	# thinks again when something new is told or his place is no longer safe. A long
	# run strings the Colony out across what is coming.
	var told := 0
	var soonest := INF
	for b in blows:
		told += b.get_instance_id() % 100003
		soonest = minf(soonest, b.until())
	var mid := _colony_middle(here)
	var flock := _colony_sample(mid)
	var follows := maxf(0.0, soonest * COLONY_PACE - 0.3)
	if _refuge != Vector3.INF and not _threatened(_refuge):
		# Something new told that does not reach the Colony where it waits: it stays.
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
		# Where the Lead Rat itself would be struck is the last choice, not none: with
		# the Last Light's blows over each other there may be nowhere quite clear.
		var score := c.distance_to(here) + c.distance_to(goal) * 0.1 + 30.0 * _flock_hit(c, mid, flock, follows)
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


## Whether the dev bot holds its surge: while it is still on its way to its refuge,
## or where the surge would send the Colony (at the Archangel, or a shade) or the
## way there is about to be struck.
func _hold_surge(here: Vector3, goal: Vector3) -> bool:
	if here.distance_to(_refuge) > 2.5:
		return true
	var prey := goal if state == LAST else base_at
	return _threatened(prey) or _threatened(here.lerp(prey, 0.5)) or burns(here.lerp(prey, 0.5))


## What share of the Colony something told would take if the Lead Rat went to `c`
## (for the bot): each rat closes on it, gathering, but goes no further than
## `follows` before the blow, so a long run leaves the Colony strung out behind; and
## a run across something burning now loses whoever crosses it.
func _flock_hit(c: Vector3, mid: Vector3, flock: Array[Vector3], follows: float) -> float:
	if flock.is_empty():
		return 0.0
	var n := 0
	for o in flock:
		var now := mid + o
		var to := now.move_toward(c + o * 0.6, follows)
		if _threatened(to) or burns(now.lerp(to, 0.33)) or burns(now.lerp(to, 0.67)):
			n += 1
	return n / float(flock.size())


## Up to sixteen of the Colony's rats, as where they stand from its middle.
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


## Where the middle of the Colony's adults is.
func _colony_middle(here: Vector3) -> Vector3:
	if colony.sim == null:
		return here
	var ps: PackedVector3Array = colony.sim.rat_positions(false)
	if ps.is_empty():
		return here
	var mid := Vector3.ZERO
	for p in ps:
		mid += p
	mid /= ps.size()
	mid.y = 0.0
	return mid


func _candidates(here: Vector3, goal: Vector3) -> Array[Vector3]:
	var out: Array[Vector3] = [here, goal]
	for r: float in [1.5, 2.5, 4.0, 5.5, 7.5, 10.0, 13.0]:
		for k in 12:
			out.append(here + _dir(TAU * k / 12 + r * 0.3) * r)
	for k in 8:
		out.append(goal + _dir(TAU * k / 8) * 2.5)
	out.append(base_at + (here - base_at).normalized() * 2.0)
	for b in blows:
		match b.kind:
			"judge":
				for s: Vector4 in b.shelters:
					out.append(Vector3(s.x, 0, s.y))
			"field":
				var d := _dir(b.angle)
				var n := Vector3(-d.z, 0, d.x)
				for k in range(-4, 5):
					out.append(b.at + n * (b.rows.x + b.rows.y) * 0.5 * b.cell.y + d * k * 4.0)
			"cross":
				# Out along the middles between its arms (and between a star's eight).
				for j in range(1, 16, 2):
					for r: float in [5.0, 8.0, 11.0, 14.0]:
						out.append(b.at + _dir(b.angle + j * PI / 8.0) * r)
			"beam":
				# Its gap passes along one line: the nearest stretch of that line.
				var d := _dir(b.angle)
				var n := Vector3(-d.z, 0, d.x)
				var across := (here - b.at).dot(n)
				for k in range(-2, 3):
					out.append(b.at + d * b.gap + n * (across + k * 2.5))
			"toll":
				# Its gap runs out from the bell: the wedge, as far out as the Lead Rat is.
				var r := maxf(4.0, Vector2(here.x - b.at.x, here.z - b.at.z).length())
				for f: float in [0.6, 1.0, 1.4]:
					out.append(b.at + _dir(b.gap) * r * f)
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
		var ahead := soon + 0.5 if not b.live() else 0.8
		if b.kind in ["toll", "beam", "blaze"]:
			# A front that runs on, or arms that turn: wherever it will be before it ends.
			ahead = soon + maxf(0.0, b.burn - maxf(0.0, b.t - b.warn))
		if _hits(b, p, ahead):
			return true
	return false


# ------------------------------------------------------------------ its death
func lost(s: Soul) -> void:
	if s != heart:
		if shades.has(s):
			_shade_fell(s)
		return
	souls.erase(s)
	hush()
	for shade in shades:
		if is_instance_valid(shade) and shade.dead < 0.0:
			shade.dead = 99.0
	state = DIE
	left = DYING
	fall()
	_drop_ring()
	var rows: Array = rec.phases
	if rows.size() and float(rows[-1][2]) < 0.0:
		rows[-1][2] = snappedf(_now(), 0.1)
	rec.fell = snappedf(_now(), 0.1)
	rec.fight = snappedf(_now() - sealed_at, 0.1) if sealed_at >= 0.0 else -1.0
	rec.colony_at_fall = colony_size()
	_tick = -1.0
	body = "struck0"
	eyes = 0.0
	want_wide = "high"
	want_upper = "open"
	want_lower = "open"
	want_hover = 3.4
	GameFeel.hitstop(get_tree(), 0.5, 0.05, 2)
	shake(1.0)
	_feathers_off(20)


## A shade eaten: what it did comes to nothing, and a share of what is left of the
## Archangel goes with it.
func _shade_fell(s: Soul) -> void:
	for b in blows:
		if b.shade == s and not b.done:
			_end_blow(b)
	(rec.shades as Array).append([String(s.get_meta(&"shade")), snappedf(_now(), 0.1)])
	burst(s.global_position, 4.0, 14, 10)
	var standing := 0
	for other in shades:
		standing += int(is_instance_valid(other) and other.dead < 0.0 and other != s)
	var meter := heart.infection
	if standing == 0:
		meter.apply_direct(maxf(0.5, 100.0 - meter.value))
	else:
		meter.apply_direct((100.0 - meter.value) / float(standing + 1))


func _feathers_off(n: int) -> void:
	for k in n:
		church.bits.toss("feather", position + Vector3(dice.randf_range(-11, 11), dice.randf_range(3, 9), dice.randf_range(-7, 0)), Vector3(dice.randf_range(-4, 4), dice.randf_range(0, 4), dice.randf_range(-1, 2)), dice.randf_range(1.8, 3.4), dice.randf_range(1.2, 3.0), dice.randf_range(-3, 3), 0.12)


## The last flight feathers come away from the tips towards the shoulders.
func _moult() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or DisplayServer.get_name() == "headless":
		return
	var long: float = cam.size * 0.40 / plane.global_basis.y.length()
	for side: float in [-1.0, 1.0]:
		var root := Wings.along(wide, long, clampf(1.0 - shed + dice.randf_range(-0.1, 0.1), 0.0, 1.0))
		var at: Vector3 = plane.to_global(Vector3(side * (0.62 + root.x), _shoulder() + root.y, 0.0))
		church.bits.toss("feather", at, Vector3(side * dice.randf_range(1.4, 3.5), 1.0, 1.8), 3.1, dice.randf_range(2.4, 3.7), side * 0.75, 0.18)


func _die(delta: float) -> void:
	var t := DYING - left
	hover = lerpf(hover, want_hover, 1.0 - exp(-2.0 * delta))
	if t < 0.7:
		body = "struck0" if frame(t, 8.0, 2) else "struck1"
	elif t < 3.3:
		body = "die"
		want_wide = "spread"
		want_upper = "slack"
		shed = clampf((t - 0.7) / 2.3, 0.0, 1.0)
		if fmod(t, 0.08) < delta:
			_moult()
			church.bits.spear(position + Vector3(0, 2.5, -2.0), dice.randf() * TAU, 5.0 + t * 4.0, 0.25)
		if fmod(t, 0.3) < delta:
			shake(0.25 + 0.2 * t)
	elif t < 4.1:
		if patch == null and not UiKit.reduce_motion() and Settings.effects_level > 0:
			# The light breaks out from under it, cut as the street foes' is (light.gd
			# `Patch.cut()`: strokes of bone with the street between them); never a flood.
			patch = light.open_holy(Light.ROUND, position, Vector3.RIGHT, Vector2(3.0 * MARK, 0), 1).cut()
			patch.burn()
			GameFeel.hitstop(get_tree(), 0.3, 0.05, 2)
		if patch:
			# Widening by drawings, out to where the burst's spears will fall.
			patch.put(position, Vector3.RIGHT, Vector2((3.0 + 9.0 * floorf((t - 3.3) * 12.0) / 9.6) * MARK, 0))
	elif not _stood:
		_stood = true
		if patch:
			patch.close()
		patch = null
		burst(position, 9.0, 34, 26)
		crowd.rout(40.0)
		colony.knockback_rats_in_circle(position, 7.0, 9.0, false, 0.0)
		for k in 5:
			InkEffects.mark(get_tree(), &"crack", position + Vector3(cos(k * 1.3), 0, sin(k * 1.3)) * 2.4, k, 8.0, 30.0)
		_feathers_off(40)
	if left <= 0.0 and not done and not game.picker.visible and not game.awakening.playing() and not game.announce.playing():
		done = true
		church.won()


# ------------------------------------------------------------------ for the films
## What a film would call this moment, and how long into it the picture is best.
func film_key() -> Array:
	match state:
		DESCEND:
			return ["seal", 0.9] if _announced else ["landing", 1.6]
		LULL:
			return ["lull%d" % (phase + 1), 4.0]
		DIE:
			return ["fall", 1.2]
		SHIFT:
			return ["halo-breaks", 0.6]
		OPEN:
			return ["p%d-open" % (phase + 1), 1.0]
	var main: Blow = null
	for b in blows:
		if b.shade == null and b.name != "recall" and (main == null or b.live() and not main.live()):
			main = b
	if main == null and blows.size():
		main = blows[0]
	if main:
		var name := main.name if main.shade == null else String(main.shade.get_meta(&"shade")) + "-" + main.kind
		var p := "p%d-%s" % [phase + 1, name] if state != LAST else "last-%s" % name
		if main.live():
			return [p + "-strike", 0.15 if main.burn < 1.0 else 0.6]
		return [p + "-warn", main.warn * 0.7]
	if state == LAST:
		return ["last-light", 2.0]
	return ["p%d-idle" % (phase + 1), 1.5]


# ------------------------------------------------------------------ drawn
func draw() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or plane == null:
		return
	_draw_feathers()
	_draw_seal_pillars()
	_draw_shades()
	if state != LAST:
		_warm_shades()
	var b := cam.global_basis
	# Small on a small page and large on a large one, but never less than huge.
	var size := clampf(cam.size / 56.0, 0.3, 1.5)
	_sink_to_page(cam, size, b)
	# Thrown down as a blow lands, shaking as it holds (seraph.gd drawing): all of it.
	var thrown := (b.x * _jolt.x + b.y * _jolt.y) * size
	var flat := Transform3D(b.scaled_local(Vector3.ONE * size), position + b.y * (hover - _sunk) + b.z * 0.6 + thrown)
	plane.global_transform = flat
	plane.lead_at(lead.global_position)
	light.behind(plane, 0.0 if _stood else 200.0)
	if clock - _tick < TICK and _tick >= 0.0:
		return
	_tick = clock
	_ticks += 1
	var drawn := _drawn()
	_key = drawn[0]
	_jolt = drawn[1]
	plane.start()
	_pose_wings(cam, size)
	_pose_body(flat)
	plane.finish()


## The Seven Seals (beta 4): over each seal a pillar of its light falls, point first, in the
## last of its warning, and lands as it strikes, squashed and driven into the stones; it
## stands while it burns and sinks as it goes. The seals still to come keep their warnings.
const PILLAR := 0.8
const PILLAR_FALL := 0.45


func _draw_seal_pillars() -> void:
	for b in blows:
		if b.kind != "seal" or b.done:
			continue
		var into := b.t - b.warn
		if into < -PILLAR_FALL:
			continue
		var drop := 0.0
		var squash := Vector3.ONE
		if into < 0.0:
			var u := -into / PILLAR_FALL
			drop = u * u * 18.0
		else:
			drop = -0.6 - 3.0 * maxf(0.0, into - 0.1)
			if into < 0.1 and not UiKit.reduce_motion():
				squash = Vector3(1.25, 0.8, 1.25)
		cast.place("seal_pillar", Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis.from_scale(squash * PILLAR * MARK), b.at + Vector3(0.0, drop, 0.0)))


## Its feathers in the street: the ring's, those driven in, those in flight.
func _draw_feathers() -> void:
	for s in stakes:
		var lands: float = s[4]
		var t := clock - lands
		if t < -0.3:
			continue
		var drop := clampf(-t / 0.3, 0.0, 1.0)
		var lean: float = s[2]
		var sink := 0.0
		if ring_falls >= 0.0:
			# Outwards, all of them, and down into the stones.
			var f := clampf(ring_falls / 0.9 - fposmod(float(s[5]), 1.0) * 0.3, 0.0, 1.0)
			lean += f * f * 1.2
			sink = clampf((ring_falls - 1.4) / 1.6, 0.0, 1.0) * 2.8
			if ring_falls > 3.2:
				continue
		var a: float = s[5]
		var tangent := Vector3(-sin(a), 0, cos(a))
		var xf := Transform3D(Basis(tangent, -lean) * Basis(Vector3.UP, float(s[1])) * Basis.from_scale(Vector3.ONE * float(s[3])), (s[0] as Vector3) + Vector3(0, drop * drop * 16.0 - sink, 0))
		cast.place("quill", xf)
	for q in quills:
		var lands: float = q[4]
		var t := clock - lands
		if t < -0.3:
			continue
		var drop := clampf(-t / 0.3, 0.0, 1.0)
		cast.place("quill", Transform3D(Basis(Vector3.RIGHT, float(q[2])) * Basis(Vector3.UP, float(q[1])) * Basis.from_scale(Vector3.ONE * float(q[3])), (q[0] as Vector3) + Vector3(0, drop * drop * 14.0, 0)))
	for b in blows:
		if b.kind != "fly":
			continue
		for f: Array in b.fly:
			if f[6]:
				continue
			var d: Vector3 = f[1]
			var flat := Basis(d.cross(Vector3.UP), d, Vector3.UP)
			if not f[11] or float(f[3]) < 0.0:
				if f[8]:
					# Called: it shivers and leans towards the wing.
					var lean := 0.15 + 0.55 * clampf(b.t / maxf(b.warn, 0.01), 0.0, 1.0) + 0.05 * sin(clock * 40.0)
					cast.place("quill", Transform3D(Basis(d.cross(Vector3.UP).normalized(), -lean) * Basis(Vector3.UP, float(f[9])) * Basis.from_scale(Vector3.ONE * float(f[10])), f[0]))
				else:
					# Held at the wing, fanned, before the throw.
					cast.place("quill", Transform3D(flat * Basis.from_scale(Vector3.ONE * float(f[10])), (f[0] as Vector3) + Vector3(0, 1.6, 0)))
				continue
			var size: float = f[10] * (1.3 if f[8] else 1.0)
			cast.place("quill", Transform3D(flat * Basis.from_scale(Vector3.ONE * size), (f[0] as Vector3) + d * float(f[3]) + Vector3(0, 0.9, 0)))


## The Church's dead, printed in paper inside a heavy ink line, so they hold on the
## lit street (cast.gd ghost()); struck, they go black.
func _draw_shades() -> void:
	for s in shades:
		if not is_instance_valid(s) or s.dead > 1.2:
			continue
		var kind := String(s.get_meta(&"shade"))
		var white := not s.infection.flashing(Run.now_ms())
		var at := s.global_position + Vector3(0, 0.15 * sin(clock * 3.0 + s.t), 0)
		if s.dead >= 0.0:
			if fmod(s.dead, 0.16) > 0.08:
				continue
			at.y -= s.dead * 1.4
		match kind:
			"reliquary":
				var turn := Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, s.yaw)
				_shade_print("shrine2", Transform3D(turn * Basis.from_scale(Vector3.ONE * 1.72), at + Vector3(0, 1.98, 0)), white)
			"inquisitor":
				_shade_print("inq_walk0" if s.moving and frame(clock, 6.0, 2) == 0 else "inq_stand", stand(at, s.yaw, 2.35), white)
			"bell":
				var turn := Basis(Vector3.RIGHT, -0.62) * Basis(Vector3.UP, s.yaw)
				var swing := 0.0
				var pop := Vector3.ONE
				for b in blows:
					if b.shade == s and b.kind == "toll":
						if b.live():
							pop = bell_scale(b.t - b.warn)
						swing = 0.6 * sin(b.t * 9.0)
				_shade_print("bell", Transform3D(turn * Basis(Vector3.RIGHT, floorf(swing * 10.0) / 10.0) * Basis.from_scale(pop * 1.6), at + Vector3(0, 2.6, 0)), white)


const SHADE_KEYS := ["shrine2", "inq_stand", "inq_walk0", "bell"]


func _shade_print(key: String, xf: Transform3D, ghost: bool) -> void:
	cast.place(cast.ghost(key) if ghost else key, xf)


## The shades' heavy prints are cut while it comes down, one a drawing, so the Last
## Light starts without a stall.
func _warm_shades() -> void:
	for key: String in SHADE_KEYS:
		if not cast.holds(key + "/ghost"):
			cast.ghost(key)
			return


## Only the drawing: it hangs so low that the whole head stays on the page. What it
## hits is on the ground and stays there.
func _sink_to_page(cam: Camera3D, size: float, b: Basis) -> void:
	var want := 0.0
	if not (_stood or state == DESCEND and not _announced):
		var top := (position - cam.global_position).dot(b.y) + hover + (Seraph.head_at(body).y + 4.5) * size
		want = clampf(top - cam.size * 0.5, 0.0, 11.0 * size)
	_sunk = lerpf(_sunk, want, 0.18) if absf(want - _sunk) > 0.05 else want


## While an arm strikes its wings are drawn up and back out of the arm's way; a cast's
## gather draws them in (a breath before they open again).
const ARM_KEYS := ["right_g", "left_g", "right", "left", "swing_r", "swing_l", "raise", "down_hit", "curse", "curse_hit"]
const GATHER_KEYS := ["raise_g", "call_g", "curse_g"]
## Calling down (rain, eyes, judgement): the great wings thrown up with its arms, the
## small upper ones opened out of their way, so the call reads from far off as a reach
## up and not as a hover; they come down again with the strike.
const CALL_KEYS := ["call"]


func _pose_wings(cam: Camera3D, size: float) -> void:
	var quick := 0.5 if state in [SWEEP, STRIKE, SHIFT] or state == DESCEND and _announced else 0.24
	if state == JUDGE and _cast_body == "close":
		quick = 1.0
	var to := want_wide
	var low_to := want_lower
	var up_to := want_upper
	if _cast_body not in ["", "close"] and state in [SWEEP_WARN, SWEEP, STRIKE_WARN, STRIKE, RAIN, WHEEL_WARN, WHEEL, JUDGE_WARN, JUDGE]:
		if _key in ARM_KEYS:
			# Out of the arm's way: the great wings hauled up, the low ones behind him.
			to = "lift"
			low_to = "open"
		elif _key in CALL_KEYS:
			to = "lift"
			up_to = "open"
		elif _key in GATHER_KEYS:
			to = "fold"
	wide = Wings.towards(wide, Wings.WIDE[to], quick)
	wide_left = Wings.towards(wide_left, Wings.WIDE.get(to + "_l", Wings.WIDE[to]), quick)
	upper = Wings.towards(upper, Wings.UPPER[up_to], 0.3)
	lower = Wings.towards(lower, Wings.LOWER[low_to], 0.3)
	if _stood:
		return
	var shoulder := Vector2(0.62, _shoulder())
	# As far out as the page is high, whatever its width: the tips well inside it.
	var long := cam.size / size * 0.40
	for f: float in [-1.0, 1.0]:
		var n := 3 + int(f)
		var arm: Array = wide if f > 0.0 else wide_left
		Wings.mass(plane, shoulder + Vector2(0.0, 0.2), f, long, arm, -2.5, _ticks, shed, n)
		Wings.mass(plane, shoulder + Vector2(-0.1, 0.4), f, 6.4, upper, -1.95, _ticks, shed, n + 8, true)
		var under := low_to == "veil"
		Wings.mass(plane, Vector2(0.95 if under else 0.45, _shoulder() - 2.0), f, 5.6, lower, 1.3 if under else -1.95, _ticks, shed, n + 18, true)
		_eyes_of(Wings.mass_eyes(shoulder + Vector2(0.0, 0.2), f, long, arm, _ticks, n), -2.0, n)


func _eyes_of(all: Array, z: float, n: int) -> void:
	for i in all.size():
		_eye(Vector3(all[i][0].x, all[i][0].y, z + 0.02 * i), all[i][1], n * 5 + i * 3, all[i][2])


## They open one after another, blink by themselves, are all on the Lead Rat, and shut
## together when a bite goes in.
func _eye(at: Vector3, r: float, n: int, turn := 0.0) -> void:
	if shed > 0.3 + 0.1 * (n % 5):
		return
	var wide_open := state in [WHEEL, JUDGE, WHEEL_WARN, JUDGE_WARN, LAST]
	var open := eyes > (n % 8) / 8.0 and not (_struck > 0.0 and state == OPEN) and (n * 7 + _ticks / 2) % 29 != 0
	var basis := Basis(Vector3.BACK, turn)
	plane.place("eye0" if not open else "eye2" if wide_open else "eye1", Transform3D(basis * Basis.from_scale(Vector3(r, r, 1)), at))
	if not open:
		return
	var to: Vector3 = plane.to_local(lead.global_position) - at
	var look := Vector2(to.x, to.y).normalized()
	var iris := r * (0.40 if not wide_open else 0.50)
	plane.place("iris", Transform3D(Basis.from_scale(Vector3(iris, iris, 1)), at + Vector3(look.x * r * 0.34, look.y * r * 0.14, 0.12)))


func _shoulder() -> float:
	return 5.4 if not body.begins_with("kneel") else 3.4


func _pose_body(flat: Transform3D) -> void:
	if _stood:
		_draw_relics(flat)
		return
	var key := _key
	if state == OPEN:
		key = "kneel0" if frame(clock, 1.5, 2) else "kneel1"
		if _struck > 0.0 and _ticks % 5 < 2 and not UiKit.reduce_motion():
			key = "kneel1"
	elif state == SHIFT:
		key = "struck0" if frame(clock, 6.0, 2) else "struck1"
		if left < SHIFT_TIME * 0.4:
			key = "call"
	plane.place("angel_" + key, Transform3D(Basis.IDENTITY, Vector3(0, 0, 0)))
	_draw_mask(key)
	var head := Seraph.head_at(key) + Vector3(0, 0.1, -2.0)
	if halo_broken < 0.0:
		var turn := floorf(clock * 6.0) * (0.16 if state in [WHEEL, WHEEL_WARN] else 0.045)
		plane.place("halo", Transform3D(Basis(Vector3.BACK, turn) * Basis.from_scale(Vector3(HALO, HALO, 1.0)), head))
		for k in 3:
			var d := Vector2.from_angle(turn + PI * 0.5 + TAU * k / 3 + 0.3 * k)
			_eye(head + Vector3(d.x, d.y, 0.0) * HALO * 0.87 + Vector3(0, 0, 0.2), 0.66 - 0.08 * k, k * 3 + 2, d.angle() + PI * 0.5)
		# The wheel in the wheel.
		for f: float in [-1.0, 1.0]:
			plane.place("hoop", Transform3D(Basis(Vector3.BACK, f * 0.42 + 0.06 * sin(floorf(clock * 6.0) * 0.4)) * Basis.from_scale(Vector3(6.2, 1.5 + 0.5 * sin(floorf(clock * 6.0) * 0.22 + f), 1.0)), head + Vector3(0, -0.4, -0.5 - 0.2 * f)))
	else:
		_draw_halves(head)
	_draw_sword(flat)


## Lids down while it waits and judges; it looks while nothing gets in; and when it
## is down among the rats the face has slipped.
func _draw_mask(key: String) -> void:
	var kind := 1 if eyes > 0.4 else 0
	if key in ["kneel0", "kneel1", "struck0", "struck1", "die"]:
		kind = 2
	elif state in [DESCEND, JUDGE, JUDGE_WARN, LULL]:
		kind = 0
	var askew := 0.0
	var at := Seraph.head_at(key)
	if kind == 2:
		askew = 0.14 if _ticks % 4 < 2 else 0.22
	elif Seraph.POSES.has(key) and absf(float(Seraph.POSES[key].get("lean", 0.0))) > 0.18:
		# Its face goes with the lean.
		askew = -0.14 if float(Seraph.POSES[key]["lean"]) > 0.0 else 0.14
	if state == DIE:
		# It comes off, and falls.
		var t := floorf(clampf(DYING - left - 1.2, 0.0, 2.0) * 12.0) / 12.0
		at += Vector3(0.5 * t, -2.6 * t * t, 0.6)
		askew += 1.1 * t
	if phase >= 2 and state != DIE:
		# What was under it all the time.
		var wide_open := state in [SWEEP, STRIKE, JUDGE, WHEEL, SHIFT, LAST] or _ticks % 14 < 3
		plane.place("maw1" if wide_open else "maw0", Transform3D(Basis.from_scale(Vector3(1.35, 1.35, 1)), at + Vector3(0, -1.55, -0.3)))
		at += Vector3(0.10, 0.50, 0.1)
		askew += 0.09
	plane.place("mask%d" % kind, Transform3D(Basis(Vector3.BACK, askew) * Basis.from_scale(Vector3.ONE * 1.5), at))


func _draw_halves(head: Vector3) -> void:
	for f: float in [-1.0, 1.0]:
		var t := floorf(minf(halo_broken, 3.0) * 12.0) / 12.0
		if halo_broken > 3.0:
			# One half stays, askew, behind its head.
			if f > 0.0:
				plane.place("halo_r", Transform3D(Basis(Vector3.BACK, 0.5) * Basis.from_scale(Vector3(HALO, HALO, 1.0)), head + Vector3(0.3, -0.3, 0)))
			continue
		var fall_by := 0.0 if f > 0.0 else t * t * 2.4
		plane.place("halo_l" if f < 0.0 else "halo_r", Transform3D(Basis(Vector3.BACK, f * minf(0.5, t) + (t * 1.8 if f < 0.0 else 0.0)) * Basis.from_scale(Vector3(HALO, HALO, 1.0)), head + Vector3(f * minf(0.3, t), -fall_by, 0)))


func _sweeping() -> Blow:
	for b in blows:
		if b.kind == "sweep":
			return b
	return null


func _draw_sword(_flat: Transform3D) -> void:
	var key := "sword0" if _ticks % 4 < 2 else "sword1"
	var y := _shoulder()
	if state == DIE:
		# Released by its hand, the sword hangs for a beat, tips and strikes
		# the same spot where the player finds it after the page burns.
		var t := floorf((DYING - left) * 12.0) / 12.0
		var drop := clampf((t - 1.75) / 1.40, 0.0, 1.0)
		drop *= drop
		var grip := Vector3(-2.2, 6.0, 1.5).lerp(Vector3(0, 3.6 - hover + _sunk / plane.global_basis.y.length(), 1.0), drop)
		var angle := lerp_angle(1.86, PI + 0.08, smoothstep(0.35, 2.75, t))
		plane.place(key, Transform3D(Basis(Vector3.BACK, angle) * Basis.from_scale(Vector3(0.9, lerpf(0.82, 0.5, drop), 1)), grip))
		return
	if state == OPEN and not sword_out:
		# Driven into the street before it, up to the quillons.
		plane.place(key, Transform3D(Basis(Vector3.BACK, PI + 0.06) * Basis.from_scale(Vector3(1.0, 0.42, 1.0)), Vector3(0, y - 0.6, 3.0)))
		return
	var b := _sweeping()
	if b == null and state in [RAIN, WHEEL, WHEEL_WARN, JUDGE, JUDGE_WARN, LULL, LAST, SHIFT, DESCEND]:
		# It hangs over its head by itself.
		plane.place(key, Transform3D(Basis(Vector3.BACK, PI) * Basis.from_scale(Vector3(0.78, 0.62, 1)), Vector3(0, y + 7.0 + 0.08 * (_ticks % 3), -0.9)))
		return
	var hand := Seraph.sword_hand(_key) + Vector3.BACK * 0.55
	var angle := PI            # point down before it
	var long := 0.62
	if b:
		long = 1.0
		if b.live():
			angle = _page_angle(b.angle + b.flank * b.half * (2.0 * b.swept - 1.0)) - PI * 0.5
			# One blade, no trail: drawn longer on the drawing it strikes on.
			if clock - _hit_clock < 2.0 / 12.0:
				long = 1.2
		else:
			angle = _page_angle(b.angle - b.flank * b.half * (1.25 + 0.1 * (_ticks % 2))) - PI * 0.5
	elif state == STRIKE_WARN:
		angle = -0.93 + 0.035 * (_ticks % 2)
		long = 1.0
	elif state == STRIKE:
		angle = PI
		long = 1.0
	plane.place(key, Transform3D(Basis(Vector3.BACK, angle) * Basis.from_scale(Vector3(1.15, long * 1.1, 1.0)), hand))


## A direction on the ground, as it lies on the page.
func _page_angle(a: float) -> float:
	return atan2(-sin(a) * 0.88, cos(a))


## What is left in the street: the sword, upright, and the wheel.
func _draw_relics(_flat: Transform3D) -> void:
	plane.set_blank(false)
	# Who died (beta 4): itself, on its face behind the sword (seraph.gd `fallen`; the feast draws
	# `angel_half_eaten` in its place).
	plane.place("angel_fallen", Transform3D(Basis.IDENTITY, Vector3(0.0, 1.4 - hover, -0.8)))
	plane.place("sword0", Transform3D(Basis(Vector3.BACK, PI + 0.08) * Basis.from_scale(Vector3(0.9, 0.5, 1)), Vector3(0, 3.6 - hover, 1.0)))
	var t := clampf(DYING - left - 4.1, 0.0, 1.6)
	plane.place("halo_l", Transform3D(Basis(Vector3.BACK, 1.1 + t * 1.5) * Basis.from_scale(Vector3(2.0, 1.2, 1)), Vector3(-2.0 - t * 2.2, 0.6 - hover, 0.5)))
