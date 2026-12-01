# Look plan v2: closing the gap to the concept sheets

Written by Opus after the first ink pass (docs/adr/0002). Astra implements it. The goal is for an
in-game screenshot at gameplay zoom to sit beside `docs/concept/E05_building_variations.webp`,
`E06b_street_details_topdown.webp` and `E02_market_square.webp` and read as the same artist's work.

## 1. Where we are

The current pipeline:
- **Ink material** `shaders/ink/ink_surface.gdshader`: a flat swatch plus line-art texture, two-tone
  sun shading, and hatching on the shade, mid-tone and cast-shadow parts.
- **Page pass** `shaders/ink/page.gdshader`: depth and normal contours, paper grain, Decay ageing.
- **Conversion** `scripts/style/ink.gd` and `ink_style.gd` turn any StandardMaterial3D into the ink
  material.
- **Assets:** the kit in `Assets/kit/`, built by `tools/blender/kit_*.py`, and the characters in
  `Assets/characters/`.

The latest screenshots are `docs/work/style/ink2_y0.png` (Year 0) and `ink2_y2.png` (Year 2), and
`docs/work/style/ink2_compare.jpg` puts them beside E02.

**The camera is not the gap.** E05 and E06b draw buildings and props almost straight down, roofs
first, exactly like our orthographic 65° camera. Do not change the camera, the world scale or the
gameplay.

## 2. The gap, measured

Measured on the sheets and on our screenshots (medians; see section 6 for the script):

| | Concept (E02, E05, E06b) | Game now | Target |
|---|---|---|---|
| Paper and ground colour | #e3c29b to #ecc99f | #ead6af | **#e4c49c** (warmer, darker tan) |
| Brightness variation in open paper or ground (luma SD, 0–255) | 22 to 45 | 16 | **25 to 40** |
| Mean brightness (V) of a scene | 0.67 to 0.72 | 0.76 | **0.68 to 0.72** |
| Pixels darker than V 0.30 | 1.2 to 1.4 % | 2.4 to 3.0 % | **≤ 1.6 %**: dark is reserved for lines |
| Mean saturation | 0.36 to 0.39 | 0.29 to 0.30 | **0.34 to 0.40** (warm paper, not brighter swatches) |

What the eye sees, in order of impact:

1. **Line density.** The sheets draw every shingle, stone, plank, board, thatch tuft, stave and
   cobble with a pen, and every part of an object has its own dark outline. Ours shows flat swatches
   with sparse texture lines. This is the biggest gap, and most of it is asset work.
2. **Fills read as watercolour washes on paper.** Paper grain and fibre show through every colour.
   Fills vary in tone: patches, per-shingle value shifts, and darker pigment pooling against edges.
   Ours are clean, even fills that read as vector or 3D.
3. **No dark fills.** The sheets' darkest roof is a mid grey-brown with dense drawn texture, and the
   only true darks are lines and holes (the well shaft). Our Shingle_BROWN_DARK roofs and the swarm
   mass make big dark areas.
4. **Outlines.** The sheets use a dark, slightly irregular outline of about 2 px at 1080p around
   every object and every part, and heavier lines on silhouettes, ridges, hips and eaves. Ours are
   thinner, lighter and mostly silhouette-only.
5. **Hatching.** Shade sides and cast shadows use fine, dense, parallel diagonal hatching: about
   1 px lines at 3–5 px spacing at 1080p, cross-hatched where darkest. Shaded areas barely change
   tone; the lines do the work. Ours is wider-spaced and uniform.
6. **Paper.** The sheets have warm tan parchment with visible fibres, mottling and faint stains,
   darker towards the edges. Ours is pale cream and almost flat.
7. **Small things.** Smoke is drawn curls, not spheres. Trees are clustered leaf masses, each
   outlined, with leaf scribbles. Well water is a black shaft with drawn ripple rings (E06b), not
   flat blue. Vines and grass tufts grow at wall bases. Pebbles are scattered, each outlined.

## 3. Techniques, and how they map onto our pipeline

- **Tonal art maps** (Praun et al., *Real-Time Hatching*, SIGGRAPH 2001): pre-drawn, mip-mapped
  hatch textures at increasing tone, blended per pixel by the lit tone. We keep our procedural
  world- and object-space lines, which are stable and cheap, but adopt the TAM idea:
  - Stroke density, not fill darkness, encodes tone, in 3–4 levels: none, single, denser single,
    cross.
  - Line width stays constant in screen pixels.
