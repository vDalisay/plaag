# The Telling and the daughter's circlet: handover

Branch `story2` (worktree `plaag-town`), cut by Opus. The **Telling** is in its second cut:
eight lino plates, redrawn from nothing (brief: `BRIEF-plates2.md`). The **Archangel**'s
circlet is from the first cut and unchanged (below).

## The Telling, second cut

Eight plates printed as lino blocks: light gouged out of black in tapering cuts that
follow the form, tone cut as engraved rows (bone cuts on black under half light, black rows
on cleared bone over it), a cut border, ink and paper unevenness. No gradients, glow or
blur. Red only for the stone, blood, fire and eyes. The Church's ink (the reliquary's light,
the bishop's ring, the circlet's stone) is printed white on a layer of its own and tinted in
the engine with `EnemyInk.bright()`, so it follows the player's pigment. Yellow nowhere (the
crown is the king's black iron crown; the title's yellow crown follows the Telling).

Each plate fades in (0.8 s), its line 0.4 s later, stands, and fades out (0.6 s). The
drawings move at 12 a second, poses not tweens. Untouched it runs about 37 s (30 s with
reduced motion, one plate pressed on).

| | Plate | Line (exact) | What moves |
|---|---|---|---|
| 1 | Night over a vale cut in rows; a vast shut eye lies along the sky, its lashes hanging; a lone watcher on the near hill under a dead tree, a castle and a river far off. The star crosses the whole sky on a long bone trail. | `A star fell.` | the star falls the plate's length; its blaze boils; the eye's red slit opens a crack as it passes |
| 2 | A forge's mouth blazing in rays; the iron crown on the anvil, the stone held to it in tongs from a fist at the left; a bishop's black sleeve and raised hand at the right, a Church ring on it, his stole a column of black lozenges. | `Its stone was set in a crown.` | the fire boils; the tongs come down and set the stone (a flash), then lift away |
| 3 | A cathedral: a reliquary of tamed light in the Church's ink on the altar under the great arch; three crowned kings on the steps, the nearest huge in the foreground in ermine, kneeling. | `Kings knelt to the light.` | candles boil; the near king bows |
| 4 | The daughter's land: a burnt keep on its crag at the right, smoke drawn out of it across the sky, the fields in rows; a snapped banner pole leaning in the ash with its burnt cloth; her circlet (the Archangel's: a fine band, two small uneven points, the lozenge with its stone in the Church's ink) lying in a pool of light. She is never shown. | `His daughter would not.` | the fires and embers boil |
| 5 | The oak's great limb across a pale sky, far smokes; the king hanging from it by the rope, crowned, in his robe and ermine, small against the sky. | `The king hanged himself.` | he sways; a crow comes in and lands on the limb |
| 6 | Close: the king's dead head in profile, bowed, crowned; a crow on the crown's points; a great crow beating in the air before his face with the eye's red string from its beak to the socket; more crows wheeling. | `The crows took his eyes.` | the tearing crow beats and tugs; the crown crow caws; the murder wheels |
| 7 | At the oak's foot, as low as a rat: the king's shoes hang into the top of the plate. The crown falls past them and strikes the ground; the stone jumps out of it; a starved rat comes from the roots, arched against the dawn, takes the stone in its teeth, and its eye goes red. | `The crown fell. A rat ate the stone.` | the crown tumbles and bounces; the stone jumps; the rat comes, sniffs, bites, lifts its head, its eye goes red |
| 8 | Night. A bone moon cut in bowed rows, the sky in rings round it; crows across it. Before it the rat rises onto its haunches, uncrowned, red-eyed, mouth open, paws up. Down the moonlit hill at the right the horde pours toward it, each rat with a red eye. | `And the rat rose.` | its eye opens, it rises in three drawings and opens its mouth; the horde pours (three drawings); the crows beat across the moon |

The daughter never appears. Nothing says Church, shard or Lead Rat.

### When it shows, skip and replay (kept from the first cut)

