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

**Words.** Three beats carry a line (daughter, mud, bite). None says what the picture shows. A line comes in after 0.6 s and stays readable for at least 2 s before the beat can end. Its heavy word shivers in red. Nothing is cleared for the words. Instead, those beats keep the foot of the page dark under them:
- the mud's foreground lies in shadow
- the standing King's mantle goes black toward its foot

## The art pass (after review)

The first cut was mostly empty black crossed by thin dashed lines. Every beat is now worked to the edges in the manner of a period woodcut:
- large black masses carved by white
- tone built from gouges that follow the form
- cross-cuts where the light is strongest

**Tools.** `telling.py` gains three:
- **`lens`**: one gouge, pointed at both ends.
- **`gouges(region, width, ...)`** fills a region with staggered rows of short gouges.
  - Each cut's width comes from a light function. Its angle is either fixed or follows the form (`turn`). The cuts grow coarser toward us (`scale`).
  - The threshold where a cut drops out is dithered, so a tone thins away with no hard edge.
- **`night(region, glow, ...)`** works a sky the same way: gouges fat in the glow, a second cut crossing them where it is brightest.

Every sky, ground, wall and floor is cut with these in place of the old ruled knife lines.

**Per beat.**
- **mud**:
  - The crown is big: 1.6 times its old size, about a quarter of the page high. It lies tipped in the mud right beside the stone, its collet empty.
  - The stone and the crown grow from 1.0 to 1.6 as the ground comes up during the fall (`MUD_S`), so the star-to-mud cut still matches.
  - The mud:
    - furrows of gouges, fine far off and coarse near
    - lit clumps and black hollows
    - two ruts with thrown-up ridges and water in them
    - puddles holding the low light in long bars
    - hoof and boot prints
    - churned clods round where the crown came down
    - the skull and ribs as before
- **bite**:
  - The rat is a black mass. Its fur is cut by `rat_fur`, in gouges that follow the form: back along the flank, round the haunch, falling at the belly, short along the face. It has no ribs.
  - It is cut at 2.7 (was 4.0), with its tail laid down along the mud (`TAIL_DOWN`). Haunch and tail stay inside a 16:9 page.
  - The stone is at 1.6, as in the mud. The eyes take the red as before.
  - The title's Rat King is untouched; `fur=False` keeps its ribs.
- **star**:
  - The low sky and the cloud banks are worked to the edges.
  - The hills are cut along their slopes, with fields.
  - The town's walls are hatched upright and its roofs cut across them. The church tower stands out.
  - The windows are bone, not red.
- **crown (forge)**:
  - The fire is tongues of bone, swaying and torn, with black licks, over coals of bone. Nothing in it is red, and the sparks are bone too.
  - The crown, tongs, hammer and stone grow to 1.8 as the anvil comes up (`FORGE_S`). The anvil is cut 1.8 times larger to take the crown.
  - The hearth is drawn in by 120 so the fire stays on a 16:9 page.
  - The wall's stones are worked, lit by the fire and dark away from it.
- **kneel**:
  - The far kings are figures. Each is a black mass of mantle over the heels, the back bowing at 1.2 s, the hands joined, crowned. The window's light is cut down their folds.
  - The pillars are cut upright and lit on the side toward the light. The nave wall and floor are worked.
- **daughter**:
  - The smoke is a long black river rolling off to the left, cut in long swirling gouges, its belly lit from the fire under it.
  - The keep's fire is bone tongues; its windows and the embers are bone.
  - The sky round the keep glows in worked gouges.
- **rope and crows**:
  - Both nights are worked to the edges, darkest above.
  - The crow is 1.6 times the old size. A bone rim is cut round it, with more rows of feathers, so it reads against the King.

**Red** is now the stone, the Rat King's eyes and the threads at the hanged King's eyes, and nothing else. That includes the stone's own fire as it falls.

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

The frames are in `films/`: chosen frames in `3440/` and `1920/`, and contact sheets beside them. Everything but `sheet_title.jpg` is from the art pass's films.

