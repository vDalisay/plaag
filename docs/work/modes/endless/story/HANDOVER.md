# The telling and the daughter's circlet: handover

Branch `story` (worktree `plaag-town`), cut by Opus. Two things were made: the **Telling**
(five woodcut plates before the first run) and the **Archangel**'s circlet.

## The Telling

Five full-screen plates in the title's woodcut: black page, bone cut out of it, red in one
or two spots, yellow nowhere (the crown here is the King's black crown, not the Lead
Rat's). Each fades in slowly from black, its line under it a moment later, stands about
five seconds and fades out. The drawings move at 12 a second, as poses.

| | Plate | Line (exact) | What moves |
|---|---|---|---|
| 1 | A vast shut eye drawn in the dark of the sky; under it a vale in knife lines, a castle with red windows on the hill; the star falls across it, its red stone in a bone blaze. | `A star fell.` | the star crosses the sky; its blaze boils in three drawings |
| 2 | The stone held in tongs by a black gloved fist over a pale crown on the anvil; its light bursts out round it, upward. | `Its stone was set in a crown.` | sparks boil in three drawings |
| 3 | The King hanging from the tree's arm against the moon, crowned, the stone red in the crown; two crows on the arm; small fires on the dark land. | `The king hanged himself.` | he sways; the crows caw now and then |
| 4 | Dawn in a grey band of knife lines; the King close, no longer whole, crows on him pecking and more wheeling round. | `The crows fed. The crown fell.` | the crows peck and fly; at two seconds the crown slips off his head and tumbles down to the dark, and the stone pops out of it and arcs away |
| 5 | A low moon behind tall grass; the rat sits up against it, the crown lies tipped over and empty in the grass. | `A rat ate the stone.` | the rat looks down at the stone in the grass, then has it in its teeth, then its eye is red |

The daughter never appears. Nothing says Church, shard or Lead Rat.

### When it shows, skip and replay

- **The first Play** shows it, then the run comes in behind the swarm. `Settings.story_seen`
  (saved in `user://plaag_settings.cfg`, the settings file, not the run save) is set when it
  starts, so an existing save loses nothing and the telling shows once even if it is skipped.
- **A press** (accept, any key, a click, a pad button) goes on to the next plate (the one
  showing fades out quicker). Presses in a plate's first 0.35 s are ignored.
- **Holding** the press 0.7 s skips the rest: a small red claw cut grows at the lower right
  while it is held (one cut, two, three), the title's own claw.
- **ESC** (cancel) skips the rest at once.
- **Replay**: a quiet fifth entry under Quit on the title, small and grey, `The Starstone`.
  It shows the telling again and comes back to the title (backwards swarm).
- **Reduced motion**: the plates hold their rest drawing (no boil, no sway, no flying; the
  crown is held in the air with the stone beside it); the rat's three poses still change,
  held; fades are short.

Where it goes after is the root meta `story_after` (`"round"` by default, `"title"` from the
quiet entry). Headless Play still goes straight into the round.

## The circlet

On the Archangel's mask (`seraph.gd` `mask()`) and its three plates (`plate_art.gd`
`_mask()`): the heavy brow band and large diamond became a fine band high on the brow,
bowed a little, with a bone glint where it crosses the black hair on each side, two
small uneven ink points and a small setting in the middle holding the eye in the Church's
ink. The split mask keeps the left half and the left point. Not a crown; it reads on a
second look at 13 m and is gone by 34 m, as a jewel should be.

## Files

- `docs/work/modes/endless/story/src/story.py`: cuts the plates (Python, shapely; the
  title's kit in `../../playtest4/menus/src` and `../../picker/src`). `python -B story.py`
  writes `scripts/ui/menus/story_cuts.gd` (215 KB). `look.py` previews a plate without the
  engine: `python -B look.py plate 5 out.png 1920 1080 [look|bite|gulp]`.
- `scripts/ui/menus/story.gd`, `scenes/ui/story.tscn`: the telling. Its positions mirror
  story.py's `REST` and `PHASES5`.
- `scripts/ui/menus/menu_art.gd`: prints pieces from `story_cuts.gd` too (loaded only when
  asked for).
- `scripts/ui/title.gd`: the first Play goes through the telling; `The Starstone` entry.
- `scripts/ui/settings.gd`: `story_seen`.
- `scripts/ui/menus/menu_film.gd`: `--menu-film=story[,reduced]`; the title film sets
  `story_seen` so Play still goes into the run; the loop film now meets the telling on its
  first Play and skips it with ESC.
- `scripts/modes/endless/church/seraph.gd`, `plate_art.gd`: the circlet.
- `GLOSSARY.md`: **Telling**.

## Film and checks

    ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe','--menu-film=story')
    (add ,reduced; -Resolution 1280x720 or 3440x1440)
    ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe','--god','--seed=43','--perf-crowd=70','--limit=180','--church-stage=angel+plates')

Results on this branch (Godot 4.6.3, rendered runs on the hidden desktop):

- `--menu-film=story` passes at 1280x720, 1920x1080 and 3440x1440, and with `,reduced`:
  the first Play opens the telling, `story_seen` is saved, each plate prints (the next is
  printed on the worker pool while one shows), a press goes on (558 ms to the next plate),
  the last plate leads into the run, the quiet entry tells it again, a held press skips
  it (0.7 s) and ESC skips it, both back to the title. Told in 34 s untouched (27 s reduced).
- The existing films pass: `--menu-film=title`, `esc`, `loop` (now meets the telling on its
  first Play and skips it with ESC) and `--nest-film`.
- `--endless-check` passes on seeds 43 and 57 (41 checks, 0 failed).
- `--church-stage=angel+plates` films the circlet at 13 m and prints the plates.

## Chosen frames

In `docs/work/modes/endless/story/films/`:

- `1080_plate1_star.jpg`: A star fell.
- `1080_plate2_crown.jpg`: Its stone was set in a crown.
- `1080_plate3_king.jpg`: The king hanged himself.
- `1080_plate4_crown_falls.jpg`: The crows fed. The crown fell. (the crown tumbling, the stone out of it)
- `1080_plate5_bite.jpg` (and `_look`, `_gulp`): A rat ate the stone.
- `archangel_circlet_close.png`: the circlet at 13 m in the street (left) and on the looking plate (right); the whole frame is `archangel_13m.jpg`, the whole plate `archangel_plate_looking.png`.

Also: `1080_title_quiet_entry.jpg` (The Starstone under Quit), `1080_hold_claw.jpg` (the
hold's claw at the lower right), `720_*`, `3440_*` and `reduced_*`.

## Known issues

- The telling runs about 34 s untouched (27 s with reduced motion). It is meant to be
  pressed through; the user may want shorter stands (`STAND` in story.gd).
- Plate 2's anvil is black on black, so the pale crown seems to stand on a few knife lines
  of light rather than on an anvil; the gloved fist reads as a dark arm more than a hand.
- Plate 5's rat is the title's Lead Rat drawing without its crown; its shut mouth still
  shows the teeth, so "look" and "gulp" differ mostly by the head's turn and the red eye.
- The crown in plate 4 falls into the dark foot of the plate and is then seen only by its
  bone cuts.
- The circlet is drawn in mask units; at 34 m and wider it is under 3 px and goes.
- Only the title's Play shows it. The Nest's own Play (`nest.gd`) still goes straight into
  the run, so a new player who opens the Nest first and plays from there meets the telling
  only on a later title Play. Left so because the Nest is another lane's and its film
  expects Play to open the round.
- No sound was added.
