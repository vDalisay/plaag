# Handover: look lane (`look`)

Opus art lane on branch `look` (worktree `C:\Users\Home\Documents\plaag-look`, cut from `horde` at a44dbbe). Three asks from the user on 2026-12-07: the Lead Rat's tail, a darkening edge while it gorges, and enemy bars with the woodcut's character. Not pushed, not merged.

## What changed and why

### 1. The tail (`rat_meshes.gd`, `lead_figure.gd`, `lead_outline.gdshader`)

"The rat tail gets stuck under some sort of shader around me." The Lead Rat's line is twelve passes that push the whole mesh out in screen space (bone 5.3 px, red 3.6 px at 1080p). The tail is 0.06 m at its root and 0.016 m at its tip, a few pixels wide at the street camera, so the line round it was far wider than the tail and drew a long red-and-bone box. That box was the "shader".

- `_cut_rat` marks the Lead Rat's tail. Every tone of the tail keeps, in its vertex alpha, how far it is from the tip: 0.5 at the root, 0 at the tip. The rest of the rat stays at 1. The ink shaders read no alpha, so nothing else sees this.
- `lead_outline.gdshader` draws the full line where the alpha is 1. Along the tail it draws `tail_width`, tapered by `smoothstep(0.04, 0.80, alpha * 2)`. That gives 1.6 px red and 0.9 px bone at the root, running out before the tip (`TAIL_LINE`, `TAIL_EDGE` in `lead_figure.gd`).
- The tail stays in the mask, so the body's line no longer reaches round it, and the tail's own hairline joins the body's line at the rump.
- What it looks like now:
  - At 13 m: the ringed ink-and-bone tail with a thin red thread along its root.
  - At 34 and 41 m: a thin curved line where there was a thick red band.

### 2. Gorging: the night closes on the meal (`gorge_mouth.gd`, `page.gdshader`, `ink_style.gd`)

"The gorging is still missing a bit of a vignette effect while it's eating." The mouth's gums came in from the edges, but the street behind them stayed as bright as ever.

- A new global shader parameter, `endless_gorge` (vec2), is registered beside `endless_ring` in `ink_style.gd`.
  - x: how far the night has closed, 0 to about 1.1.
  - y: which cut of its torn edge is showing.
- `gorge_mouth.gd` `_close_night()` drives it from `gorge_intensity`.
  - It follows `smoothstep(0.20, 0.85, intensity)`. It comes in at 2.4 a second and goes with the mouth (`GONE`, 0.45 s).
  - Each bite pulls it in a step (`SNAP` x 0.10).
  - Its torn edge is cut again 4 times a second.
  - It is reset when the mouth leaves the tree.
- The page pass's four-ink branch darkens from the screen's edge in its own hatching. It uses the page's hatch threshold, so the lines thicken until they close to black: there is no blur and no soft fade.
  - The edge is torn by noise.
  - Red and the enemy's ink are laid on after it and never dim.
  - The lantern's pool draws in with it, from 0.70 to 0.54 of the screen's height at the top of a feast.
  - The street round the Lead Rat stays lit: at the strongest, the hatching starts about 0.7 of the way from the middle to the edge.
- Reduced motion holds it at 0.6, still, and without the bite's pull. Effects reduced (`effects_level == 0`) holds it at 0.8.
- The unused `gorge_vignette` uniform and its tunnel branch in `page.gdshader` are removed; nothing set them.

### 3. The bars (`cut_bar.gd` new, `world_overlay.gd`, `hud_marks.gd`)

"The hp bars of the enemies look good, but aren't really thematic." The old bars were rects: parchment, a fill, an ink frame and a pulsing frame. The woodcut-art skill's HUD rule for bars (`ui.md`) is "a hand-cut strip, black, bone and red with notches, 4-6 px, ends uneven; a hit flashes the red one drawing to bone". The enemy's bars keep the enemy's ink where ours would be red. The slots keep their sizes: 3 to 7 units high, which is 3 to 7 px at the 720-line base and twice that at 1440.

