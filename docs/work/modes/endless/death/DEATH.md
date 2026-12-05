# The Lead Rat's death

After the playtest the user asked for a death that is "more over the top and dramatic. Like fading to black while the crown flips", with a new crown model for it. This note is the handover for that work, done on branch `death`.

## The sequence

The Run ends exactly when it did: `end_round` emits `round_ended` and pauses the tree. The HUD waits on `plates.done()` and then opens the Results. Only what is printed between those two moments has changed.

The plate draws at 12 drawings a second. Drawing *n* falls at *n*/12 s after the blow. If the Glutton is worn, the Maw King's collapse (1.25 s) plays first, in the open, and the blow lands on the frame it ends.

| Drawing | Time | What happens |
|---|---|---|
| 0 | 0.00 s | The page is struck black, with the rat cut out in bone and red and bone rays around it. A hitstop runs (WOUND, 0.30 s, scale 0.05). The street is already frozen by the Round's own pause, which is the swarm freezing. The crown still sits on the head, at street size. |
| 1 | 0.08 s | The same page, inverted: bone, with the rat in ink. |
| 2, 3, 4 | 0.17 to 0.33 s | Three red gashes, each with a bone edge in ink, are cut across the frozen street. Each is cut in two drawings, and the first full drawing is fat. The street jolts along each gash, using the camera's h/v offset: 9, then −5, then 2.5 px of 720. |
| 3 | 0.25 s | The crown leaves the head at street size. |
| 3 to 20 | 0.25 to 1.67 s | The crown is in the air: two full turns end over end, while also turning and leaning. It grows slowly and then fast, as a thing thrown towards us does, to 0.8 of the page height at about 1.0 s, arcing out to the left and back through the middle. Wherever a broad face turns to the light it catches it: a lens of bone runs along the band and a star of gouges is struck from it. |
| 5 to 8 | 0.42 to 0.67 s | The street drains through the page pass, one step a drawing: first its colour, then its greys, until it is a print in black and bone (`palette_mix` 1, `pal_keys` 0; `pal_dark` 0.24 → 0.43; `pal_light` 0.70 → 0.46). |
| 7 to 19 | 0.58 to 1.58 s | The black comes in from the page's edges as a torn block, bitten and tongued, with a broken bone line just inside it. It closes on the dead rat, and is solid black from drawing 20. |
| 21 | 1.75 s | The crown lands in the dark. The page jolts, five bone chips fly from under its rim, and a floor of bone slivers appears under it. |
| 22 to 24 | 1.83 to 2.0 s | It bounces once. |
| 25 | 2.08 s | It falls again, with smaller chips. |
| 26 to 32 | 2.17 to 2.67 s | It rocks and settles. It landed tipped towards us, and each rock turns it further round and up, towards face-on. |
| 33 to 40 | 2.75 to 3.4 s | It lies alone in a pool of black, nearly face-on, turned a little and leaning onto its side. All four points stand clear against the black, and the front point's lozenge and the red stone face us. The stone catches the light once, at drawings 36 and 37. |
| end | 3.4 s | The Results open. The last drawing stays for 0.45 s under their 0.25 s fade. |

- **Skipping.** Any key after 0.35 s goes straight to the crown at rest, and then to the Results.
- **Reduced motion.** The page fades to plain black over 0.6 s. The crown and its floor fade in at rest, over the second half of that fade. There is no shake, no hitstop and no drain. The whole thing lasts 1.6 s.

## The crown

`death_crown.gd` makes the crown as a 3D object rather than a flat picture.

**How it is built.** The crown is a strip of gold bent round a ring of uneven radius, dented once behind. Its top edge is cut into four points: the front point is tallest, and the back point is bent and bitten. The points flare out.

**Each drawing.** Each drawing turns the strip through an orthographic view and prints it flat as one SVG, lit from the upper left. The parts are printed in this order:

1. One ink mass with a thin bone rim.
2. A few gold lines on the inside, where it is lit.
3. Front faces in shadow, in ink, so that the inside never shows through them.
4. The gold of every face turned to the light, as one shape, so that no seam shows between faces.
5. The sheet's cut edge. Where it turns to the light it is lit bone, with a few breaks in it.

**Marks on the gold.**

- The ink groove under the crest.
- A bone lip under the groove.
- The engraving: five lines run round the band at uneven heights, and four lines run up each point. Each line starts at its own shade and swells as the gold turns away from the light. It runs into the ink of the shadow there, and carries on as a gold line that thins to nothing.
- Bone down the lit edge of each point.
- The red stone in an ink setting, with a bone glint.
- The ink lozenge in the front point.
- Four studs.
- The back seam and its rivets.

