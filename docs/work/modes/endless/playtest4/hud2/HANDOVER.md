# HUD2 handover (playtest 4, Endless)

Branch `playtest4-hud2`, worktree `plaag-p3-glutton`. Drawn by Opus. Not pushed.

## What the user asked for, and what was done

1. **The health mark is now an icon.** The rat's head in `scripts/ui/health_jaw.gd` is cut again as a few bold black shapes: the head, an ear, an almond eye with a wedge pupil, the jaw, a red throat and six teeth. It has a bone rim and one red.
   - The generator is `src/icon.py`, which writes `scripts/ui/health_parts.gd`. That file is now 30 KB; it was 288 KB.
   - Kept: a tooth is lost per hit, flung as a chip or root with two drops. At the last point the head turns red, the jaw hangs and the ear goes back. The struck swap uses the shader. Reduced motion holds the poses.
   - The animation is simpler. A strike shows one gash instead of three, and opens the jaw in 5 drawings with a nod, a shut eye and an ear flick. Idle is a breath and a blink. Everything runs at 12 fps.
   - Deleted: the knot, the flea, `health_first*.gd`, their parts and cutters (knot.py, flea.py, marks.py, export*.py, jaw2.py) and the `--health-mark` flag. `HudHealth.make()` builds only the jaw now.
2. **The Endless HUD no longer shows the Candle.** `_place_candle` and `CANDLE_SMALL` are gone from `hud.gd`, and the Candle is hidden in Endless.
   - The Exterminator schedule still runs, unseen.
   - Candle mode still draws its Candle; `hud_candle.gd` is untouched.
   - GLOSSARY "Candle" now says Endless does not show it.
3. **Blight is now a gnawed rat's tail along the top of the page** (`scripts/modes/endless/meter.gd`, cut by `src/tail.py` into `meter_cuts.gd`).
   - The tail grows from just right of the icon toward the level number at the top right. Taken Blight lengthens it with ringed segments in ink and bone rim. The track ahead is a thin bone-and-ink line.
   - On a level up the tail goes red for 2 drawings, sheds back in 4, then regrows. The number flashes red.
   - Banked picks show as red drops under the number, up to 8.
   - Calm mode holds the red for 0.25 s and keeps the track still.
   - GLOSSARY "Blight" describes the tail.

Rules held: no glows, blur, gradients, shadows or see-through fills, and no new words. Poses run at 12 fps.

## Pictures (this folder)

Every picture comes from real Endless runs at seed 43 (`scripts/ui/hud_film.gd`), rendered on the hidden desktop.

| Picture | What it shows |
|---|---|
| `before_after_1080.jpg`, `before_after_3440.jpg` | The playtest 4 merge beside hud2. Rows: the whole screen, the top band and the bottom band (the old bottom bar is gone). |
| `hud_1080.jpg`, `hud_720.jpg`, `hud_3440.jpg` | Whole screens: full, hurt, last, banked, boss, boss_hurt, quest. |
| `top_1080.jpg`, `top_720.jpg`, `top_3440.jpg` | The top band at every moment: struck frames, the last point, level up frames 0-7, banked, the boss bar, the boss struck, the quest line. |
| `corner_1080.jpg`, `corner_720.jpg`, `corner_3440.jpg` | The icon close up in every state. |
| `icon_states_1080.jpg` | The icon's sizes (1/1 to 31/42) and the struck, last, snap and heal sequences frame by frame. |
| `calm_top_1080.jpg` | The same moments with reduced motion. |
| `icon_cut.jpg`, `tail_cut.jpg` | Cutter previews: the icon's parts and states, and the tail's parts. |

The best five: `before_after_1080.jpg`, `top_720.jpg`, `corner_1080.jpg`, `hud_3440.jpg`, `icon_states_1080.jpg`.

## Numbers

- **Icon:** drawn at 0.46 page px per cut unit. The head is about 100 logical px wide, beside a 1.42× health number. At 3440x1440 the logical height is still 720, so the icon fills the same share of the height and looks small against the wide screen.
- **Tail:**
  - It runs from x=142 to 18 px short of the right edge, at y=20, tapering from 15 to 5 logical px with a 1.8 px rim.
  - The level number is drawn at 1.25×.
  - The boss block moved down by `top_room` 14 units, and the quest line follows it.
- **Clearances:**
  - At 1080 and 720, the ward caption and "Stand in the ring" sit under the boss bar with about 12 px clear.
  - Edge pointers start below the tail (`rite_marks.gd` TOP 18).
  - No overlaps at 1280x720, 1920x1080 or 3440x1440. See `top_*`.
- **Code:** commit a130bdd removed 2361 lines and added 369. `meter.gd` is 176 lines; `meter_cuts.gd` is 7 KB.
- **Checks:** `--endless-check --seed=43` passes in 8.9 s. The rendered films passed in 129 s (1080, four scenes), 59 s (720) and 61 s (3440).

## Not done

- Performance was not measured again. The tail draws 4-13 cached textures plus one polyline, and the icon has fewer parts than before, so no regression is expected. This has not been checked.
- `hud_candle.gd` still has an Endless branch that no longer runs. I left it because the file belongs to another lane.
- No sound was added for the tail's level up.
- Godot made no `.uid` files for `hud_film.gd` or `meter_cuts.gd` in headless runs. The editor will add them when it next opens the project.
- `hud_film.gd` is a dev film script and is not used by the game.

## Hooks in other lanes' files

- `scripts/modes/endless/rite_marks.gd`: `const TOP := 18.0` keeps edge pointers under the tail. The top-left health zone is now `Rect2(0, 0, 0.27h, 0.17h)`.
- `scripts/ui/world_overlay.gd`: in `_clear_of_corners`, the Endless corner zone is now 0.27 wide and 0.17 tall (variable `tall`).
- `scripts/ui/hud_marks.gd`: `top_room` is 14 in Endless and moves the boss block and `bottom_of_top()` down. It also calls `HudHealth.make()`.
- `scripts/vfx/vfx_film.gd`: `_health()` films only the jaw.
- `round.gd` is untouched; it still feeds `meter.gd` the same way.

Docs updated: `GLOSSARY.md` (Candle, Blight), `docs/guidance/woodcut-animation.md` (the health row and a new Blight tail row) and `.claude/skills/woodcut-art/ui.md` (the health icon lesson).

## Afterwards: the detailed jaw back

The user (2026-12-04): "i dont like the new health icon version. just use the previous detailed one for now". health_jaw.gd, health_parts.gd and hud_health.gd are back as they were at the playtest 4 merge (make() takes no flag); the corner zones in world_overlay.gd and rite_marks.gd are the large ones again; Blight's tail starts at 272 units, clear of the jaw and its figure. The icon cut stays in git history and in src/icon.py. detailed_1080.jpg, detailed_3440.jpg.

