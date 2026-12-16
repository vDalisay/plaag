## Infection meter of a townsperson (0..100 %); the host dies at 100.
## Two stages (2026-11-28 design):
## 1. Bites kill fast. For ordinary townsfolk a Bite only adds its chunk; the
##    meter never climbs on its own (base_rate 0, bites_raise_rate false).
## 2. Contagion is the slow plague: catch_plague(rate) sets slow_rate, and from
##    then on the meter climbs by itself.
## Exterminators keep the old rate model: bites_raise_rate is true in their
## scenes, so each Bite raises bonus_rate (which fades by bonus_decay) against
## their self-Cleanse, and chunk_multiplier keeps raw chunks small.
## Only Bites emit `bitten(chunk)` for the Round's Bite count and Perks.
## Damage numbers hear all hits before a death can retire the target.
## Exterminators (M6) also set `bonus_decay`: their Bite rate bonus fades
## (exponentially, per second), so only Bites kept up together can beat them.
class_name InfectionComponent
extends Node

const RunClock := preload("res://scripts/game/run_clock.gd")

signal infected            # first time value goes above 0
signal died                # value reached 100
signal value_changed(value: float)
## A Bite landed (UX pass): the Infection it added at once (after gain_multiplier).
signal bitten(chunk: float)
signal struck(until: int)
## Emitted when an entity with cleanse_rate > 0 has its Cleanse overwhelmed
## (base_rate + bonus_rate > cleanse_rate) after previously resisting.
signal cleanse_broken
## The ward closed at one of `ward_at` (Endless): nothing gets in while it holds.
signal warded(phase: int)
signal ward_broken

@export var base_rate := 0.0         # %/s once infected (0: ordinary townsfolk never climb on their own)
@export var gain_multiplier := 1.0   # scales Bite chunk + rate bonus (Exterminators < 1)
@export var bites_raise_rate := false  # Exterminators: each Bite also raises bonus_rate
@export var chunk_multiplier := 1.0:  # extra scale on Bite chunks only (Exterminators < 1)
	get:
		return chunk_multiplier * swipe_multiplier if swipe_multiplier != 1.0 and BiteComponent.lead_biting else chunk_multiplier
var swipe_multiplier := 1.0
@export var cleanse_rate := 0.0      # %/s self-Cleanse (Exterminators > 0)
@export var bonus_decay := 0.0       # 1/s fade of bonus_rate (0 = permanent; Exterminators > 0)

## Endless: however many Bite, the meter climbs by less than this in a second
## (0 = no limit). Half of it is reached at `gain_half` %/s over the Cleanse.
@export var gain_cap := 0.0
@export var gain_half := 2.5
@export var ward_at: Array[float] = []
@export var ward_time := 3.0

var shared_meter: InfectionComponent  # A carried shrine is bitten through its bearers.

## The same pooled node can be two different people within one number window.
static var _last_life := 0
var life_id := _new_life()

static func _new_life() -> int:
	_last_life += 1
	return _last_life

## Real-time end of the hit accent on a boss bar.
var struck_until := 0
const HIT_MS := 167

## The white flash of a struck body (ink_titan's `flash`, the Crowd's INSTANCE_CUSTOM.w):
## two drawings at twelve a second from the hit, and never oftener than three times a
## second however fast the Bites come. Under Reduced motion (`calm`, kept by the Crowd
## each tick) it is a little longer and at most once a second.
var flash_from := -100000
static var calm := false
const FLASH_MS := 167
const FLASH_GAP_MS := 333
const CALM_FLASH_MS := 250
const CALM_GAP_MS := 1000
## A boss's or an Elite's flash is one drawing, the drawing printed the other way round
## (ink_titan's `flash` 2): with twenty rats on him it comes at most three times a
## second and is gone before the next drawing, so his own drawing is what is read.
const STRUCK_MS := 83
var flash_ms := FLASH_MS

## The overlay that prints Damage numbers, found once rather than on every
## physics tick of every person whose plague is climbing.
static var _feedback: WeakRef = weakref(null)
# The Round has one StreetArms. A later Round may reuse this script.
static var _arms: Node

