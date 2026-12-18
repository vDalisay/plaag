## The recipe of every event effect: which particles and ground marks a
## burst kind makes. Colours follow the effect colour rules: RED for plague
## only, near-black ink for rat deaths / impacts / flies, pale parchment for
## dust and smoke, sage GREEN for the Plague Doctor, AMBER (emissive) for fire.
## Bursts stay low (<= 0.8 u near the ground) and short (<= 1 s).
## play(kind, pos, dir, scale, extra): `pos` on the ground (y ignored unless
## the kind says so), `dir` a direction (flat) where it matters, `scale` the
## size, `extra` a kind-specific number.
extends RefCounted

const Particles := preload("res://scripts/vfx/vfx_particles.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const Areas := preload("res://scripts/vfx/vfx_areas.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const A := Areas.Kind
## The great crater's pit over the printed mark's radius (vfx_area.gdshader PIT).
const PIT_SHARE := 0.40
## The Executioner's sweep on the street: (angle off his heading, metres out)
## where the edge first touches and where it sticks.
const SCAR_FROM := Vector2(-0.72, 3.7)
const SCAR_TO := Vector2(0.45, 4.1)
const C := Particles.Life

const INK := Color(0.06, 0.05, 0.04)
const RED := Color(0.72, 0.12, 0.10)
## A softer plague red for clouds (still saturated enough to stay a red wash).
const RED_SOFT := Color(0.80, 0.30, 0.25)
const PALE := Color(0.93, 0.88, 0.76)
const PALE2 := Color(0.82, 0.78, 0.70)
## Sand on a pale street: it prints in the grey of the hatching (the tone gate's middle).
const DUST := Color(0.44, 0.41, 0.37)
const PLASTER := Color(0.88, 0.85, 0.78)
const STRAW := Color(0.76, 0.68, 0.53)
const GREEN := Color(0.30, 0.55, 0.25)
const GREEN_SOFT := Color(0.42, 0.62, 0.34)
const AMBER := Color(1.0, 0.55, 0.10)
## Ground marks: a corpse's blot (dark sepia, hatched dense by the shader),
## what's left of an eaten corpse, scorched ground.
const SEPIA := Color(0.42, 0.36, 0.29)
const REMAINS := Color(0.35, 0.29, 0.24)
const SCORCH := Color(0.36, 0.30, 0.24)
## Blood left on the street, in red ink.
const BLOOD := Color(0.52, 0.085, 0.07)

## Size factors for the far game camera (see _pe).
const PUFF_K := 2.0
const STROKE_K := 1.6
const STROKE_LEN_K := 1.5
## Grains of sand and stones of grit print smaller than a puff (Recipes._grit).
const GRIT_K := 1.5
const FLAME_K := 1.5

## Height of each mark kind over the base (later kinds lie on top).
const LAYER := {&"blot": 0.0, &"scorch": 0.002, &"feed_stain": 0.006, &"crack": 0.004, &"remains": 0.008, &"splat": 0.008, &"drop": 0.011, &"blood": 0.010}

## How far each kind is brought towards the camera (vfx_layers.gd); everything
## else lies over the dead and the rats.
const LIFT := {
	&"enemy_rupture": Layers.OVER_ROOFS, &"hellfire": Layers.OVER_ROOFS,
	&"endless_rupture": Layers.OVER_ROOFS, &"swollen_land": Layers.OVER_ROOFS, &"endless_litter": Layers.OVER_ROOFS, &"endless_crater": Layers.OVER_ROOFS, &"endless_cow": Layers.OVER_ROOFS, &"foe_blow": Layers.OVER_ROOFS, &"foe_ward": Layers.OVER_ROOFS,
	&"endless_toll": Layers.OVER_ROOFS, &"endless_collapse": Layers.OVER_ROOFS, &"endless_wave": Layers.OVER_ROOFS,
	&"miasma_pulse": Layers.OVER_ROOFS, &"cleanse_pulse": Layers.OVER_ROOFS, &"bubo_burst": Layers.OVER_ROOFS,
	&"incense": Layers.OVER_ROOFS, &"house_miasma": Layers.OVER_CROWD, &"ext_beaten": Layers.OVER_ROOFS,
	&"boss_break": Layers.OVER_ROOFS, &"lead_hurt": Layers.OVER_ROOFS, &"lead_death": Layers.OVER_ROOFS, &"lead_bleed": Layers.OVER_CROWD,
	&"lead_bite": Layers.OVER_CROWD, &"bite": Layers.OVER_CROWD, &"infect": Layers.OVER_CROWD,
	&"plague_death": Layers.OVER_CROWD, &"pup_born": Layers.OVER_CROWD, &"pup_mature": Layers.OVER_CROWD,
	&"cleanse_deflect": Layers.OVER_CROWD, &"contagion": Layers.OVER_CROWD, &"cough": Layers.OVER_CROWD,
	&"fever_wisp": Layers.OVER_CROWD, &"heal": Layers.OVER_CROWD, &"herb": Layers.OVER_CROWD,
	&"incense_trail": Layers.OVER_CROWD, &"stomp": Layers.OVER_CROWD, &"club": Layers.OVER_CROWD,
	&"broom": Layers.OVER_CROWD, &"torch_impact": Layers.OVER_CROWD, &"rat_splat": Layers.OVER_CROWD,
	&"trap_snap": Layers.OVER_CROWD, &"cat_pounce": Layers.OVER_CROWD, &"surge": Layers.OVER_CROWD,
	&"pickup": Layers.OVER_CROWD, &"gore": Layers.OVER_CROWD, &"giant_land": Layers.OVER_CROWD, &"gnawed": Layers.OVER_BODIES,
	&"door_dust": Layers.GROUND, &"plaster": Layers.GROUND,
	&"great_crater": Layers.OVER_CROWD, &"axe_scar": Layers.OVER_CROWD, &"ward_swing": Layers.OVER_CROWD, &"sparks": Layers.OVER_CROWD,
}

## Every kind, in the order --vfx-test plays them.
const TEST_KINDS: Array[StringName] = [
	&"bite", &"infect", &"cough", &"flies", &"topple", &"blot", &"corpse_splat", &"rat_splat",
	&"lead_hurt", &"lead_death", &"lead_bleed", &"nibble", &"pup_born", &"pup_mature", &"run_dust",
	&"stomp", &"broom", &"club", &"fire_test", &"cat_pounce", &"trap_snap", &"herb", &"heal",
	&"cleanse_pulse", &"incense_trail", &"incense", &"ext_arrive", &"ext_beaten", &"contagion",
	&"door_dust", &"plaster", &"house_miasma", &"miasma_pulse",
	&"lead_bite", &"plague_death", &"bubo_burst", &"boss_break", &"cleanse_deflect", &"fever_wisp",
	&"surge", &"pickup", &"feed_stain", &"torch_impact", &"flame", &"smoke",
	&"endless_wave", &"endless_cloud", &"endless_seep", &"endless_rupture", &"endless_litter",
	&"endless_crater", &"endless_cow", &"foe_blow", &"foe_ward", &"endless_toll", &"endless_collapse", &"swipe", &"bitten", &"gore", &"gnawed", &"fell", &"giant_land", &"maul", &"swollen_land", &"cleave", &"fireball", &"jaws", &"egg_burst", &"embers", &"furrow",
	&"ward_swing", &"sparks", &"groove", &"hellfire",
]
## The true size each kind is played at by --vfx-test and the proof sheet.
const TEST_SCALE := {
	&"endless_wave": 5.0, &"endless_cloud": 4.0, &"endless_seep": 2.0, &"endless_rupture": 4.0, &"endless_litter": 4.0,
	&"endless_crater": 3.0, &"endless_cow": 4.6, &"foe_blow": 3.3, &"foe_ward": 4.0, &"endless_toll": 5.0, &"endless_collapse": 3.4, &"miasma_pulse": 5.0, &"cleanse_pulse": 5.0,
	&"bubo_burst": 4.0, &"incense": 3.0, &"torch_impact": 2.0, &"stomp": 1.4, &"club": 1.7, &"broom": 2.6,
	&"surge": 4.0, &"swipe": 2.0, &"house_miasma": 4.0, &"maul": 1.6, &"swollen_land": 3.0, &"cleave": 5.3, &"ward_swing": 17.0, &"groove": 2.0, &"sparks": 1.0, &"embers": 8.0, &"furrow": 2.4, &"hellfire": 1.48,
}

const _FRIENDLY_KINDS := {
	&"endless_rupture": true, &"endless_litter": true, &"swollen_land": true, &"endless_wave": true,
	&"endless_crater": true, &"endless_toll": true, &"endless_cow": true, &"giant_land": true,
	&"gore": true, &"rat_splat": true, &"gnawed": true, &"endless_seep": true,
	&"endless_cloud": true, &"miasma_pulse": true, &"bubo_burst": true, &"house_miasma": true,
}

var v: Node3D
var puffs: Particles
var strokes: Particles
var flames: Particles
var enemy_flames: Particles
var grit: Particles
var areas: Areas
var decals: Variant
var full := true
var ground := -1.0             # the same everywhere, or below zero: ask the Vfx node
var _fleck_scale := 1.0
var _lift := Layers.OVER_BODIES


func _init(vfx: Node3D) -> void:
	v = vfx
	puffs = vfx.get("puffs")
	strokes = vfx.get("strokes")
	flames = vfx.get("flames")
	enemy_flames = vfx.get("enemy_flames")
	grit = vfx.get("grit")
	areas = vfx.get("areas")
	decals = vfx.get("decals")


func play(kind: StringName, pos: Vector3, dir: Vector3, scale: float, extra: float, half_arc := 0.0) -> void:
	_lift = float(LIFT.get(kind, Layers.OVER_BODIES))
	_fleck_scale = 1.0
	areas.friendly = _FRIENDLY_KINDS.has(kind)
	if areas.friendly and areas.repeat_at(pos):
		_fleck_scale = 0.27
	var flat := Vector3(dir.x, 0.0, dir.z)
	flat = flat.normalized() if flat.length_squared() > 0.0001 else _rand_flat()
	match kind:
		&"enemy_rupture":
			# Keep Wrath's print separate even over a fresh plague rupture.
			areas.add(A.RUPTURE, pos, scale, 0.42, EnemyInk.mark(), Vector3.ZERO, 0.0, true)
			_flame(pos, scale, true)
		&"hellfire": _hellfire(pos, scale)
		&"endless_rupture":
			if areas.add(A.RUPTURE, pos, scale if scale > 1.2 else 2.6, 0.42):
				for i in _n(4):
					_puff(pos + Vector3.UP * 0.16, _rand_flat() * 2.4, 0.13, 0.36, RED_SOFT, 0.0, 1.0)
		&"swollen_land": _swollen_land(pos, flat, scale)
		&"endless_litter":
			if areas.add(A.TICKS, pos, scale if scale > 1.2 else 3.0, 0.45):
				_ink_ring(pos, 0.3, 4.0, _n(10), 0.32, 0.25)
		&"endless_cloud": areas.renew(A.CLOUD, pos, scale, 1.3)
		&"endless_seep": areas.add(A.SEEP, pos, scale, 3.0 if extra <= 0.0 else extra)
		&"endless_crater":
			areas.add(A.CRATER, pos, scale, 0.8)
			areas.add(A.STAR, pos, scale * 0.62, 0.22)
			_dust_ring(pos, _n(7), scale * 0.3, scale * 1.1, Vector2(0.22, 0.34), 0.42)
			for i in _n(6):
				var outward := _rand_flat()
				_puff(pos + Vector3.UP * 0.2 + outward * scale * 0.4, outward * 3.0 + Vector3.UP * 1.6, 0.2, 0.40, RED if i % 2 else RED_SOFT, 5.0, 1.5)
		&"endless_cow": _cow_lands(pos, scale)
		&"foe_blow": _foe_blow(pos, dir, scale, int(extra))
		&"great_crater": _great_crater(pos, scale)
		&"axe_scar": _axe_scar(pos, flat, scale)
		&"foe_ward":
			areas.add(A.RUPTURE, pos, scale, 0.6, EnemyInk.mark_or(Areas.RED), Vector3.ZERO, 0.0, true)
			areas.add(A.TICKS, pos, scale * 1.3, 0.4, EnemyInk.mark_or(Areas.RED))
			_dust_ring(pos, _n(10), 0.8, scale, Vector2(0.16, 0.26), 0.5)
		&"endless_toll":
			areas.add(A.TOLL, pos, scale, 0.75)
			_dust_ring(pos, _n(10), scale * 0.5, scale * 1.2, Vector2(0.16, 0.26), 0.4)
		&"endless_collapse":
			# A stone's pressure front follows the rats it threw, beyond its bloody core.
			# Falling masonry only lays down the plaster and splinters below.
			if extra > 0.0:
				areas.add(A.WAVE, pos, extra, 0.58, EnemyInk.mark())
			for i in _n(9):
				var outward := _rand_flat()
				_puff(pos + outward * scale * randf_range(0.5, 1.0) + Vector3.UP * randf_range(0.2, 1.2), outward * randf_range(1.5, 3.2) + Vector3.UP * 0.8,
					randf_range(0.28, 0.5), randf_range(0.45, 0.7), PLASTER if i % 3 else PALE2, 0.0, 2.2)
			for i in _n(4):
				var out := _rand_flat()
				_se(pos + out * scale * 0.5 + Vector3.UP, out * 5.0 + Vector3.UP * 3.0, Vector3(0.08, 0.08, 0.5), 0.5, C.DROP, INK, 9.0, 0.5, out)
		&"endless_wave":
			areas.add(A.WAVE, pos, scale, clampf(0.32 + scale * 0.03, 0.42, 0.75))
			_dust_ring(pos, _n(6), 0.18, 1.4, Vector2(0.10, 0.16), 0.32)
		&"swipe":
			# For the Lead Rat, scale is length and the last argument is
			# width. Centre the existing teeth cut along the strip.
			if half_arc > 0.0:
				var across := flat.cross(Vector3.UP)
				var middle := pos + flat * (scale * 0.5) - across * (half_arc * 0.5)
				areas.add(A.TEETH, middle, scale * 0.56, extra, RED, across, half_arc, true)
			else:
				areas.add(A.SWIPE, pos, scale, 0.34 if extra <= 0.0 else extra, RED, flat, deg_to_rad(72.0))
		&"cleave":
			# The Executioner's axe round through its arc, `extra` its half angle: one long
			# cut, and the cobbles it bit thrown on the way the axe went (his right to his left).
			var half := extra if extra > 0.0 else 1.48
			areas.add(A.CLEAVE, pos, scale, 0.42, RED, flat, half)
			for i in _n(8):
				var at := lerpf(-half, half, (i + randf()) / 8.0)
				var out := flat.rotated(Vector3.UP, at)
				var on := Vector3.UP.cross(out) * -1.0
				_se(pos + out * scale * randf_range(0.72, 0.9) + Vector3.UP * 0.15, (on * randf_range(2.5, 5.5) + out * randf_range(0.5, 2.0)) + Vector3.UP * randf_range(1.8, 3.6),
						Vector3(0.11, 0.11, 0.20) * randf_range(0.8, 1.4), 0.55, C.DROP, INK if i % 3 else PALE, 11.0, 0.4, on)
		&"bitten":
			# The catching pole supplies the size of its bite in enemy ink.
			if extra > 0.0:
				areas.add(A.BITE, pos, extra, 0.30, EnemyInk.mark(), flat)
			else:
				areas.add(A.BITE, pos, scale * 0.42, 0.30, RED, flat)
		# A hound's jaws shut on the street, `scale` its reach (elites.gd Cerberus): they
		# hold half a second.
		&"jaws": areas.add(A.FANGS, pos, scale, 0.5, RED, flat)
		&"gore": _gore(pos, flat, scale)
		# A bite into a big body: red thorns torn out round the Lead Rat's jaws,
		# wider and more of them the harder it bit (`extra` 0..1); four drawings.
		&"maul": areas.add(A.MAUL, pos, scale, 4.5 / Areas.FPS, RED, flat, clampf(extra, 0.0, 1.0) * PI * 0.5, true)
		&"gnawed": _gnawed(pos, scale)
		&"giant_land": _giant_land(pos, flat, scale)
		&"ward_swing":
			# Other blows borrow just the grit, along their own marked edge.
			if half_arc > 0.0:
				_swing_grit(pos, flat, scale, half_arc)
			else:
				_ward_swing(pos, flat, scale, extra if extra > 0.0 else 0.86)
		&"sparks": _sparks(pos, flat, scale)
		&"groove":
			# The groove the Executioner's dragged axe cuts on his run (charge_lane.gd),
			# `scale` long and `extra` half wide: narrow, and it lies four seconds.
			var half_width := extra if extra > 0.0 else 0.3
			var long := maxf(0.4, scale * 0.5)
			areas.add(A.FURROW, pos, long, 4.0, PALE, flat, half_width / long, true)
		&"fell": areas.add(A.STAR, pos, 0.9, 0.2)
		&"bite": _bite(pos, flat, scale, false)
		&"lead_bite": _bite(pos, flat, scale, true)
		&"infect": _infect(pos)
		&"fever_wisp": _fever_wisp(pos, scale)
		&"plague_death": _plague_death(pos)
		&"bubo_burst": _bubo_burst(pos, scale)
		&"cleanse_deflect": _cleanse_deflect(pos)
		&"boss_break": _boss_break(pos)
		&"cough": _cough(pos, flat)
		&"topple": _dust_ring(pos, _n(5), 0.2, 1.2, Vector2(0.14, 0.2), 0.5)
		&"blot": mark(&"blot", pos, randf() * TAU, 0.58 * scale, 14.0)
		&"corpse_splat": _corpse_splat(pos, scale)
		&"rat_splat": _rat_splat(pos, scale)
		&"lead_hurt": _lead_hurt(pos)
		&"lead_bleed": _lead_bleed(pos, flat, scale)
		&"lead_death": _lead_death(pos)
		&"nibble": _nibble(pos, flat)
		&"pickup": _star(pos + Vector3.UP * 0.22, _n(3), 0.22, 0.19)
		&"surge":
			areas.add(A.TICKS, pos, 2.2 if scale <= 1.2 else scale, 0.35)
			_dust_ring(pos, _n(6), 0.62, 3.0, Vector2(0.07, 0.12), 0.27)
		&"feed_stain": mark(&"feed_stain", pos, randf() * TAU, 0.64, 13.0, 1.25)
		&"pup_born": _pup_born(pos)
		&"pup_mature": _pup_mature(pos)
		&"run_dust": _run_dust(pos, flat, scale)
		&"stomp": _stomp(pos, scale)
		&"club": _club(pos, scale)
		&"broom": _broom(pos, flat, scale, extra if extra > 0.0 else 100.0)
		&"flame": _flame(pos, scale)
		&"enemy_flame": _flame(pos, scale, true, dir, extra)
		&"furrow":
			# The furrow the Executioner's axe tears behind his dash (charge_lane.gd),
			# `scale` one stride's length and `extra` its half width: it lies two and a
			# half seconds, and the cobbles it bit leap out to either side.
			var half_width := extra if extra > 0.0 else 0.9
			var long := maxf(1.0, scale * 0.6)
			areas.add(A.FURROW, pos, long, 2.6, PALE, flat, half_width / long)
			var across := Vector3.UP.cross(flat).normalized()
			for i in _n(3):
				var side := -1.0 if i % 2 == 0 else 1.0
				var out := across * side
				_se(pos + flat * randf_range(-0.5, 0.5) * scale + out * half_width * 0.4 + Vector3.UP * 0.1,
						out * randf_range(1.6, 3.6) + flat * randf_range(0.5, 2.5) + Vector3.UP * randf_range(1.5, 3.2),
						Vector3(0.10, 0.10, 0.17) * randf_range(0.7, 1.5), 0.5, C.DROP, INK if i % 3 else PALE, 11.0, 0.4, out)
		&"embers":
			# Embers (bone_wyrm.gd): the gout's line left burning, `scale` its length
			# and `extra` its width, for three seconds.
			areas.add(A.EMBERS, pos, scale * 0.5, 3.0, RED, flat, extra / maxf(0.1, scale * 0.5))
		&"egg_burst":
			# The Wyrm's Egg bursts across its waist (bone_wyrm.gd): fire out of the
			# break, and the shell's chips thrown either way along it, `dir`.
			_flame(pos, 0.7)
			for i in _n(10):
				var out := flat * (1.0 if i % 2 else -1.0)
				_se(pos + out * 0.1, out * randf_range(1.5, 3.5) + Vector3(randf_range(-1.5, 1.5), randf_range(2.0, 3.8), randf_range(-1.5, 1.5)),
						Vector3(0.10, 0.10, 0.16) * randf_range(0.8, 1.5), 0.6, C.DROP, PALE if i % 4 == 0 else INK, 11.0, 0.4, out)
		&"fireball":
			# A thrown fire, at its height: tongues left behind it along its flight.
			for i in _n(2):
				_fe(pos - flat * randf_range(0.0, 0.35), Vector3.UP * randf_range(0.3, 0.6) - flat * randf_range(0.4, 0.9),
					Vector3(0.30, 0.55, 0.30) * randf_range(0.8, 1.15) * scale, randf_range(0.22, 0.32), C.FLAME, AMBER, 0.0, 1.5)
		&"torch_impact":
			_flame(pos, scale)
			areas.add(A.RUPTURE, pos, scale, 0.5, EnemyInk.mark_or(Areas.RED))
		&"smoke": _smoke(pos, scale)
		&"fire_test": _fire_test(pos)
		&"cat_pounce": _dust_ring(pos, _n(5), 0.2, 1.6, Vector2(0.12, 0.18), 0.5)
		&"trap_snap":
			areas.add(A.STAR, pos, 1.1, 0.26, EnemyInk.mark_or(Areas.RED))
			_star(pos + Vector3(0, 0.35, 0), _n(7), 0.4, 0.3)
		&"herb": _herb(pos, scale)
		&"heal": _heal(pos)
		&"cleanse_pulse": _cleanse_pulse(pos, scale, extra if extra > 0.0 else 0.5)
		&"miasma_pulse": _miasma_pulse(pos, scale, extra if extra > 0.0 else 0.4)
		&"incense_trail": _incense_trail(pos)
		&"incense": _incense(pos, scale)
		&"ext_arrive": _ext_arrive(pos)
		&"ext_beaten": _ext_beaten(pos)
		&"contagion": _contagion(pos, dir if dir.length_squared() > 0.01 else flat * 1.8)
		&"door_dust": _door_dust(pos, flat)
		&"plaster": _plaster(pos, flat)
		&"house_miasma":
			if scale <= 1.2 or areas.renew(A.CLOUD, pos, scale, 1.3):
				_house_miasma(pos)
		_:
			push_warning("Vfx: unknown burst kind %s" % kind)
	areas.friendly = false
	_fleck_scale = 1.0


## Ground marks by kind name (decal()).
func mark(kind: StringName, pos: Vector3, rot: float, size: float, life: float, spread := 0.15) -> void:
	var d: Variant = decals if decals != null else v.get("decals")
	# Each kind on its own layer (no z-fighting where marks overlap).
	var y := _ground(pos) + 0.02 + float(LAYER.get(kind, 0.006)) + randf() * 0.0015
	var at := Vector3(pos.x, y, pos.z)
	match kind:
		&"blot":
			d.call("add", &"blob", at, rot, size, life, 0.6, SEPIA, 0.7)
		&"feed_stain":
			d.call("add", &"blob", at, rot, size, life, spread, REMAINS.darkened(0.32), 0.66)
		&"splat":
			_splat_mark(at, size, life, INK, spread)
		&"remains":
			_splat_mark(at, size, life, REMAINS, spread)
		&"drop":
			d.call("add", &"drop", at, rot, size, life, spread, INK)
		&"crack":
			d.call("add", &"crack", at, rot, size, life, spread, INK)
		&"blood":
			d.call("add", &"blood", at, randf() * TAU, size, life, spread, BLOOD, randf_range(0.75, 1.0))
			for i in _n(4):
				var o := _rand_flat() * size * randf_range(1.2, 2.0)
				d.call("add", &"blood_drop", at + o + Vector3(0, 0.003, 0), 0.0, size * randf_range(0.12, 0.24), life, spread, BLOOD)
		&"scorch":
			d.call("add", &"scorch", at, rot, size, life, 0.3, SCORCH)
		_:
			push_warning("Vfx: unknown decal kind %s" % kind)


# ---------------------------------------------------------------------- plague
## A directional ink cut and a narrow jet. The Lead Rat leaves a second pale tooth mark.
func _bite(pos: Vector3, away: Vector3, scale: float, is_lead := false) -> void:
	var k := 1.20 if is_lead else 0.90
	var side := away.cross(Vector3.UP)
	var contact := Vector3(pos.x, 0.52, pos.z) - away * 0.14
	var n := _n(clampi(roundi(scale) + (4 if is_lead else 2), 3, 6))
	for i in n:
		var jet := away.rotated(Vector3.UP, randf_range(-0.48, 0.48))
		var vel := jet * randf_range(1.7, 3.8) + Vector3.UP * randf_range(0.7, 1.8)
		if i == 0:
			_se(contact, vel, Vector3(0.085, 0.065, 0.31) * k, 0.32, C.DROP, RED, 8.0, 0.7, jet)
		else:
			_drop(contact + side * randf_range(-0.10, 0.10), vel, randf_range(0.065, 0.12) * k,
				randf_range(0.27, 0.46), RED if i % 3 else SEPIA)
	var up: Vector3 = v.get("cam_up")
	var slash := (away + up * 0.65).normalized()
	_se(contact, away * 1.4, Vector3(0.082, 0.05, 0.77) * k, 0.16, C.TICK, INK, 0.0, 3.0, slash)
	if is_lead:
		_se(contact + side * 0.15, away, Vector3(0.06, 0.045, 0.50), 0.13, C.TICK, PALE, 0.0, 3.0, slash)


## Rising dark-crimson miasma wisp on feverish/critical townsfolk.
func _fever_wisp(pos: Vector3, scale: float) -> void:
	var c := Vector3(pos.x, 1.2, pos.z) + _rand_flat() * 0.35
	_puff(c, Vector3.UP * randf_range(0.8, 1.35) + _rand_flat() * 0.25,
		randf_range(0.11, 0.18) * scale, randf_range(0.55, 0.8), RED if randf() < 0.55 else RED_SOFT, 0.0, 0.6)


## Plague rupture climax when an infected person hits 100%.
func _plague_death(pos: Vector3) -> void:
	var c := Vector3(pos.x, 0.85, pos.z)
	for i in _n(6):
		var o := _rand_flat()
		_drop(c, o * randf_range(1.4, 2.8) + Vector3.UP * randf_range(1.4, 2.6), randf_range(0.075, 0.12), 0.5,
			RED if i % 3 != 0 else INK)


## Bubo Rupture keystone: wide crimson contagion explosion on death.
func _bubo_burst(pos: Vector3, radius: float) -> void:
	var c := Vector3(pos.x, 0.65, pos.z)
	if not areas.add(A.RUPTURE, pos, radius, 0.5):
		return
	var n := _n(clampi(roundi(radius * 2.5), 7, 11))
	for i in n:
		var o := Vector3.RIGHT.rotated(Vector3.UP, TAU * (float(i) + randf_range(-0.3, 0.3)) / float(n))
		_puff(c + o * 0.3, o * radius * randf_range(0.9, 1.5) + Vector3.UP * 0.3, randf_range(0.12, 0.22), 0.5, RED if i % 2 == 0 else RED_SOFT, 0.0, 2.5)


## Boss shrugging off weak solo bites (sage/parchment deflect sparks).
func _cleanse_deflect(pos: Vector3) -> void:
	var c := Vector3(pos.x, 1.15, pos.z)
	for i in _n(4):
		var o := _rand_flat()
		_pe(c + o * 0.35, o * randf_range(1.2, 2.0) + Vector3.UP * 0.8, Vector3.ONE * 0.09, 0.38, C.DROP,
			_sage(true) if i % 2 == 0 else PALE, 1.5, 1.8)


## Dramatic crimson break when the Colony overwhelms an Exterminator's Cleanse.
func _boss_break(pos: Vector3) -> void:
	var c := Vector3(pos.x, 0.62, pos.z)
	areas.add(A.RUPTURE, pos, 3.4, 0.6, RED, Vector3.ZERO, 0.0, true)
	areas.add(A.STAR, pos, 2.2, 0.3, RED, Vector3.ZERO, 0.0, true)
	var count := _n(9)
	for i in count:
		var a := TAU * float(i) / float(count)
		var o := Vector3(cos(a), 0.0, sin(a))
		_puff(c + o * 0.35, o * 2.4 + Vector3.UP * randf_range(0.3, 1.0), randf_range(0.10, 0.19), 0.48,
			RED if i % 2 == 0 else RED_SOFT, 0.0, 2.2)


## First infection: a soft red ring of puffs round the chest, swelling out.
func _infect(pos: Vector3) -> void:
	var c := Vector3(pos.x, 1.3, pos.z)
	var n := _n(8)
	for i in n:
		var a := TAU * float(i) / float(n) + randf_range(-0.25, 0.25)
		var o := Vector3(cos(a), 0.0, sin(a))
		_puff(c + o * randf_range(0.3, 0.45) + Vector3(0, randf_range(-0.15, 0.15), 0), o * randf_range(0.6, 1.0) + Vector3.UP * 0.2,
			randf_range(0.12, 0.22), randf_range(0.55, 0.7), RED_SOFT, 0.0, 1.5)


## A pale puff from the mouth drifting forward, one red fleck in it.
func _cough(mouth: Vector3, fwd: Vector3) -> void:
	for i in _n(2):
		_puff(mouth + fwd * 0.1 * i, fwd * 0.7 + Vector3.UP * 0.15 + _rand_flat() * 0.15,
			randf_range(0.15, 0.2), 0.9, PALE, 0.0, 1.2)
	_pe(mouth + fwd * 0.08, fwd * 0.85 + Vector3.UP * 0.05, Vector3.ONE * 0.06, 0.85, C.DROP, RED, 0.0, 1.0)


## Contagion: red cough clouds drifting from one person to the next. `span`
## is from the coughing mouth to the other person's chest.
func _contagion(mouth: Vector3, span: Vector3) -> void:
	var life := 0.85
	_puff(mouth, span.normalized() * 0.4, 0.16, 0.6, PALE, 0.0, 1.0)
	for i in _n(3):
		var k := randf_range(0.8, 1.05)
		var vel := span * k / life + Vector3(0, randf_range(-0.1, 0.25), 0) + _rand_flat() * 0.2
		_pe(mouth + span * 0.06 * i, vel, Vector3.ONE * randf_range(0.17, 0.23), life, C.DROP, RED_SOFT)


## A red miasma puff rising from the roof of a fallen house (`pos` with y).
func _house_miasma(pos: Vector3) -> void:
	for i in _n(8):
		var o := _rand_flat() * randf_range(0.0, 0.9)
		_puff(pos + o, Vector3.UP * randf_range(0.6, 1.1) + o * 0.3, randf_range(0.14, 0.24), randf_range(0.50, 0.76),
			RED_SOFT if i % 3 != 0 else RED, 0.0, 0.6)


## The Exterminator beaten: a big red miasma bloom. The Round ends (and the
## world pauses) on the same frame, so it is shown already half bloomed.
func _ext_beaten(pos: Vector3) -> void:
	var c := Vector3(pos.x, 0.4, pos.z)
	var count := _n(14)
	for i in count:
		var a := TAU * float(i) / float(count) + randf() * 0.3
		var o := Vector3(cos(a), 0.0, sin(a))
		var r := randf_range(0.2, 0.9)
		_pe(c + o * r + Vector3(0, randf_range(0.0, 0.6), 0), o * randf_range(1.2, 2.0) + Vector3.UP * randf_range(0.5, 1.3),
			Vector3(1.0, 0.52, 0.85) * randf_range(0.26, 0.48), 1.0, C.PUFF, RED_SOFT if i % 4 != 0 else RED, 0.0, 1.4, Vector3.ZERO, -INF, 0.3)
	_splat_mark(Vector3(pos.x, _ground(pos) + 0.024, pos.z), 1.0, 30.0, Color(0.55, 0.12, 0.09), 0.0)


# ---------------------------------------------------------------------- deaths
## What's left of an eaten corpse: an irregular blob plus satellite drops.
func _corpse_splat(pos: Vector3, scale: float) -> void:
	mark(&"remains", pos, 0.0, 0.48 * scale, 10.0, 0.16)
	for i in _n(3):
		_drop(Vector3(pos.x, 0.22, pos.z), _rand_flat() * randf_range(0.9, 1.6) + Vector3.UP * 1.4, 0.05, 0.35, INK)


## A rat's death: radial ink droplets and an ink splat on the ground.
func _rat_splat(pos: Vector3, scale: float) -> void:
	var c := Vector3(pos.x, 0.15, pos.z)
	for i in _n(7):
		var o := _rand_flat()
		_drop(c, o * randf_range(1.2, 2.4) * scale + Vector3.UP * randf_range(1.0, 1.8), randf_range(0.055, 0.08) * scale,
			randf_range(0.35, 0.5), INK)
	mark(&"splat", pos, 0.0, 0.34 * scale, 9.0, 0.1)


## The Lead Rat is hurt: a bigger ink burst and an ink ring.
func _lead_hurt(pos: Vector3) -> void:
	var c := Vector3(pos.x, 0.3, pos.z)
	for i in _n(10):
		var o := _rand_flat()
		_drop(c, o * randf_range(1.8, 3.0) + Vector3.UP * randf_range(1.4, 2.4), randf_range(0.07, 0.11), 0.5, INK)
	areas.add(A.STAR, pos, 1.5, 0.26, RED, Vector3.ZERO, 0.0, true)
	areas.add(A.TICKS, pos, 1.9, 0.34, RED, Vector3.ZERO, 0.0, true)
	for i in _n(5):
		var o := _rand_flat()
		_se(c, o * randf_range(2.2, 3.6) + Vector3.UP * 1.6, Vector3(0.07, 0.055, 0.3), 0.36, C.DROP, RED, 8.0, 0.6, o)
	mark(&"blood", pos, 0.0, 0.4, 40.0, 0.08)


## The Lead Rat bleeds (lead_rat.gd _bleed, feedback_beta B4): at each tick two
## teardrops are thrown off its flanks and three drops print a metre out, clear
## of its body even standing, a trail as it goes. Never a pool: the wound was
## paid at the blow.
func _lead_bleed(pos: Vector3, fwd: Vector3, scale: float) -> void:
	var side := fwd.cross(Vector3.UP).normalized()
	var c := Vector3(pos.x, 0.5 * scale, pos.z)
	for i in _n(2):
		var s := side * (1.0 if i == 0 else -1.0)
		var o := (s - fwd * randf_range(0.1, 0.5)).normalized()
		_se(c + o * 0.45 * scale, o * randf_range(2.4, 3.2) + Vector3.UP * randf_range(1.4, 1.8), Vector3(0.07, 0.055, 0.3) * clampf(scale, 1.0, 1.6), 0.36, C.DROP, RED, 8.0, 0.6, o)
	var d: Variant = v.get("decals")
	if d == null:
		return
	for i in _n(3):
		var at := pos + side * (1.0 if i % 2 == 0 else -1.0) * randf_range(0.75, 1.2) * scale - fwd * randf_range(0.0, 0.5) * scale
		at.y = _ground(at) + 0.02 + float(LAYER[&"blood"]) + 0.003
		d.call("add", &"blood_drop", at, 0.0, randf_range(0.10, 0.16) * scale, 9.0, 0.1, BLOOD)


## The Lead Rat dies: a large splat (shown at once: the Round ends with it).
func _lead_death(pos: Vector3) -> void:
	var c := Vector3(pos.x, 0.2, pos.z)
	for i in _n(12):
		var o := _rand_flat()
		_pe(c, o * randf_range(2.0, 3.4) + Vector3.UP * randf_range(1.2, 2.2), Vector3.ONE * randf_range(0.08, 0.12),
			0.6, C.DROP, INK, 9.0, 0.4, Vector3.ZERO, _ground(pos) + 0.03, 0.12)
	_splat_mark(Vector3(pos.x, _ground(pos) + 0.026, pos.z), 0.85, 60.0, INK, 0.0)


## A strip tears loose first, followed by short spatters along the pull.
func _nibble(pos: Vector3, pull: Vector3) -> void:
	var jaw := Vector3(pos.x, 0.22, pos.z) + pull * 0.20
	_se(jaw, pull * 2.7 + Vector3.UP * 1.6, Vector3(0.10, 0.065, 0.26),
		0.42, C.DROP, REMAINS, 8.0, 0.6, pull, _ground(pos) + 0.03)
	for i in _n(3):
		_drop(jaw, pull.rotated(Vector3.UP, randf_range(-0.65, 0.65)) * randf_range(1.0, 2.2)
			+ Vector3.UP * randf_range(0.9, 1.7), 0.075, 0.38, INK if i == 0 else SEPIA)


## Feeding bites down: red strips torn along the pull, drops and a fleck of bone.
func _gore(pos: Vector3, pull: Vector3, scale: float) -> void:
	var jaw := Vector3(pos.x, 0.34, pos.z)
	areas.add(A.SPLASH, pos, 0.95 * scale, 0.34, RED, pull)
	for i in _n(clampi(roundi(3.0 * scale), 2, 7)):
		var out := pull.rotated(Vector3.UP, randf_range(-1.0, 1.0))
		_se(jaw, out * randf_range(1.8, 4.2) * sqrt(scale) + Vector3.UP * randf_range(1.2, 2.8),
			Vector3(0.10, 0.07, randf_range(0.22, 0.42)) * sqrt(scale), randf_range(0.34, 0.5), C.DROP, RED, 9.0, 0.6, out, _ground(pos) + 0.03)
	for i in _n(clampi(roundi(4.0 * scale), 2, 9)):
		var out := pull.rotated(Vector3.UP, randf_range(-1.5, 1.5))
		_drop(jaw, out * randf_range(1.2, 3.4) * sqrt(scale) + Vector3.UP * randf_range(1.2, 2.6),
			randf_range(0.06, 0.13), randf_range(0.32, 0.52), BLOOD if i % 3 else INK)
	_pe(jaw, pull * 1.6 + Vector3.UP * 2.4, Vector3(0.10, 0.05, 0.05), 0.5, C.DROP, PALE, 9.0, 0.4, Vector3.ZERO, _ground(pos) + 0.03)


## The Swollen Dead (breeds.gd): a body thrown by a Bloater's burst comes down
## and bursts in its turn. The street goes out in a black sheet the way it fell,
## the burst's red spikes over it, never thinned so every link of a chain shows,
## and a red blot stays where it lay, so a chain leaves its line down the street.
func _swollen_land(pos: Vector3, fwd: Vector3, scale: float) -> void:
	areas.add(A.SPLASH, pos, scale * 0.55, 0.42, INK, fwd, 0.0, true)
	areas.add(A.RUPTURE, pos, scale, 0.42, Areas.RED, Vector3.ZERO, 0.0, true)
	areas.add(A.STAR, pos, scale * 0.32, 0.2)
	mark(&"blood", pos, 0.0, 0.5, 9.0)
	for i in _n(4):
		var out := fwd.rotated(Vector3.UP, randf_range(-1.2, 1.2))
		_drop(Vector3(pos.x, 0.3, pos.z), out * randf_range(1.6, 3.6) + Vector3.UP * randf_range(1.4, 2.6), randf_range(0.07, 0.13), randf_range(0.34, 0.5), BLOOD if i % 2 else INK)


## Half a ton of cow: the street goes out in a black sheet with a red one over it, and
## clods, dust and scraps are thrown over the roofs.
func _cow_lands(pos: Vector3, scale: float) -> void:
	areas.add(A.CRATER, pos, scale, 0.95)
	areas.add(A.STAR, pos, scale * 0.8, 0.25)
	var first := _rand_flat()
	areas.add(A.SPLASH, pos, scale * 1.15, 0.6, INK, first)
	areas.add(A.SPLASH, pos, scale * 0.72, 0.4, RED, -first.rotated(Vector3.UP, 0.4))
	areas.add(A.TICKS, pos, scale * 1.25, 0.4, BLOOD)
	_dust_ring(pos, _n(14), scale * 0.3, scale * 1.9, Vector2(0.26, 0.46), 0.55)
	for i in _n(11):
		var out := _rand_flat()
		_se(pos + out * scale * 0.2 + Vector3.UP * 0.4, out * randf_range(4.0, 9.0) + Vector3.UP * randf_range(4.0, 9.0),
			Vector3(0.16, 0.13, randf_range(0.35, 0.7)), randf_range(0.55, 0.8), C.DROP, INK if i % 3 else RED, 16.0, 0.4, out, _ground(pos) + 0.03)
	for i in _n(12):
		var out := _rand_flat()
		_drop(pos + Vector3.UP * 0.5 + out * scale * 0.2, out * randf_range(2.5, 7.0) + Vector3.UP * randf_range(3.0, 6.5), randf_range(0.12, 0.24), randf_range(0.5, 0.75), BLOOD if i % 3 else PALE)


## A heavy blow of the enemy's (Impact): a crater in his ink, and what it made of
## the Colony in red, smeared the way it fell. `core` is what it killed within.
func _foe_blow(pos: Vector3, ahead: Vector3, core: float, dead: int) -> void:
	var ink := EnemyInk.mark_or(Areas.RED)
	if core < 1.0:
		areas.add(A.STAR, pos, core * 1.5, 0.2, ink)
		_dust_ring(pos, _n(4), core * 0.5, core * 3.0, Vector2(0.12, 0.18), 0.4)
	elif ahead != Vector3.ZERO:
		areas.add(A.SWIPE, pos, core, 0.32, ink, ahead, 1.05)
		_dust_ring(pos, _n(8), core * 0.6, core * 1.4, Vector2(0.16, 0.26), 0.5)
	else:
		areas.add(A.CRATER, pos, core, 0.55 + 0.12 * core, ink)
		areas.add(A.STAR, pos, core * 0.75, 0.2, Areas.BONE)
		_dust_ring(pos, _n(roundi(4.0 + 3.0 * core)), core * 0.4, core * 2.0, Vector2(0.18, 0.2 + 0.07 * core), 0.55)
		areas.add(A.FISSURE, pos, core * 1.18, 5.0, Areas.BONE, _rand_flat())
		for i in _n(roundi(2.5 * core)):
			var out := _rand_flat()
			_se(pos + out * core * 0.2 + Vector3.UP * 0.3, out * randf_range(2.5, 3.0 + 1.6 * core) + Vector3.UP * randf_range(2.5, 3.5 + 1.4 * core),
				Vector3(0.14, 0.11, randf_range(0.25, 0.5)), randf_range(0.5, 0.75), C.DROP, INK if i % 3 else PALE2, 15.0, 0.4, out, _ground(pos) + 0.03)
	if dead <= 0:
		return
	var wet := clampf(dead / 30.0, 0.15, 1.0)
	var way := ahead if ahead != Vector3.ZERO else _rand_flat()
	var middle := pos + ahead * core * 0.55
	if dead > 5:
		areas.add(A.SPLASH, middle, core * (0.45 + 0.35 * wet), 0.45, BLOOD, way)
	for i in _n(roundi(3.0 + 8.0 * wet)):
		var out := _rand_flat()
		_drop(middle + Vector3.UP * 0.3 + out * core * 0.3, out * randf_range(1.5, 3.0 + core) + Vector3.UP * randf_range(1.5, 3.5),
			randf_range(0.08, 0.16), randf_range(0.4, 0.6), BLOOD if i % 3 else INK)


## Cerberus's fire comes down on its circle (elites.gd; the user's call of 2026-12-16),
## `radius` the circle's: printed the circle's width across, black tongues torn out of
## a bone flash with the enemy's ink at the rim (vfx_area.gdshader hellfire()), and
## stones thrown out over the rim that come down round it.
## Never orange, never our red.
func _hellfire(pos: Vector3, radius: float) -> void:
	areas.add(A.HELLFIRE, pos, radius, 0.75, EnemyInk.mark(), Vector3.ZERO, 0.0, true)
	var floor_y := _ground(pos) + 0.03
	for i in _n(8):
		var out := _rand_flat()
		var big: float = [0.24, 0.15, 0.10][i % 3]
		_se(pos + out * radius * 0.35 + Vector3.UP * 0.4, out * randf_range(3.0, 5.5) + Vector3.UP * randf_range(3.5, 6.0),
			Vector3(big, big * 0.8, big * randf_range(1.2, 1.8)), randf_range(0.7, 1.0), C.DROP, INK if i % 4 else PALE2, 16.0, 0.3, out, floor_y)
	_dust_ring(pos, _n(8), radius * 0.6, radius * 2.4, Vector2(0.16, 0.24), 0.45)
	_ink_ring(pos, radius * 0.5, radius * 2.6, _n(12), 0.3, 0.2)


## A great blow from above (the Executioner's leap; the user's ask of
## 2026-12-14: a crater that stays, and dust pushed out that settles). The pit
## is printed and lies ten seconds (he stands in it four); the dust is thrown out hard along
## the ground, hangs, sinks and shrinks away (never fades); an ink ring flies
## out with it, and stones of three sizes go up and come down round it.
## Longer than a burst's second on purpose: the settling is the weight.
func _great_crater(pos: Vector3, radius: float) -> void:
	# Printed (vfx_area.gdshader pit()): nothing on the street hides it.
	areas.add(A.PIT, pos, radius / PIT_SHARE, 10.0, PALE, Vector3.ZERO, 0.0, true)
	_ink_ring(pos, radius * 0.5, radius * 3.4, _n(18), 0.34, 0.2)
	# Sand and grit pushed out low and hard, along the ground, then down.
	var sprays := _n(20)
	for i in sprays:
		var a := TAU * float(i) / sprays + randf() * 0.3
		var o := Vector3(cos(a), 0.0, sin(a))
		_grit(pos + o * radius * 0.65, o, 0.12, randf_range(5.0, 10.0), _n(9), 0.11, randf_range(1.1, 1.7))
	# The fine of it hangs over the pit and the ground round it, and settles.
	var clots := _n(12)
	for i in clots:
		var a := TAU * float(i) / clots + randf() * 0.5
		var o := Vector3(cos(a), 0.0, sin(a))
		_settle(pos + o * radius * randf_range(0.5, 1.25), o * randf_range(0.6, 1.8), _n(10), 0.075, randf_range(2.2, 3.0))
	for i in _n(9):
		var out := _rand_flat()
		var big: float = [0.34, 0.2, 0.13][i % 3]
		_se(pos + out * radius * 0.5 + Vector3.UP * 0.4, out * randf_range(3.0, 6.5) + Vector3.UP * randf_range(4.0, 7.0),
			Vector3(big, big * 0.8, big * randf_range(1.2, 2.0)), randf_range(0.9, 1.3), C.DROP, INK if i % 4 else PALE2, 16.0, 0.3, out, _ground(pos) + 0.03)


## The sweep bitten into the street (Executioner; the user's ask of 2026-12-14),
## `pos` his feet and `ahead` his heading: the edge touches the stones off to his
## right and runs round to where the axe stuck, off to his left (his "hit"
## drawing, executioner_meshes.gd). Printed (vfx_area.gdshader gouge()), with the
## chips it threw and a little dust off the bite.
func _axe_scar(pos: Vector3, ahead: Vector3, scale: float) -> void:
	var touched := pos + ahead.rotated(Vector3.UP, SCAR_FROM.x) * SCAR_FROM.y * scale
	var stuck := pos + ahead.rotated(Vector3.UP, SCAR_TO.x) * SCAR_TO.y * scale
	var along := Vector3(stuck.x - touched.x, 0.0, stuck.z - touched.z)
	# In the print the edge touches at -1 and the bite ends at 0.82 of its half length.
	var half := along.length() / 1.82
	var dir := along.normalized()
	areas.add(A.GOUGE, touched + dir * half, half, 6.0, PALE, dir, 0.3 * scale / half, true)
	_dust_ring(stuck, _n(7), 0.3, 2.6, Vector2(0.16, 0.24), 0.8)
	for i in _n(5):
		var out := (dir + _rand_flat() * 0.7).normalized()
		_se(stuck + Vector3.UP * 0.3, out * randf_range(2.5, 4.5) + Vector3.UP * randf_range(2.5, 4.0),
			Vector3(0.12, 0.1, randf_range(0.2, 0.35)), randf_range(0.6, 0.85), C.DROP, INK if i % 3 else PALE2, 15.0, 0.4, out, _ground(stuck) + 0.03)


## One of the three great swings of the Executioner's Ward (ward_cast.gd; the
## user's ask of 2026-12-14: a few huge swings, more spectacular), `pos` his
## feet, `ahead` the middle of the third of the circle it cuts, `reach` how far
## the cut prints and `half` half its angle. The cut printed through it, and
## what it tore up thrown on round the way it went (his right to his left):
## sand low, stones high, dust hanging after.
func _ward_swing(pos: Vector3, ahead: Vector3, reach: float, half: float) -> void:
	areas.add(A.CLEAVE, pos, reach, 0.9, RED, ahead, half, true)
	var r := reach * 0.42
	var stuck := pos + ahead.rotated(Vector3.UP, half * 0.92) * r
	_swing_grit(pos, ahead, r, half)
	var stones := _n(7)
	for i in stones:
		var out := ahead.rotated(Vector3.UP, lerpf(-half, half, (i + randf()) / stones))
		var on := Vector3.UP.cross(out)
		_se(pos + out * r * randf_range(0.8, 1.1) + Vector3.UP * 0.2, on * randf_range(3.5, 6.5) + out * randf_range(1.0, 3.0) + Vector3.UP * randf_range(3.0, 5.5),
			Vector3(0.16, 0.13, 0.26) * randf_range(0.7, 1.4), randf_range(0.8, 1.1), C.DROP, INK if i % 3 else PALE2, 15.0, 0.3, on, _ground(pos) + 0.03)
	_dust_ring(stuck, _n(6), 0.4, 3.2, Vector2(0.18, 0.26), 0.9)


func _swing_grit(pos: Vector3, ahead: Vector3, r: float, half: float) -> void:
	var sprays := _n(16)
	for i in sprays:
		var a := lerpf(-half, half, (i + randf()) / sprays)
		var out := ahead.rotated(Vector3.UP, a)
		var on := Vector3.UP.cross(out)
		_grit(pos + out * r * randf_range(0.7, 1.25), (on * 0.85 + out * 0.55).normalized(), 0.35, randf_range(5.0, 9.5), _n(5), 0.1, randf_range(0.9, 1.4))
		if i % 4 == 1:
			_settle(pos + out * r * randf_range(0.9, 1.3), (on + out) * 0.8, _n(6), 0.07, randf_range(1.6, 2.2))


## Iron dragged over stone (charge_lane.gd): slivers struck off the bite,
## bone inside an ink line, thrown back, up and aside and gone in a blink;
## one in four long, the rest short, so the spray is never a comb.
func _sparks(pos: Vector3, ahead: Vector3, scale: float) -> void:
	var floor_y := _ground(pos) + 0.02
	var side := Vector3.UP.cross(ahead)
	var lift := _lift
	for i in _n(5):
		var vel := -ahead * randf_range(4.0, 12.0) * scale + side * randf_range(-6.0, 6.0) + Vector3.UP * randf_range(2.0, 7.0)
		var long := randf_range(0.9, 1.5) if i % 4 == 0 else randf_range(0.4, 0.75)
		var life := randf_range(0.16, 0.32)
		var at := pos + Vector3.UP * 0.12 + side * randf_range(-0.4, 0.4) - ahead * randf_range(0.0, 0.5)
		var thick := randf_range(0.09, 0.13)
		_lift = lift
		_se(at, vel, Vector3(thick, thick, long), life, C.DROP, INK, 10.0, 0.6, vel.normalized(), floor_y)
		_lift = lift + 0.35
		_se(at, vel, Vector3(thick * 0.5, thick * 0.5, long * 0.78), life, C.DROP, PALE, 10.0, 0.6, vel.normalized(), floor_y)
	_lift = lift


## The last of a body is eaten: a burst of scraps where it lay.
func _gnawed(pos: Vector3, scale: float) -> void:
	for i in _n(6):
		var o := _rand_flat()
		_se(Vector3(pos.x, 0.25, pos.z), o * randf_range(1.4, 2.8) * scale + Vector3.UP * randf_range(1.0, 2.2),
			Vector3(0.09, 0.06, 0.26), randf_range(0.36, 0.5), C.DROP, RED if i % 3 else INK, 9.0, 0.6, o, _ground(pos) + 0.03)
	for i in _n(2):
		_se(Vector3(pos.x, 0.3, pos.z), _rand_flat() * 1.4 + Vector3.UP * 1.9, Vector3(0.05, 0.05, 0.24), 0.5, C.DROP, PALE, 9.0, 0.4,
			Vector3.ZERO, _ground(pos) + 0.03)
	mark(&"blood", pos, 0.0, 0.42 * scale, 90.0, 0.2)


## A Pup is born: crisp crimson-ink birth pop + bright dust burst so spawns read unmistakably.
func _pup_born(pos: Vector3) -> void:
	var c := Vector3(pos.x, 0.22, pos.z)
	for i in _n(5):
		var o := _rand_flat()
		_pe(c, o * randf_range(0.8, 1.8) + Vector3.UP * randf_range(0.9, 1.6),
			Vector3.ONE * randf_range(0.09, 0.15), 0.34, C.PUFF, RED_SOFT if i % 2 == 0 else PALE, -0.4, 3.2)
	for i in _n(6):
		var a := TAU * float(i) / 6.0 + randf_range(-0.2, 0.2)
		var o := Vector3(sin(a), 0.0, cos(a))
		_se(c, o * randf_range(1.4, 2.5) + Vector3.UP * randf_range(1.2, 2.0),
			Vector3(0.04, 0.04, 0.26), 0.32, C.TICK, RED if i % 2 == 0 else INK, 7.5, 1.5)
	_ink_ring(pos, 0.16, 0.65, _n(8), 0.24, 0.25)


## A Pup matures into a full Adult: bold snapping ink ring + upward growth sparks.
func _pup_mature(pos: Vector3) -> void:
	var c := Vector3(pos.x, 0.24, pos.z)
	_ink_ring(pos, 0.25, 0.95, _n(12), 0.32, 0.32)
	for i in _n(5):
		var o := _rand_flat()
		_se(c, o * randf_range(0.9, 1.8) + Vector3.UP * randf_range(1.4, 2.2),
			Vector3(0.04, 0.04, 0.28), 0.30, C.TICK, INK, 6.0, 1.8)


# ---------------------------------------------------------------------- weapons
## Something of `size` comes down on four feet: dust kicked out to the sides and
## behind, and grit over it.
func _giant_land(pos: Vector3, fwd: Vector3, size: float) -> void:
	var side := Vector3(-fwd.z, 0, fwd.x)
	for i in _n(8):
		var flank := -1.0 if i % 2 else 1.0
		var out := (side * flank - fwd * randf_range(-0.4, 0.9)).normalized()
		_grit(pos + out * size * 0.3 - fwd * size * randf_range(-0.3, 0.3), out, 0.35, size * randf_range(1.0, 1.7), _n(4), clampf(size * 0.035, 0.05, 0.11), randf_range(0.5, 0.8))
	for i in _n(3):
		var out := (side * (1.0 if i % 2 else -1.0) - fwd * 0.3).normalized()
		_settle(pos + out * size * 0.4, out * size * 0.35, _n(5), clampf(size * 0.025, 0.04, 0.07), randf_range(0.8, 1.2))
	for i in _n(5):
		var out := (side * randf_range(-1.0, 1.0) - fwd * 0.6).normalized()
		_se(Vector3(pos.x, 0.1, pos.z) + out * size * 0.3, out * randf_range(2.0, 4.0) + Vector3.UP * randf_range(1.6, 3.2),
			Vector3(0.05, 0.05, 0.16), randf_range(0.3, 0.45), C.DROP, INK, 11.0, 0.5, out, _ground(pos) + 0.03)


func _stomp(pos: Vector3, radius: float) -> void:
	areas.add(A.CRATER, pos, radius, 0.5, EnemyInk.mark_or(Areas.RED))
	_dust_ring(pos, _n(9), radius * 0.45, radius * 2.6, Vector2(0.18, 0.26), 0.55)
	mark(&"crack", pos, randf() * TAU, radius * 0.85, 6.0, 0.06)


## Club: an ink impact star of spikes, dust, and a wider crack.
func _club(pos: Vector3, radius: float) -> void:
	areas.add(A.CRATER, pos, radius, 0.55, EnemyInk.mark_or(Areas.RED))
	areas.add(A.STAR, pos, radius * 0.8, 0.22, EnemyInk.mark_or(Areas.RED))
	_dust_ring(pos, _n(7), radius * 0.4, radius * 2.2, Vector2(0.2, 0.28), 0.55)
	mark(&"crack", pos, randf() * TAU, radius * 1.0, 7.0, 0.05)


## Broom: dust swept along the arc (from `origin`, facing `fwd`, `radius`
## long, `arc_deg` wide) and straw flecks flung out.
func _broom(origin: Vector3, fwd: Vector3, radius: float, arc_deg: float) -> void:
	var half := deg_to_rad(arc_deg) * 0.5
	var base := atan2(fwd.x, fwd.z)
	areas.add(A.SWIPE, origin, radius, 0.3, EnemyInk.mark_or(Areas.BONE), fwd, half)
	var n := _n(9)
	for i in n:
		var a := base + lerpf(-half, half, float(i) / float(maxi(n - 1, 1)))
		var o := Vector3(sin(a), 0.0, cos(a))
		var tangent := Vector3(cos(a), 0.0, -sin(a))
		var p := Vector3(origin.x, 0.15, origin.z) + o * radius * randf_range(0.75, 0.95)
		_puff(p, o * 1.4 + tangent * 1.0 + Vector3.UP * 0.25, randf_range(0.14, 0.2), randf_range(0.45, 0.55), PALE, 0.0, 3.0)
	for i in _n(6):
		var a := base + randf_range(-half, half)
		var o := Vector3(sin(a), 0.0, cos(a))
		var p := Vector3(origin.x, 0.2, origin.z) + o * radius * randf_range(0.5, 0.9)
		_se(p, o * randf_range(1.5, 2.6) + Vector3.UP * randf_range(1.6, 2.4), Vector3(0.03, 0.03, 0.2),
			randf_range(0.5, 0.65), C.DROP, STRAW, 8.0, 0.5, Vector3.ZERO, _ground(p) + 0.02)


## Keep the hostile torch's vertex colours. White here is the identity multiplier.
func _flame(pos: Vector3, scale: float, enemy := false, velocity := Vector3.ZERO, flight := 0.0) -> void:
	var s := randf_range(0.7, 1.1) * scale
	var at := Vector3(pos.x, maxf(pos.y, 0.08) if enemy else 0.08, pos.z)
	var vel := Vector3.UP * randf_range(0.5, 0.9) + _rand_flat() * 0.15
	var life := randf_range(0.35, 0.5)
	if enemy:
		# A travelling flame keeps pace with its hit until the next sample.
		if flight > 0.0:
			vel = velocity
			life = flight
		enemy_flames.emit(at, vel, Vector3.ONE * 0.55 * s, life, C.FLAME, _lifted(Color.WHITE), 0.0, 0.0 if flight > 0.0 else 1.5)
	else:
		_fe(at, vel, Vector3(0.26, 0.55, 0.26) * s, life, C.FLAME, AMBER, 0.0, 1.5)


## Pale smoke rising off a fire.
func _smoke(pos: Vector3, scale: float) -> void:
	_puff(Vector3(pos.x, 0.55, pos.z), Vector3.UP * randf_range(0.7, 1.0) + _rand_flat() * 0.2,
		randf_range(0.16, 0.22) * scale, randf_range(0.8, 1.0), PALE2, 0.0, 0.4)


func _fire_test(pos: Vector3) -> void:
	for i in 10:
		_flame(pos + _rand_flat() * randf_range(0.0, 0.6), 1.0)
	for i in 3:
		_smoke(pos + _rand_flat() * 0.4, 1.0)
	mark(&"scorch", pos, randf() * TAU, 0.85, 4.0)


# ---------------------------------------------------------------------- doctor
## His herbs: sage, and in Endless the enemy's ink.
func _sage(soft: bool) -> Color:
	return EnemyInk.solid_or(GREEN_SOFT if soft else GREEN)


## Sage herb smoke swirling round the Plague Doctor's cleanse aura.
func _herb(centre: Vector3, radius: float) -> void:
	var a := randf() * TAU
	var r := randf_range(1.1, 1.7) * radius
	var o := Vector3(cos(a), 0.0, sin(a))
	var tangent := Vector3(-sin(a), 0.0, cos(a))
	_puff(Vector3(centre.x, randf_range(0.4, 1.2), centre.z) + o * r, tangent * randf_range(1.2, 1.8) + Vector3.UP * 0.25 - o * 0.25,
		randf_range(0.18, 0.26), randf_range(0.8, 1.0), _sage(randf() < 0.6), 0.0, 0.3)


## Green flecks rising from a cleansed townsperson.
func _heal(pos: Vector3) -> void:
	for i in _n(4):
		_pe(Vector3(pos.x, 0.9, pos.z) + _rand_flat() * 0.3, Vector3.UP * randf_range(0.9, 1.5) + _rand_flat() * 0.2,
			Vector3.ONE * randf_range(0.06, 0.09), randf_range(0.6, 0.8), C.DROP, _sage(false), -0.5, 1.0)


## The cleanse pulse: a ring of green puffs racing out to `radius` in `t` s.
func _cleanse_pulse(pos: Vector3, radius: float, t: float) -> void:
	areas.add(A.CROSSES, pos, radius, t + 0.25, EnemyInk.mark_or(Areas.SAGE))
	var n := _n(clampi(roundi(radius * 4.0), 8, 24))
	var start := 0.6
	for i in n:
		var a := TAU * float(i) / float(n) + randf() * 0.12
		var o := Vector3(cos(a), 0.0, sin(a))
		_pe(Vector3(pos.x, 0.25, pos.z) + o * start, o * (radius - start) / t, Vector3.ONE * randf_range(0.22, 0.3),
			t + 0.2, C.DROP, _sage(i % 2 == 0))


## The Lead Rat's Miasma: a ring of sickly red-sepia drops rushing out to
## `radius` over `t` s, with a few fever wisps and an ink rim at the edge.
func _miasma_pulse(pos: Vector3, radius: float, t: float) -> void:
	areas.add(A.WAVE, pos, radius, t + 0.2)
	var n := _n(clampi(roundi(radius * 4.0), 10, 24))
	var start := 0.4
	for i in n:
		var a := TAU * float(i) / float(n) + randf() * 0.12
		var o := Vector3(cos(a), 0.0, sin(a))
		_pe(Vector3(pos.x, 0.2, pos.z) + o * start, o * (radius - start) / t, Vector3.ONE * randf_range(0.2, 0.3),
			t + 0.15, C.DROP, RED_SOFT if i % 3 == 0 else SEPIA)
	for i in _n(5):
		var o := _rand_flat()
		_puff(Vector3(pos.x, 0.3, pos.z) + o * radius * 0.4, o * radius * 0.8 + Vector3.UP * 0.4, randf_range(0.3, 0.42),
			0.7, RED_SOFT if i % 2 == 0 else SEPIA, 0.0, 1.0)


## Censer trail: a small pale-green wisp where the censer swings.
func _incense_trail(pos: Vector3) -> void:
	_puff(pos, Vector3.UP * 0.35 + _rand_flat() * 0.15, randf_range(0.08, 0.12), 0.5, _sage(true) if randf() < 0.5 else PALE, 0.0, 1.0)


## The incense cloud bursts: pale and sage puffs billowing up, an ink rim.
func _incense(pos: Vector3, radius: float) -> void:
	for i in _n(14):
		var o := _rand_flat()
		var r := radius * randf_range(0.1, 0.75)
		_puff(Vector3(pos.x, 0.3, pos.z) + o * r, o * 0.8 + Vector3.UP * randf_range(0.4, 0.8), randf_range(0.36, 0.5),
			randf_range(0.8, 1.0), PALE if i % 3 != 0 else _sage(true), 0.0, 1.0)
	areas.add(A.CLOUD, pos, radius, 0.9, EnemyInk.mark_or(Areas.SAGE))


# ---------------------------------------------------------------------- arrivals, houses
func _ext_arrive(pos: Vector3) -> void:
	areas.add(A.TOLL, pos, 4.5, 0.8, EnemyInk.mark_or(Areas.RED))
	_dust_ring(pos, _n(12), 0.5, 3.0, Vector2(0.26, 0.36), 0.8)
	v.call("disturb", pos, 8.0)


## Rats pouring in or out of a door (`out` points out of the house).
func _door_dust(door: Vector3, out: Vector3) -> void:
	var side := out.cross(Vector3.UP)
	for i in _n(3):
		var at := door + side * randf_range(-0.34, 0.34) + Vector3.UP * 0.09
		_se(at, out * 2.3, Vector3(0.045, 0.035, 0.26), 0.26, C.TICK, SEPIA, 0.0, 2.0, out)
	for i in _n(3):
		var p := Vector3(door.x, 0.15, door.z) + side * randf_range(-0.5, 0.5)
		_puff(p, out * randf_range(0.6, 1.1) + side * randf_range(-0.4, 0.4) + Vector3.UP * 0.2, randf_range(0.13, 0.18),
			randf_range(0.4, 0.55), PALE, 0.0, 2.5)


## Plaster dust falling from the eaves (`pos` with y; `out` away from the wall).
func _plaster(pos: Vector3, out: Vector3) -> void:
	var side := out.cross(Vector3.UP)
	var floor_y := _ground(pos) + 0.02
	for i in _n(5):
		var p := pos + side * randf_range(-0.6, 0.6)
		_se(p, out * randf_range(0.2, 0.6) + Vector3.UP * randf_range(0.0, 0.5), Vector3(0.07, 0.05, 0.08),
			randf_range(0.7, 0.9), C.DROP, PLASTER, 7.0, 0.3, Vector3.ZERO, floor_y)
	for i in _n(2):
		_puff(pos + side * randf_range(-0.4, 0.4), out * 0.3 + Vector3.DOWN * 0.6, randf_range(0.12, 0.16), 0.6, PALE, 0.0, 1.0)


# ---------------------------------------------------------------------- building blocks
## Dust thrown out from a ring of `r0`: sand and grit along the ground
## (speed drops with drag), and a little of it hanging that settles.
func _dust_ring(pos: Vector3, n: int, r0: float, speed: float, size: Vector2, life: float) -> void:
	if ground >= 0.0:
		grit.emit_dust_ring(pos, n, r0, speed, size.y, life, ground, _lift / Layers.LIFT_MOST, _fleck_scale)
		return
	var grain := clampf(size.y * 0.42, 0.045, 0.12)
	for i in n:
		var a := TAU * float(i) / float(n) + randf() * 0.4
		var o := Vector3(cos(a), 0.0, sin(a))
		_grit(pos + o * r0, o, 0.3, speed, 3, grain, life * 1.35)
		if i % 3 == 0:
			_settle(pos + o * (r0 + speed * 0.12), o * speed * 0.25, 4, grain * 0.7, life * 1.6)


func _run_dust(pos: Vector3, fwd: Vector3, scale: float) -> void:
	_grit(pos - fwd * 0.2, -fwd, 0.9, 0.9, 2, 0.05 * scale, randf_range(0.3, 0.42))


## Grit (the user's ask of 2026-12-14: dust smaller and grittier, sand and
## small stones thrown about, never balls). From `pos` along `out` (flat; ZERO
## for every way, else up to `spread` radians off it) at about `speed`: `n`
## grains of sand, pale and grey, every fifth a stone of ink; each goes up a
## little, comes down, lies, and shrinks away where it fell.
func _grit(pos: Vector3, out: Vector3, spread: float, speed: float, n: int, size: float, life: float) -> void:
	var floor_y := _ground(pos) + 0.02
	for i in n:
		var o := _rand_flat() if out == Vector3.ZERO else out.rotated(Vector3.UP, randf_range(-spread, spread))
		var stone := i % 5 == 4
		var col := INK if stone or i % 3 == 2 else (DUST if i % 3 == 1 else PALE)
		var b := size * randf_range(0.35, 1.0) * (2.1 if stone else 1.0)
		var shape := Vector3(randf_range(0.7, 1.3), randf_range(0.45, 0.9), randf_range(0.8, 1.7)) * b
		var vel := o * speed * randf_range(0.4, 1.2) + Vector3.UP * randf_range(0.5, 2.2) * (1.7 if stone else 1.0)
		_ge(Vector3(pos.x, floor_y + 0.1, pos.z) + o * randf() * 0.3, vel, shape, life * randf_range(0.65, 1.15), C.DROP, col,
			13.0 if stone else 8.0, 0.5 if stone else 1.5, floor_y)


## Dust that hangs and settles: `n` specks close together, drifting on `vel`,
## caught by the air and sinking slowly; a speckled clot, not a ball.
func _settle(pos: Vector3, vel: Vector3, n: int, size: float, life: float) -> void:
	var floor_y := _ground(pos) + 0.02
	var at := Vector3(pos.x, floor_y + randf_range(0.25, 0.7), pos.z)
	for i in n:
		var b := size * randf_range(0.4, 1.0)
		_ge(at + Vector3(randf_range(-0.3, 0.3), randf_range(-0.12, 0.2), randf_range(-0.3, 0.3)),
			vel * randf_range(0.7, 1.2) + Vector3(randf_range(-0.25, 0.25), randf_range(0.0, 0.35), randf_range(-0.25, 0.25)),
			Vector3(randf_range(0.8, 1.3), randf_range(0.5, 0.9), randf_range(0.8, 1.4)) * b, life * randf_range(0.7, 1.1),
			C.PUFF, PALE if i % 3 == 0 else (INK if i % 5 == 4 else DUST), 0.45, 1.8, floor_y)


## Short ink dashes laid along a ring, flying out from `r0` to about `r1`.
func _ink_ring(pos: Vector3, r0: float, r1: float, n: int, life: float, y: float) -> void:
	for i in n:
		var a := TAU * float(i) / float(n)
		var o := Vector3(cos(a), 0.0, sin(a))
		var tangent := Vector3(-sin(a), 0.0, cos(a))
		_se(Vector3(pos.x, y * 0.4, pos.z) + o * r0, o * (r1 - r0) / life * 1.6, Vector3(0.05, 0.04, 0.2), life,
			C.DROP, INK, 0.0, 3.2, tangent)


## An ink impact star: spikes radiating from `c` in the camera plane.
func _star(c: Vector3, n: int, length: float, life: float) -> void:
	var r: Vector3 = v.get("cam_right")
	var u: Vector3 = v.get("cam_up")
	var a0 := randf() * TAU
	for i in n:
		var a := a0 + TAU * float(i) / float(n)
		var axis := r * cos(a) + u * sin(a)
		var l := length * (1.0 if i % 2 == 0 else 0.6)
		_se(c + axis * (0.12 + l * 0.5), axis * 1.8, Vector3(0.05, 0.05, l), life, C.TICK, INK, 0.0, 6.0, axis)


## An irregular splat mark plus 4-6 satellite drops round it.
func _splat_mark(at: Vector3, size: float, life: float, color: Color, spread: float) -> void:
	var d: Variant = decals if decals != null else v.get("decals")
	d.call("add", &"blob", at, randf() * TAU, size, life, spread, color, randf_range(0.75, 1.0))
	for i in _n(5):
		var o := _rand_flat() * size * randf_range(1.25, 1.9)
		d.call("add", &"drop", at + o + Vector3(0, 0.003, 0), 0.0, size * randf_range(0.12, 0.22), life, spread, color)


func _puff(pos: Vector3, vel: Vector3, size: float, life: float, color: Color, grav := 0.0, drag := 0.0) -> void:
	_pe(pos, vel, Vector3(1.0, 0.64, 0.84) * size, life, C.PUFF, color, grav, drag)


## Every particle goes through these, scaled up for the far game camera (a
## Lead Rat is about 40 px long at 1600x900): sizes in the recipes are "rat
## sized" and the K factors make them read on screen.
func _pe(pos: Vector3, vel: Vector3, shape: Vector3, life: float, curve: int, color: Color, grav := 0.0, drag := 0.0,
		axis := Vector3.ZERO, floor_y := -INF, pre := 0.0) -> void:
	puffs.emit(pos, vel, shape * PUFF_K * _fleck_scale, life * _fleck_scale, curve, _lifted(color), grav, drag, axis, floor_y, pre)


func _se(pos: Vector3, vel: Vector3, shape: Vector3, life: float, curve: int, color: Color, grav := 0.0, drag := 0.0,
		axis := Vector3.ZERO, floor_y := -INF) -> void:
	strokes.emit(pos, vel, Vector3(shape.x * STROKE_K, shape.y * STROKE_K, shape.z * STROKE_LEN_K) * _fleck_scale, life * _fleck_scale, curve, _lifted(color),
		grav, drag, axis, floor_y)


func _ge(pos: Vector3, vel: Vector3, shape: Vector3, life: float, curve: int, color: Color, grav := 0.0, drag := 0.0, floor_y := -INF) -> void:
	grit.emit(pos, vel, shape * GRIT_K * _fleck_scale, life * _fleck_scale, curve, _lifted(color), grav, drag, Vector3.ZERO, floor_y)


func _fe(pos: Vector3, vel: Vector3, shape: Vector3, life: float, curve: int, color: Color, grav := 0.0, drag := 0.0) -> void:
	flames.emit(pos, vel, shape * FLAME_K * _fleck_scale, life * _fleck_scale, curve, _lifted(color), grav, drag)


## The colour with its layer in the alpha (shaders/vfx_solid.gdshader).
func _lifted(color: Color) -> Color:
	return Color(color.r, color.g, color.b, _lift / Layers.LIFT_MOST)


## A falling droplet that comes to rest on the ground and shrinks away: a
## teardrop, its fat end ahead.
func _drop(pos: Vector3, vel: Vector3, size: float, life: float, color: Color) -> void:
	_se(pos, vel, Vector3(0.95, 0.75, 2.3) * size, life, C.DROP, color, 9.0, 0.4, -vel, _ground(pos) + 0.03)


func _n(count: int) -> int:
	return count if full else maxi(1, (count + 1) / 2)


func _ground(p: Vector3) -> float:
	return ground if ground >= 0.0 else float(v.call("ground_y", p))


static func _rand_flat() -> Vector3:
	var a := randf() * TAU
	return Vector3(sin(a), 0.0, cos(a))
