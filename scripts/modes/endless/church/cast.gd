extends "res://scripts/modes/endless/cut_figures.gd"
## The Church's players: black blocks with the light cut out, inked by the page
## like everyone else in the street. The enemy's ink is cut in its key colour and
## the page prints it in the player's pigment.

const Pigment := preload("res://scripts/style/enemy_ink.gd")
const K_INK := INK
const K_DARK := Color("2b241e")
const K_GREY := Color("6b6157")
const K_LINEN := Color("d9c69c")
const K_BONE := BONE
const K_FOE := Pigment.KEY
# The palest thing on the page is bone, also where holy light is meant.
const K_WHITE := BONE
const K_LIT := Pigment.KEY
## A pose nobody has cut yet is played with one that is.
const STAND_IN := {"inq_ward": "inq_pray0", "inq_exhausted": "inq_stagger1", "inq_": "inq_stand", "angel_ward": "angel_hover0", "angel_exhausted": "angel_kneel0",
	"angel_": "angel_hover0", "shrine_exhausted": "shrine1", "shrine": "shrine0", "bell": "bell", "ring": "ring2", "ward": "kneel", "tired": "kneel"}

var _cuts := {}
var _missing := {}


## The enemy ink where it must shine: cut on black, or in the light itself.
static func bright() -> Color:
	var m := Pigment.mark()
	return Color.from_hsv(m.h, clampf(m.s * 0.95, 0.0, 1.0), clampf(m.v * 1.75, 0.0, 0.86))


## `rim_key`: 0 an ink line round it, 1 a bone one.
func cut(rim_key: int, width: float, lift := 1.2, _layer := 0, flat_tones := false) -> ShaderMaterial:
	var key := [rim_key, width, lift, flat_tones]
	if not _cuts.has(key):
		var body := ink(Color.WHITE, BONE if rim_key == 1 else INK, width)
		for m: ShaderMaterial in ([body, body.next_pass] if body.next_pass else [body]):
			m.set_shader_parameter("lift", lift)
			m.set_shader_parameter("flat_tones", flat_tones)
		_cuts[key] = body
	return _cuts[key]


func open(_lead: Vector3) -> void:
	begin()


## For a cast that is only drawn twelve times a second (the Archangel).
func lead_at(_p: Vector3) -> void:
	pass


func start() -> void:
	begin()


## One drawing cut the other way round: bone all over.
func set_blank(on: bool) -> void:
	for body: ShaderMaterial in _cuts.values():
		body.set_shader_parameter("vertex_tones", not on)
		body.set_shader_parameter("tint", BONE if on else Color.WHITE)


func place(key: String, xf: Transform3D) -> void:
	super.place(key if _counts.has(key) else known(key), xf)


func known(key: String) -> String:
	if not _missing.has(key):
		_missing[key] = ""
		for start_of: String in STAND_IN:
			if key.begins_with(start_of) and _counts.has(STAND_IN[start_of]):
				_missing[key] = STAND_IN[start_of]
				break
		if _missing[key] == "" and not _counts.is_empty():
			_missing[key] = "kneel" if _counts.has("kneel") else _counts.keys()[0]
	return _missing[key]
