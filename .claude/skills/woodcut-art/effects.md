# Effects

Three ways to draw one. Choose by what it must sit over, then look at "Draw layers" in the VFX contract.

| | Where | For |
|---|---|---|
| Printed area mark | `vfx_areas.gd` + `vfx_area.gdshader` (`add`, `renew`, `hold`, kinds in `enum Kind`) | anything with a true radius: telegraphs, waves, swipes, bite marks |
| Solid particle | `vfx_recipes.gd` `_pe / _se / _fe`, pooled | drops, splinters, dust, sparks: opaque geometry the page inks |
| Baked mesh | a `*_meshes.gd` block | debris, a rupture's shell, a thrown thing, a standing stain |

## Area mark or telegraph

- Torn rim 14+ strokes of uneven length, a gap in every ring, bone outside, black inside, the ink colour inside that. Rays are gouges: fat at the root, sharp at the tip, 1:3 in length.
- Widths in metres, thinner at the far end; nothing under 2 px at the widest view.
- A telegraph is a hand-cut rim with hatching that **fills in by strokes** with `t * t`, plus prints that show direction. Enemy: `EnemyInk.mark()`. Never a filled wedge, a see-through sector, a closed rectangle, or lines that cross the whole street (the Inquisitor's lanes).
- Poses at 12 fps. Strike frame: one drawing, oversized 1.15, then it tears open and leaves in 3-4 drawings.
- Solid red and black of effects stay under 15 % of the screen, `areas` thins from 7 %. `--vfx-film=20 --vfx-scenes=cover` measures it. Call `add()`, do not draw your own quad.
- Never under anything that hides the Lead Rat; 4 m of paper round him.

## Blood and gore

Blood is a cut shape, not a spray. What makes it blocky and machine-made, and what to do:

- Equal tongues, rectangles with a square end, straight bars: no. A tongue is a teardrop: thin where it leaves, fat at 70 %, round end, then a hair of a neck and a drop of its own. 5-9 of them, longest 3 times the shortest, along the pull, two that go the wrong way.
- The pool is one mass with bays bitten out of it, not a star. Fourteen rim points, alternate radii 0.36-0.60 and 0.48-0.98, squashed 0.8 in z, off-centre (`_blot` in `stains.gd`, three shapes). 4 drops thrown off, each 0.08-0.19 wide, 1.0-1.45 out.
- One bone cut inside for the light on wet, on the same side everywhere (upper left), only where the shape is wider than 12 px.
- Darken with a black shadow side sawn into it (as the teeth are), not with a second red.
- 0.34 s: swell, throw (longest), hang, fall. Then the stain stays. Bites throw one flying drop; a great burst throws 6.
- Gore has things in it: an eye, a tooth, a shoe. One per burst, bone, readable.
- Never fade by alpha. Shrink, sink or be gone between two drawings.
- In a shader, a tongue is a distance to a segment whose radius grows with `s*s` (`tear` in `vfx_area.gdshader`), seven of them joined with `min`; the shadow and the light come from the screen slope of that distance, so the light stays upper left however the mark lies.
- A flat pool needs 40 rim points: round heads, narrow bays. At 14 it is a star. Drops 10 points, the tail towards the pool; five-sided drops read as gravel.

## Debris and death

Break along the block's own cuts: timbers, boards, strips, with bone end-grain. 5-9 pieces of three sizes, three drawings of fall, rest at odd angles, one rolls on. The last thing to move is the one that says who died (hat, crown, staff).

## Light, fire, smoke

Fire: red tongues, black rim, bone heart, five drawings. Holy light is cut too: rays with torn edges, the enemy green in the edge and in the cuts. The user wants its abilities loud: pure white and bright enemy green, in a torn form (below).

Holy light (`shaders/church/light.gdshader`), as the user asked for it after seeing bone and black ("I actually liked the white and green ... it gave a lot more clarity"): a torn body of pure white, the bright enemy green (`Cast.bright()`) as a rim at least 4 dots wide and as a few long gouges, black only as a thin bite outside (2 dots) with few tongues. Over a black swarm the white covers most of the black; a third stays as scratches. Walls and roofs are only cut. Its warning is the same shape as an outline: a whole green line with a 2-dot white hairline outside it, so that it stands on paper and on black rats, and few strokes over the visible ground. Straps (lanes, crosses) have whole edges and one centre line that thickens with the time gone; overlapping lanes are counted by their centre lines. Give every line a least width in dots (`2 / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y)` metres a dot), or 70 m eats it. A flood is wedges from one point with green sides and a little of the town between.

 Smoke: black curls with one bone cut, `smoke_0/1`, never a ball of alpha.
