# Astra brief: wind and cloth (make the town feel alive)

Plaag is a Godot 4.6.3 game at `C:\Users\Home\Documents\plaag`. Godot is at
`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`.
Blender 4.4 is at `C:/Program Files/Blender Foundation/Blender 4.4/blender.exe`.

The user reviewed the finished look and asked for more life:

> "there should be things moving like the linen etc. Make it feel more alive so cloth etc.
> actually behaves more like cloth as well"

Today almost nothing in the Market Square moves except actors, chimney smoke and crows. The cloth
there is rigid:
- the shop awnings and the stall canopies are static meshes;
- `scripts/world/sway.gd` swings laundry pieces as stiff quads and swings hanging signs;
- trees, shrubs and grass tufts are static.

Read these first:
- `docs/adr/0002-concept-sheet-art-direction.md` and `docs/dev/ink_model_contract.md`;
- `shaders/ink/ink_surface.gdshader` and `ink_lib.gdshaderinc`, plus the new water shader the
  previous job added (`shaders/ink/ink_water.gdshader` and its wiring in `scripts/style/`);
- `scripts/world/sway.gd`, `ambient.gd` and `chimney_smoke.gd`, and the `laundry` and `signs`
  wiring in `scripts/game/district.gd` (around line 960 and `_laundry_lines`);
- the awnings, stalls, trees and shrubs in `tools/blender/kit_props.py` and `kit_mesh.py`, and the
  densify dressing in `district.gd`;
- `swarm_rat_vat.gdshader`'s `pose_rate` and `scripts/style/` `PoseStepper`. All drawn motion in
  this game steps at **12 fps**, like the six-drawing sheets, and the wind must too.

## Goal

### 1. One shared wind

Add a global wind:
- a direction;
- a base strength;
- gusts as a low-frequency noise field travelling across the town in the wind direction.

Expose it as global shader uniforms (via a small autoload or the existing style autoload), so
everything that moves samples the same field. A gust should visibly roll across the square: the
laundry on one side lifts first, then the awnings, then the trees on the far side.

### 2. Cloth that behaves like cloth (vertex shader)

Build a reusable `shaders/ink/ink_cloth.gdshader`. It keeps the full ink look of
`ink_surface.gdshader` (share the code through an include, not a copy) and adds
wind-driven deformation:
- **Pinning.** Pinned edges stay fixed: a laundry piece's top edge at its pegs, an awning's wall
  edge and its pole corners, a stall canopy's frame. Use vertex colour or a UV channel for the pin
  weight, set in the Blender kit generators.
- **Free parts.** The free parts billow and sag:
  - a large slow belly that swells with gusts;
  - travelling ripples running from the pinned edge to the free edge;
  - a hem that flutters faster with a little lag.
  Amplitude scales with the wind field at the object's position.
- **Normals.** Recompute them so the hatching and shading follow the folds. A billowing sheet's
  shading changes as it moves; that is what makes it read as cloth.
- **Stepped motion.** Motion steps at 12 fps, offset per object so not everything ticks in sync.

Apply it to:
- every shop awning (all 3 variants);
- both market stall canopies;
- the laundry (replace `sway.gd`'s rigid quads with subdivided cloth pieces on the cloth shader,
  pinned at the pegs; keep the line's fold-away behaviour near the Lead Rat);
- the cloth patches or sacking hung on walls, if any;
- any banner or flag.

Add laundry lines to the Market Square where E02 and E06b suggest them, strung between houses or
across a gap near the houses, never across the open centre or blocking the camera's view of the
rat. Keep them non-solid.

### 3. Other things that move

All of these step at 12 fps, are driven by the same wind, and are cheap (vertex shader, no
per-frame CPU per object):
- **Trees and shrubs.** Canopies sway, and the leaf clusters at the edges flutter more than the
  centre. Trunks stay still.
- **Grass tufts and weeds.** At wall bases they bend with gusts.
- **Hanging signs.** They swing with the wind field rather than their own sine.
- **Chimney smoke.** It leans and drifts downwind and bends harder in gusts.
- **Wind-blown debris.** Now and then a gust carries a few leaves, straw bits or a scrap of paper
  across the square, drawn as small ink sprites. They are sparse: at most a handful at once.

### 4. Settings

`ambient.gd` already halves sway under reduce-motion. Make every new motion respect it, scaling
down to about 30 %. Wind must never move anything that has gameplay collision.

## Rules

- **Paths you may write:**
  - `shaders/ink/`;
  - `scripts/style/`;
  - `scripts/world/` (sway, ambient, chimney smoke, new wind or debris scripts);
  - the ambient and laundry wiring and the dressing functions in `scripts/game/district.gd`;
  - `tools/blender/kit_*.py` and `Assets/kit/`;
  - `docs/dev/ink_model_contract.md` (document the cloth pin rule and the wind uniforms);
  - `docs/work/look/`.
- **Do not change** gameplay, colliders, the navigation grids, the camera, scale, the HUD, rigs or
  character models.
- The static look of every frame must stay the same apart from the motion and the new laundry
  lines.
- No git commits.

## Verify

- **Motion strips.** For an awning, a stall canopy, a laundry line, a tree and the smoke, render
  12-frame strips 1/12 s apart, during a gust and in calm, as `docs/work/look/cloth_motion_*.png`.
  Also record a short frame sequence of the whole square while a gust rolls across it, as
  `cloth_gust_sequence.png`.
- **District frames.** Y0, Y2 and `--decay=1`.
- **Nav check.** Bot smoke runs in Y0 and Y2, the door reachability check, and the nav grids
  identical to the control.
- **Kit audit.** `kit_review.py --audit-only` passes.
- **Perf.** Three interleaved runs at `--start-colony=1` and 1500, Y0 and Y2, staying within 5 % of
  the latest medians in `water_report.md`, or in `densify_report.md` if that is missing.
- **Report.** Write `docs/work/look/cloth_wind_report.md` with what moves, how, perf and what still
  differs. Delete any temporary copies.
