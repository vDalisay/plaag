# Astra brief: ink water (well shaft and trough)

Plaag is a Godot 4.6.3 game at `C:\Users\Home\Documents\plaag`. Godot is at
`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`.
Blender 4.4 is at `C:/Program Files/Blender Foundation/Blender 4.4/blender.exe`.

The user reviewed the finished look and said the water still needs to improve greatly: the well
shaft water and the trough beside it. Today:
- **Well shaft.** A flat dark disc with orange dashed concentric rings. It reads like a dartboard.
- **Trough.** A flat mid-blue rectangle with a few chunky white blobs.
- **Ripples.** `scripts/world/ripples.gd` adds thin blue mesh rings.

Compare `docs/work/look/props_pair.png` and `final_review_sheet.jpg` (the "Well and trough vs
E06b" row) with `docs/concept/E06b_street_details_topdown.webp` at full resolution, and with any
water on `E02`, `E04_riverside_quarter.webp` and `E06_street_details.webp`.

Read these first:
- `docs/adr/0002-concept-sheet-art-direction.md` and `docs/dev/ink_model_contract.md`;
- `shaders/ink/ink_surface.gdshader`, `ink_lib.gdshaderinc` and `page.gdshader`;
- `scripts/style/ink.gd` and `ink_style.gd`;
- `scripts/world/ripples.gd` and `scripts/world/ambient.gd`;
- the `water` surfaces in `scripts/game/district.gd` (around line 960);
- the well and trough in `tools/blender/kit_props.py`, `kit_textures.py` and `kit_mesh.py`.

## Goal

A reusable **ink water** material: a new `shaders/ink/ink_water.gdshader`, wired so that any kit
or model surface marked as water gets it. Use a material or mesh naming rule handled in
`Ink.convert_material` or `ink_style.gd`, and document the rule in `docs/dev/ink_model_contract.md`.
It must look drawn, like the sheets, and come alive in play.

### Well shaft (E06b)

- **Body.** Deep, dark ink water, a warm near-black brown-blue, not flat black.
- **Rim.** A darker band where the water meets the stone, as the shaft's inner shadow.
- **Strokes.** Fine, light, broken pen strokes over the body: short dashed arcs in a loose swirl
  or concentric pattern, pale grey-blue or cream, about 1 px at gameplay zoom, as on E06b. They
  are irregular: varied lengths, gaps, slight wobble. No orange, and no regular target rings.
- **Highlight.** A small pale crescent or glint on one side, if the sheets show one.
- **Motion.** The strokes drift and rotate very slowly, and step at the game's drawn frame rate.
  Use the 12 fps pose step (see `PoseStepper` and `swarm_rat_vat.gdshader`'s `pose_rate`), so the
  water boils gently like a hand-drawn loop rather than scrolling smoothly.

### Trough (E06b)

- **Body.** Light to mid blue, about `#7d97b8`. Darker blue along the inner edges, as the inner
  shadow and the frame's contact shadow, and a little lighter towards the centre.
- **Strokes.** Dense, fine, white or very pale wavy dashes running along the trough's length, as on
  E06b, with a few darker blue wave strokes between them. They are varied and broken, not blobs.
- **Motion.** The same stepped slow drift along the length.

### Ripples

Redraw `ripples.gd`'s rings as ink: thin, broken pen circles in the water's stroke colour. Each one
widens and fades, stepped at 12 fps. Add an occasional ring on the trough too. When something
touches the water (a rat or a townsperson drinking), a ring may start there if that is cheap; if
not, keep them ambient.

### Decay and plague

- Under `--decay=1` the water darkens and turns murky green-brown, with fewer, duller strokes.
- If the plague stain reaches the well, scummy ink blotches may float on it.

Reuse the existing `decay` and `plague` uniforms or conventions from `ink_surface.gdshader`.

## Rules

- **Paths you may write:**
  - `shaders/ink/` (new water shader and helpers);
  - `scripts/style/`;
  - `scripts/world/ripples.gd`;
  - the water lines in `scripts/game/district.gd`, and `ambient.gd` only where it wires ripples;
  - `tools/blender/kit_*.py` and `Assets/kit/` (re-export the well and trough with a water-marked
    surface);
  - `docs/dev/ink_model_contract.md`;
  - `docs/work/look/`.
- **Do not change** gameplay, the camera, scale, the HUD, rigs, other materials, or Year 0's
  non-water pixels.
- No git commits.

## Verify

- **Review strip.** A gameplay-scale and 2× pair of the well and trough beside E06b, as
  `docs/work/look/water_pair_1x.png` and `water_pair_2x.png`. Also add a short frame strip
  (6 frames, 1/12 s apart) showing the motion, as `water_motion.png`.
- **District frames.** Y0, Y2 and `--decay=1`.
- **Year 0 diff.** Diff Year 0 against `docs/work/look/densify/final_y0.png` outside the water. It
  must be pixel-identical apart from moving actors.
- **Perf.** Three interleaved runs at `--start-colony=1` and 1500, staying within 5 % of the final
  densify medians in `densify_report.md`.
- **Report.** Write `docs/work/look/water_report.md` with the frames, what changed, perf and what
  still differs. Delete any temporary copies.
