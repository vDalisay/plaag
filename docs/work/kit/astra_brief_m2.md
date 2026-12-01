# Astra brief M2: Market Square building kit, street props, shared ink line textures

You are modelling for Plaag, a Godot 4.6 game at C:\Users\Home\Documents\plaag. Use Blender 4.4
headless (`C:/Program Files/Blender Foundation/Blender 4.4/blender.exe --background
--python-exit-code 1 --python <script>`). Every asset must come from a generator script in
`tools/blender/` so it can be rebuilt.

## Read first (required)

1. `docs/dev/ink_model_contract.md`: palette, material naming, line-art textures, budgets and
   export. Follow it exactly.
2. The concept sheets in `docs/concept/`: `E05_building_variations.webp`,
   `E06_street_details.webp`, `E06b_street_details_topdown.webp` and `E02_market_square.webp`.
   These are the target look. Match their shapes, proportions and detail: chunky shingle rows,
   rope-bound thatch, half-timbering, stone plinths, patches and props.
3. `docs/concept/E07_market_square_plan.png`: where each building and prop goes.
4. `tools/blender/character.py`, for the existing conventions (sRGB to linear palette, glTF export
   settings).

## Scope: only these paths

Write only to `tools/blender/kit_*.py`, `Assets/kit/`, `Assets/ink/textures/` and `docs/work/kit/`.
Do not edit any `.gd`, `.gdshader`, `.tscn` or `project.godot` file; another agent is changing
those in parallel.

## 1. Shared tileable line textures: `Assets/ink/textures/*.png`

512 × 512, tileable, white background with ink-grey strokes (0.25 to 0.45). These are hand-drawn
line art, like pen strokes on the concept sheets: varied width, slight wobble, no gradients or
shading. You may generate them with host Python and Pillow or numpy, or with Blender. Make:
shingle, tile, thatch, planks, stone_blocks, cobbles, plaster, wicker, cloth, leaf, rope, water and
fur. For architecture, one tile = 1 m × 1 m in UV, with rows along U and down-slope along V.
Shingle has about 5 staggered rows per metre, each shingle outlined with a few grain ticks. Thatch
is dense straw strokes running down-slope, with a darker rope line every 0.8 m. Planks are board
edges every 0.25 m plus sparse grain and knots. Stone blocks are irregular coursed masonry outlines.
Plaster is very sparse specks and a crack or two, mostly blank.

## 2. Buildings: `Assets/kit/buildings/<name>.glb`

Local frame: origin at the footprint centre on the ground, ridge along X, **front (door) wall
facing +Z** in Godot. Each file contains three roof variant child nodes, `Roof_Y0`, `Roof_Y1` and
`Roof_Y2`, all exported; the game shows one per Year. Add empty nodes `Door` (on the ground at the
door threshold, on the front wall face) and `Chimney` (at the chimney top). Every building sits on a
low stone plinth, with half-timber walls (Wood_BROWN frame and Plaster_CREAM_SHADE infill), a
planked door with iron straps, one or two shuttered windows, and moss or vine tufts at the base
(Leaf_SAGE). Roof overhang is at most 0.5 m. Anything outside the footprint other than the roof
overhang stays under 0.8 m tall.

| File | Footprint (X × Z, m) | Eaves height | Notes |
|---|---|---|---|
| gabled_house_1 | 6 × 4 | 2.9 | Narrow Gabled House (E05 top left). Steep (~42°) gable, stone chimney at one end, a small woodpile lean-to under 0.8 m against a side wall. |
| gabled_house_2 | 6 × 4 | 5.8 | Two storeys; the upper storey juts 0.45 m forward on the front. |
| cottage | 6 × 4 | 2.4 | Thatched Cottage. A thick rounded thatch hood overhanging 0.5 m, a rope-and-peg ridge as in E05, and a stone chimney. |
| inn | 6 × 4 plus a 4 × 2 wing behind (local x −3..1, z −4..−2) | 2.9 | L-shaped Inn with a hipped corner where the roofs meet, and a hanging sign on an iron bracket at the front-left corner. The sign is a separate child `Sign`: a RED board with a cream tankard painted as line art. |
| warehouse | 9 × 4 | 3.2 | Long, low warehouse with ridge vents, a wide double door, and a small planked canopy over it (within 0.8 m of the front). |
| workshop | 6 × 4 plus an open lean-to 2.2 × 4 on +X (local x 3..5.2) | 2.9 | Workshop with a brick chimney (Stone_RED_DARK with line art). The lean-to has posts, a plank roof, an anvil on a stump, and a log pile. |