- `scripts/ui/cut_bar.gd` cuts every bar:
  - The block: a black strip with both ends cut on the slant and a splinter standing off the far end.
  - Its light: the same block printed in bone under it, set up and along (`LIGHT`). The light lies on the top and the far end only, never all round as a sticker rim.
  - The fill: the enemy's ink (`EnemyInk.bright()`). Its leading edge is cut on the slant with a chip out of it, and it squares off when nearly full.
- Small bars over heads (`world_overlay.gd`), for townsfolk, crowd, Prey, siege engines, Bands and Elites:
  - Struck, the slot goes to the enemy's ink and the fill to bone for the hit's drawings, as before.
  - Bars 40 units long or more carry one bone nick cut up from below.
  - A Band's bar is cut into five parts by notches from above: black across the fill, bone across the empty slot.
  - Nearly turned (tier 3), the pulsing frame is gone. The fill steps between `bright()` and `mark()` four times a second, without fading. Under reduced motion it holds.
  - The skull stands a little further off the bar's slanted end.
- The boss bar (`hud_marks.gd` `_draw_layered_bar`) is the same cut, larger.
  - The Ward layers still to come step down behind it as shorter blocks, filled in the deeper `mark()`.
  - The active layer carries three slivers of bone light along its top and three ink gouges up from below, at uneven places. They are clipped where the fill ends, so they drain with it.
  - A hit flashes a slanted bone block at the draining end, as before.
  - Cleansing still crawls bone slashes back along the fill.
  - The block carries one bone nick from below at 0.37.
  - The Ward tallies from `ward.gd` are untouched.
- What a bar costs to draw:
  - A small bar is 3 polygons: light, block, fill. Add one for a struck slot, one nick on long bars, and four notches on a Band's.
  - The boss bar's active layer is at most 11 polygons, and each layer behind it is 3.
  - The old small bar was 4 to 5 rects, so the cost is the same order. Every point is fixed: nothing moves but the fill.

## Frames to look at

All of these are in `docs/work/modes/endless/look/films/`, filmed at 3440x1440 on the hidden desktop, seed 43. The film script is `docs/work/modes/endless/look/film.gd`; its header has the command.

