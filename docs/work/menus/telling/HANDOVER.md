# The Telling, follow the stone: handover

Branch `telling` (from `horde`). Decisions 15 to 17 in `docs/plan/feel-and-telling.md`. Opus cut all of it.

## What changed

**One camera, held on the stone.** The Starstone sits at one place on the page (`STONE_AT`, 300 page units down from the top, in the middle) through every beat and across every cut. Each beat's world is laid out from the stone, so a cut is a match cut on the red stone: the picture round it changes, the stone does not move. There are no fades between beats, no moon disc and no frame, and the picture runs to every edge. The stone stays red in every beat.

**The beats, in story order.** The order is star, crown, kneel, daughter, rope, crows, mud, bite. Each beat runs at 12 drawings a second.
1. **star** (cold open): the star falls burning over the roofs of the town, its tail of bone flame behind it.
2. **crown** (earned): a smith's forge. Tongs hold the crown on the anvil and the hammer sets the stone in it, throwing sparks. Then the tongs open and draw back.
3. **kneel** (earned): the King kneels in a nave, eyes shut and hands joined, under the Church's cold light. The kings of the other lands bow behind him.
4. **daughter** (earned): the King stands with his eyes put out, a burning tower behind him on the land and ash falling. Words: *His daughter would not.*
5. **rope** (earned): the King hangs from a bough, the crown still on his fallen head, with the hangman's coil at his neck. He turns a little on the rope. The camera holds the stone, so the bough and the night swing round him.
6. **crows** (earned): the same hanged King at dawn. A crow lands on his shoulder, reaches and tears. The red threads at his eyes are the crows' work.
7. **mud** (cold open): the crown falls through the night and lands in the mud of a rutted road. The stone is thrown out of it and lies where it always is. Words: *A king fell.*
8. **bite** (cold open): the lean Rat King comes in over the stone and bites it. Its eyes take the red. Words: *The stone wanted a king.*

**The cold open** is star, mud and bite, about 15 s. **The full Telling** is all eight beats, about 37 s.

**When it is told.**
- The first Play on a new save tells the cold open alone, then goes into the run.
- The title's quiet entry tells the cold open plus every earned beat, in story order.
- The input is unchanged:
  - A press reveals the beat's words whole if they are still coming in; otherwise it cuts to the next beat.
  - A 0.7 s hold, or ESC, skips the rest.
- The root meta `story_after` and `Settings.story_seen` are kept as they were.

**Words.** Three beats carry a line (daughter, mud, bite). None says what the picture shows. A line comes in after 0.6 s and stays readable for at least 2 s before the beat can end. Its heavy word shivers in red. The block where the words sit is cleared of hatching from the beat's first drawing, so no line of the picture runs through a letter.

**Reduced motion** holds each beat's telling drawing (its `hold`) and cuts hard. The words show whole, at once.

**The title's Rat King** (decision 17) is recut as the lean Rat King of the bite, crowned, with red eyes.
- It breathes in for 11 drawings and out for 11.
- Every 132 drawings (11 s) it looks up past the words for 20 drawings.
- Its tail flicks every 70 drawings. It lashes while it hisses or after the rats scatter.
- All of it, the tail included, changes at 12 drawings a second. Reduced motion holds the breath, glance and tail still; a hiss still opens the jaw.
- The title's old fat-rat pieces (`lead_*` in `menu_cuts.gd`) are no longer drawn.

## Milestones (which beat is earned when)

Each mapping comes from data the game already records. The first comes early in a player's life and the last comes late.

| Beat | Earned when | Where it is marked |
|---|---|---|
| crown | the Death Toll reaches 100 in a run | `round_director.gd` `_toll_marks()` after each death |
| kneel | an Exterminator is beaten (not a Journeyman) | `round_director.gd` `_on_exterminator_beaten`, after the bounty |
| daughter | a Church foe other than the Archangel is beaten | `church/schedule.gd` `_fallen` |
| rope | the Death Toll reaches 1000 in a run | `round_director.gd` `_toll_marks()` |
| crows | the Archangel is beaten | `church/schedule.gd` `won()`, before the save |

- `Run.telling` holds the earned beats and is saved in `[run] telling`.
- `Run.earn(beat)` adds a beat and saves. It returns true only the first time.
- Old saves are given what their records already prove when they load (`_derive_telling`):
  - crown and rope from `bests.toll`
  - crows from `archangels_beaten`

  kneel and daughter have no record in old saves, so they are earned afresh.

## Files

