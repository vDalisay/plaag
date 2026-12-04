# Figures

A figure is a set of baked meshes, one per pose, made by a static function in a `*_meshes.gd` file, held by a `*_figures.gd` node that extends `cut_figures.gd` (or `street_figures.gd` for the Colony's own), and placed each frame by the owner of its behaviour.

## Tools

- `Shrouds.Block` (`shroud_meshes.gd`): `tri`, `quad(a,b,c,d, ink, heart)`, `tube(path, widths, ink, sides)`, `box(middle, size, turn, ink)`, `gem(at, out, size, ink)`. `heart` is a point inside: faces turn away from it. Flat colour per triangle, normals averaged by position so a rim hull stays whole.
- Helpers worth borrowing: `_sheet` (cloth swept up a leaning middle line), `_middle` / `_tilt` (a pose as sway, bow, twist, flare, droop), `_finer` (rings close enough for a cut to taper), `_rope`, `_tail`, `_snout`, `_sleeve`, `_seam`, `_face` (shrouds); `_cut` (a sliver laid on a surface), `_tooth`, `_mane` (maw); `Spine` with `hide(s, a, grow)` and `out(s, a)` (rats: a place on the hide, then cuts on it); `_heart` (pox: a torn patch following the skin); `_timber`, `_nicks` (trebuchet); `_body`, `_hood`, `_arm`, `_ring`, `_bind` (archers).
- `figures.ink(tint, rim_tint, width)` is the body with its rim; `figures.rim()` a second hull; `figures.flat()` unshaded ink. Three surfaces per mesh: body, trim (rim 0), bones or teeth (ink rim).
- `pool(key, mesh, slots, shadow)`, then each frame `begin()`, `place(key, xf)`, `finish()`.

## Recipe

1. **Say it in one sentence** with a verb: "a hood bent so far over its block that the axe looks like its spine". If there is no verb the pose will be a mannequin.
2. **Silhouette first.** On paper: one polygon, under 20 points, at 40 px high. Can it be told from every figure already in the game by outline alone? Compare to the list: hooded archer with a bow taller than he is; Reaper's cone and scythe; hunched rat; broad sack (Rat-catcher); tall cloak with a beak (Doctor). Change the outline until it can.
3. **Proportions.** People 3.4-4.2 heads, shoulders 1.2 heads wide or more, hands as big as faces, feet small, head sunk below the shoulder line for menace. A monster is 60 % its own weapon (maw: mouth and teeth; bubo: the swelling).
4. **Plan for the camera.** It looks down 62 degrees: tops of hoods, shoulders, hat brims and backs are the picture, faces are foreshortened. Tilt the face up 0.34-0.7 rad or set the features on the top of the form (the Hellmouth lies on its back). Lean the whole upright figure back 0.38-0.52 rad: `Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.UP, yaw)`. Enlarge small things 1.2-1.45.
5. **Mass.** Tubes with 5-10 profile points and 8-12 sides in `INK`. Curve profiles: belt, belly, shoulder, neck are four different widths. Never a box for a body.
   ```gdscript
   # archer_meshes.gd: hem, hip, waist, chest, neck; the lean moves every ring.
   dark.tube([hip + Vector3(0, -0.36, -lean * 0.05), hip, hip + Vector3(0, 0.20, lean * 0.15), chest, neck],
       [0.40, 0.31, 0.23, 0.32, 0.14], INK, 10)
   ```
6. **The second mass**: mantle, hump, mane, sack. Ragged hem, strips of unequal length that drag (`1.0 if k % 6 == 2 else 0.5 if k % 3 == 0 else 0.0`).
7. **The hole and the spark.** A black hole torn with 12 uneven corners, two `gem` eyes no larger than a tenth of the head, apart enough not to blot. One pale head, tongue or seam.
8. **Cuts, in this order, stopping early**: (a) the fold or muscle line of each mass, wedges wide at one end; (b) a family of 3-9 slivers at each turning edge on the camera side; (c) two or three old things: stitches, sores, patches. Vary with a seeded `RandomNumberGenerator`, never with `randf()`.
   ```gdscript
   # maw_meshes.gd: a sliver on a surface, fat near its start, gone at its end.
   var w := width * sin(PI * (0.12 + 0.86 * t)) * (1.15 - 0.5 * t)
   ```
   A fold is a wedge in the cloth's own faces, so it can never float: `cut if wave < -bar else cloth`, with `bar` tightening upwards (`_sheet`).
9. **Rim.** Width in metres at scale one: small foe 0.035-0.06, person or animal 0.05-0.075, great thing 0.085-0.14. Black body, `BONE` rim. Pale body, `INK` rim and `BONE` hull at 2-2.4 times the width (`_bind` in shrouds). Teeth and bones get an ink rim at 0.4-0.65 of the body's. Tongues and cuts get none.
10. **Poses.** 12 drawings a second. Write them as data (`POSES := {"hold": {"draw": 1.0, "lean": -0.30}}`) and bake each. A strike is at least: gather (body goes the other way), held wind-up, one smear-less hit drawing with everything past its end, overshoot, two drawings of return. The extremes are 1.5 times as far as life; the line of action swings 40 degrees or more between wind-up and hit. Walks need a bob of 0.09 and a lean that changes.
11. **In the street.** Pool it, place it, give it its shadow and its weight (dust, hem, things hit). Film beside townsfolk and a loved figure (`review.md`).

## Seen without the engine

The engine is shared and slow to get; a mesh is not. `preview/gd.py` in the playtest 4 art-king work notes turns the arithmetic of a `*_meshes.gd` file (tubes, quads, helpers, seeded dice, one-line lambdas) into Python and prints it at 62 degrees with rim and page contour; `king_pv.py` and `tide_pv.py` beside it show eight headings, every drawing of a move, and the four views in seconds. Cut there until eight headings read, then film. It shows no hatch, no lift and no crowd, so it replaces no round of `review.md`.

## A beast that walks on its feet

What the Maw King taught, for anything that cannot lie on its back as the Hellmouth does:

- **A mouth seen from over its head is a lower jaw.** The upper jaw hides it from 62 degrees whatever the pose. Make the lower one a trap wider than the skull and longer than the snout, with the teeth leaning out: a red crescent then shows in every heading, and the snout is only a black tongue lying in it.
- Hair belongs at the collar and the hem. Locks all over make a hedgehog; a fat body is a smooth black ball with six long slivers and a fold.
- What swells must push what sits on it: a face in the hide is moved out by the gut's own scale or the gut swallows it.
- Grow by joints (jaw, mane, gut), never by one scale: a young beast has a shut jaw, not a small one.

## A mass that moves (wave, swarm, smoke)

- **A wave is named by its profile, and from 62 degrees an honest sweep never shows it**: swept in the round it printed as a wall, a bird, a porcupine (three tries). Cut the profile as a flat relief (hook, hole under the lip, few cuts that follow the curve and draw together toward it, widths `min(wide, room * 0.076)`), stand it on the ground it sweeps with its foot at the near edge and choose the print by heading: side, its mirror, or the back. The hole must be open street.
- A flat sheet grows no hull: draw its rim as a bone stroke behind the outline.
- Two of them print one behind the other: push the leader along the view (0.08 of its width).
- The edge is a few whole animals, sizes 1 : 0.6 : 0.5 : 0.3, the first as big as a house. Never a grain of equal ones.
- To show the face of a tall thing lay it back by a **shear** (`Basis(x, Vector3(0, 1, -0.62) * h, z)`), not a turn: the ground plan stays true, so what is hit is what is drawn.
- An animal seen from above keeps its mouth if its head is thrown up and turned a cheek (pitch up, roll 35 degrees). Hanging down it is a black drop. A pale hollow the size of the ear reads as an eye: give the ear a crescent of rim and a thin slit.
## Rim and page-pass traps

- Rim hulls crack on faceted blocks unless normals are averaged by position. `Block` does it; do not use `SurfaceTool.generate_normals` with it.
- The rim's hull scales with the figure by `0.55 + 0.45 * size`. Set it at the figure's real size and look.
- A bone rim on paper is invisible; that is right. It shows where the figure stands on black, on roofs and on others. Never thicken it to "read" on paper: the black mass does that.
- The page pass inks depth steps. Trim floating 0.02-0.06 above the body is enough; more throws its own contour.
- Normals of trim must be the body's own or a crease line appears through the cut (`flat_tones` for small bone areas).
- Red needs `r - max(g,b) > 0.30`, else it prints grey; the enemy's ink must be exactly `EnemyInk.KEY`.
- Enemy figures throw a shadow (`pool(..., true)`); the Colony's small ones do not.
- `ink_titan` opens a hatched window over the Lead Rat; a lifted figure needs `lift`.
- Two black figures that overlap are one. Part them in play (1.6 m), or by a pale collar or hood.

## Elites and bosses

Same rules, bigger idea. Two signs each: outline, and where the colour sits (blade edge, lining). Ink of the enemy on the striking edge and one badge, 2-5 % of the figure. The wind-up must read as a silhouette without the mark on the ground. Draw it at 2.2-3 times a man, hem in the dirt, not floating over the roofs: houses in front duck or it is `lift`ed, as the Rat King is.

## Speed

- One MultiMesh per pose; slots are the real maximum. One `ArrayMesh`, at most 3 surfaces, 3 materials shared by all poses.
- Triangles to aim at (a budget, not a measurement): a late rat 250, a person 600-1500, elite 3000, boss 6000, a great single thing 12000.
- Build on worker threads (`Block.prepare()`), commit one a frame; warm before the first is needed, never in the fight. First frame under 20 ms.
- A mesh `LOD` is cut from one pose and eats brims and hands in the others. Give posed meshes a `lod_bias` of 3 or none.
- `place()` skips unchanged transforms; keep that. Late street at 1080p stays at 90 fps or more.