1. `tail_heights_before_after.jpg`: the Lead Rat running, before over after, at 13, 23, 34 and 41 m (the street camera's heights for 1, 100, 400 and 1000 rats). The 34 and 41 m pair shows the box most clearly. In the after 23 m frame the Knight Elite left over from the bars scene is fighting beside the rat.
2. `bars_13_zoom_before_after.jpg`: six bars near the Lead Rat at 4x, before beside after.
3. `bars_band_near_before.jpg` / `bars_band_near_after.jpg`: a Band's bar, with its skull.
4. `gorge_before_after.jpg`: each row is a moment of a meal, before on the left and after on the right. The rows are:
   - a person: the start, then 0.3 s in;
   - a pig: 0.6 s in, then 2 s in;
   - reduced motion with effects off;
   - after the meal.

   The before frames were filmed with horde's `page.gdshader`, `gorge_mouth.gd` and `ink_style.gd` put back.
5. `bossbar_before_after.jpg`: the boss bar for the Piper (layers 1 and 3), the Rat-catcher's Ward, the Executioner, and two bosses with and without a Ward.
6. The rest of the frames:
   - `tail_13_before.jpg` / `tail_13_after.jpg`: a 1:1 crop at 13 m.
   - `tail_after_sheet.jpg`: running both ways, crouched and sat at every height.
   - `gorge_after_sheet.jpg`: a meal in order, including an Elite (the Butcher), which only took in the run filmed after the bars.
   - `gorge_pig_06_before.jpg` / `gorge_pig_06_after.jpg`: one whole frame at half size.
   - `bars_13_near_*`, `bars_13_struck_*`, `bars_26_near_*`: crops at 1:1 round the Lead Rat at 13 and 26 m, a moment after two bitten people and the Knight Elite are struck.

The before bars were filmed with horde's `world_overlay.gd` and `hud_marks.gd` put back.

## Numbers

- **Tail line.** At the root: 1.6 px red and 0.9 px bone at 1080p, against 3.6 and 1.7 for the body. It runs out at 0.96 of the way to the tip. At 3440x1440 that is about 2.1 px red at the root.
- **Gorge night** (`endless_gorge.x`, printed by the film):

  | Meal | Value |
  |---|---|
  | A person (intensity 0.67 to 0.70) | 0.85 to 0.95 |
  | A pig (0.74 to 0.85) | 0.93 to 0.99 |
  | An Elite at the height of a bite | up to 1.08 |
  | Reduced motion and effects off | up to 0.58, under its cap of 0.6 |
  | Within 0.5 s of the meal's end | 0 |

- **Bars:**

  | Bar | Slot in units | Rim | At 3440x1440 |
  |---|---|---|---|
  | Townsperson | 30x4, to 38x6 near turning | 1.5 | 60x8 px slot, about 14 px tall with the block |
  | Crowd | 20x3 | 1.5 | |
  | Elite | 44x5 | 1.5 | |
  | Band | 74x7 | 1.5 | |

## Checks

All runs were on this branch at 4ff2be6, through `tests/run_tests.ps1`.

- `-Check import`: PASS. It wrote `cut_bar.gd.uid`, which is committed.
- `--endless-check --seed=43`: PASS, `ENDLESS_FLOW checks=137 failed=0`.
- `--endless-check --seed=57`: PASS, `ENDLESS_FLOW checks=137 failed=0`.
- The quick suite: PASS, `CHECKS_QUICK checks=97 failures=0`.
- Every film run since the film script stopped calling the editor-only `global_shader_parameter_get`: PASS, with no `ERROR` lines. The exception is `--boss-bar-film`, which has a pre-existing error (below).

The closing `Results` check (`check_flow.gd:1845`) is flaky, and it is not this lane's code:

- The first two runs on this branch both failed it, at 136/137. They were run at the same time in the two Godot slots.
- Horde's own code then failed it once on seed 43. For that run, this branch's eight changed files were put back to a44dbbe, so it ran in this worktree.
- Horde's code passed seed 57.
- This branch then passed both seeds alone.

The check gives the Lead Rat four blows with every Perk taken, then waits up to 7 s for the Results panel. a44dbbe's message says the check order already made it fail once. It looks timing-dependent; nobody has fixed it.

## What is weak

- **The empty slot is black, like the block.** On horde the larger bars had a pale empty slot. Now a bar's length is read from the block's slanted ends and its bone lip, not from a pale trough. At a glance the verdigris against the black still reads well, but a nearly empty bar is mostly black. If the user misses the pale trough, give `strip()` a dark-grey slot (`FUR` or `DARK`). That is one colour, one line.
- **The fills mean two things.** The small bars fill as Infection rises; the boss bar drains. That was already so on horde and I kept it.
- **A bar's bone lip is quiet on pale paper.** The bone print is nearly the paper's colour, so over the pale street the bar reads as a black block. The lip shows over the dark night and over figures.
- **The gorge night is strong at its height.** Over a big meal the outer fifth of the screen closes to black behind the mouth's gums. The user asked for "a bit". The values in `page.gdshader` set it:
  - `1.48 - 0.78 * gorge`, `1.80 - 0.72 * gorge` for where the hatching starts and closes;
  - `0.70 - 0.16 * gorge` for the lantern's pool;
  - `SHUT` in `gorge_mouth.gd` for the strength.

  They are the knobs if it is too much.
- **Only the four-ink page pass darkens.** The gorge night is in the page pass's four-ink branch, which Endless uses. A look without that branch gets only the mouth.
- **The tail's red thread is thin.** At 41 m it is about 2 px and is mostly lost against the black swarm when the Colony is around the Lead Rat. The body's line still marks the Lead Rat there.
- **Pre-existing, not from this lane:** `--boss-bar-film` errors in its Archangel part on horde as well: `ward.gd:509` `_break_ward` calls `close` on null. That run reports FAIL, but its frames are written. `ward.gd` belongs to the `fights` lane.
