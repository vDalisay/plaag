# The cold look (2026-12-05)

The user's words, 2026-12-04: make the colour temperature cooler; the cream more whitish
but never pure white, the greys the same; harder, colder tones. The street faded at the
start, but only the colours that drain later, never the red, the green or the black.
The enemy's Infection bars green. A small green outline round pure black enemies like cats.

This note covers the four inks, what changed where, the early street, the bars, the
outline, the films and the costs. The remap maths from HANDOVER.md beside this file still
holds. Its whole-screen start-of-Run fade is gone.

## The four inks

Picked in OKLCH, with the hue turned and the chroma set by hand, then checked for contrast.
The defaults are in `scripts/style/palette.gd` (`DEFAULT_*`). The sources (`SOURCE_*`, what
the art is printed in) are unchanged, so the remap turns the source inks into these.

| Ink | Before | After | OKLCH before | OKLCH after | Why |
|---|---|---|---|---|---|
| Ink | `#191512` | `#0b0f13` | 0.199 0.009 59 | 0.166 0.011 249 | A blue-black. The brown is gone and it is a shade darker, so the masses read harder. Its chroma is still near zero: it is black, not navy. |
| Bone | `#fff1cf` | `#e8eff3` | 0.961 0.047 88 | 0.948 0.009 232 | A cold off-white, like paper. The cream's chroma drops from 0.047 to 0.009, turned toward blue. Its lightness (0.948) stays below pure white (1.0), so it never glares. |
| Red | `#98291f` | `#961429` | 0.455 0.149 29 | 0.435 0.162 20 | Blood moves from brick toward crimson. Its hue turns 9 degrees off the orange, so it sits with the cold paper, not the warm one. A little more chroma keeps it as loud as before on the paler, colder paper. |
| Enemy | `(0.16, 0.66, 0.60)` | unchanged | 0.662 0.108 183 | the same | Verdigris was already cold. Settings > Enemy ink still chooses it. |

Contrast (WCAG ratio):
- Ink on bone: 16.2 before, 16.6 after.
- Red on bone: 7.0 before, 7.4 after.
- Enemy on ink: 6.6, so it reads clearly on the black figures it rims.
- Enemy on bone: 2.5. That is why the bars sit in an ink frame and the outline sits outside the bone rim, on the paper.

### The greys follow the inks

Every grey in the game sits on, or near, the line from black to bone in the source inks,
so the remap carries it to the new line from blue-black to cold bone:
- `FUR`, `GREY`, `LINEN` and the HUD's dim bone turn cold. Each keeps the small offset it had off the line (see Weak spots).
- The fourth ink (`round.gd` `FOURTH_INK`) moved from `#6b6157` to `#6b6355`. That puts it exactly on the source line, so the remap prints it as a clean cold grey (`#5a5e62` on screen, OKLCH 0.481 0.009 244). The old value kept a small offset off the line and printed violet (`#5a5c64`, hue 271).
- The page's paper tier (`page.gdshader` `pal_cream`) was raised from `#d9cbad` to 0.92 of the way along the line. The drained street then prints near the new bone, whitish, never white. Before, it printed beige.

### Whites

A pure white is bluer than the old cream bone. Kept as it was, that offset landed on the
cold bone and clipped to a pale enemy-cyan (`#e8fdff`): the pure white areas of the late
fight turned teal in the first after film. Past the bone end of the line, the remap now fades the offset out,
so a white lands on the new bone (`palette_remap.gdshader`, `past`). The skill says the
palest thing in the game is bone, and this keeps it that way.

### Settings, Reset and old save files

- **Swatches.** The Settings swatches still draw the source inks, so the remap shows each one in its live ink.
- **Reset.** Reset returns to the cold defaults.
- **Old save files.** A save file from before the cold look carries `palette_look` below 2 (`Palette.LOOK`). Where its ink, bone or red still equals the old source, that ink moves to the new default. A colour the player chose is kept (`settings.gd` `_near`, tolerance 0.004).
- **Removed.** The "Fade at start" row and the `palette_fade_at_start` key are gone.