1. `sheet_cold_3440.jpg`: the cold open on a fresh save. For each beat it shows the cut's first drawing, three drawings across the beat and its last drawing, so both cuts (star to mud, mud to bite) are seen from each side with the stone in one place.
2. `3440/story_1_01_mud_z_last.jpg`: the crown, about a fifth of the page high, tipped in the ruts beside the thrown stone, and *A king fell.* on the dark foot of the page.
3. `3440/story_1_02_bite_z_last.jpg`: the end of the cold open. The furred Rat King has the stone in its jaws and its eyes have taken the red.
4. `sheet_earned_3440.jpg`: the full Telling with every beat earned, all eight beats across every cut. It shows the forge's bone fire, the bowed far kings, the daughter's smoke and the big crow.
5. `sheet_1920.jpg`: the full Telling at 16:9. Check the rat's haunch and tail and the forge's fire inside the frame.
6. `sheet_reduced.jpg`: reduced motion, both tellings plus the press and the hold. `sheet_flow_3440.jpg`: the title, the run it leads into, a press and a hold.
7. `sheet_title.jpg`, `title_05_beat_*` row: the title's Rat King, from the first round. The title is unchanged since.

## Checks

These are the art pass's runs, made after the last change to the art.

- **`--menu-film=story` at 3440x1440** on the hidden desktop: PASS, 22 MENU ok, no MENU FAIL.
  - The star is on the page 260 ms after Play.
  - Mud and bite follow 1706 and 1676 ms after the beat before them was filmed. That is the beat's tail at film pace, not a wait for the bake.
  - The cold open is told in 46.8 s at film pace.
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
- **The same at 1920x1080**: PASS, 22 ok. The star is on the page in 23 ms; mud and bite follow in 1741 and 1848 ms.
- **`--menu-film=story,reduced`** at 1920x1080: PASS, 22 ok. Each beat holds its telling drawing, so mud and bite follow in about 6.1 s.
- **`--menu-film=title`** at 3440x1440, first round only (the title is unchanged since): PASS, 12 ok. Title frame average 6.1 ms, worst 14.1 ms.
- **Quick suite** (`./tests/run_tests.ps1`): PASS, `CHECKS_QUICK checks=136 failures=0`.
- **Endless checks**:
  - **Seed 43**: `ENDLESS_FLOW checks=189 failed=0`. The run is marked FAIL only for the known "2 resources still in use at exit".
  - **Seed 57**: `checks=189 failed=0`. The run is marked FAIL only for the known 'Parameter "material" is null'.
  - In the first round, seed 57 had 2 failures (Evolutions, and Rage at 42.692 against 42.710) that passed on the rerun.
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

- **The stone's size steps at two cuts.**
  - It grows during the forge (to 1.8) and the mud (to 1.6) as the world comes up, so the cuts into those beats match.
  - The cut out of the forge into the kneel steps it back to 1.0 at once, a cut to a wider shot. In the full Telling that is the one cut where the stone changes size.
- **The earned beats' figures are still the plainest work here.**
  - The kneeling King's joined hands read as a pendant.
  - The far kings are small at 16:9, where only the nearest two show at the edges.
  - The forge's tools on the wall are thin uprights.
- **The skies are of a family.** Every night is horizontal gouges with a glow. They differ in where the light lies, not in how they are cut.
- **The words are my choice and want the user's ear**: *His daughter would not.* / *A king fell.* / *The stone wanted a king.*
- **Old saves.** kneel and daughter have no record in old saves, so a veteran sees only crown, rope and crows until they meet those milestones again.
- **Weight.**
  - `story_cuts.gd` is now about 3.5 MB (was 0.64 MB), because the worked grounds and skies are many small cuts. The heaviest pieces are the mud's ground (0.6 MB) and the dawn sky (0.5 MB).
  - `story.gd` bakes one beat ahead and caps each piece at 6.5 million pixels, so at 1440p the widest skies print a little under full size.
  - The films give the timings as "on the page after" (see Checks). In the films no beat waited on its bake.
- **Dead art.** `menu_cuts.gd` still holds the old fat rat's `lead_*` pieces, which nothing draws now. They are generated by the playtest4 `menus.py`, and removing them belongs to a recut of that file.
