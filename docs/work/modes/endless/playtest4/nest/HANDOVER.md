# The Nest and the colour drain: handover

Branch `playtest4-nest`. Two things: the Nest, which replaces the Bones screen
between Endless runs, and the town's colour draining to the four inks over a run.

## The Nest

`scenes/nest.tscn` (`scripts/ui/nest/`). The warren is shown in section under the
street, as a woodcut set against the right of the page, with the words standing on
the black to its left. The section has five chambers: the Throne, the Brood, the
Larder, the Bone Heap and the Ossuary. Each upgrade is a set of things in one
chamber, and each rank bought puts one more of them there, so the chambers fill up
and come alive. Pelts hang, runners go through the galleries and drains, rats
chew, sleep and haul, and relics stand in the Ossuary niches. The Bones held lie
on the heap, which has nine stages from 0 to 2500 and grows as a dome. A purchase
takes its price off the heap: the bones fly off the heap in a 5-drawing arc to the
new thing, which jolts in.

- **Upgrades:** `scripts/modes/endless/nest_upgrades.gd` has 23 upgrades with 62
  ranks in all, for 55,123 Bones in total. Ranks cost from 8 to 7000 Bones.
  - The big unlocks are Ways (moves), Weapons (Pox, Deep, Press), Abominations
    (Foundry, Clock, Ship), Thick Skins, Weaning and The Gift.
  - The ten upgrades of the old Bones screen keep their ids in
    `Run.mode_progress`, so ranks bought before carry over.
  - Candle's Upgrade Tree is untouched.
- **Where the runs reach it:**
  - The end of a run goes to the Nest (`data/endless/config.tres` `tree_scene`).
  - The title's The Nest goes there too.
  - Play leads into a run; Back and cancel lead to the title.
- **Input:** keys, pad and mouse.
  - The arrows move the focus by where things stand and out to Play and Back. The
    film checks that every upgrade reaches Play or Back by going left.
  - Accept or a click buys.
  - Hover takes the focus.
  - Nothing blocks input: a second purchase can be made while the first is still
    flying.
- **Rendering:**
  - 12 drawings a second.
  - Reduced motion holds every runner still and skips the flight and jolt.
  - The art prints in about 190 ms at 1080p and 290 ms at 3440x1440. The frame
    p50 is 6 ms and a drawing takes 0.35 ms.
  - At ultrawide sizes the words move in to stand next to the picture.
- **Art source:** `src/nest.py` (shapely, picker kit). It exports
  `scripts/ui/nest/nest_cuts.gd`. `src/look.py` gives a PIL preview.

### Pace (numbers)

The pace comes from bot runs: `--endless-probe --repeatable --dodge --limit=1500`
on seeds 43-60. `src/pace.py` holds both sets and simulates 4000 careers in which
the cheapest rank is bought after each run.

| | Bones per run, mean | median | per seed |
|---|---|---|---|
| Nothing bought | 1494 | 14 | 14, 1017, 52, 4926, 10, 6146, 4261, 1099, 9268, 11, 13, 15, 8, 11, 14, 6, 12, 8 |
| Full Nest (`--nest=full`) | 5335 | 5828 | 2674, 8686, 7492, 8093, 6148, 1585, 6685, 9369, 8576, 2047, 5818, 9213, 3884, 5839, 1217, 5689, 889, 2124 |

- **First purchase:** after run 1, in 100% of careers. The cheapest ranks are
  Adults (8) and Noses (8), and even a run that dies at once yields 6-15 Bones.
- **Full Nest:** median 25 runs, with 10%-90% of careers between 17 and 36 runs.
- **Haulers:** the model counts their +10% a rank, as the results screen does.
- **Model assumption:** a run in the middle of a career earns, per seed,
  geometrically between the two rows, weighted by how much of the Nest is paid.
  This is a model, not a played career.

### The upgrades act (bot proof)

`--nest-acts` on seed 44 reads the run once it starts and again at the first move
hand.