- **Watercolour rendering** (Lei & Chang 2004; Luft & Deussen 2005; Montesdeoca et al.):
  - Paper texture multiplied through both fills and background.
  - Pigment granulation that settles into the paper's valleys, stronger in darker and more
    saturated fills.
  - Edge darkening that pools pigment along shape edges, modulated by low-frequency noise.
  - Slight hand tremor on lines.

  We do this in the page pass from colour, depth and normals.
- **Depth and normal edge detection** (as now), plus a cheap **part outline**: normal
  discontinuities above a lower threshold, and depth steps relative to depth (not absolute), so
  every plank and board edge gets a line.

## 4. The plan (implement in this order; screenshot and compare after each phase)

### Phase A: a look-dev scene and a measuring tool (do this first)

- `scenes/lookdev/lookdev.tscn` and `scripts/lookdev/lookdev.gd` use the gameplay camera (orthographic,
  65°, same zoom as the District) and the same environment, sun and page pass. Lay them out like
  the sheets:
  - Row 1: the six kit buildings at Year 0 (as on E05).
  - Row 2: the props grouped as in E06b (well and trough, cart and barrels, stall, gate and fence,
    crates and grain, drain).
  - Row 3: four townsfolk, the Lead Rat and a cluster of 30 swarm rats.

  Add CLI flags `--shot=<png>` and `--stage=<0..2>`. One command renders it. Use the
  `--screenshot` handling in `scripts/game/district.gd` as the model.
- `tools/look_metrics.py` takes a screenshot and a concept sheet. It prints the metrics in section 2
  (paper colour, luma SD in a chosen empty box, mean V, dark share, mean saturation). It also writes a
  side-by-side PNG at matched scale with the matching concept crop. Run it after every phase and keep
  the outputs in `docs/work/look/`.

### Phase B: paper and grading (page pass)

- Make the page colour (`Ink.PAGE`, the District ground and the environment background) tan
  **#e4c49c**. Keep `Ink.CREAM` (#efe3c8) as a swatch for cream objects, which now read lighter
  than the paper, as on the sheets.
- Make a real paper texture: a generated, tileable 1024² greyscale map of fibres and mottling, in
  `Assets/ink/textures/paper.png` from a script in `tools/`. Sample it in screen space at a fixed
  scale anchored to the world, so it doesn't swim on camera moves (use the depth-reconstructed
  world XZ for the ground). Multiply it through everything. Add faint large stains and a darker,
  warmer page edge. Keep the gorge vignette and Decay working.
- **Granulation:** darken the paper valleys inside coloured fills, more for darker and more
  saturated colours.
- **Grading:** a gentle warm split-tone toward the sheets: shadows to warm brown, highlights to
  warm cream. Map near-black to ink brown #2a211b. Keep saturation in the target range.

### Phase C: watercolour fills (surface shader and page pass)

- **Wash variation:** a low-frequency tone wobble per object (±6 % value) and per face, plus
  patchy areas. Keep it stable in object space.
- **Edge darkening:** in the page pass, darken fill colour by 8–15 % within about 3–6 px inside
  contours, modulated by noise. Cheap version: reuse the contour samples at two radii.
- **Lift dark fills:** no material fill may land below V 0.32 after shading. Lighten
  BROWN_DARK-type fills in render, not in the palette: compress the value range at the low end, and
  let lines carry the dark.

### Phase D: lines (page pass)

- **Silhouette contour:** about 2 px at 1080p, scaled by resolution, ink #2a211b at full strength,
  with pressure variation and gentle wobble. Heavier (2.5–3 px) where the depth step is large: roof
  edges over the ground, eaves.
- **Part lines:** about 1.2–1.5 px on normal creases with a lower threshold, and on depth steps
  relative to depth. Every plank, board, stone ring and roof hip should get a line. Ensure ridges
  and hips are lines (crease detection or a modelled ridge beam).
- **Hand tremor and broken lines:** slight noise-based gaps along long straight lines (5–10 %), so
  lines don't look plotted.

### Phase E: hatching as tone (surface shader)

- Rework hatching into tonal levels driven by `lit tone × fill value`:
  - Lit, light fills: none.
  - Mid-tone (faces turning away, mid fills): single diagonal lines.
  - Shade side: denser single lines.
  - Deep shade and cast shadow on dark fills: cross-hatching.
- Lines stay about 1 px at 1080p (derive the width from screen-space derivatives, so it is
  constant on screen). Spacing is about 3–5 px. Keep the strokes anchored in world space for the
  ground and object space for actors and kit pieces.
- Shade tone changes little (about 0.92); the lines carry the shadow.
- **Cast shadows on the ground:** fine dense diagonal hatch with a faint warm-brown tone, as on
  E05 and E06b.
- **Roofs:** hatch along the slope direction on the shaded slope (derive it from the face normal),
  as the sheets do.

