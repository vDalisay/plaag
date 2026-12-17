## A small warm light for anything that burns: lanterns, torches and fire
## patches. It casts no shadows and flickers in steps of 1/12 s, like the rest
## of the drawing. Reduce Motion keeps the light and calms the flicker.
## Use one of the constructors below and add the result as a child of the
## burning thing (scripts/world/fire_props.gd builds the visible fires).
class_name FireLight
extends OmniLight3D

const RunClock := preload("res://scripts/game/run_clock.gd")
## Torchlight's orange (the owner's ask of 2026-12-16): inside a torch's pool the page
## lets a faint share of the street's own colour through, and this is what warms it.
const COLOR := Color("ff9a42")
const STEP_RATE := 12.0

var base_energy := 1.0
## Share of the energy the flicker may take away (0 = steady).
var flicker := 0.25
var _phase := 0.0
var _step := -1
var _pool_idx := -1

static var _all: Array[FireLight] = []
static var _ticker: Node


class _Ticker extends Node:
	func _process(_delta: float) -> void:
		if FireLight._all.is_empty():
			return
		var now := RunClock.now_ms() * 0.001 * FireLight.STEP_RATE
		for l: FireLight in FireLight._all:
			var step := int(floor(now + l._phase))
			if step == l._step:
				continue
			l._step = step
			var t := float(step) / FireLight.STEP_RATE
			var wave := sin(t * 5.3 + l._phase) * 0.5 + sin(t * 2.1 + l._phase * 1.7) * 0.3
			var spark := fposmod(sin(float(step) * 12.9898 + l._phase) * 43758.5453, 1.0) - 0.5
			l.light_energy = l.base_energy * (1.0 - l.flicker * (0.5 + (wave + spark * 0.4) * 0.5))


static func lantern() -> FireLight:
	return _make(0.7, 3.4, 0.15)


## A torch in a wall bracket.
static func wall_torch() -> FireLight:
	return _make(0.4, 3.4, 0.3)


## A pole torch standing in the street.
static func pole_torch() -> FireLight:
	return _make(0.45, 4.0, 0.3)


## A brazier or a burning barrel.
static func brazier() -> FireLight:
	return _make(0.4, 3.3, 0.35)


## A torch carried by a townsperson.
static func torch() -> FireLight:
	return _make(0.4, 3.2, 0.32)


static func fire(radius: float) -> FireLight:
	return _make(0.7, radius * 2.4 + 1.4, 0.4)


static func _make(energy: float, reach: float, wobble: float) -> FireLight:
	var l := FireLight.new()
	l.name = "FireLight"
	l.base_energy = energy
	l.light_energy = energy
	l.omni_range = reach
	l.omni_attenuation = 1.4
	l.flicker = wobble
	return l


func _ready() -> void:
	light_color = COLOR
	shadow_enabled = false
	light_specular = 0.0
	light_bake_mode = Light3D.BAKE_DISABLED
	# No distance fade: the high orthographic camera sits further away than
	# any sensible fade distance; off-screen lights are culled anyway.
	var p := global_position
	_phase = fposmod(p.x * 0.73 + p.z * 1.31, 17.0)
	var settings := get_node_or_null("/root/Settings")
	if settings != null and bool(settings.get("reduce_motion")):
		flicker *= 0.3
	set_process(false)
	_join()


# A light that leaves the tree (a chunk's scenery reparented, a holder pooled) and comes
# back flickers again, as it did when each light kept its own _process.
func _enter_tree() -> void:
	if is_node_ready():
		_join()


func _join() -> void:
	if _pool_idx < 0:
		_pool_idx = _all.size()
		_all.append(self)
	if _ticker == null or not is_instance_valid(_ticker):
		_ticker = _Ticker.new()
		_ticker.name = "FireLightTicker"
		var root := get_tree().root
		if root != null:
			root.add_child.call_deferred(_ticker)


func _exit_tree() -> void:
	if _pool_idx >= 0 and _pool_idx < _all.size() and _all[_pool_idx] == self:
		var last := _all.size() - 1
		if _pool_idx != last:
			var moved := _all[last]
			_all[_pool_idx] = moved
			moved._pool_idx = _pool_idx
		_all.resize(last)
		_pool_idx = -1
