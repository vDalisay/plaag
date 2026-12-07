# The Telling, cut like the cards: handover

Branch `recut` (from `horde`). The story, the camera on the stone, the match cuts, the beats, the milestones, the words, the input and the save are as the `telling` lane left them (decisions 15 to 17 in `docs/plan/feel-and-telling.md`). This pass redraws every picture in it, because the user turned down the last one for its "textured look". Opus cut all of it.

## What changed in the look

**From texture to fields.** The last pass worked every sky, ground, wall and robe to the edges with rows of small gouges (`gouges`, `night`). It read as grey noise and not as the cards. Now every beat is cut the way the Perk cards are:
- big flat fields of bone and ink, about a quarter to a half of the screen bone
- black figures standing on a bone field, or bone shapes in a black one
- detail as a few placed cuts: a fur edge, folds, flame tongues, a sawtooth on a torn edge, a cloud's lobes with their arcs, and the cards' short strokes radiating round a bright field
- red only on the stone, the eyes and blood
- full bleed: no frame, no card border, no disc round the scene

**Tools** in `telling.py`, taken from the picker's kit (`kit.py`, `crows.py`, `title_cuts`):
- `carve(field, ...)`: the cards' frame strokes, cut round a compact field from its outline with the notches filled, at `CARVE` = 2.2 times the card's size so they hold at full screen. It is kept off long level edges, where it stood up like grass.
- `scallops`: a cloud bank's lobes with their arcs, as on the cards.
- `saw`: a torn sawtooth edge.
- `streak`: a long bone streak of cloud or speed.
- `halo`: the cards' thin bone rim, for a black figure on black.
- `fire` and `tongue`: fire as a bone field cut by black licks.
- `nick_star`: a small cut star.

**Each beat.**
1. **star.** A bank of scalloped bone cloud under a black night, with a black land in front of it: the town, its church, a gibbet and firs. The star falls burning with a bone tail, its glory cut in short rays round the red stone.
2. **crown (forge).** The forge's mouth is one great bone fire in a black wall, cut by black licks, with the anvil standing black against it. The crown waits on the anvil; the tongs bring the stone and the hammer sets it, throwing sparks. **The stone is at its own size (1.0) all through the forge**, and the crown on the anvil is the size of the crown on the King's head in the next beat. The old 1.8 grow-in is gone, so the forge-to-kneel cut no longer jumps.
3. **kneel.** A nave of three bone lancet windows, the great one behind the King with its tracery. The windows throw bone pools on the floor. The King kneels black in the middle, crowned, eyes shut, **his hands laid on the pommel of a sword** standing before him, fingers parted. The kings of the other lands bow in the side windows' light.
4. **daughter.** The sky is a bone field under a black canopy of smoke, its belly scalloped. The King stands black in the middle, his eyes put out: empty almonds, the sockets black. Behind him a burning keep on its black hill, bare trees, a gibbet, falling ash. Words: *His daughter would not.*
5. **rope.** The King hangs from a black bough, rope and coil at his neck, crown on his fallen head. **A low moon** stands off to the left behind him, cut by a black hill and by bars of cloud. The night to the right is black with a few streaks and stars. The bough and the night swing round the stone as before.
6. **crows.** Dawn as a **sunburst**: wide bone rays from a low sun behind the hanged King, black between them. A crow lands on his shoulder, reaches and tears; the threads at his eyes are red.
7. **mud.** The night is black above a wide bone field of mud under the moon. A black road runs through it: ruts with thrown-up ridges, pools, prints, clods, the skull and ribs. The crown falls through the dark and lands tipped in the mud; the stone is thrown out beside it. The stone and the crown grow from 1.0 to 1.6 during the fall, as before (`MUD_S`). Words: *A king fell.*
8. **bite.** The lean Rat King comes in over the stone on the bone mud, black with a thin bone rim, fur cut along its back, ribs, teeth and whiskers. It bites the stone and its eye takes the red. Words: *The stone wanted a king.*

**Each scene has its own sky**: cloud bank (star), fire (forge), lancet windows (kneel), smoke canopy over a bone sky (daughter), setting moon (rope), sunburst (crows), black night over bone mud (mud and bite).

**Unchanged**:
- the title's lean Rat King (`lean_cuts.gd` is byte for byte what it was)
- `story.gd`, `run.gd`, the milestones, the checks, the words and the timings

### The beats, the input and the milestones