### Phase F: asset line density (Blender generators and textures)

Re-author the shared line textures and the kit at 2–3× the current line density, drawn rather than
plotted: tapered, slightly wobbly strokes, each with its own value.
- **Shingle and tile roofs:** individual shingles in staggered rows, each outlined, with a
  per-shingle value shift (±8 %) baked into the texture as tone. Add lighter patches on Year 0 and
  1 roofs (as on E05). Model ridge and hip beams as separate geometry with their own outline.
  Reduce the solid darkness of Shingle_BROWN_DARK roofs: the sheet's "dark" roof is a textured mid
  grey-brown.
- **Thatch:** dense strand strokes in clumps, with a ragged eave silhouette (modelled), and a rope
  and peg ridge.
- **Walls:** stone plinth with each stone outlined; plaster with faint mottling; timbers with grain.
- **Props (E06b):** well stones outlined one by one, and the shaft is ink black with drawn ripple
  rings instead of flat blue; barrel staves and hoops; crate boards with grain and nails; sacks with
  folds and tie; cart planks; stall canopy cloth with folds and weave stipple; fence posts with
  vines.
- **Trees:** canopy as clustered leaf masses, each with its own outline and inner leaf scribbles
  (E02 and E05 corners).
- **Ground (in the surface shader):** fine sand stipple, more scattered pebbles each outlined
  (`scripts/world/ground_scatter.gd` already places pebbles; give them the look), and grass and vine
  tufts at wall bases and fence posts.
- **Smoke** (`scripts/world/chimney_smoke.gd`): replace the spheres with drawn curl sprites, a few
  line-art wisp textures on billboards, cream with an ink outline, that rise and fade (still no
  flashing).
- Characters and rats are out of this pass, except that they get the new outlines and hatching
  automatically. Note anything they need for a later pass.

### Phase G: tuning and acceptance

Iterate until all of these hold:
- **Metrics:** every section 2 target is met on the look-dev scene and on a District screenshot
  (`--start-colony=250`, Years 0 and 2).
- **Side-by-sides:**
  - Buildings beside E05: shingle rows read, every building has a crisp dark outline, roof patches
    show, and no flat dark roof.
  - Props beside E06b: each prop reads as the drawing, with stones and boards outlined.
  - The District beside E02: paper tone, grain, line density and shadow hatching match.
- **Readability:**
  - The Lead Rat, the Colony, townsfolk and the Exterminator stay readable against the busier
    ground.
  - The HUD is unaffected.
  - Decay (`--decay=1`) still ages the page.
  - Plague blotches still show.
- **Performance** (`--perf`):
  - With `--start-colony=1`, no more than 10 % slower than now (about 190 fps at 3440×1440 on this
    machine).
  - With `--start-colony=1500`, no more than 10 % slower than the same command run before your
    changes. Measure it first.
  - Keep the page pass to one full-screen pass, with at most about 24 texture taps a pixel.

## 5. Rules

- **Scope.** Write only to:
  - `shaders/ink/`, `shaders/swarm_rat_vat.gdshader` (outlines and hatching only)
  - `scripts/style/`, `scripts/world/chimney_smoke.gd`, `scripts/world/ground_scatter.gd`
  - `scripts/lookdev/`, `scenes/lookdev/`
  - `tools/` (new scripts, and the kit generators `tools/blender/kit_*.py`)
  - `Assets/kit/`, `Assets/ink/`
  - `docs/work/look/`, `docs/dev/ink_model_contract.md` (update it to match)
  - In `scripts/game/district.gd`, only the lines that set the ground material and colour.
  - In `scenes/game/district.tscn`, only the environment background colour.

  Do not change gameplay, the camera, scale, colliders, character rigs or animation, the HUD, or
  `project.godot` (except a new input-free setting if truly needed).
- **Palette.** The palette swatches stay as named in `scripts/style/ink.gd` and the contract. Grade
  in render, not by renaming swatches. `Ink.PAGE` may change to #e4c49c.
- **Rebuildable.** Every asset still comes from a script in `tools/`.
- **Checks.** Godot 4.6.3 is at
  `C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`. After
  adding a `class_name`, run `--headless --path . --import`. District screenshots use
  `--path . scenes/game/district.tscn -- --screenshot=<png> --screenshot-delay=6 --start-colony=250
  [--stage=2] [--decay=1]`.
- **Git.** Do not commit.

## 6. Report

When done, write `docs/work/look/look_v2_report.md`:
- the final metrics table (concept, before, after),
- the side-by-side PNGs (E05, E06b, E02),
- the perf numbers,
- every file changed,
- what still differs and why.
