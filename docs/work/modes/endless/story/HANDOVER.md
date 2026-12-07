# The Telling and the daughter's circlet: handover

> Superseded for the Telling: the follow-the-stone cut (decisions 15-17) replaced these
> plates, and its generator and handover sit with the menus' telling work. The plates'
> generator (src/story.py, src/look.py) is gone from the tree and kept in git history.

Branch `story3` (worktree `plaag-town`, cut from `horde` at f6fc001), cut by Opus. The
**Telling** is in its third cut: eight plates in the first cut's manner. The **Archangel**'s
circlet is from the first cut and unchanged (below).

## Why a third cut

The second cut (eight lino plates, redrawn from nothing, printed to PNGs) was judged worse
than the first: "I want you to iterate more on the previous ones. i just saw some
imperfections but you just redrew everything. Make it more in style of the previous style,
it was more simple." So the third cut starts from the first cut's own sources (git
`e410c30`: `story.py`, `look.py`, the runtime SVG pieces in `story_cuts.gd`), keeps its
drawings where they worked, mends what was wrong in them, and cuts the beats it never had
in the same manner. The second cut's PNGs (`Assets/story/`), `story_plates.gd` and its
sources (`lino.py`, `common.py`, `p1..p8.py`, `plates.py`) are deleted; they are in git
history (`story2`).

