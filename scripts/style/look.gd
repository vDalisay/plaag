extends RefCounted
## The street's value ladder: today's parchment page, or one of three trial looks the
## user is choosing between (docs/work/look/LOOK.md). Every shader that prints the
## street, the townsfolk, the props, the enemy and the page reads the global shader
## value `ink_look` (0 today, 1 quiet, 2 night, 3 dusk); at 0 nothing changes.
## In the trial looks red is the player's and the enemy's ink marks danger, so the
## street's own colour (awnings, roofs, cloth, the townsfolk's tints) is printed grey.
##
## Dev flag (after `--`): --look=today|quiet|night|dusk|quiet2|night2.

## quiet2 and night2 are quiet and night with the street's and the foes' cuts kept
## (ink_look 1 or 2 with ink_look_detail 1).
## cold, cold2, lantern and hardsun (6-9) are today's page re-cut; each keeps to its own
## `ink_look == N` branches in the shaders. 10 ("neon") is a placeholder for a look made
## on another branch; until it lands it prints today's page. lantern1-5 (11-15) are
## lantern lit like a vignette, on a ladder of papers.
const NAMES: Array[String] = ["today", "quiet", "night", "dusk", "quiet2", "night2", "cold", "cold2", "lantern", "hardsun", "neon", "lantern1", "lantern2", "lantern3", "lantern4", "lantern5"]

static var current := 0
## Flat unshaded materials the townsfolk's cut in the enemy's key (a mob's torch fire,
## a pole's cloth): [WeakRef, their grey in the trial looks].
static var _flats: Array = []


## The look the game starts in: the user's pick of 2026-12-06 (docs/work/look/LOOK.md).
const DEFAULT := "lantern"


## Registered with the other globals by InkStyle; the flag is read once there.
## Without --look= the game starts in DEFAULT; --look=today brings back the old page.
static func from_args() -> void:
	var index := NAMES.find(DEFAULT)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--look="):
			index = maxi(0, NAMES.find(arg.trim_prefix("--look=")))
	choose(index)


static func choose(index: int) -> void:
	current = clampi(index, 0, NAMES.size() - 1)
	var family := current if current < 4 or current > 5 else current - 3
	RenderingServer.global_shader_parameter_set("ink_look", float(family))
	RenderingServer.global_shader_parameter_set("ink_look_detail", 1.0 if current == 4 or current == 5 else 0.0)
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null and tree.root != null:
		var light := tree.root.find_child("Sun", true, false) as DirectionalLight3D
		if light != null:
			sun(light)
	var live: Array = []
	for entry: Array in _flats:
		var m := (entry[0] as WeakRef).get_ref() as BaseMaterial3D
		if m != null:
			_tint(m, entry)
			live.append(entry)
	_flats = live


static var _sun_default := Vector3.INF


## hardsun: the sun low over the street, so houses, figures and props throw long
## shadows; every other look keeps the district's sun.
static func sun(light: DirectionalLight3D) -> void:
	if _sun_default == Vector3.INF:
		_sun_default = light.rotation_degrees
	light.rotation_degrees = Vector3(-26.0, -45.0, 0.0) if current == 9 else _sun_default


static func named() -> String:
	return NAMES[current]


## A flat of the street cut in the enemy's key (its albedo, or its vertex colours) that
## does not mark danger: kept as it is today, printed in `grey` in the trial looks.
static func street_flat(m: BaseMaterial3D, grey: Color) -> void:
	var entry := [weakref(m), grey, m.albedo_color, m.vertex_color_use_as_albedo]
	_flats.append(entry)
	_tint(m, entry)


static func _tint(m: BaseMaterial3D, entry: Array) -> void:
	m.albedo_color = entry[2] if current == 0 else entry[1]
	m.vertex_color_use_as_albedo = entry[3] if current == 0 else false
