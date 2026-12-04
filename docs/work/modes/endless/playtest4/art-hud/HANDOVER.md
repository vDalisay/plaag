# Art of the HUD: health mark, gorging mouth, blood, wound

Branch `playtest4-art-hud`. Endless only; Candle and Prospect draw as before.

## To choose

The user on the first three: "Improve the jaw one but also come up with 2 other options in theme". The heart and the ribs are dropped. `--health-mark=jaw|knot|flea` (default jaw; `HudHealth.make` in `scripts/ui/hud_health.gd`).

| Mark | In the street | Every state |
| --- | --- | --- |
| jaw | `jaw_hud_3440.jpg`, `jaw_hud_1080.jpg` | `jaw_states.jpg`, `jaw_states_1080.jpg` |
| knot | `knot_hud_3440.jpg`, `knot_hud_1080.jpg` | `knot_states.jpg`, `knot_states_1080.jpg` |
| flea | `flea_hud_3440.jpg`, `flea_hud_1080.jpg` | `flea_states.jpg`, `flea_states_1080.jpg` |

A states sheet reads left to right: 8/8, 5/8, 1/8, 1/1, 4/4, 9/16, 31/42, the hit (nine frames), the heal (nine), the bite (five), the fall to the last point (five). `marks_calm.jpg`: reduced motion, struck and held.

Ranking: **1 jaw, 2 knot, 3 flea.** The jaw belongs to the gorging mouth and a tooth goes at each hit. The knot is the best story and the widest shape; its rats are small at 1080p. The flea's level reads fastest of the three and it has the least to do with the Lead Rat.

Once chosen, delete the other two, `health_first.gd`, `health_first_cuts.gd` (the first jaw, the heart and the ribs, `--health-mark=jaw1|heart|ribs`, pictures in `first/`) and their parts in `health_parts.gd`.

## What was made

- **Jaw** (`health_jaw.gd`). A starved plague rat's head. Six big teeth, each in seven drawings (whole, chipped, cracked, snapped, torn out with root and blood), 42 steps in all, so a hit always changes a tooth. Full it snarls wide, hurt it sinks, at the last point it hangs out of its joint. A greater maximum brings longer fangs and scars, never more teeth. The eye narrows and dies. It breathes, twitches its lip, drips, snaps when the Lead Rat bites, licks when healed.
- **Knot** (`health_knot.gd`). A rat king round the figure: three to seven rats by the maximum, each alive, gashed, limp, gnawed, then bones on its tail. The blow takes the rat nearest to it; healing gnaws one back.
- **Flea** (`health_flea.gd`). The bag's red level is the health (48 levels); a hit bursts a spurt out of it, it shrivels and curls; healing it drinks; growth makes it fatter and more horned.
- **All.** Puppets: the parts (`health_parts.gd`) are printed once on the worker pool, a pose is transforms at 12 fps, rims under everything. Struck: one drawing with ink and red exchanged (`health_swap.gdshader`), then the jolt along the blow. The last point stays exchanged, the whole mark red. Reduced motion: one held drawing, the gash stays, nothing flies. The figure is always there; 1 to 42 filmed, more works the same.
- **Candle.** 0.56 of its size, left of where the boss head and bar stand.
- **Mouth.** `scripts/modes/endless/gorge_mouth.gd`, cuts in `scripts/vfx/gorge_cuts.gd`: ten gum pieces with uneven teeth and a torn edge, strands of blood in six poses, four bridges that tear, two rats. Never over the middle. Reduced motion: thin, still corners. `mouth_before_after_1080.jpg`, `mouth_before_after_3440.jpg`, `mouth_poses.jpg`.
- **Blood.** Splash and gnashed bite are smooth-joined teardrops in five drawings (`vfx_area.gdshader` kinds 17 and 18), strokes are slivers, thrown drops are teardrops, pools are five cut shapes. `blood_before_after.jpg` (the before shots already lie on new pools; the old pools are in `stains_before.jpg`).
- **Wound.** `scripts/ui/wound_rim.gd`: a torn lip, gouges and four hooked claws cut in from the side of the blow, five poses, 0.42 s. `wound.jpg`.

## For the FEEL lane

`HudMarks.struck(from_dir: Vector2 = Vector2.ZERO)`. `from_dir` is on the page, from the Lead Rat toward the attacker. Call it before `hurt()` in `hud.gd` `_on_lead_hurt`. A `hurt()` within 120 ms adds nothing; a `hurt()` alone nicks every edge. Nobody passes a direction yet. At the merge drop FEEL's `_draw_wound_rim` in `world_overlay.gd`: this rim replaces it. `lead_rat.gd` is untouched.

## Hooks in others' files

- `scripts/game/colony.gd` `_show_mouth`: one line picks the new mouth in Endless.
- `scripts/ui/hud.gd`: `_place_candle`, `CANDLE_SMALL`. `hud_candle.gd`: one line (no zero raster when headless). `woodcut.gd`: the "/" glyph.
- `scripts/ui/hud_marks.gd`: `HudHealth.make(...)` at (16, 14); `rat._bite.bit` goes to `mark.snapped()`; `struck`, the mark and rim children; the ribs under the Lead Rat's feet are hidden in Endless (`mark != null` in `_draw_ribs`; take it out to have them back).
- `scripts/ui/world_overlay.gd` `_clear_of_corners` and `scripts/modes/endless/rite_marks.gd` `_clear`: the pointers at the edge keep off the mark and its figure.
- `scripts/vfx/vfx.gd`, `vfx_areas.gd`, `vfx_recipes.gd`: one to three lines each, all ask for Endless. `vfx_meshes.gd`: `sliver()`. `vfx_film.gd`: scenes mouth, health, wound, blood, page1080, calm.

The blocks are cut in `src/` (python: `export2.py` from `rig.py`, `jaw2.py`, `knot.py`, `flea.py` writes `health_parts.gd`; `export.py`, `mouth_export.py`, `stains_export.py` write the `*_cuts.gd`).

## Numbers

- Visual rounds of the three marks now standing: jaw 5 as drawings and 4 in the engine, knot 3 and 4, flea 3 and 4.
- Visual rounds in the engine before: first marks 5, mouth 4, blood 4, rim 4; before those mark 4, mouth 2, blood 3 as drawings.
- A mark's print took 10 ms median, 28 ms worst on the main thread at 1440p (busy machine), so it is made on the worker pool; at rest the mark is one textured quad.
- Late street, 1080p, 400 townsfolk and 220 Adults at 1200 s, ten other lanes working: GPU median 5.7 ms, CPU frame median 22 ms, 34 fps, over 134 frames. **The 90 fps target is not shown**; there is no base run beside it and the sample is short. Measure again on a quiet machine after the merge. That run never opened the mouth.
- Last films (`health` at 1080p and 1440p ultrawide) and the last `--endless-check`, 12.7 s under a short limit: PASS, no script error. The 1440p film is older than three small edits: the knot 4 units off the edge, the pointers, and the flash held to the first drawing after a blow at any frame rate (that last one was checked, not filmed).

## Not done

- Late-street frame rate with the mouth open; the mark over 42 in a film. The new marks were not profiled in a late street.
- At 31/42 the flea's figure stands close to its palp.
- No sound.
- The blow's direction is drawn in the probes only until FEEL calls `struck`.

## Told plainly

Early on four edits of mine landed in the main checkout (a relative path). All were copied here; I restored those four files there and deleted my stray `scripts/ui/hud_health.gd`. Two runs also started in `plaag-p3-all` with wrong arguments because a shared script was overwritten; both stopped at once.