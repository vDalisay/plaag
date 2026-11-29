## The District rots as the plague takes it (after Unharvest): Decay follows
## the Round's Outcry (0..1, deaths toward the Exterminator) and slowly turns
## the scene eerie. The paper goes cold and grey, the sun dims and cools, a
## low mist rises, lanterns gutter and more crows come. It only ever deepens
## within a Round (the Outcry never drains) and every Round starts clean.
## Quiet by design: slow changes, nothing that flashes or moves on screen.
## Ambient creates it (setup()) and reads `value` for the lanterns and crows.
## Debug flag (after `--`): --decay=<0..1> fixes the Decay (screenshots).
extends Node

## How fast (per s) the Decay follows the Outcry: slow, so it creeps.
const RATE := 0.06
## Outcry -> Decay curve: below 1 the first deaths already show.
const CURVE := 0.75

## Parchment overlay values at no Decay and at full Decay.
const PAPER_LIGHT := [Color(0.68, 0.61, 0.50), Color(0.50, 0.50, 0.46)]
const PAPER_DARK := [Color(0.24, 0.19, 0.16), Color(0.11, 0.11, 0.11)]
const EXPOSURE := [1.05, 0.80]
const HATCH := [0.88, 1.0]
## Lights and environment at full Decay (the start values are read in setup()).
const SUN_ENERGY_MULT := 0.55
const SUN_COLOR := Color(0.78, 0.84, 0.80)
const FILL_ENERGY_MULT := 0.6
const AMBIENT_ENERGY_MULT := 0.6
## Low ground mist: depth fog plus a height falloff under MIST_HEIGHT.
const MIST_COLOR := Color(0.40, 0.42, 0.39)
const MIST_DENSITY := 0.009
const MIST_HEIGHT := 1.2
const MIST_HEIGHT_DENSITY := 0.35
## Extra crows at full Decay.
const CROWS := 6

var value := 0.0

var _overlay: ShaderMaterial
var _sun: DirectionalLight3D
var _fill: DirectionalLight3D
var _env: Environment
var _crows: Node
var _director: Node
var _target := 0.0
var _fixed := -1.0
var _sun_energy := 1.45
var _sun_color := Color.WHITE
var _fill_energy := 0.28
var _ambient_energy := 0.26
var _crows_added := 0
var _applied := -1.0


## info: {overlay: ShaderMaterial, sun, fill: DirectionalLight3D, environment:
## Environment, crows: Node (crows.gd)}; any may be missing.
func setup(info: Dictionary) -> void:
	_overlay = info.get("overlay")
	_sun = info.get("sun")
	_fill = info.get("fill")
	_env = info.get("environment")
	_crows = info.get("crows")
	if _sun:
		_sun_energy = _sun.light_energy
		_sun_color = _sun.light_color
	if _fill:
		_fill_energy = _fill.light_energy
	if _env:
		_ambient_energy = _env.ambient_light_energy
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
		_overlay.set_shader_parameter("parchment_light", (PAPER_LIGHT[0] as Color).lerp(PAPER_LIGHT[1], v))
		_overlay.set_shader_parameter("parchment_dark", (PAPER_DARK[0] as Color).lerp(PAPER_DARK[1], v))
		_overlay.set_shader_parameter("scene_exposure", lerpf(EXPOSURE[0], EXPOSURE[1], v))
		_overlay.set_shader_parameter("hatch_strength", lerpf(HATCH[0], HATCH[1], v))
	if _sun:
		_sun.light_energy = _sun_energy * lerpf(1.0, SUN_ENERGY_MULT, v)
		_sun.light_color = _sun_color.lerp(SUN_COLOR, v)
	if _fill:
		_fill.light_energy = _fill_energy * lerpf(1.0, FILL_ENERGY_MULT, v)
	if _env:
		_env.ambient_light_energy = _ambient_energy * lerpf(1.0, AMBIENT_ENERGY_MULT, v)
		_env.fog_density = MIST_DENSITY * v
		_env.fog_height_density = MIST_HEIGHT_DENSITY * v
	if _crows:
		var add := roundi(CROWS * v)
		if add != _crows_added:
			_crows.set("base_count", int(_crows.get("base_count")) + add - _crows_added)
			_crows_added = add
