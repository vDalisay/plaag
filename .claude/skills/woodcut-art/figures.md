# Figures

A figure is a set of baked meshes, one per pose, made by a static function in a `*_meshes.gd` file, held by a `*_figures.gd` node that extends `cut_figures.gd` (or `street_figures.gd` for the Colony's own), and placed each frame by the owner of its behaviour.

## Tools

- `Shrouds.Block` (`shroud_meshes.gd`): `tri`, `quad(a,b,c,d, ink, heart)`, `tube(path, widths, ink, sides)`, `box(middle, size, turn, ink)`, `gem(at, out, size, ink)`. `heart` is a point inside: faces turn away from it. Flat colour per triangle, normals averaged by position so a rim hull stays whole.
- `bosses/knife.gd` for anything the size of an Exterminator: three blocks (`dark` mass with a bone rim, `pale` bone with an ink rim, `marks` flat cuts with none), `Hide` (a skin round a bent, twisted middle line; a place on it is `u` along and `a` round), `gouge` (a cut lying on a hide), `sliver` (a free cut), `rags`, `plate` (a blade from its outline), `strap` (apron, feather, coat tail), `whip`, `tail`, `limb`, `hand`, `slits`, `rat`. `bosses/foundry.gd` cuts the drawings on a thread and inks one a frame.
- `preview.py` (beside this file) prints any `bosses/*_meshes.gd` in seconds without the engine, so ten rounds cost no queue. Film afterwards all the same.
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
10. **Poses.** 12 drawings a second. Write them as data (`POSES := {"hold": {"draw": 1.0, "lean": -0.30}}`) and bake each. A strike is at least: gather (body goes the other way), held wind-up, one smear-less hit drawing with everything past its end, overshoot, two drawings of return. The extremes are 1.5 times as far as life; the line of action swings 40 degrees or more between wind-up and hit. Walks need a bob of 0.09 and a lean that changes. An enemy's attack also follows "A boss's attack" in the woodcut animation guidance:
   - the wind-up grows through a long tell;
   - the weapon is drawn as big as its reach;
   - the world answers where the edge bit;
   - the recovery shows the cost;
   - moves that belong together are one action;
   - the marks land in the order of the strikes;
   - nothing slides.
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
- A bone rim on paper is invisible; that is right. It shows where the figure stands on black, on roofs and on others. Never thicken it to "read" on paper: the black mass does that. From far off it is another matter: the page inks 2.5 px on either side of every edge, so a rim under 7 px prints black. Past 22 m of view an Exterminator is printed once more over the finished page (`ink_exterminator_print`) with a rim of 3.4 px however small he is. Put those pixels in the shader (`rim_pixels`; take `abs(PROJECTION_MATRIX[1][1])`, it is negative), never in metres.
- **Two zooms, one drawing.** The alpha of a tone says what it turns into past 44 m of view (`knife.gd`): `INK_FAR`, `BONE_FAR` and `LINEN_FAR` become the enemy's ink (a whole axe face, a beak, a bell, cage bars, one leg of the hose), `DARK_TO_BONE` opens, bone cuts under 0.08 close. Near: black mass, cream cuts, green only as detail (an edge, a badge, rings, stitches). Far: one green area of 8 x 8 px or more, and the outline.
- Marks go under the figure by stencil: his shaders write 2; `vfx_area` and `church/light` print where it is not 2.
- The page pass inks depth steps. Trim floating 0.02-0.06 above the body is enough; more throws its own contour.
- Normals of trim must be the body's own or a crease line appears through the cut (`flat_tones` for small bone areas).
- Red needs `r - max(g,b) > 0.30`, else it prints grey; the enemy's ink must be exactly `EnemyInk.KEY`.
- A figure that must stand beside the loved ones goes through the page: real inks and `CutFigures.ink` (`ink_titan`) materials, enemy ink as `EnemyInk.KEY`, printed by the page in the player's colour. A figure printed after the page, with its own quantised greys, looks like a sticker however well it is cut.
- A hook, snout or crook must bend to the side or the back: from 62 degrees above anything that nods forward covers the face.
- A hood that is a ball with a crescent on it is a glossy ball. Give it a point, pull the point back and to one side, put the light on the hole's upper hem only, and leave the crown black.
- Black enemies in a black swarm vanish. Give each one big shape of bone or enemy ink that is at least 8 dots across at 70 m (a whole cape, a whole cross face, a ring of lip, a nailed skull). The page inks 2 dots of every edge, so slivers and thin rims are gone by 55 m and thin bone goes grey; scale a bone rim's width with `cam.size / 16`, and an ink rim down by the same.
- A pale figure may be mostly bone (the Archangel): layered rows of small shapes, the black only in cuts, in the overlaps the page inks by itself (0.15 of depth between rows is enough) and in one dark pair of shapes behind it. Two slits side by side in a round feather read as a cowrie or a skull; one shaft and one bitten barb read as a feather.
- Eyes are separate instances (lid, ball, iris): they blink and follow for the price of a transform.
- Enemy figures throw a shadow (`pool(..., true)`); the Colony's small ones do not.
- `ink_titan` opens a hatched window over the Lead Rat; a lifted figure needs `lift`.
- The Colony is black. A black boss in it needs a rim of 0.10-0.135 m, and a face: turned up the page he is a black back, so a great figure is never shown more than 1.0-1.5 rad round (`figure.gd` FAR), except in the stroke itself: a drawing named in `AIMED` goes where its mark lies, and those that are `true` are cut again for each quarter (the blade turned to the page, the pipe over his head). Film him among 100 rats before believing a gallery on empty paper.
- Two black figures that overlap are one. Part them in play (1.6 m), or by a pale collar or hood.

- A cut printed with the body's shader goes grey and hatched on the shaded side. Cuts and enemy ink on a lit figure belong in a third, unshaded surface (`ink_titan_flat.gdshader`).
- The page inks the edge of every cut, so one under 6 px wide where it is fattest (0.07 m at the 13 m view, 0.19 m at 34 m) prints grey. Fewer and fatter: `knife.BOLD` is 1.4 for that. Judge width in the engine; the previewer has no page pass.
- A `top_level` node takes its parent's turn and place when it enters the tree. Set the whole `global_transform`, never only the position, or a gallery will look right and the game will show his back.
- A dark ring, hole or stripe lying on a pale limb belongs in the pale block, in `INK`. In the dark block its bone hull shows as a halo. A hole in a bell or a mouth goes in `marks`.
- `Shrouds.Block.tube` is open at both ends; the knife's is shut.
- A blade or a pipe aimed along the camera is a dot. On a figure leaned back 0.46 the eye comes from `(0, 0.59, 0.81)`: keep long things within 0.45 of square to it, and turn a blade's flat to the page with `edge = axis.cross(Vector3(0, 0.59, 0.81))`.
- A hat brim hides everything under it unless it is tipped back past 0.65 rad and slid off the brow. In a stooped pose let it hide the face; in an upright one show two slits and the nose.
- Lift a figure over the roofs only while a house stands between it and the page (a ray toward the camera); lifted always, it floats.

## Elites and bosses

Same rules, bigger idea. Two signs each: outline, and where the colour sits (blade edge, lining). Ink of the enemy on the striking edge and one badge, 2-5 % of the figure. The wind-up must read as a silhouette without the mark on the ground. Draw it at 2.2-3 times a man, hem in the dirt, not floating over the roofs: houses in front duck or it is `lift`ed, as the Rat King is.

## Speed

- One MultiMesh per pose; slots are the real maximum. One `ArrayMesh`, at most 3 surfaces, 3 materials shared by all poses.
- Triangles to aim at (a budget, not a measurement): a late rat 250, a person 600-1500, elite 3000, boss 6000, a great single thing 12000.
- Build on worker threads (`Block.prepare()`), commit one a frame; warm before the first is needed, never in the fight. First frame under 20 ms.
- A mesh `LOD` is cut from one pose and eats brims and hands in the others. Give posed meshes a `lod_bias` of 3 or none.
- `place()` skips unchanged transforms; keep that. Late street at 1080p stays at 90 fps or more.