These are as before.
- **The order** is star, crown, kneel, daughter, rope, crows, mud, bite, at 12 drawings a second. **The cold open** is star, mud and bite, about 15 s. **The full Telling** is all eight beats, about 37 s.
- **When it is told.** The first Play on a new save tells the cold open, then goes into the run. The title's quiet entry tells the cold open plus every earned beat, in story order.
- **The input.** A press reveals the line whole, or cuts to the next beat. A 0.7 s hold, or ESC, skips the rest.
- **Reduced motion** holds each beat's telling drawing and cuts hard.

| Beat | Earned when | Where it is marked |
|---|---|---|
| crown | the Death Toll reaches 100 in a run | `round_director.gd` `_toll_marks()` |
| kneel | an Exterminator is beaten (not a Journeyman) | `round_director.gd` `_on_exterminator_beaten` |
| daughter | a Church foe other than the Archangel is beaten | `church/schedule.gd` `_fallen` |
| rope | the Death Toll reaches 1000 in a run | `round_director.gd` `_toll_marks()` |
| crows | the Archangel is beaten | `church/schedule.gd` `won()` |

`Run.telling` holds the earned beats (`[run] telling`). Old saves derive crown and rope from `bests.toll` and crows from `archangels_beaten`.

## Weight

`scripts/ui/menus/story_cuts.gd` went from **3,486,624 bytes to 654,565** (81 % less). Flat fields are a few large polygons where the textured pass was thousands of gouges. `lean_cuts.gd` is unchanged at 137,311 bytes.

## Files

- `docs/work/menus/telling/src/telling.py` cuts every piece and lays out every beat. `python -B telling.py` writes `scripts/ui/menus/story_cuts.gd` and `scripts/ui/menus/lean_cuts.gd`. Its lean-rat section is kept verbatim so the title's Rat King does not change. `look.py` beside it previews a beat, a strip, a cut or a sheet without the engine.
- `.claude/skills/woodcut-art/ui.md` has a new section, **"A scene"**: how a whole-screen plate is cut so it sits with the cards (two values in big fields, placed cuts, no all-over texture, faces and hands, one sky per scene, no frame or disc, one scale for a held object across cuts, check beside a card). `SKILL.md` points to it.
- Everything else (`story.gd`, `menu_film.gd`, `run_checks.gd`, `run.gd`, the marks) is untouched.

## Frames to look at first

In `films/`: chosen frames in `3440/` and `1920/`, contact sheets beside them.

1. **`sheet_hand_3440.jpg`**: a Perk card (Dark Young) beside the kneel and the bite at the same height. Check that they look like one hand.
2. **`sheet_earned_3440.jpg`**: the full Telling, all eight beats. Each row is the cut's first drawing, three across the beat and its last. Check:
   - the stone in one place and at one size across star to crown to kneel to daughter to rope to crows
   - that the skies differ
3. **`3440/story_2_02_kneel_z_last.jpg`**: the kneeling King's hands on the sword, the windows, the far kings.
4. **`3440/story_2_05_crows_z_last.jpg`** and **`3440/story_2_04_rope_z_last.jpg`**: the sunburst and the moon. Check that the moon reads as a moon in the sky, not as a disc round the King.
5. **`sheet_cold_3440.jpg`**: the cold open on a fresh save (star, mud, bite).
6. **`sheet_1920.jpg`**: the full Telling at 16:9. Check the fire, the far kings and the rat's tail inside the frame.
7. **`sheet_flow_3440.jpg`**: the quiet entry, the run it leads into, a press, a hold, back at the title.

## Checks

These runs were made after the last change to the art (`b97f6e9`).

- **`--menu-film=story` at 3440x1440** on the hidden desktop: PASS, 22 MENU ok, no MENU FAIL, `MENU_FILM ok=true`.
  - The cold open on a fresh save:
    - a new save has met no beat
    - the first Play tells the three beats whole
    - the Telling is saved as seen
    - it leads into the run
  - Every earned beat is kept after a reload.
  - The quiet entry tells all eight in story order.
  - The input:
    - a press cuts to the next beat
    - a held press skips
    - ESC skips and goes back to the title
    - Play then goes straight into the run
  - The star is on the page 70 ms after Play. Each later beat follows 1688 to 1725 ms after the one before was filmed: the beat's tail at film pace, not a wait for the bake.
  - The cold open is told in 46.7 s and the full Telling in 118.4 s, at film pace.