func _report_gain(amount: float) -> void:
	if not is_inside_tree():
		return
	var feedback: Node = _feedback.get_ref()
	if feedback == null or not feedback.is_inside_tree():
		feedback = get_tree().get_first_node_in_group(&"infection_feedback")
		if feedback == null:
			return
		_feedback = weakref(feedback)
	feedback.add_hit(self, amount)


## A shared meter takes the Infection, but the hit belongs to the bearer.
func _mark_hit(amount: float, bearer: InfectionComponent) -> void:
	if amount > 0.0 and ward_left <= 0.0:
		(bearer if bearer else self)._report_gain(amount)
		var now := RunClock.now_ms()
		struck_until = now + HIT_MS
		if now - flash_from >= (CALM_GAP_MS if calm else FLASH_GAP_MS):
			flash_from = now
		struck.emit(struck_until)


func flashing(now: int) -> bool:
	return lit(flash_from, now, flash_ms)


static func lit(from: int, now: int, ms := FLASH_MS) -> bool:
	return now - from < (CALM_FLASH_MS if calm else ms)

var ward_left := 0.0
var _phase := 0
var _pending := 0.0
var _raw := 0.0
var value := 0.0                     # 0..100
var bonus_rate := 0.0                # accumulated from Bites (only when bites_raise_rate)
var slow_rate := 0.0                 # %/s of Contagion's slow plague, once caught

var _was_infected := false
var _dead := false
## One verdict per life, before died listeners can retire or reuse the host.
var killed_by := &""
var _pending_source := &"colony"
var _was_overwhelmed := false


func _physics_process(delta: float) -> void:
	if _dead:
		return
	if bonus_decay > 0.0 and bonus_rate != 0.0:
		bonus_rate *= exp(-bonus_decay * delta)
		if bonus_rate < 0.005:
			bonus_rate = 0.0
	if cleanse_rate > 0.0 and not is_overwhelmed() and value <= 0.05:
		_was_overwhelmed = false
	if gain_cap > 0.0:
		_step_capped(delta)
		return
	if value <= 0.0:
		return
	var rate := base_rate + slow_rate + bonus_rate - cleanse_rate
	if rate != 0.0:
		if rate > 0.0:
			_report_gain(minf(rate * delta, 100.0 - value))
		_set_value(value + rate * delta)


func _step_capped(delta: float) -> void:
	_raw = lerpf(_raw, _pending / delta + base_rate + slow_rate + bonus_rate, 1.0 - exp(-delta / 0.5))
	_pending = 0.0
	if ward_left > 0.0:
		ward_left -= delta
		if ward_left <= 0.0:
			ward_broken.emit()
		return
	var over := _raw - cleanse_rate
	var step := gain_cap * over / (over + gain_half) if over > 0.0 else over
	if value <= 0.0 and step <= 0.0:
		return
	# Chunks were reported on impact. Only the ongoing plague is new here.
	if step > 0.0 and slow_rate > 0.0:
		_report_gain(minf(slow_rate, step) * delta)
	if _phase < ward_at.size() and value + step * delta >= ward_at[_phase]:
		_set_value(ward_at[_phase])
		_phase += 1
		ward_left = ward_time
		warded.emit(_phase)
		return
	_set_value(value + step * delta, _pending_source)


## Adds a Bite: an instant chunk of Infection (and, for Exterminators, a rate bonus).
func bite(chunk: float, rate_bonus: float, source := &"colony", bearer: InfectionComponent = null) -> void:
	if shared_meter:
		shared_meter.bite(chunk, rate_bonus, source, self)
		return
	if _dead or is_inf(ward_left):
		return
	var eff_bonus := rate_bonus
	if cleanse_rate > 0.0 and is_inside_tree():
		var run := get_node_or_null("/root/Run")
		if run != null and run.has_method("stat"):
			eff_bonus *= maxf(1.0, float(run.call("stat", "cleanse_pressure_mult")))
	var was_over := is_overwhelmed()
	if bites_raise_rate:
		bonus_rate += eff_bonus * gain_multiplier
	var gained := chunk * gain_multiplier * chunk_multiplier
	_mark_hit(gained, bearer)
	if gain_cap > 0.0:
		_pending_source = source
		_pending += gained
	else:
		_set_value(value + gained, source)
	if cleanse_rate > 0.0 and not was_over and is_overwhelmed() and not _was_overwhelmed:
		_was_overwhelmed = true
		cleanse_broken.emit()
	bitten.emit(gained)


