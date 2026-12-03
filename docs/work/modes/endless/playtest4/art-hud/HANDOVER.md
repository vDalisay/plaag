# Art of the HUD: health mark, gorging mouth, blood, wound

Branch `playtest4-art-hud`. Endless only; Candle and Prospect draw as before.

## To choose

The Lead Rat's health mark, upper left: `--health-mark=jaw|heart|ribs` (default jaw; `HudHealth.kind` in `scripts/ui/hud_health.gd`).
Full HUD at 3440x1440 over a crowded street: `jaw_hud_3440.jpg`, `heart_hud_3440.jpg`, `ribs_hud_3440.jpg`. States (full, hurt, one left, one of one, four, sixteen, forty-two, struck, healing): `jaw_states.jpg`, `heart_states.jpg`, `ribs_states.jpg`.

My pick is the jaw: it counts point for point at 8 and at 42, stays legible where the heart needs its figure past 20, and belongs to the gorging mouth. The heart is the calmest, the ribs the most gruesome and the smallest to read.

## What was made

- **Mark.** Struck: one red print, five poses of jolt along the blow, a thin red crack with bone lips from that side, the lost tooth (drop of blood, rib) flies 0.75 s. Heals by thirds of a tooth. The last point is red. Max 1 to 42 drawn; past that teeth only narrow. Reduced motion: crack held, no jolt, nothing flies.
- **Candle.** 0.56 of its size, left of where the boss head and bar stand.
- **Mouth.** `scripts/modes/endless/gorge_mouth.gd`, cuts in `scripts/vfx/gorge_cuts.gd`: ten gum pieces with uneven teeth and a torn edge, strands of blood in six poses, four bridges that tear, two rats. Never over the middle. Reduced motion: thin, still corners. `mouth_before_after_1080.jpg`, `mouth_before_after_3440.jpg`, `mouth_poses.jpg`.
- **Blood.** Splash and gnashed bite are smooth-joined teardrops in five drawings (`vfx_area.gdshader` kinds 17 and 18), strokes are slivers, thrown drops are teardrops, pools are five cut shapes. `blood_before_after.jpg` (the before shots already lie on new pools; the old pools are in `stains_before.jpg`).
- **Wound.** `scripts/ui/wound_rim.gd`: a torn lip, gouges and four hooked claws cut in from the side of the blow, five poses, 0.42 s. `wound.jpg`.

## For the FEEL lane

`HudMarks.struck(from_dir: Vector2 = Vector2.ZERO)`. `from_dir` is on the page, from the Lead Rat toward the attacker. Call it before `hurt()` in `hud.gd` `_on_lead_hurt`. A `hurt()` within 120 ms adds nothing; a `hurt()` alone nicks every edge. Nobody passes a direction yet. At the merge drop FEEL's `_draw_wound_rim` in `world_overlay.gd`: this rim replaces it. `lead_rat.gd` is untouched.

## Hooks in others' files

- `scripts/game/colony.gd` `_show_mouth`: one line picks the new mouth in Endless.
- `scripts/ui/hud.gd`: `_place_candle`, `CANDLE_SMALL`. `hud_candle.gd`: one line (no zero raster when headless). `woodcut.gd`: the "/" glyph.
- `scripts/ui/hud_marks.gd`: `struck`, the mark and rim children; the ribs under the Lead Rat's feet are hidden in Endless (`mark != null` in `_draw_ribs`; take it out to have them back).
- `scripts/vfx/vfx.gd`, `vfx_areas.gd`, `vfx_recipes.gd`: one to three lines each, all ask for Endless. `vfx_meshes.gd`: `sliver()`. `vfx_film.gd`: scenes mouth, health, wound, blood, page1080, calm.

The blocks are cut in `src/` (python: `export.py`, `mouth_export.py`, `stains_export.py` write the `*_cuts.gd`).

## Numbers

- Visual rounds in the engine: mark 5, mouth 4, blood 4, rim 4; before those mark 4, mouth 2, blood 3 as drawings.
- A mark's print took 10 ms median, 28 ms worst on the main thread at 1440p (busy machine), so it is made on the worker pool; at rest the mark is one textured quad.
- Late street, 1080p, 400 townsfolk and 220 Adults at 1200 s, ten other lanes working: GPU median 5.7 ms, CPU frame median 22 ms, 34 fps, over 134 frames. **The 90 fps target is not shown**; there is no base run beside it and the sample is short. Measure again on a quiet machine after the merge. That run never opened the mouth.
- Last films: PASS. `--endless-check` fails as on the base: "The drawn shaft wounds the Lead Rat", "Hollow Fangs: health 5.00 -> 5.00". It was not run after the last small edits (crack width, dry poses, film); the last films ran on them without a script error.

## Not done

- Late-street frame rate with the mouth open; the mark over 42 in a film.
- The crack's two branches still run a little straight; seen only for half a second.
- No sound.
- The blow's direction is drawn in the probes only until FEEL calls `struck`.

## Told plainly

Early on four edits of mine landed in the main checkout (a relative path). All were copied here; I restored those four files there and deleted my stray `scripts/ui/hud_health.gd`. Two runs also started in `plaag-p3-all` with wrong arguments because a shared script was overwritten; both stopped at once.