**The drawings.** `poses(41)` gives one drawing per twelfth of a second, and identical drawings are cut once, which leaves 33. They are:

- face-on on the head;
- the tumble through face, tipped back, into the ring, edge-on from above and below, back, upside down, and three-quarter views;
- the landing, bounce and rock;
- the rest pose, with its two stone glints. The crown stands nearly face-on, turned 0.32 rad so that the front point is a little to the right, tipped 0.07 rad towards us and leaning 0.15 rad onto its side. The left, front and right points stand against the black, the back point shows between the left and front points, and the lozenge and stone look at us. There is no view into the ring at rest.

All of them are on the contact sheet, `films/after_crown_sheet.jpg`. The street's crown sits top left for comparison.

**Cutting and memory.**

- The drawings are cut once, at their display size, on a worker. Cutting starts when the plate is ready, and again when the window changes size by more than 8 %.
- The finished drawings are uploaded three a frame, so the street never stutters.
- If the Lead Rat dies before the cut has finished, the plate waits for it then, because the street has stopped anyway.
- The in-air drawings (3 to 20) are on screen for a twelfth of a second each, so they are cut at 0.75 of their display size (`AIR_CUT` in `death_plate.gd`) and drawn up to size. Their rims and edges are measured at the size they are shown at, so the ink border stays as thick as before. The landing and rest drawings are cut at full size.
- Measured cost: 1920×1080 takes 2.6 s of worker time and 20.0 MB of texture; 3440×1440 takes 3.0 s and 36.6 MB. Before the in-air drawings were cut smaller, it was 3.0 s and 32.2 MB, and 3.5 s and 59.0 MB.

**The street crown was not recut.** Face-on, the new crown already matches it: three points with the middle one tallest, a red stone in the band under the groove, and a lozenge in the middle point, in the same yellow. It is now larger and turns in the round. The street crown still uses `chain_marks.gd` unchanged.

**The Maw King's crown.** The Maw King wears a different crown: his own Sprite3D, with five jagged points and no stone. At the blow it is hidden (`layers = 0`, because `king.gd` resets `visible` on every pose), and the street crown is thrown from where it sat. This is a deliberate swap: the crown that falls is the Lead Rat's.

## Files

| File | What |
|---|---|
| `scripts/modes/endless/death_crown.gd` | New. The crown: `poses()`, `cuts()`, `cut()` (one drawing as SVG), `floor_cut()`, `image()`. |
| `scripts/modes/endless/death_plate.gd` | New. The sequence: cutting on a worker and uploading, timing, the hitstop, jolts and drain (`_feel`), and drawing (blow, gashes, tide, floor, chips, crown). The camera offsets are restored at the end and on exit. |
| `scripts/modes/endless/plates.gd` | The old death code is gone (`DEATH_END`, `_draw_death`, the polygon `_crown`). It holds a `DeathPlate`, finds the rat and the crown as the blow lands (`locate_death`), and keeps `done()`, the skip and `film_step` for the film. |
| `scripts/modes/endless/death_film.gd` | New. `--endless-probe --death-film[=maw]` films the death frame by frame, and `--death-sheet` prints the crown sheet headless. |
| `scripts/modes/endless/probe.gd` | Starts the death film. |
| `scripts/modes/endless/check_flow.gd` | The wait for the Results is raised from 4 s to 7 s: 1.25 s collapse + 3.4 s + slow frames. |
| `docs/guidance/woodcut-animation.md` | The "Lead Rat dies" row now describes the new sequence, including the face-on rest and the 0.75 cut in the air. |
| `*.gd.uid` | The three new scripts' uids, from the import. |

## Checks

| Check | Result |
|---|---|
| `--endless-check --seed=43`, headless | PASS, 45/45 |
| `--endless-check --seed=57`, headless | PASS, 45/45 |
| `--endless-check --seed=43`, `-Rendered` | PASS, 45/45 (Results opened within the new wait) |
| Quick suite (`run_checks`) | PASS |
| Import | PASS |
| After the review fixes (face-on rest, 0.75 cut in the air): `--endless-check --seed=43`, `-Rendered` | PASS, 45/45 |
| After the review fixes: quick suite (`run_checks`) | PASS |

After the review fixes, the 1920×1080 and 3440×1440 plain films, the Maw King film, the reduced-motion film and the crown sheet were all made again, and the `after_*` frames were replaced. The headless checks on seeds 43 and 57 were not run again, because the fixes change only the crown's drawings and the size they are cut at.

The films all ended with `ok=true`, the Results open, and no script errors:

