# Ink model contract

> **Note (2026-12-04).** Plaag is one game, Endless (docs/adr/0007). What this contract says about the removed Candle game (Districts, Rounds, Years, the Outcry and Decay) is history; the rest still describes the code.

The rules a 3D model must follow so the engine draws it in the concept-sheet style
(`docs/concept/`, decision in `docs/adr/0002-concept-sheet-art-direction.md`). The engine adds the
outer ink contour, the hatched shading and cast shadows, and the paper. The model supplies **shape,
flat palette colour and drawn surface lines**.

## Camera and scale

- Gameplay camera: **orthographic**, pitched **65 degrees** down, looking north (−Z). About 25 m of
  ground fills the screen height, so 1 m is roughly 40 px at 1080p.
- 1 Blender unit = 1 m. Godot is +Y up. The origin sits on the ground at the footprint centre.
- Characters face **−Z** in Godot (Blender +Y), as the existing models in `Assets/characters/` do.
  Humans are about 2.7 m tall, which is deliberately oversized for readability. Keep the existing
  model's height and footprint when you replace it.
- Design for the top view: hats, hoods, shoulders, carried tools and roofs carry the read. Use the
  chunky proportions of the sheets, with a big head or hat and a short body.

## Palette

Author in display sRGB. glTF stores linear values, so convert as `tools/blender/character.py`
`ink_palette()` does. Use only these swatches:

| Name | sRGB hex | Typical use |
|---|---|---|
| CREAM | `#EFE3C8` | linen, aprons, bread crust light, page-coloured plaster |
| CREAM_SHADE | `#D8C6A2` | shirts, sacks, worn plaster |
| STONE | `#CBBE9F` | stone blocks, well, cobbles, chimneys |
| INK | `#2A211B` | eye dots, iron grates, holes (sparingly) |
| BROWN_DARK | `#5E4A3A` | shingle roofs, dark wood, boots |
| BROWN | `#8B6B4E` | timber, barrels, rat fur |
| BROWN_LIGHT | `#B8946A` | fresh wood, handles, crates, skin of rats' ears and tails |
| SKIN | `#E2C29A` | human skin |
| RED | `#B5523B` | brick red cloth, awnings, tile roofs, the Lead Rat's blaze |
| RED_DARK | `#8E3B2B` | red in shadow folds, brick |
| OCHRE | `#C9973F` | ochre cloaks, thatch, straw, brass, bread |
| OCHRE_LIGHT | `#DDB46A` | thatch highlights, wicker, grain |
| BLUE | `#4F6A92` | slate-blue cloth, water, slate roofs |
| BLUE_DARK | `#3B5072` | blue in folds |
| SAGE | `#6E7F4A` | sage cloaks, leaves, green roofs |
| SAGE_DARK | `#55633A` | foliage shadow, moss |
| METAL | `#A9A699` | helmets, iron fittings (grey-cream, never bright) |

Never use pure black or white, purples, cyans or neon colours.

## Materials

- Every material is a plain glTF PBR material: base colour from the palette, **roughness 1,
  metallic 0**, no normal maps. Emission is allowed only on `Glow` materials (lantern glass,
  windows at night).
- **Name each material `<Surface>_<Swatch>`**, for example `Cloth_BLUE`, `Shingle_BROWN_DARK`,
  `Fur_BROWN` or `Wood_BROWN_LIGHT`. The engine reads the surface type from that prefix. The
  surfaces are Cloth, Skin, Fur, Wood, Shingle, Thatch, Tile, Stone, Plaster, Metal, Rope, Wicker,
  Leaf, Water, Glow and Ink.
- **Drawn surface lines** go in the material's base colour texture as **line art**: a white
  (1.0) background with dark strokes at about 0.25 to 0.58 grey. The engine multiplies it by the
  base colour, so a stroke reads as a darker shade of the same colour, as on the sheets. Strokes
  vary in width and wobble slightly, like a pen. Shingles and tiles may carry a pale 220–255 grey wash with an independent value per unit. Don't paint directional lighting or outlines along
  the mesh silhouette; the engine draws those.
- Shared tileable line textures live in `Assets/ink/textures/` (512 × 512 PNG for metre tiles, 1536 × 512 for shingles and straw, 1536 × 1024 for clay and slate with separate front and back drawings). Their
  names are `shingle`, `tile`, `slate`, `thatch`, `planks`, `stone_blocks`, `cobbles`, `plaster`, `fur`,
  `wicker`, `cloth`, `leaf`, `rope` and `water`. Architecture maps 1 texture tile to 1 m × 1 m in
  UV. Roof drawings instead span 12 m across the ridge and 4 slope UV metres vertically. Their grey tones include grain, pigment variation and fine pen pressure. Characters may have
  their own unique line textures.

### Water

