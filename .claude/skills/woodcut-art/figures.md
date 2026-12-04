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

## Rim and page-pass traps

- Rim hulls crack on faceted blocks unless normals are averaged by position. `Block` does it; do not use `SurfaceTool.generate_normals` with it.
- The rim's hull scales with the figure by `0.55 + 0.45 * size`. Set it at the figure's real size and look.
- A bone rim on paper is invisible; that is right. It shows where the figure stands on black, on roofs and on others. Never thicken it to "read" on paper: the black mass does that.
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
- Two black figures that overlap are one. Part them in play (1.6 m), or by a pale collar or hood.

## Elites and bosses

Same rules, bigger idea. Two signs each: outline, and where the colour sits (blade edge, lining). Ink of the enemy on the striking edge and one badge, 2-5 % of the figure. The wind-up must read as a silhouette without the mark on the ground. Draw it at 2.2-3 times a man, hem in the dirt, not floating over the roofs: houses in front duck or it is `lift`ed, as the Rat King is.

## Speed

- One MultiMesh per pose; slots are the real maximum. One `ArrayMesh`, at most 3 surfaces, 3 materials shared by all poses.
- Triangles to aim at (a budget, not a measurement): a late rat 250, a person 600-1500, elite 3000, boss 6000, a great single thing 12000.
- Build on worker threads (`Block.prepare()`), commit one a frame; warm before the first is needed, never in the fight. First frame under 20 ms.
- A mesh `LOD` is cut from one pose and eats brims and hands in the others. Give posed meshes a `lod_bias` of 3 or none.
- `place()` skips unchanged transforms; keep that. Late street at 1080p stays at 90 fps or more.