| | `--nest=full` | empty (`--nest=none:0`) |
|---|---|---|
| Lead max health | 10 | 4 |
| rat speed / bite cooldown | +0.75 / -0.24 | 0 / 0 |
| quiet, birth, pup maturity | 0.15, 3, -2.4 | 0, 0, 0 |
| rat health, feed time, pups feed, breed cooldown | 1, -0.24, 1, -0.12 | 0 |
| Adults at start | 4 (3 + 1) | 1 |
| rerolls, burnt-leaf rerolls | 5, 3 | 2, 0 |
| Gift hand at start | yes | no |
| weapons open | pox, deep, press | none |
| forms closed | none | foundry, clock, ship |
| first move hand | at 45 s, 5 cards | (bot dead before 90 s) |

- Elsewhere in `round.gd`:
  - Blight gather: `rank_of("blight")`.
  - Luck weighting: `rank_of("luck")`.
  - Relics: `unlock`.
  - Trophies: `drop`.
  - Noses: `reach`.
  - Haulers: the results.
- Over 18 bot runs, the full Nest raised the mean Bones per run from 1494 to 5335
  and the median from 14 to 5828. With it, 7 of the 18 runs beat the Archangel.

Probe and check runs without `--nest=` still open the weapons and forms, so the
other lanes' runs play as before.

## The colour drain

- **What it does:**
  - A run starts in the town's full colour.
  - `palette_mix` follows the dead: people (`director.dead_count`) plus Prey eaten
    (`prey.eaten`), divided by 50.
  - It moves at most 0.3 a second, so a burst of deaths still fades in, and it
    never goes back within the run (`round.gd` `_drain_colour`).
- **What stays the same:**
  - A new page uniform, `pal_keys`, holds our red and the enemy ink in their own
    inks at every mix.
  - The crown is HUD (`chain_marks.gd`) and is not touched.
- **Dev flag:** `--ink-drain=<0..1>` starts a run at a given mix.
- **Film:** `--drain-film` (with the bot) takes a picture at 0, 12, 25, 37 and 50
  dead and checks that the drain never goes back.
  - Seed 44 with the full Nest reached the marks at 3, 13, 30, 41 and 50 s.
  - The drain values were 0.04, 0.24, 0.50, 0.74 and 1.00; it then held at 1.0
    and never went back (the film checks this).

## Also fixed

`bosses/ward.gd` `show_bar` called `is_dead()` on a freed Ward meter. That caused
a script error in long runs and once an access violation (seen in 2 of 3 bot
batches). It now skips a freed meter or foe.

## Films (this folder)

- `film/1080_*`, `720_*`, `3440_*`: the Nest empty, part bought and full; a
  purchase drawing by drawing; a refused one; reduced motion (`*_reduced_*`).
- `film/drain_00|12|25|37|50.jpg`: the colour drain.
- `film/720_play_into_run.jpg`: Play from a full Nest; the run opens on the Gift hand.

Rerun with:

    .\tests\run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe','--nest-film')
    (--nest-film=reduced for reduced motion)

    .\tests\run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe','--repeatable','--dodge','--seed=44','--nest=full','--drain-film')

    .\tests\run_tests.ps1 -Check endless -Arguments @('--endless-probe','--repeatable','--dodge','--seed=44','--nest-acts','--nest=full')

## Open

- **Playtest the pace.** The bots die early without upgrades (median 14 Bones), so
  a human's early runs will likely earn more and fill the Nest faster than 25
  runs.
- **Drain at mid mix.** The mid mix is a straight cross-fade between the colour
  page and the inked tiers. If it reads as washed out, an alternative is to
  desaturate first and then step the tiers in.
- **Water.** The water shader's `four` flag is still on from the first frame, so
  water middles print in ink even in full colour.
- **Flaky check.** The "Drumbeat partner favoured" check in `--endless-check`
  fails now and then, before this work too.
