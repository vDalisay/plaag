extends RefCounted
## The street's value ladder (docs/adr/0008): lantern, Plaag's look, or today, the old
## parchment page kept as a flag. One global shader value, `ink_look`, carries it:
## 0 today, 1 lantern. Lantern prints the page in its inks from the first second, lights
## a pool round the Lead Rat and drops the dark beyond it; the street keeps no colour of
## its own, so red stays the player's and the enemy's ink stays danger's.
##
## Dev flag (after `--`): --look=today|lantern. The trial looks that led here are in
## git history (docs/work/look/LOOK.md names the commits).

const NAMES: Array[String] = ["today", "lantern"]
const DEFAULT := "lantern"

static var current := 0
## Flat unshaded materials the townsfolk cut in the enemy's key (a mob's torch fire,
## the pole cloth, a ratter's cudgel ring): their today colour and their lantern grey.
static var _flats: Array = []


## Without --look= the game starts in DEFAULT; --look=today brings back the old page.
static func from_args() -> void:
	var index := NAMES.find(DEFAULT)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--look="):
			index = maxi(0, NAMES.find(arg.trim_prefix("--look=")))
	choose(index)


static func choose(index: int) -> void:
	current = clampi(index, 0, NAMES.size() - 1)
	RenderingServer.global_shader_parameter_set("ink_look", float(current))
	var live: Array = []
	for entry: Array in _flats:
		var m := (entry[0] as WeakRef).get_ref() as BaseMaterial3D
		if m != null:
			_tint(m, entry)
			live.append(entry)
	_flats = live


static func named() -> String:
	return NAMES[current]


## A flat material in the enemy's key that only means cloth or fire: grey in lantern.
static func street_flat(m: BaseMaterial3D, grey: Color) -> void:
	var entry := [weakref(m), grey, m.albedo_color, m.vertex_color_use_as_albedo]
	_flats.append(entry)
	_tint(m, entry)


static func _tint(m: BaseMaterial3D, entry: Array) -> void:
	m.albedo_color = entry[2] if current == 0 else entry[1]
	m.vertex_color_use_as_albedo = entry[3] if current == 0 else false