- **The first Play** shows it, then the run. `Settings.story_seen` is set when it starts.
- **A press** goes on to the next plate (presses in a plate's first 0.35 s are ignored).
- **Holding** the press 0.7 s skips the rest; the red claw grows at the lower right.
- **ESC** skips the rest at once.
- **Replay**: `The Starstone`, the quiet entry under Quit on the title; comes back to the title.
- **Reduced motion**: each plate held still at its telling moment (the star mid-sky, the
  stone set, the rat with the stone and the red eye, the rat risen); fades are short.

## How the plates are made

All offline, in Python (numpy, PIL, shapely), in `docs/work/modes/endless/story/src/`:

- `lino.py`: the block. A plate is 1200 x 600 units cut on an index canvas (4 px a unit)
  in inks INK, BONE, RED, DARK, GREY, CHURCH; printed at 2 px a unit (2400 x 1200) with
  `press()` (ink mottle, paper tone). The marks: `family` (cuts along curves, each as wide
  as the light), `tone_rows` (the engraved tone), `rim` (broken slivers on the lit edge),
  `comb` (fur, feather tips, grass), `chatter`, `ribbon`, `rough`, `poly_pts`, `bend`, and
  `Moved` (draws through a scale, turn and shift).
- `common.py`: the shared drawings: `border`, `gnarl` (trees), `fire`/`flame`, `crown` (the
  king's iron crown), `crow` (perch, caw, peck, tug, side0..3) and `crow_spread` (in the air,
  from below, four wing drawings).
- `p1.py` .. `p8.py`: one plate each: `back()` (what stands still), `overlays()` (what
  moves: {name: (block, anchor or None)}) and `scene(t, reduced)` (what is drawn over the
  back at t seconds from the start of the fade-in: [(name, x, y, turn)]).
- `plates.py`: `draft n out.png [t]`, `look n out.png W H [t]` (as on a screen), `parts`,
  `sheet out.png` (the contact sheet), and `bake`: prints every plate into `Assets/story/`
  (backs as RGB, overlays cropped to their ink, Church ink as `*_church.png`, each with a
  mipmapped `.import`) and writes `scripts/ui/menus/story_plates.gd`: every layer's file,
  box and anchor, and what is drawn at every twelfth of a second of each plate, and the
  held frame for reduced motion. The timings (`FADE_IN`, `FADE_OUT`, `STAND`) live in
  plates.py and go out with the bake. After a bake, import:
  `./tests/run_tests.ps1 -Check import -LockWaitSeconds 600`.

The printed plates weigh 2.7 MB in all. A bake takes about a minute and a half.

`scripts/ui/menus/story.gd` plays the table: it loads a plate's layers on the resource
loader's threads (the next plate while one shows), lays the plate out 720 units to the
screen's height (its top at 24, as wide as fits under 1200 with 20 units of page each side),
clips the drawings to the plate in a `clip_contents` Control, and draws each step's layers,
the Church layers tinted with `EnemyInk.bright()`. The first cut's `story_cuts.gd`, `story.py`
and `look.py` are gone (in git history); `menu_art.gd` no longer reads story pieces.

## Files

- `docs/work/modes/endless/story/src/*.py`: the plates (above).
- `Assets/story/*.png` (+ `.import`): the prints.
- `scripts/ui/menus/story_plates.gd`: generated by the bake. Do not edit.
- `scripts/ui/menus/story.gd`, `scenes/ui/story.tscn`: the Telling.
- `scripts/ui/menus/menu_film.gd`: `--menu-film=story[,reduced]` films eight plates.
- `scripts/ui/menus/menu_art.gd`: the story fallback removed.
- `GLOSSARY.md`: **Telling** (eight plates).

## Film and checks

    ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--menu-film=story')
    (add ,reduced; -Resolution 1280x720 or 3440x1440)

Results on this branch (Godot 4.6.3, rendered runs on the hidden desktop):

- `--menu-film=story` passes at 1920x1080, 1280x720 and 3440x1440, and `,reduced` at
  1920x1080: the first Play opens the Telling, `story_seen` is saved, each plate loads
  (0 to 1.3 s while the one before it shows), a press goes on (357 ms), the last plate
  leads into the run, the quiet entry tells it again, a held press skips it and ESC skips
  it, both back to the title. Told in 36.9 s with one plate pressed on (30.1 s reduced).
- `--endless-check` passes on seeds 43 and 57 (41 checks, 0 failed).
- The existing films pass at 1920x1080: `--menu-film=title`, `esc`, `loop` (meets the
  Telling on its first Play and skips it with ESC) and `--nest-film`.

## Chosen frames

In `docs/work/modes/endless/story/films2/`:

- `contact_sheet.jpg`: all eight plates with their lines (offline print, the hero moment of each).
- In the engine at 1920x1080: `1080_plate1_star.jpg`, `1080_plate2_crown.jpg`,
  `1080_plate3_kings.jpg`, `1080_plate4_daughter.jpg`, `1080_plate5_hanged.jpg`,
  `1080_plate6_eyes.jpg`, `1080_plate7_rat_stone.jpg`, `1080_plate8_rat_rose.jpg`; also
  `1080_plate7_stone_jumps.jpg`, `1080_plate8_rising.jpg`, `1080_hold_claw.jpg`,
  `1080_title_quiet_entry.jpg`.
- `720_plate3/6/8.jpg`, `3440_plate3/6/8.jpg`, `reduced_plate1/6/7/8.jpg`.

The first cut's frames stay in `films/`.

## Known issues

- Plate 1's shut eye reads first as a pale band of cloud; the lashes and the red slit that
  opens as the star passes make it an eye on a second look. Its tree is scribbly.
- Plate 2's bishop is a sleeve and a hand more than a man.
- Plate 3's near king is a large black mass; the floor's rows are busy.
- Plate 5's far smokes are faint and the king is small; the robe's hem is a little regular.
- Plate 6: the neck is a block; the crows in the air, from below, read as crows at 1080 and
  up, smaller ones as specks.
- Plate 7: the rat's ribs and fur cuts are a little even; the crown lies small in the grass.
- Plate 8: the rat's mouth is a flat red wedge; the horde reads as a heaving slope with red
  eyes more than as single rats (meant, but the near ones could be cut finer).
- The plates are printed at 2400 x 1200: one to one at 1440 lines, shrunk with mipmaps below.
  At 3440x1440 the plate stands 1200 x 600 page units wide, so it does not fill the width;
  the black page shows at the sides, as in the first cut.
- Only the title's Play shows it (the Nest's own Play still goes straight into the run).
- No sound.

## The circlet (first cut, unchanged)

On the Archangel's mask (`seraph.gd` `mask()`) and its three plates (`plate_art.gd`
`_mask()`): a fine band high on the brow, bowed a little, with a bone glint where it
crosses the black hair on each side, two small uneven ink points and a small setting in the
middle holding the eye in the Church's ink. Plate 4 of the Telling shows the same circlet
lying in the ash. Frames: `films/archangel_circlet_close.png`, `archangel_13m.jpg`,
`archangel_plate_looking.png`.