## The early street

Before, the whole screen was faded at the start of a Run: the red, the enemy ink and the
black faded with the street. That fade is removed, from `begin_run` and `set_run_elapsed`
through `end_run`, `push_menu`, `pop_menu`, `--palette-fade` and the Settings row.

The street is now printed faded at its source, in the page pass:
- `page.gdshader` `early_chroma` takes `Ink.EARLY_CHROMA` (0.55).
- Each colour that will drain keeps 55 % of its chroma. The other 45 % goes to the paper's own hue at the same luminance.
- The drain's tone tiers do not move, so the drain then takes these faded colours to the four inks exactly as before.
- Our red and the enemy ink are keys (`pal_keys`), mixed in after the fade, so they print at full strength from the first frame. Black stays black, and the HUD, bars and marks are not touched.
- Dev flag `--early-chroma=<0..1>` tries another share. 0.55 was judged on film against 0.4 and 0.7 (`films/early_chroma_trials.jpg`, left to right, t=6 s; the bot plays a little differently each time):
  - At 0.4 the coats and the river are close to grey. The street then starts almost as it ends, and the drain has little to take.
  - At 0.7 the blues still stand off the cold paper like a coloured print.
  - The 90th-percentile OKLCH chroma of the river was 0.027, 0.035 and 0.041 for 0.4, 0.55 and 0.7, and of a coat 0.040, 0.057 and 0.064.

## Bars in the enemy's ink

Every bar over the enemy now fills in the enemy's ink. It follows Settings > Enemy ink;
Verdigris, the default, is the green.
- **People's Infection bars** (`world_overlay.gd` `_draw_bars`).
  - The fill is `EnemyInk.bright()`.
  - At tier 3 it pulses between bright and the flat mark.
  - The pulse frame and the skull use `EnemyInk.mark()`.
  - A blow flashes the slot in the enemy's ink and the fill in bone.
- **Elite and crowd bars** (`_cut_bar`). The same fill and the same flash. The band's skull is in the mark.
- **The Exterminator emblem's pressure arc.** It was sage to amber, then red. It is now mark, then bright, then ink while towering.
- **The HUD boss gauge** (`hud_marks.gd` `_bar`). The fill is in his ink, inside a bone rim and an ink frame; it was red in a teal rim. A blow flashes the slot in his ink.
- **Unchanged.** The Lead Rat's health, the Colony's marks and every bar that is ours stay red.

## The outline round black enemies

A crisp line in the enemy's ink, 2 px at 1080 (`EnemyEdge.WIDTH`, scaled with the
viewport's height), drawn outside the figure's bone rim. No glow, no alpha.

**How it is drawn.**
- It is an inverted hull with the rim's own swell (`enemy_edge.gdshaderinc`), pushed outward in screen space by the projected normal.
- It never prints over its own figure. The figure's place is held in the stencil buffer, and the edge reads "not equal".
- **Elites, Exterminators and their hounds** already write stencil 2 in their opaque pass, so their edge (`enemy_edge.gdshader`) is a `next_pass` on all three of their inks (`elites/foundry.gd`, `bosses/foundry.gd`).
  - The dead lose it through the instance uniform `edged` (`stage.gd` `fall`, `hound.gd` `_on_died`).
- **Cats, dogs and rival rats** (`prey_figures.gd` `EDGED`). Their MultiMesh batches gain a mask pass (`enemy_mask.gdshader`, stencil 4, nothing printed), then the edge (`enemy_edge_prey.gdshader`, compares with 4).
  - The rim swell is read from each surface's own RIM pass, so the edge follows each part's outer rim.
  - One pair of materials is shared per rim width.
  - The struck red flash batches carry no edge.
