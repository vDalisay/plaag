## Where every effect is drawn, in one place (docs/dev/vfx_contract.md, "Draw
## layers").
##
## Solid effects (particles, flames) go through the page pass, which inks them.
## They are not moved in the world: their depth is brought LIFT metres towards
## the camera (shaders/vfx_solid.gdshader), so they win against whatever stands
## that close in front of them. The camera is orthographic, so nothing shifts
## on screen.
##
## Printed marks (vfx_areas.gd) are drawn after the page pass, on top of the
## finished picture, in the four inks. The page quad is at priority 0, so a
## see-through material at 0 or below is never visible.
extends RefCounted

# ---- solid effects: metres towards the camera
## Under bodies, rats and people.
const GROUND := 0.0
## Run dust, crumbs, blood: over the dead and the rats.
const OVER_BODIES := 1.6
## What a blow or a death throws up: over everyone standing.
const OVER_CROWD := 4.2
## What an area throws up: over the houses too.
const OVER_ROOFS := 15.0
const LIFT_MOST := 16.0
## Live hunters and elites clear even a flying flock or the Maw. Fallen blocks
## drop their instance lift, while the Lead Rat's own cut and warnings stay above.
const THREAT := 23.0

# ---- printed marks: render priority (the page is 0)
## The sky's shadow over the page and what the Great Crow throws on the street
## (shaders/vfx_crow_veil.gdshader, vfx_crow_shadow.gdshader): under every mark.
const VEIL := 1
## Torchlight's flame (fire_props.gd, ink_flame.gdshader): after the page, so it
## keeps its orange, the one orange in the street; under every mark.
const TORCH := 1
## The Colony's areas: waves, clouds, bursts.
const MARK := 2
## The boards of Landmarks, Altars, Bonfires and Trophies (rite_sign.gd).
const SIGN := 3
## Swipes and bite marks.
const CUT := 4
## What is about to hit the Colony, over everything else in the world.
const TELEGRAPH := 6
## The Lead Rat's crown, the bars and the HUD are canvas layers over all these.