- **The same at 1920x1080**: PASS, 22 ok, no FAIL. Beats follow in 1709 to 1748 ms.
- **Quick suite** (`./tests/run_tests.ps1`): PASS, `CHECKS_QUICK checks=136 failures=0`. It includes the Telling checks.
- **Endless checks**:
  - seed 43: `ENDLESS_FLOW checks=196 failed=0` (196 now, after the lesser gnaws' checks). The run is marked FAIL only for the known 'Parameter "material" is null'.
  - seed 57: `ENDLESS_FLOW checks=196 failed=0`. Again marked FAIL only for the known 'Parameter "material" is null'.

Reduced motion was not filmed again. `story.gd` is unchanged, and it holds each beat's `hold` drawing as before. The old `sheet_reduced.jpg` shows the textured pass, so it is removed (git keeps it). `sheet_title.jpg` is kept: the title and its Rat King are unchanged.

## Textured or framed pieces elsewhere (not redrawn)

I looked at the loading page and the death sequence (`docs/work/menus/loading`, `docs/work/menus/death`) against the same rule. Nothing was changed. Frames are in those folders' `films/`.

**Carry the all-over texture:**
1. **The death scurry.** Frames: `3440/death_016_scurry_pours_in`, `death_019_stone_taken`, `death_024_covered`.
   - Every rat is the same black body crossed by even bone rib stripes, repeated by the dozen. Together they make a striped pattern over the screen, the "lace" the skill warns of.
   - In the cover they dim to grey rats with grey stripes: a third value, not two.
2. **The loading cover.** Frame: `3440/loading_a_01_cover_1`.
   - The wipe over the title is a mass of small rats drawn in grey outline with fine fur hatching.
   - It reads as a grey shimmer, not as black rats on a field.
3. **The street under the death and the loading reveal.** Frames: `death_004_crown_thrown`, `death_016_scurry_pours_in`, `loading_a_20_reveal_1`.
   - This is the live street: the page's grey diagonal hatching on every surface, under the lantern's soft round light.
   - It is the game world's look, not a plate. It is listed so the next pass knows the crown and scurry are drawn over a textured ground.

**Framed or outlined, though not textured:**
4. **The gorging mouth at death.** `sheet_maw.jpg`: its ring of red and bone teeth closes round the whole view, a frame round the scene.
5. **The loading ring.** Frame: `3440/loading_a_116_building_072`.
   - The running rats are thin bone outlines with ribs and a bristled edge: a sticker rim, not black cut from a field.
   - Otherwise it is clean: black page, red stone, short rays.

**Fit the cards:**
- **The death blow.** `death_000_blow`: a starburst of bone and red rays round the rat's disc. It is flat and clean.
- **The Results icons.** `death_082_results`: hourglass, skull, rat and bone, flat bone on black with no texture and no frame. They are small, about a twentieth of the screen's height, beside numbers twice their weight.

## Weak or unfinished

- **The rope's moon is big.** Its radius is over half the screen's height, and the King hangs at its right edge.
  - It is off the middle and cut by a hill and bars of cloud. Still, at 16:9 it can read as a disc behind him.
  - If the user sees the old moon disc in it, a smaller moon further left, with the King on black and a halo, is the next step.
- **Night beats sit at the low end of the bone share.** Measured on the last drawing of each beat in the 3440 film (21:9 / 16:9): rope 24/31 %, crown 25/33 %, kneel 28/32 %, star 29/28 %, bite 32/30 %, mud 35/33 %, crows 38/39 %, daughter 44/40 %. A whole Perk card is 33-42 % and its picture alone about 56 %.
- **The forge.**
  - The short strokes round the fire glitter a little where they meet the tongues.
  - The hammer and the smith's arm are black on black with only a thin rim, and are hard to read.
  - The strips of lit floor under the fire can read as steps.
- **Small things.**
  - The daughter's King is small in a large sky.
  - The far kings in the nave and the star's town are small. At 16:9 only parts of the side windows' kings show.
  - At 16:9 the daughter's burning keep is cut by the right edge.
  - At 21:9 the rope's bough runs above the frame and shows only as a thin line along the top.
- **The crows' sunburst** is the most designed thing in the Telling: wide rays of fairly even width. If it reads as a flourish, break the rays' widths and lengths more.
- **The daughter's King** had a glint in each eye in the first cut of this pass. It is now back to eyes put out, as the story has it: an empty almond with a black socket.
- **The engine's cold look.** The page bone `#fff1cf` prints as a cold blue-white (about 224, 232, 240) under the game's look, and the ink as a blue-black. The cards print the same way, so the two still match. A sheet from before the look round will look warmer.
- **Still open from the last pass:**
  - The words want the user's ear: *His daughter would not.* / *A king fell.* / *The stone wanted a king.*
  - Old saves cannot derive kneel or daughter.
  - The fat rat's dead `lead_*` pieces are still in `menu_cuts.gd`.
