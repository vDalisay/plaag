## The District rots as the plague takes it (after Unharvest): Decay follows
## the Round's Outcry (0..1, deaths toward the Exterminator) and slowly ages
## the page itself (docs/adr/0002): the parchment browns and stains, the ink
## bleeds, the colours fade, a pale mist rises and more crows come. The light
## stays as it is, so the ink drawing keeps its read. Decay only ever deepens
## within a Round (the Outcry never drains) and every Round starts clean.
## Quiet by design: slow changes, nothing that flashes or moves on screen.
## Ambient creates it (setup()) and reads `value` for the lanterns and crows.
## Debug flag (after `--`): --decay=<0..1> fixes the Decay (screenshots).
extends Node

## How fast (per s) the Decay follows the Outcry: slow, so it creeps.
const RATE := 0.06
## Outcry -> Decay curve: below 1 the first deaths already show.
const CURVE := 0.75

## Low ground mist, the colour of old paper: depth fog plus a height falloff.
const MIST_COLOR := Color(0.80, 0.76, 0.68)
const MIST_DENSITY := 0.006
const MIST_HEIGHT := 1.2
const MIST_HEIGHT_DENSITY := 0.3
## Extra crows at full Decay.
const CROWS := 6

var value := 0.0

var _overlay: ShaderMaterial
var _env: Environment
var _crows: Node
var _director: Node
var _target := 0.0
var _fixed := -1.0
var _crows_added := 0
var _applied := -1.0


## info: {overlay: ShaderMaterial (the page pass), environment: Environment,
## crows: Node (crows.gd)}; any may be missing. Lights in `info` are ignored.
func setup(info: Dictionary) -> void:
	_overlay = info.get("overlay")
	_env = info.get("environment")
	_crows = info.get("crows")
	if _env:
		_env.fog_enabled = true
		_env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		_env.fog_light_color = MIST_COLOR
		_env.fog_light_energy = 1.0
		_env.fog_sun_scatter = 0.0
		_env.fog_height = MIST_HEIGHT
		_env.fog_aerial_perspective = 0.0
		_env.fog_sky_affect = 0.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--decay="):
			_fixed = clampf(float(arg.trim_prefix("--decay=")), 0.0, 1.0)
	value = maxf(_fixed, 0.0)
	_apply()


## Decay for an Outcry of `outcry` (0..1).
static func from_outcry(outcry: float) -> float:
	return pow(clampf(outcry, 0.0, 1.0), CURVE)


func _process(delta: float) -> void:
	if _director == null or not is_instance_valid(_director):
		_director = get_tree().get_first_node_in_group("round_director")
	if _director:
		var o: Variant = _director.get("outcry")
		if o != null:
			_target = from_outcry(float(o))
	var goal := _fixed if _fixed >= 0.0 else _target
	value = goal if _fixed >= 0.0 else move_toward(value, goal, RATE * delta)
	if absf(value - _applied) >= 0.002:
		_apply()


func _apply() -> void:
	_applied = value
	var v := value
	if _overlay:
		_overlay.set_shader_parameter("decay", v)
	if _env:
		_env.fog_density = MIST_DENSITY * v
		_env.fog_height_density = MIST_HEIGHT_DENSITY * v
	if _crows:
		var add := roundi(CROWS * v)
		if add != _crows_added:
			_crows.set("base_count", int(_crows.get("base_count")) + add - _crows_added)
			_crows_added = add
