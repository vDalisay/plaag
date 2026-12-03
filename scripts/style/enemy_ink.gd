## The one ink of everything the enemy does in Endless: warnings, arrows, boss
## trim, the Church's light. Rubric red is the player's own. Which pigment it is
## is the player's choice (Settings); never write its colour anywhere else.
extends RefCounted

## name -> [flat mark on the paper, solid block that stays bright where the page darkens]
const INKS := {
	"verdigris": [Color(0.23, 0.48, 0.41), Color(0.13, 0.66, 0.51)],
	"woad": [Color(0.24, 0.38, 0.50), Color(0.16, 0.46, 0.74)],
	"smalt": [Color(0.20, 0.29, 0.56), Color(0.14, 0.30, 0.86)],
	"folium": [Color(0.41, 0.28, 0.49), Color(0.52, 0.24, 0.70)],
	"terre": [Color(0.38, 0.44, 0.28), Color(0.40, 0.52, 0.18)],
}

static var current := "verdigris"


static func mark() -> Color:
	return INKS[current][0]


static func solid() -> Color:
	return INKS[current][1]