## Catches Contagion's slow plague: from now on the meter climbs by at least
## `rate` %/s on its own. `chunk` is the instant Infection that marks the catch.
func catch_plague(rate: float, chunk := 1.0, source := &"colony", bearer: InfectionComponent = null) -> void:
	if shared_meter:
		shared_meter.catch_plague(rate, chunk, source, self)
		return
	if _dead or is_inf(ward_left):
		return
	_mark_hit(chunk * gain_multiplier, bearer)
	slow_rate = maxf(slow_rate, rate * gain_multiplier)
	if gain_cap > 0.0:
		_pending_source = source
		_pending += chunk * gain_multiplier
		return
	_set_value(value + chunk * gain_multiplier, source)


## Net Infection change per second right now (positive = climbing, negative = Cleansing).
func net_rate() -> float:
	if _dead:
		return 0.0
	return base_rate + slow_rate + bonus_rate - cleanse_rate


## True when incoming Infection rate exceeds self-Cleanse (always true for ordinary townsfolk).
func is_overwhelmed() -> bool:
	return cleanse_rate <= 0.0 or (base_rate + slow_rate + bonus_rate) > cleanse_rate


## 0..1 ratio of current Bite pressure against Cleanse resistance (1 = Cleanse broken).
func cleanse_pressure() -> float:
	if cleanse_rate <= 0.0:
		return 1.0
	return clampf((base_rate + bonus_rate) / cleanse_rate, 0.0, 1.0)


## Visual escalation tier for escalating plague presentation:
## 0 healthy, 1 tainted (1..30), 2 feverish (31..65), 3 critical (66..99), 4 dead.
static func visual_tier(val: float) -> int:
	if val >= 100.0:
		return 4
	if val >= 66.0:
		return 3
	if val >= 31.0:
		return 2
	if val > 0.0:
		return 1
	return 0


## Removes some Infection at once (Exterminator Cleanse, future cures).
func cleanse(amount: float) -> void:
	if _dead or is_inf(ward_left):
		return
	_set_value(value - amount)


## Adds an exact chunk of Infection at once (e.g. Censer Find), respecting
## shared meters, active Wards and Ward thresholds.
func apply_direct(amount: float, bearer: InfectionComponent = null) -> void:
	if shared_meter:
		shared_meter.apply_direct(amount, self)
		return
	if amount <= 0.0 or _dead or ward_left > 0.0:
		return
	_mark_hit(amount, bearer)
	if _phase < ward_at.size() and value + amount >= ward_at[_phase]:
		_set_value(ward_at[_phase])
		_phase += 1
		ward_left = ward_time
		warded.emit(_phase)
		return
	_set_value(value + amount)


func is_infected() -> bool:
	return value > 0.0 and not _dead


func is_dead() -> bool:
	return _dead


func _set_value(v: float, source := &"colony") -> void:
	var nv := clampf(v, 0.0, 100.0)
	if nv == value:
		return
	value = nv
	value_changed.emit(value)
	if value > 0.0 and not _was_infected:
		_was_infected = true
		infected.emit()
	if value >= 100.0 and not _dead:
		_dead = true
		killed_by = source
		_death_events(source)


# Native and script meters both record the verdict before listeners run.
func _death_events(source: StringName) -> void:
	var started := Time.get_ticks_usec() if PerfCounters.on else 0
	if is_inside_tree() and source != &"town":
		var victim := get_parent()
		if victim.is_in_group("townsfolk") or victim.is_in_group("indoors") or victim.is_in_group("prey") or victim.is_in_group("raid_quarry"):
			if not is_instance_valid(_arms) or not _arms.is_inside_tree() or _arms.get_tree() != get_tree():
				_arms = get_tree().get_first_node_in_group(&"street_arms")
			if _arms:
				_arms.colony_kill(victim, killed_by)
	died.emit()
	if PerfCounters.on:
		PerfCounters.add(&"death_us", Time.get_ticks_usec() - started)
		PerfCounters.add(&"death_calls", 1000)