- **Draw order.** Priority 2 is MARK's band, after the page (0) and VEIL (1). The mask is at 1.
- **The Lead Rat.** On an Elite or Exterminator, the edge leaves out what lies nearer the camera than the Lead Rat within 2.4 m of it, as the veil does, so a great figure's edge never cuts across the rat.
- **Never edged.** The Colony's rats, the Lead Rat and the Colony's crows are never touched: none of their materials gain the pass.

**Cost.**
- Elites and bosses: one extra hull draw per figure.
- Prey: two extra draws per edged MultiMesh batch (mask and edge), not per animal.

## Films

All films are in `films/` beside this file. They were taken on seed 43 in a bot Run unless
noted, on the hidden desktop, at 1920x1080 or 3440x1440. "Before" is `horde` at 0df8591,
which still faded the whole screen at the start of a Run. Each pair is
`<name>_before.jpg` and `<name>_after.jpg`. The bot does not play the same Run twice, so
the two frames of a Run pair show the same moment of the clock, not the same street.

| Pair | What it shows |
|---|---|
| `fade_t006_1080` | The early street at 6 s. Before, the whole screen is faded, the red dull and the black brown. After, the street's colour is soft and cold, while the red, the crown, the bars, the black and the cat's edge are at full strength. |
| `fade_t060_1080`, `fade_t185_1080` | The same Run at 60 s and 185 s, as the drain goes on. |
| `run_t060_3440` | 60 s at 3440x1440: the HUD, the cold paper, the edged dogs. |
| `late_1080`, `late_3440` | A big late moment (600 s on, drained, 160 rats, an Exterminator): beige paper before, cold grey-white after. The pure white areas land on bone, not cyan. |
| `picker_1080` | The perk picker: crimson on cold bone. |
| `title_1080`, `title_3440` | The title plate. |
| `settings_1080`, `esc_settings_1080` | Settings from the title and from the ESC menu. The swatches show the live inks. There is no "Fade at start" row. |
| `story_1080`, `story_3440` | A Telling plate. |
| `nest_1080`, `nest_3440` | The Nest. |
| `elites_1080` | Eight Elites among the townsfolk, each edged in the enemy's ink. |

Single sheets:
- `bars_pair.jpg`: Infection bars close up, red before, the enemy's green after.
- `cat_outline_pair.jpg`: a cat at 4x, before and after.
- `boss_edge_after.jpg`, `hound_edge_after.jpg`: the Executioner and the hound galleries. They show the edge round every Exterminator and hound (the pale hounds too) and none round the great rat beside them.
- `early_chroma_trials.jpg`: `EARLY_CHROMA` at 0.4, 0.55 and 0.7.

## Frame rate

Measured at 1920x1080 on the hidden desktop. Before means `horde` at 0df8591, checked out
in this worktree for the extra runs.

**The briefed Run** (`--endless-probe --bot --seed=43 --limit=300`; the bot dies at 85 s in both):

| | avg fps | median ms | p95 ms |
|---|---|---|---|
| Before | 164.5 | 6.10 | 8.69 |
| After | 164.7 | 6.09 | 7.80 |

**A big late Run** (`--bot --god --seed=43 --start-at=600 --limit=690 --uncapped`, about 400 rats and two Exterminators). `--gpu-perf` was added on all but the first run of each:

| Run | avg fps | median ms | p95 ms | GPU median ms | kills |
|---|---|---|---|---|---|
| before 1 | 183.8 | 4.43 | 9.75 | | 384 |
| before 2 | 154.4 | 5.24 | 11.38 | 2.53 | 510 |
| before 3 | 133.9 | 6.28 | 13.06 | 2.57 | 610 |
| before 4 | 155.0 | 5.41 | 11.85 | 2.45 | 353 |
| after 1 | 138.6 | 6.19 | 13.90 | | 605 |
| after 2 | 126.2 | 7.22 | 14.16 | 2.57 | 699 |
| after 3 | 152.4 | 5.35 | 11.39 | 2.57 | 537 |
| after, `--no-enemy-edge` | 130.9 | 6.64 | 13.03 | 2.81 | 479 |

