extends RefCounted
## The enemy's edge: a thin cut line in the enemy's ink round a black enemy (a cat,
## a stray dog, a rival rat, an Elite, an Exterminator and his hounds), so that a
## black mass that fights back reads as the enemy's at a glance. It is printed over
## the finished page, where the page's own contour cannot fill it, at WIDTH page
## pixels however far the view opens, and only outside the figure. Never round the
## Colony's own: its rats, the Lead Rat, its crows, whose language is red.

const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const EDGE := preload("res://shaders/ink/enemy_edge.gdshader")
const PREY_EDGE := preload("res://shaders/ink/enemy_edge_prey.gdshader")
const MASK := preload("res://shaders/ink/enemy_mask.gdshader")

## Pixels on a 1080-line page: a cut, not a sticker outline.
const WIDTH := 2.0
## After the page (0) and the far prints and the sky's shadow (1), with the Colony's
## marks (vfx_layers.gd); a Prey's mask goes down just before. Bosses and Elites draw
## their edge above Colony cuts (4) and below telegraphs (6).
const ORDER := 2
const BOSS_ORDER := 5


## The edge for a figure in the Exterminators' inks, which keep their place in
## stencil 2 themselves: hang it at the end of its black ink's passes, given the
## rim that ink has (metres, and the least pixels of its RIM_PIXELS pass).
static func edge(rim_width: float, rim_pixels := 3.4) -> ShaderMaterial:
	var m := _edge(EDGE)
	m.render_priority = BOSS_ORDER
	m.set_shader_parameter("rim_width", rim_width)
	m.set_shader_parameter("rim_pixels", rim_pixels)
	return m


## A Prey's place and its rim (metres), kept for its edge (prey_edge), drawn before it.
static func mask(rim_width: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = MASK
	m.render_priority = ORDER - 1
	m.set_shader_parameter("rim_width", rim_width)
	return m


## Given the Prey's outermost rim in metres.
static func prey_edge(rim_width: float) -> ShaderMaterial:
	var m := _edge(PREY_EDGE)
	m.set_shader_parameter("window_radius", 0.0)
	m.set_shader_parameter("rim_width", rim_width)
	return m


## Whether figures get the edge at all. Dev flag (after `--`): --no-enemy-edge leaves
## it off, to weigh what it costs.
static func on() -> bool:
	return not OS.get_cmdline_user_args().has("--no-enemy-edge")


## The ink of the edge, which follows the player's pigment (EnemyInk.bright()).
static func ink() -> Color:
	return EnemyInk.bright()


static func _edge(shader: Shader) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.render_priority = ORDER
	m.set_shader_parameter("width", WIDTH)
	m.set_shader_parameter("edge_ink", ink())
	return m
