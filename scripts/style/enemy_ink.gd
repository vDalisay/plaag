## The one ink of everything the enemy does in Endless: warnings, arrows, boss
## trim, the Church's light. Rubric red is the player's own. Which pigment it is
## is the player's choice (Settings); never write its colour anywhere else.
##
##   solid()  for world meshes, which the page inks: always the same key colour,
##            which the page prints in the player's pigment. Bake it and forget it.
##   mark()   for flat marks printed after the page (areas), asked for as it is drawn
##   bright() for canvas work on a black ground (plates, the HUD)
extends RefCounted

## What world meshes are cut in. The page (four inks) reads it by its hue.
const KEY := Color(0.10, 0.72, 0.56)

## name -> [plain name, flat mark on the paper, as the page prints it, on black]
const INKS := {
	"verdigris": ["Verdigris", Color(0.06, 0.41, 0.39), Color(0.04, 0.47, 0.43), Color(0.16, 0.66, 0.60)],
	"woad": ["Woad", Color(0.15, 0.37, 0.56), Color(0.14, 0.41, 0.63), Color(0.30, 0.57, 0.82)],
	"smalt": ["Smalt", Color(0.15, 0.25, 0.60), Color(0.15, 0.27, 0.70), Color(0.36, 0.49, 0.92)],
	"folium": ["Folium", Color(0.38, 0.20, 0.50), Color(0.43, 0.22, 0.58), Color(0.64, 0.42, 0.78)],
	"terre": ["Terre verte", Color(0.33, 0.42, 0.20), Color(0.37, 0.47, 0.20), Color(0.55, 0.65, 0.34)],
}
const FIRST := "verdigris"

static var current := FIRST
static var _page: ShaderMaterial
## A street printed in four inks and this one (Endless) is up.
static var on := false


static func mark() -> Color:
	return INKS[current][1]


static func solid() -> Color:
	return KEY


static func printed() -> Color:
	return INKS[current][2]


static func bright() -> Color:
	return INKS[current][3]


## Shared code asks with its own colour for a page not in four inks (the title, tools).
static func mark_or(other: Color) -> Color:
	return mark() if on else other


static func solid_or(other: Color) -> Color:
	return KEY if on else other


## The player's choice (Settings); what is on the page changes with it.
static func choose(name: String) -> void:
	current = name if INKS.has(name) else FIRST
	if _page:
		_page.set_shader_parameter("pal_enemy", printed())


## The page of a Round in four inks, until that Round is gone (lift).
static func print_on(page: ShaderMaterial) -> void:
	_page = page
	on = true
	choose(current)


static func lift(page: ShaderMaterial) -> void:
	if _page == page:
		_page = null
		on = false