Use an opaque, upward-facing surface with a material named `Water_<Swatch>`.
`Water_INK` draws a deep round shaft. `Water_BLUE` and other Water swatches
draw shallow blue water. Map UV0 once across the entire pool, from 0 to 1
along both axes. Centre a round pool at (0.5, 0.5) with radius 0.5.
For a trough, run U along its length. The shader draws the edge wash and
broken pen strokes in those coordinates and advances them at 12 poses per
second. A water surface needs no baked strokes or line texture. District
Decay ages the water and the district stain adds floating flecks to deep pools.

## Geometry

- Low poly with clean silhouettes. Concept detail comes from line art, not triangles. Budgets:
  humans ≤ 3,000 triangles, animals ≤ 1,800, the Lead Rat ≤ 1,600, the swarm rat ≤ 260, a building
  ≤ 4,000 per roof variant included, a prop ≤ 800.
- Use flat or lightly smoothed normals. Folds and planks should be shapes with real angles, so the
  engine finds crease lines on them.
- Avoid meshes thinner than 0.06 m, because they flicker at this scale. Whiskers are line art, not
  geometry.

## Animation

- Skeletal glTF actions at 24 fps. The engine poses them in **steps of about 12 fps**, so author
  strong, readable key poses, as on the A-series six-frame sheets.
- Each actor has the clip names listed for it in `Assets/characters/README.md`. In-place
  locomotion; the gameplay code moves the root.

## Export and review

- Export `.glb` with `+Y up` and named nodes. Buildings and props go in `Assets/kit/`. Characters go
  in `Assets/characters/<name>/`.
- Generator scripts are kept in `tools/blender/` so every asset can be rebuilt headless:
  `blender --background --python-exit-code 1 --python tools/blender/<script>.py`.
- Self-check renders go to `docs/work/<asset group>/`, with an orthographic camera pitched
  65 degrees down. Final review happens in-game at the gameplay camera, beside the matching
  concept crop.

## Paper, wash and review

The ground uses the display swatch `#E4C49C`. Cream objects retain `#EFE3C8`.
The surface material lifts dark pigment before adding texture strokes and plague
blotches. Shingles, tile and thatch use the local slope for hatching. Keep roof
repairs clear of the main slope and wind their faces outward on both sides.
The cottage's ochre straw uses brown line ink and a -0.8 mip bias. Vary the
number of strokes across each layer, with the finest coverage on its lit crown.
The well drum maps each block face across a unit UV square so its ink joint
continues across the three facets. Paving uses the same screen-width ink
calculation with U running from zero at the perimeter to 0.5 at the centre.

Run `python tools/paper_texture.py`, `python tools/wash_texture.py` and
`python tools/smoke_wisps.py` to regenerate paper, surface marks and chimney curls.
The page samples the periodic paper field at depth-reconstructed world positions.
Keep fibre faint at gameplay zoom. The ground wash uses an eight-metre tile with
soft blooms, small clustered specks, irregular stones with shaded undersides and short dashes. Use the same open-paper
boxes at native resolution for every comparison. Target 6-18 luma SD and compare
the residual after a six-pixel Gaussian blur with the sheets (5.44-18.08 SD).
For District dark coverage, pass `--district-hud` at the reference ultrawide resolution.
For roof slopes, map courses and straw using common ridge and downslope axes
across facets. Wooden shakes use warm brown pigment (display hue 20-40 degrees), a dark
front slope near #5a4a3d and a lighter back strip near #7d6b5a. Straw uses
wavy horizontal grooves across rounded hips and a rolled eave. Tile_RED uses an orange-red wash over rounded courses with clay ridge and hip caps. Tile_BLUE uses chapel blue
over a separate staggered slate drawing. The inn wing projects courses from its own ridge.
Named roof swatches remain the source palette.
Directional hatching and the Decay and gorge effects share the game's existing passes.

Inspect the three rows at gameplay zoom with
`godot --path . scenes/lookdev/lookdev.tscn -- --stage=0 --shot=docs/work/look/review.png`.
Use `tools/look_metrics.py --help` for paired crops and paper sample coordinates.

## Wind and cloth

UV0 carries the ink drawing. On wind-driven kit fabric, exported UV2.x is freedom of
movement, from 0 at a support to 1 at loose fabric. UV2.y runs from the attachment
toward the hem. Blender's second UV layer stores (freedom, 1 - travel), accounting for
the glTF V flip. Seams, ink ribbons and hems need the same weights as the fabric below
them. Peg the laundry along its top row. The procedural sheet reads this distance
from UV0.y. Hanging signboards use UV2.x for distance below the bracket pivot in metres.

InkStyle registers four shader globals at runtime. `wind_direction` is a unit vector
in world XZ, `wind_base` is the calm strength, `wind_time` is scaled game time in
seconds and `wind_motion` is 1 or 0.3 under Reduce Motion. Use `wind_pose(anchor)`
and `wind_field(anchor, pose)` from `wind.gdshaderinc`. The field travels downwind
at 6.6 metres per second. Each object holds its drawing for a twelfth of a second.
Preserve the source mesh frame and its second UV layer for animated kit surfaces.
Collision and navigation always use rest geometry.
