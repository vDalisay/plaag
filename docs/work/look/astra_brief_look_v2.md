# Astra brief: implement Look plan v2

You are working on Plaag, a Godot 4.6.3 game at `C:\Users\Home\Documents\plaag`. Blender 4.4 is at
`C:/Program Files/Blender Foundation/Blender 4.4/blender.exe` (run it as `--background
--python-exit-code 1 --python <script>`), and Godot at
`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`.

Implement **`docs/work/look/look_plan_v2.md`** in full, phases A to G in order. Read it first,
then:
- `docs/adr/0002-concept-sheet-art-direction.md` and `docs/dev/ink_model_contract.md`;
- the current pipeline: `shaders/ink/ink_surface.gdshader`, `shaders/ink/page.gdshader`,
  `shaders/ink/ink_lib.gdshaderinc`, `scripts/style/ink.gd`, `scripts/style/ink_style.gd`;
- the kit: `docs/work/kit/README.md` and `tools/blender/kit_*.py`;
- the target sheets: `docs/concept/E05_building_variations.webp`,
  `E06b_street_details_topdown.webp`, `E02_market_square.webp`.

Look at the sheets at full resolution and at our screenshots (`docs/work/style/ink2_y0.png`,
`ink2_y2.png`) before you start.

Work visually. After every phase, render the look-dev scene and a District screenshot, run
`tools/look_metrics.py`, look at the side-by-sides yourself, and iterate until that phase's part
of the acceptance list holds. Judge against the sheets, not against your own previous render.

Keep to the plan's scope and rules: no gameplay, camera, scale, HUD or rig changes, and no git
commits. Another reviewer (Opus) will check your result in-game against the sheets.

Finish with `docs/work/look/look_v2_report.md`, as section 6 of the plan describes. In your final
message, summarise the before and after metrics, the perf numbers, the files changed, and what
still differs.