**What the late numbers say.**
- **The drawing costs next to nothing.** The GPU's median frame is 2.52 ms before and 2.57 ms after, about 0.05 ms for the remap, the outline and the early fade together. Turning the outline off did not make the GPU faster.
- **The frame is bound by the simulation, not the GPU.** A frame takes 4.4 to 7.2 ms, and that time follows the bot's Run. The same code swings by 50 fps between Runs.
- **The after Runs averaged lower.** They averaged 139 fps against 157 before, but they fall inside the same spread. The run with the outline off sits among them, and nothing on the CPU side of these changes is heavy:
  - a colour lookup per bar;
  - one comparison per frame in `prey_figures.gd`.
  
  I read it as noise in four Runs against three. A longer, fixed-seed measurement without the bot would settle it.
- **3440x1440 was not measured.** The remap reads 4.95 Mpx there, so expect it to cost a little more than at 1080.

## Checks

- **Quick suite** (`tests/run_tests.ps1`): 18 checks, 0 failures. `check_palette` covers:
  - the defaults equal `Palette.DEFAULT_*`;
  - there is no whole-screen fade and no `palette_fade_at_start`;
  - an old save file with source ink and bone and a custom red loads with the cold ink and bone and keeps the red;
  - `palette_look` persists.
- **Endless flow** (`--endless-check`): seed 43 and seed 57 each ran 41 checks with 0 failed.
- **Films.** Every film run passed, and no script or shader errors appear in the logs of the runs checked.

## Weak spots

- **A second line.** The woodcut skill asks for no double rim on a black figure. The edge sits outside the bone rim, so an edged figure now has a bone line and then a green one. The user asked for it, so it is kept thin (2 px) and outside, where it reads as a mark on the paper, not part of the cut.
- **Pale figures are edged too.** The brief named cats, dogs, rival rats, Elites, Exterminators and hounds, and `EDGED` follows it by kind, not by colour. So the pale rival rats and the Executioner's pale hounds get the line as well (`films/hound_edge_after.jpg`). If only pure black should carry it, drop "rat" from `EDGED` and leave the hound off in `bosses/foundry.gd`.
- **Corners.** The hull is pushed along the normals, so at a sharp concave corner (between ears, at a hood's peak) the line thickens a little.
- **Struck flashes.** A struck Prey's red flash batch has no edge, so the line blinks off for the length of the flash.
- **Greys keep their offsets.** Greys that sit off the old black-to-bone line keep their small offset after the remap. These are all near neutral (OKLCH chroma 0.005 to 0.014), but `FUR`, `WOOD` and the UI's ink lean a hair violet (hue about 290) and `LINEN` a hair warm (hue 104). Putting them on the line, as was done for `FOURTH_INK`, would make them pure cold greys.
- **Whites flatten.** White now lands on bone. The pure white areas of the late fight (the white cross in `late_1080`) are still 15 to 20/255 lighter than the drained paper, but they no longer glare.
- **Bars follow the pigment.** The bars use the chosen enemy ink. With Verdigris they are green; a player who picks another pigment gets bars in that colour.
- **Red cloth at the start.** Street cloth already cut in our red (awnings, banners) is a key (`pal_keys`), so it prints at full strength from the first frame. The old whole-screen fade used to dull it along with everything else. The early street is now soft everywhere except there.
- **Teal coats.** Some townsfolk's green-blue kit passes the page's enemy-key test and prints in the enemy's teal (see `elites_1080`, before and after alike). The old fade dulled it with everything else. Now it is as strong as the enemy's own marks, though smaller and not edged. This is older than this lane; the fix is in the kit colours (`Ink.KIT_WASH`), not the palette.
- **The remap is always on.** The defaults are no longer the sources, so the full-screen remap runs every frame (one screen read and about 55 ALU operations per pixel). See Frame rate.
