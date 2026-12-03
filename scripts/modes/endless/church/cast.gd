extends "res://scripts/modes/endless/cut_figures.gd"
## The Church's players, printed over the finished page so that bare white and the
## enemy ink hold. A mesh names its inks by number (these constants), and the
## pigment is put in here: it can change while they stand in the street.

const Pigment := preload("res://scripts/style/enemy_ink.gd")
const FIGURE := preload("res://shaders/church/figure.gdshader")
const FIGURE_RIM := preload("res://shaders/church/figure_rim.gdshader")
const K_INK := Color(0.0, 0, 0)
const K_BONE := Color(0.1, 0, 0)
const K_WHITE := Color(0.2, 0, 0)
const K_FOE := Color(0.3, 0, 0)
const K_LIT := Color(0.4, 0, 0)
const K_GREY := Color(0.5, 0, 0)
const K_LINEN := Color(0.6, 0, 0)
const K_DARK := Color(0.7, 0, 0)
const PRIORITY := 4
var _pigment := ""
var _cuts := {}


## The enemy ink where it must shine: cut on black, or in the light itself.
static func bright() -> Color:
	var m := Pigment.mark()
	return Color.from_hsv(m.h, clampf(m.s * 0.95, 0.0, 1.0), clampf(m.v * 1.75, 0.0, 0.86))


static func palette() -> PackedColorArray:
	return PackedColorArray([INK, BONE, Color(1.0, 0.996, 0.975), Pigment.mark(), bright(), Color("6b6157"), Color("d9c69c"), Color("2b241e")])


## `rim_key` is the number of the ink round it (0 ink, 1 bone, 2 white, 3 enemy).
func cut(rim_key: int, width: float, lift := 1.2, layer := 0, flat_tones := false) -> ShaderMaterial:
	var key := [rim_key, width, lift, layer, flat_tones]
	if _cuts.has(key):
		return _cuts[key]
	var body := ShaderMaterial.new()
	body.shader = FIGURE
	body.render_priority = PRIORITY + layer
	body.set_shader_parameter("lift", lift)
	body.set_shader_parameter("flat_tones", flat_tones)
	_inks.append(body)
	if width > 0.0:
		var edge := ShaderMaterial.new()
		edge.shader = FIGURE_RIM
		edge.render_priority = PRIORITY + layer
		edge.set_shader_parameter("lift", lift)
		edge.set_shader_parameter("rim_width", width)
		edge.set_shader_parameter("rim_ink", rim_key)
		_inks.append(edge)
		body.next_pass = edge
	for m: ShaderMaterial in ([body, body.next_pass] if body.next_pass else [body]):
		m.set_shader_parameter("inks", palette())
	_cuts[key] = body
	return body


func begin(lead: Vector3) -> void:
	super(lead)
	if _pigment != Pigment.current:
		_pigment = Pigment.current
		for m in _inks:
			m.set_shader_parameter("inks", palette())


## For a cast that is only drawn twelve times a second (the Archangel).
func lead_at(p: Vector3) -> void:
	for m in _inks:
		m.set_shader_parameter("lead_at", p)


func start() -> void:
	for key: String in _counts:
		_counts[key] = 0
	if _pigment != Pigment.current:
		_pigment = Pigment.current
		for m in _inks:
			m.set_shader_parameter("inks", palette())


func set_blank(on: bool) -> void:
	for m in _inks:
		m.set_shader_parameter("blank", 1.0 if on else 0.0)