- 1920×1080 plain;
- 3440×1440 plain;
- 1920×1080 Maw King;
- 1920×1080 reduced motion.

Every frame of the main film was looked at full size, and the other films through their sheets and chosen frames.

The films run through `tests/run_tests.ps1 -Check endless -Rendered -Resolution <w>x<h>` with `-Arguments` `--endless-probe`, `--death-film` (or `--death-film=maw`), `--seed=43`, and optionally `--reduce-motion`. The crown sheet uses the same arguments, headless, with `--death-sheet` added.

## Films

These are in `films/`. Each film has a contact sheet (`*_sheet.jpg`) and a few full frames, numbered by drawing.

- **`before_*`**: the old death (three black frames, three cuts, a bone polygon crown hopping off), at both sizes, plus the Maw King and reduced motion.
- **`after_*`**: the new death, with the same set of films.

The most telling frames:

- `after_1920x1080_plain_sheet.jpg`, the whole sequence;
- `after_1920x1080_plain_009.jpg`, the crown big, face-on, catching the light over the drained street as the black tears in;
- `after_1920x1080_plain_038.jpg`, the crown at rest alone in the black, nearly face-on with its four points clear: the last image of every Run;
- `after_1920x1080_plain_036.jpg`, the same rest with the stone's glint;
- `after_3440x1440_plain_013.jpg`, from behind and upside down, catching the light at 21:9;
- `after_crown_sheet.jpg`, every drawing of the crown.

## Decisions

- **Length.** 3.4 s from the blow, plus 0.45 s held under the Results' fade. Reduced motion lasts 1.6 s.
- **The swarm freezes.** It does not scatter. That freeze is the Round's existing pause, so no gameplay or simulation code was touched.
- **The drain.** It goes all the way to a stark black-and-bone print, so that the black tide reads against it.
- **The Maw King.** His collapse plays first, and then the full sequence, blow included. The old code skipped its black frames after the collapse.
- **The camera.** The jolts use the camera's `h_offset` and `v_offset`, which nothing else sets, so they cannot fight follow_camera's shake. They are restored at the end.
- **Size.** The crown peaks at 0.8 of the page height ("big and close to the camera") and lands at 0.36 of it.
- **The rest pose.** At review, the first rest showed the crown tipped with its hollow towards the camera, and it read as a crumpled gold cup. It now ends close to the face-on drawing on the crown sheet, leaning onto its side, because that is the last image of every Run. The bounce and the rocks are kept: they swing round to that view and die away on it.
- **Memory.** The in-air drawings are cut at 0.75 size, and the rest drawings stay at full size, because the rest is held and looked at.

## Weak spots

- **Memory.** The 33 drawings are still held as textures for the whole Run: 20.0 MB at 1080p and 36.6 MB at 1440p. They could be cut only when the Lead Rat is low, or freed after the Results, if that matters.
- **Soft drawings in the air.** The in-air drawings are drawn up from 0.75 size, so their fine gold lines are a little softer than at rest. At a twelfth of a second each this does not show in motion.
- **The back point at rest.** At rest the back point shows only as a small dark point between the left and front points, and the right point is seen edge-on as a curl. All four still stand clear against the black.
- **Ring views.** Views straight down or up the ring (drawings 4, 11, 12, 16 and 21) read as a gold ring, with the points foreshortened. They work in motion, but taken alone they look like a band.
- **Plain gold.** The broad lit gold is plain; the engraving only lives where the band turns from the light. The ink mass and the bone rim are even in width, like the street crown's. The ink border is about 24 px at the peak at 1080p.
- **The seam.** At some angles (drawing 12) the back seam and the bitten point show as black notches in the gold edge. They are meant, but they could be read as faults.
- **The first drain step.** It lays the page pass's diagonal seam hatching over the whole street for one drawing. This is most visible at 21:9.
- **The floor.** Its slivers read as ripples on a pool of ink rather than a floor. I kept them, because a "pool of black" was asked for.
- **Skipping.** A skip goes to the crown at rest without the drain. The black covers the street, so nothing shows.
- **Timing.** The plate keeps real time, capped at 0.05 s a frame, so a very slow frame slows the sequence instead of dropping drawings.
- **Window resizes.** A resize during the death keeps the drawings already cut, scaled.
- **The hitstop.** It is mostly symbolic, because the tree is already paused at the blow. It still runs, through `GameFeel` (PROCESS_MODE_ALWAYS), and resets itself after 0.3 s.
- **Colour.** The page's palette remaps the plate's ink and bone (navy-black and cool bone in these films). This is the same for every HUD plate and was left alone.