The manner, held on every plate: one emblem on the black page, held in a hatched disc
(knife lines fat at the edge, thin at the heart, a ring of short cut rays round it) or in a
burst of cut rays; no frame; flat cut shapes with bone edges; red in one or two spots;
the Church's ink only where the Church is. Inks exact: INK #191512, BONE #fff1cf, RED
#98291f, GREY #6b6157, DARK #2b241e; the Church's ink is `EnemyInk.bright()`, printed by
`menu_art.gd` for the new role `c`. Yellow nowhere (the crown is the king's black crown).

## The Telling, third cut

Each plate fades in (0.8 s), its line 0.4 s later, stands 3 to 4.2 s, and fades out
(0.6 s). The drawings move at 12 a second, poses not tweens. Untouched it runs about 37 s
(about 30 s with reduced motion, one plate pressed on).

| | Line (exact) | Plate | From | What moves |
|---|---|---|---|---|
| 1 | `A star fell.` | A vast shut eye in the dark of the sky; under it the low sky in knife lines over a black ridge, three firs on it and a castle with red windows; the star falls across, its red stone in a bone blaze and trail. | first cut, mended | the star crosses; its blaze boils (three drawings) |
| 2 | `Its stone was set in a crown.` | A burst of cut rays round a hatched disc of forge light; the crown on the anvil in bone, thorn points; the stone held to its socket in tongs from a black fist at the right. | first cut, mended | the sparks boil (three drawings) |
| 3 | `Kings knelt to the light.` | The Church's tamed light: a monstrance in bone metal (lunette, ring, cross, knopped stem, foot), the shard in its lunette, a sunburst of straight and flame rays round it in the Church's ink, a pool of the same ink on the floor dying into the dark; three crowned kings kneel in it on one knee, hands raised, cloaks trailing. | new | the lunette boils; the near king bows lower at 1.5 s |
| 4 | `His daughter would not.` | Her land burnt: a disc of light dimmed by smoke (the knife lines close up into billows), the burnt keep small on its crag with fire in its windows, her banner's pole snapped with its cloth hanging; near, in the ash, her circlet (the Archangel's), lying tipped, its stone in the Church's ink. She is never shown. | new | embers boil (three drawings) |
| 5 | `The king hanged himself.` | The moon in its hatched disc behind the tree's arm; the king hangs from it, crowned, the stone red in the crown; two crows on the arm; small fires on the dark land below, each standing on ground it lights. | first cut, mended | he sways; the crows caw now and then |
| 6 | `The crows took his eyes.` | Dawn in a hatched disc, two clouds across it; the hanged king close, head and shoulders, his head fallen forward on the rope, crowned; a crow on his shoulder at his face; a red thread from the eye to its beak. | new (the first cut's plate 4 had crows on him; this is close) | the crow reaches in, pulls the thread (it drawing back), and lifts a wing |
| 7 | `The crown fell. A rat ate the stone.` | The first cut's low moon behind the grass; the crown falls into the grass at the right, tipped and empty, the stone jumping out of it to the rat's feet; the rat sits up, looks down, takes the stone in its teeth, its eye goes red, the gulp swells its throat. | first cut's plates 4 and 5, joined and mended | the crown falls (from 0.85 s, once the plate is up) and lands; the stone arcs out; the rat's head looks, bites, gulps (four poses) |
| 8 | `And the rat rose.` | Night again: a great low moon in its hatched disc; on the ridge before it the rat rises onto its haunches, red-eyed, mouth open on red, paws up; six small rats come up over the ridge either side, all facing it. | new | its eye opens, it rises in two drawings and opens its mouth; the small rats come up |

The daughter never appears. Nothing says Church, shard or Lead Rat (the shard in the
monstrance and the circlet's stone are only seen).

### What came from the first cut

Plates 1, 2, 5 and the two halves of 7 are the first cut's drawings, kept: the shut eye,
the castle, the star and its blaze; the forge's burst, the tongs and fist, the crown on
the anvil; the moon, the tree, the hanging king, the perched crows, the fires; the low
moon, the grass, the rat (the title's Lead Rat's body) and its three heads. Kept too: the
runtime approach (pieces as SVG paths in `story_cuts.gd`, printed by `MenuArt.bake` on
the worker threads while the plate before shows), the hatched disc and cut rays, the
moon, the timings' shape and the whole flow (skip, hold, ESC, replay, reduced motion).

### What was mended (the imperfections)

- **Plate 1**: the far pines dissolved into broken lines; now three firs stand black on
  the near ridge where the low sky is strong. The vale's stray lines between the ridges
  are gone (the land is one black). The stone's heart was a box; now a sliver of light
  along its upper face.
- **The crown** (every plate): the first cut's beaded points made it a toy; now an old
  crown, three points sharp as thorns, flanks bowed in.
- **Plate 2**: the crown's outer points stepped out past the band; now they end with it.
  The fingers were a mitten; now each curls round the handles as its own lump, each with
  a crescent of the stone's light on it, and the jaws, thumb and sleeve keep a broken rim,
  so the hand reads off the dark. The floating anvil line is gone; one fold in the sleeve.
- **Plate 5**: two far fires floated alone in the dark; they are gone, and the ground
  either side of each fire left is lit by it. The king's hair and head are one mass (a
  sliver of light parted them into a beak), and he wears the sharp crown.
- **Plate 7**: the crown no longer falls inside the fade-in; it falls once the plate is up
  (0.85 s), so "The crown fell" is seen. The gulp is seen, not only the red eye: a lump
  swells the throat, its underside caught, and the eye screws half shut over the red.

### When it shows, skip and replay (kept)

- **The first Play** shows it, then the run. `Settings.story_seen` is set when it starts.
- **A press** goes on to the next plate (presses in a plate's first 0.35 s are ignored).
- **Holding** the press 0.7 s skips the rest; the red claw grows at the lower right.
- **ESC** skips the rest at once.
- **Replay**: `The Starstone`, the quiet entry under Quit on the title; comes back to the title.
- **Reduced motion**: each plate held still at its telling moment (the star mid-sky, the
  near king bowed, the crow at the thread, the crown already down with the rat's heads
  still changing, held, the rat risen); fades are short.

## How the plates are made

Offline, in Python (shapely, numpy, PIL), in `docs/work/modes/endless/story/src/`, with
the picker's kit (`../../picker/src/kit.py`) and the title's pieces
(`../../playtest4/menus/src/menus.py`):

- `story.py` cuts every piece. `python -B story.py` writes
  `scripts/ui/menus/story_cuts.gd` (370 KB): `ART` (each piece's box and its layers as
  role and SVG path; roles k ink, b bone, r red, d dark, g grey, c the Church's ink, h the
  bone rim added to rimmed pieces), `NECK` (the Lead Rat's head pins for plate 8's bodies)
  and `SOCKET7` (the fallen crown's socket, where the stone jumps from). Page units: 720 to
  the screen's height, x 0 at the middle. Each plate's section has its constants at its
  head; story.gd mirrors the ones it needs.
- `look.py` previews without the engine: `python -B look.py plate N out.png W H [t]`
  (plate N at t seconds), `strip N out.png` (its moving moments), `sheet` (all eight).

`scripts/ui/menus/story.gd` plays them: `_pieces(n)` lists a plate's pieces and their
print scales, `_bake` prints the next plate while one shows, and one draw function per
plate places the pieces at each twelfth of a second. `menu_art.gd` reads story pieces from
`story_cuts.gd` when `Cuts.ART` lacks them, and prints role `c` in `EnemyInk.bright()`.

## Files

- `docs/work/modes/endless/story/src/story.py`, `look.py`: the plates (above).
- `scripts/ui/menus/story_cuts.gd` (+ `.uid`): generated by story.py. Do not edit.
- `scripts/ui/menus/story.gd`, `scenes/ui/story.tscn`: the Telling.
- `scripts/ui/menus/menu_art.gd`: story pieces and the Church's ink role.
- `scripts/ui/menus/menu_film.gd`: `--menu-film=story[,reduced]` films eight plates.
- `GLOSSARY.md`: **Telling** (eight plates, each one emblem on the black page).
- Deleted: `Assets/story/` (162 files), `scripts/ui/menus/story_plates.gd`, the second
  cut's `src/*.py`.

## Film and checks

    pwsh -NoProfile -Command "& ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--menu-film=story','--seed=43')"
    (',reduced' after story; -Resolution 3440x1440)

Results on this branch (Godot 4.6.3 console, rendered runs on the hidden desktop):

- The import (`-Check import`) was run with `story_cuts.gd` in and `Assets/story/` gone.
- `--menu-film=story` passes at 1920x1080 and 3440x1440, and `,reduced` at 1920x1080: the
  first Play opens the Telling, `story_seen` is saved, every plate prints while the one
  before it shows (0 to 1.3 s; up to 1.8 s in the reduced run), a press goes on (382 ms;
  157 ms reduced), the last plate leads into the run, the quiet entry tells it again, a
  held press skips it (about 0.3 s after the hold) and ESC skips it, both back to the
  title. Told in 36.9 s with one plate pressed on (37.0 s at 3440, 29.8 s reduced).
- `--menu-film=title`, `esc`, `loop` (meets the Telling on its first Play and skips it)
  and `--nest-film` pass at 1920x1080.
- `--endless-check` passes on seeds 43 and 57 (41 checks, 0 failed).

## Chosen frames

In `docs/work/modes/endless/story/films3/`, all from the engine:

- `contact_sheet.jpg`: the eight plates at 1080, each at its most readable moment.
- `1080_plate1_star.jpg`, `1080_plate2_crown.jpg`, `1080_plate3_kings.jpg`,
  `1080_plate4_daughter.jpg`, `1080_plate5_hanged.jpg`, `1080_plate6_eyes.jpg`,
  `1080_plate7_rat_stone.jpg`, `1080_plate8_rat_rose.jpg`; also `1080_plate7_crown_falls.jpg`,
  `1080_plate7_gulp.jpg`, `1080_hold_claw.jpg`, `1080_title_quiet_entry.jpg`.
- `3440_plate3_kings.jpg`, `3440_plate6_eyes.jpg`; `reduced_plate1_star.jpg`,
  `reduced_plate7_rat_stone.jpg`.

The first cut's frames stay in `films/`, the second cut's in `films2/`. A later pass on the
crows, the Lead Rat and the moon discs (plates 4 to 8) is written up in `PLATES4.md`, its
frames in `films4/`.

## Critique against the first cut

The first cut's strength was one emblem in a disc of cut light and almost nothing else;
the third cut keeps that on all eight, and the four new plates are built the same way.
Where it stands:

- Plate 1 is the first cut's plate with its faults taken out; the shut eye is still faint
  (dark on black, as in the first cut), so the plate reads as star, sky and castle first.
- Plate 2 reads better than the first cut: the hand is a hand and the crown a crown.
- Plate 3 is the busiest plate: the monstrance and its rays read at once, but the kings
  are small, rimmed outlines in the pool rather than black silhouettes on light.
- Plate 4 reads as burnt land and a jewel in the ash; the embers are tiny.
- Plate 5 is the first cut's plate, cleaner; the hanging king is a narrow black column.
- Plate 6 is the strongest new plate: crown, fallen face, crow and the red thread read at
  a glance. One crow says "crows".
- Plate 7 now shows both halves of its line; the fallen crown is a plain black shape.
- Plate 8 is the first cut's rat risen against the moon; the small rats on the ridge read
  as rats at 1080 and up.

## Known issues

- Plate 1's shut eye is faint; the firs are a small dark wedge against the low sky.
- Plate 2 keeps the first cut's placing: the tongs hold the stone high in the forge light,
  above the crown, not down at the socket on its band.
- Plate 3's kings are rimmed outlines on black, not silhouettes on light; at 1080 they
  read as kneeling crowned figures, smaller than the emblem would like.
- Plate 4's embers are tiny flecks.
- Plate 5's king is a long narrow black column; his head is a heavy mass.
- Plate 6: the shoulders are flat; one crow for "crows"; in its third pose the wing is large.
- Plate 7: the fallen crown is plain black with its socket and a bone edge; the crown's
  fall is quick (0.6 s).
- Plate 8: the small rats' red eyes add several red flecks beyond the one or two spots.
- At 3440x1440 the plates stand at 720 units high; the black page shows wide at the sides,
  as in the first cut.
- Only the title's Play shows it (the Nest's own Play still goes straight into the run).
- No sound.

## The circlet (first cut, unchanged)

On the Archangel's mask (`seraph.gd` `mask()`) and its three plates (`plate_art.gd`
`_mask()`): a fine band high on the brow, bowed a little, with a bone glint where it
crosses the black hair on each side, two small uneven ink points and a small setting in the
middle holding the eye in the Church's ink. Plate 4 of the Telling shows the same circlet
lying in the ash. Frames: `films/archangel_circlet_close.png`, `archangel_13m.jpg`,
`archangel_plate_looking.png`.