Roof variants per building, using the concept's roof patches (lighter or differently coloured
squares):

| Building | Roof_Y0 (poor, patched) | Roof_Y1 | Roof_Y2 |
|---|---|---|---|
| gabled_house_1 and _2 | Shingle_BROWN_DARK, 3 to 4 patches, slightly sagging | Shingle_BROWN_DARK, 1 patch | Tile_BLUE (slate), crisp |
| cottage | Thatch_OCHRE with RED and CREAM cloth patches, uneven | Thatch_OCHRE, neat | Thatch_OCHRE_LIGHT, neat, a second ridge rope |
| inn | Shingle_BROWN with patches | Tile_RED, 1 patch | Tile_RED, crisp |
| warehouse | Shingle_BROWN_DARK, patches | Shingle_BROWN_DARK | Shingle_BROWN_DARK with neat vents |
| workshop | Shingle_SAGE, patches | Shingle_SAGE | Shingle_SAGE, crisp |

## 3. Props: `Assets/kit/props/<name>.glb`

Origin on the ground at the prop's centre, front facing +Z. Match E06 and E06b.

| File | Size (m) | Notes |
|---|---|---|
| well | ⌀ 2.2, 1.0 tall rim; crossbeam posts 2.0 tall | Stone ring with a dark water hole (Water_BLUE plus an Ink inner ring), a wooden crossbeam with rope and a hanging bucket. |
| trough | 2.0 × 0.6 × 0.5 | Plank trough holding Water_BLUE. |
| stall_striped | 2.6 × 1.6, 2.2 tall | Canopy in RED and CREAM stripes; table with baskets of apples (RED), bread loaves (OCHRE), herbs (SAGE) and a BLUE cloth; a stool. |
| stall_plain | 2.6 × 1.6, 2.2 tall | BLUE canopy; produce crates. |
| handcart | 2.2 × 1.1 | Two-wheeled plank cart with handles and spoked wheels. |
| barrel | ⌀ 0.7 × 0.9 | Staves and hoops. |
| crate | 0.9 cube | Planks with an X brace. |
| crate_slatted | 0.9 × 0.7 × 0.6 | Open slats. |
| grain_sack | 0.6 × 0.8 | Open sack (CREAM_SHADE) showing grain (OCHRE_LIGHT). |
| basket_grain | ⌀ 0.6 | Wicker basket full of grain. |
| grain_spill | 1.2 × 0.8, under 0.05 tall | A flat scatter of grain and a tipped basket: a Scrap spot. |
| notice_post | 2.2 tall | Post with a plank roof and a CREAM notice bearing a RED cross. |
| tree_a, tree_b | crown ⌀ 3.5 to 4, 4.5 tall | Leafy clustered crown (Leaf_SAGE plus SAGE_DARK lobes, scalloped silhouette) on a gnarled BROWN trunk, as in E02. |
| fence_wattle | one 2 m segment | Woven wattle between stakes, with vines. |
| fence_palisade | one 2 m segment | Pointed stakes bound with rope. |
| gate | 2 m wide | Planked Z-brace gate with a ring pull, on posts. |
| drain_grate | 0.8 × 0.6 | Iron grate (Metal) set in a stone frame. |
| sign_bread, sign_tankard | 0.9 board on a 1.2 m iron bracket | RED board with a cream bread or tankard painted as line art. For house fronts. |
| bench | 1.6 × 0.4 | Plank bench. |
| log_pile | 1.6 × 0.8 | Stacked logs with visible end rings. |
| bucket | ⌀ 0.35 | Wooden bucket. |

## 4. Self-check renders: `docs/work/kit/`

For every building (all three roof variants) and every prop, render an orthographic view pitched
65 degrees down from the south (Blender Workbench or EEVEE, flat lighting, parchment-coloured
background `#EFE3C8`). Also composite one contact sheet each, `buildings.png` and `props.png`.
Compare them against the concept sheets and iterate until shape, proportion and line detail clearly
match. Then write `docs/work/kit/README.md` with an inventory table (file, triangles, materials,
nodes) and the rebuild commands.

Work until everything above exists and you have checked it against the concepts. In your final
message, list what was made, the triangle counts, and anything you could not match.