- `docs/work/menus/telling/src/telling.py` cuts every piece and lays out every beat's drawings.
  - `python -B telling.py` writes `scripts/ui/menus/story_cuts.gd` (the beats, cold open and pieces) and `scripts/ui/menus/lean_cuts.gd` (the title's Rat King).
  - `look.py` next to it previews a beat, a strip, a cut or a sheet of pieces without the engine.
- `scripts/ui/menus/story.gd`: the beats it tells (`beats_for`), baking one beat ahead under a pixel cap, the hard cut, the line, the cleared block, skip and reduced motion.
- `scripts/game/run.gd`: `TELLING_BEATS`, `telling`, `earn()`, saving and loading, and the derivation for old saves.
- `scripts/game/round_director.gd` and `scripts/modes/endless/church/schedule.gd`: the five marks.
- `scripts/ui/menus/menu_art.gd`: `lean_*` pieces print from `lean_cuts.gd`.
- `scripts/ui/menus/title_page.gd`: the new Rat King's breath, glance and tail.
- `scripts/ui/menus/menu_film.gd`: `--menu-film=story` films the cold open and the full Telling, beat by beat, across every cut.
- `tests/run_checks.gd`: the Telling checks.
- The old plates' generator (`docs/work/modes/endless/story/src/story.py`, `look.py`) is removed so it cannot overwrite `story_cuts.gd`. It stays in git history.

## Frames to look at first

The frames are in `films/`: chosen frames in `3440/` and `1920/`, and contact sheets beside them.

1. `3440/story_1_02_bite_z_last.jpg`: the end of the cold open. The Rat King has the stone in its jaws and its eyes have taken the red.
2. `sheet_cold_3440.jpg`: the cold open on a fresh save. For each beat it shows the cut's first drawing, three drawings across the beat and its last drawing, so both cuts (star to mud, mud to bite) are seen from each side with the stone in one place.
3. `3440/story_2_04_rope_b1_22.jpg`: the hanged King, the rope lit and the coil at his neck.
4. `sheet_earned_3440.jpg`: the full Telling with every beat earned, all eight beats across every cut.
5. `sheet_title.jpg`, `title_05_beat_*` row: the title's new Rat King.
6. `sheet_1920.jpg` (the full Telling at 16:9), `sheet_reduced.jpg` (reduced motion, both tellings plus the press and the hold) and `sheet_flow_3440.jpg` (the title, the run it leads into, a press and a hold).

## Checks

- **`--menu-film=story` at 3440x1440** on the hidden desktop: PASS, 22 MENU ok, no MENU FAIL.
  - Cold open on a fresh save:
    - a new save has met no beat
    - the first Play tells the three beats whole
    - the Telling is saved as seen
    - it leads into the run
  - Every earned beat is kept after a reload.
  - The quiet entry tells all eight in story order.
  - Input:
    - a press cuts to the next beat
    - a held press skips at the 0.7 s mark
    - ESC skips and goes back to the title
    - Play then goes straight into the run
- **The same at 1920x1080**: PASS, 22 ok.
- **`--menu-film=story,reduced`** at 1920x1080: PASS, 22 ok.
- **`--menu-film=title`** at 3440x1440: PASS, 12 ok. Title frame average 6.1 ms, worst 14.1 ms.
- **Quick suite** (`./tests/run_tests.ps1`): PASS, `CHECKS_QUICK checks=136 failures=0`.
- **Endless checks**:
  - **Seed 43**: `ENDLESS_FLOW checks=189 failed=0`. The run is marked FAIL only for the known "2 resources still in use at exit".
  - **Seed 57**: the first run had 2 of 189 failing:
    - Evolutions (known flaky)
    - Rage, where the Colony's chunk came back 42.692 against 42.710

    The rerun had `checks=189 failed=0`, marked FAIL only for the known 'Parameter "material" is null'.
- **New checks in `tests/run_checks.gd`**:
  - the cold open alone on no milestones
  - earned beats in story order
  - all eight beats with everything earned
  - every beat has drawings, a hold and its pieces
  - `Run.earn` survives a reload, and old saves derive their beats
  - a press reveals the line, then cuts
  - reduced motion reveals at once and holds the telling drawing

The films run at a quarter of real pace or so (`Engine.time_scale` 0.3) so the pictures land on the drawings. Real time is about 15 s for the cold open and 37 s for the full Telling.

## Weak or unfinished

- **The earned beats' figures are the weakest art here.**
  - The forge's crown and stone are small on the anvil, its fire reads as a row of red teeth, and the chimney's bricks are flat grey blocks.
  - The kneeling kings behind the King are small crowns over outline arcs. That is the outline look decision 15 rules out.
  - The daughter's smoke is a scalloped cartoon bank.
  - The crow is small beside the King's head and black on black; only its bone feather cuts make it read.
  - The kneel's joined hands read as a pendant.
- **The bite's rat.** Its bone hatching reads like ribs. Its body is ink on the ink of the mud, so the figure is carried by its white cuts alone. At 16:9 its haunch and tail run off the right.
- **The mud.** The empty crown lies small, well left of the stone. On a small 16:9 screen it may not read as a crown.
- **The words are my choice and want the user's ear**: *His daughter would not.* / *A king fell.* / *The stone wanted a king.* Each sits on a block cleared of hatching. On the mud that block shows as a slightly darker plate.
- **Old saves.** kneel and daughter have no record in old saves, so a veteran sees only crown, rope and crows until they meet those milestones again.
- **Bake size.** `story.gd` bakes one beat ahead and caps each piece at 6.5 million pixels. At 1440p four pieces print a little under full size and are slightly soft:
  - the star's sky at 99 %
  - the daughter's ash at 95 %
  - the rope's and crows' skies at 86 %

  Above 1440p more pieces will be capped.
- **Dead art.** `menu_cuts.gd` still holds the old fat rat's `lead_*` pieces, which nothing draws now. They are generated by the playtest4 `menus.py`, and removing them belongs to a recut of that file.
