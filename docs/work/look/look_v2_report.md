# Look v2 review

The roof courses, repairs, well shaft, pen hatching and parchment are visible in the gameplay captures. Phase G remains open on District dark coverage and measured performance. The target sheets have quieter open ground and clearer separation between roof planes.

## Frames for in-game review

[Six buildings, six prop groups and actors](G_look.png) · [District Year 0](G_district.png) · [District Year 2](y2.png) · [Full Decay](decay.png) · [Exterminator, infected baker and trees](proof.png)

![Buildings beside E05](G_look_pair.png)

![Well and trough beside E06b](props_pair.png)

![District beside E02](district_pair.png)

The crop pairs preserve aspect ratio and align the apparent size of the houses or well. Full-frame metrics are independent of these display crops.

## Measurements

| Image | Paper RGB | Ground luma SD | Mean V | V below 0.30 | Mean S |
|---|---|---:|---:|---:|---:|
| E02 | `#e5c39a` | 18.53 | 0.708 | 5.77% | 0.398 |
| E05 | `#e0be96` | 5.88 | 0.746 | 5.66% | 0.375 |
| E06b | `#e8c397` | 9.20 | 0.810 | 4.27% | 0.394 |
| Look-dev before | `#ead6af` | 7.87 | 0.804 | 4.52% | 0.296 |
| Look-dev after | `#e8c79e` | 27.30 | 0.716 | 0.18% | 0.362 |
| District Y0 before | `#ebd7b0` | 8.53 | 0.789 | 6.47% | 0.294 |
| District Y0 after | `#e2c39b` | 26.32 | 0.712 | 2.11% | 0.356 |
| District Y2 before | `#ebd7b0` | 8.53 | 0.777 | 6.07% | 0.296 |
| District Y2 after | `#e2c39b` | 26.32 | 0.691 | 2.17% | 0.363 |
| Plan target | `#e4c49c` | 25–40 | 0.68–0.72 | ≤1.6% | 0.34–0.40 |

The tool measures value and saturation in display sRGB over the entire image, including the HUD and the sheets’ titles and borders. Paper is the channel median in a fixed open rectangle. Luma SD uses Rec. 709 coefficients in 8-bit display units. District uses normalized bounds (0.26, 0.29, 0.34, 0.33) in both years, look-dev (0.30, 0.66, 0.36, 0.75). E02, E05 and E06b use (0.47, 0.15, 0.50, 0.21), (0.33, 0.40, 0.35, 0.47) and (0.31, 0.47, 0.35, 0.51), respectively. The concept measurements differ from the brief, especially open-paper variation and dark coverage.

A diagnostic frame with the 3D page temporarily set to white measured 1.45% dark pixels. Translucent border and HUD pixels also darken over the finished parchment. The whole-frame numbers above retain these pixels. The ground material and background use the specified swatch, while the exposed paper median varies with texture, grading and position.

## Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Each run used the District, `--perf`, the stated `--start-colony`, and a screenshot delay of nine seconds. Values are the four two-second FPS reports, with the median used for comparison. The displayed rat count includes the Lead Rat.

| Start colony | Before FPS samples | Final FPS samples | Median FPS | Change |
|---:|---|---|---:|---:|
| 1 | [202, 254, 240, 236] | [240, 295, 305, 298] | 238 → 296.5 | +24.6% |
| 1500 | [116, 121, 128, 122] | [55, 112, 105, 118] | 121.5 → 108.5 | -10.7% |

A second 1,500-rat run returned 105, 134, 95 and 97 FPS, with a median of 101 FPS. Pooling both final runs gives 105 FPS, 13.6% below the 121.5 FPS baseline. The scripted final benchmarks preceded a texture-only redraw of the smoke atlas at the same dimensions. Independent Godot processes ran on the same machine during the later benchmarks. The timings include that contention. The samples do not isolate the cost of this change. Profiling led to baking the wash, pen variation and sand marks into one lookup on the surface material. The page remains one fullscreen draw, with 19 explicit texture lookups on its normal path including the two paper-pressure lookups.

## Visual findings

- E05’s large repairs track the irregular shingle rows. The kit now has separate repaired shingles, slope hatching and a ragged thatch edge, but the shingles form a more regular grid and the repairs have lower contrast. The cottage’s straw reads more speckled than E05’s directional bundles.
- The well has individually modelled stones, a dark shaft and broken ripple rings. The cart bed has individual planks, crates have nails, and the tied sack differs in silhouette from the open basket. Tiny fittings and wood grain lose definition at the actual gameplay zoom.
- The page is visibly warmer. Fibres remain stronger than the open paper on the sheets. Cobble paving covers more of the Year 2 view than on E02.
- The Exterminator’s cage, townsfolk clothing, plague blotches and the full-Decay brown wash are visible in the proof frames. The Lead Rat’s blaze is easier to find in the look-dev row than among 250 overlapping rats. The swarm’s overlapping bodies and small costume details remain character-art follow-ups. The HUD still draws above the page.
- All 29 GLBs passed `python tools/blender/kit_review.py --audit-only` for embedded textures, palette, anchors, UVs and active triangle budgets. The final import succeeded with sandbox warnings for the certificate store and user-level editor caches. Runtime logs also report that Godot could not persist its shader cache. The output frames were saved.

## Reproduction

```powershell
python tools/paper_texture.py
python tools/wash_texture.py
python tools/smoke_wisps.py
python tools/blender/kit_textures.py
& 'C:/Program Files/Blender Foundation/Blender 4.4/blender.exe' --background --python-exit-code 1 --python tools/blender/kit_generate.py -- --no-preview
python tools/blender/kit_review.py --audit-only
godot --headless --path . --import
godot --path . scenes/lookdev/lookdev.tscn -- --stage=0 --shot=docs/work/look/G_look.png
godot --path . scenes/game/district.tscn -- --start-colony=250 --screenshot-delay=6 --screenshot=docs/work/look/G_district.png
```

Use the Godot 4.6.3 console executable for `godot`. Add `--stage=2` for Year 2 or `--decay=1` for the aged District. Look-dev also accepts `--proofs` for the infected actor, Exterminator and trees. The Y0 capture also measures exactly #e4c49c in the larger open rectangle (0.26, 0.34, 0.34, 0.44) used during iteration. Year 2 places paving in that rectangle, so the table uses the same higher strip of exposed ground for both years. The look-dev frame is arranged for the review monitor’s ultrawide aspect at the gameplay camera’s starting zoom. Phase A used individual neutral swarm meshes. The final row uses the game’s vertex-animation shader, colours and adult scale.

## Phase captures

Each phase letter has a full look-dev and District PNG and two crop pairs in this folder. Measurements below reuse the final paper rectangles.

| Image | Paper RGB | Ground luma SD | Mean V | V below 0.30 | Mean S |
|---|---|---:|---:|---:|---:|
| A look-dev | `#ead6af` | 7.87 | 0.804 | 4.52% | 0.296 |
| A District | `#ebd7b0` | 8.53 | 0.788 | 6.54% | 0.294 |
| B look-dev | `#debe97` | 32.92 | 0.756 | 6.04% | 0.341 |
| B District | `#e3c39a` | 32.01 | 0.744 | 7.57% | 0.332 |
| C look-dev | `#d9ba93` | 32.69 | 0.757 | 3.87% | 0.335 |
| C District | `#dfbf98` | 32.03 | 0.743 | 6.38% | 0.329 |
| D look-dev | `#d9ba93` | 32.69 | 0.753 | 4.86% | 0.335 |
| D District | `#debf97` | 36.50 | 0.736 | 8.05% | 0.329 |
| E look-dev | `#d9ba93` | 32.69 | 0.751 | 4.93% | 0.335 |
| E District | `#dfbf98` | 32.03 | 0.733 | 8.14% | 0.329 |
| F look-dev | `#d8ba93` | 32.38 | 0.751 | 4.41% | 0.335 |
| F District | `#dfbf97` | 31.54 | 0.733 | 7.95% | 0.329 |
| G look-dev | `#e8c79e` | 27.30 | 0.716 | 0.18% | 0.362 |
| G District | `#e2c39b` | 26.32 | 0.712 | 2.11% | 0.356 |

## File inventory

The list includes authored sources, rebuilt models, newly generated and reimported textures, Godot import sidecars and the retained review evidence. All paths are relative to the project root.

<details><summary>Show file paths</summary>

```text
Assets/ink/textures/cloth.png
Assets/ink/textures/cloth.png.import
Assets/ink/textures/cobbles.png
Assets/ink/textures/cobbles.png.import
Assets/ink/textures/fur.png
Assets/ink/textures/fur.png.import
Assets/ink/textures/leaf.png
Assets/ink/textures/leaf.png.import
Assets/ink/textures/paper.png
Assets/ink/textures/paper.png.import
Assets/ink/textures/planks.png
Assets/ink/textures/planks.png.import
Assets/ink/textures/plaster.png
Assets/ink/textures/plaster.png.import
Assets/ink/textures/rope.png
Assets/ink/textures/rope.png.import
Assets/ink/textures/shingle.png
Assets/ink/textures/shingle.png.import
Assets/ink/textures/smoke_wisps.png
Assets/ink/textures/smoke_wisps.png.import
Assets/ink/textures/stone_blocks.png
Assets/ink/textures/stone_blocks.png.import
Assets/ink/textures/thatch.png
Assets/ink/textures/thatch.png.import
Assets/ink/textures/tile.png
Assets/ink/textures/tile.png.import
Assets/ink/textures/wash.png
Assets/ink/textures/wash.png.import
Assets/ink/textures/water.png
Assets/ink/textures/water.png.import
Assets/ink/textures/wicker.png
Assets/ink/textures/wicker.png.import
Assets/kit/buildings/cottage.glb
Assets/kit/buildings/cottage.glb.import
Assets/kit/buildings/cottage_cloth.png
Assets/kit/buildings/cottage_cloth.png.import
Assets/kit/buildings/cottage_leaf.png
Assets/kit/buildings/cottage_leaf.png.import
Assets/kit/buildings/cottage_planks.png
Assets/kit/buildings/cottage_planks.png.import
Assets/kit/buildings/cottage_plaster.png
Assets/kit/buildings/cottage_plaster.png.import
Assets/kit/buildings/cottage_rope.png
Assets/kit/buildings/cottage_rope.png.import
Assets/kit/buildings/cottage_stone_blocks.png
Assets/kit/buildings/cottage_stone_blocks.png.import
Assets/kit/buildings/cottage_thatch.png
Assets/kit/buildings/cottage_thatch.png.import
Assets/kit/buildings/gabled_house_1.glb
Assets/kit/buildings/gabled_house_1.glb.import
Assets/kit/buildings/gabled_house_1_leaf.png
Assets/kit/buildings/gabled_house_1_leaf.png.import
Assets/kit/buildings/gabled_house_1_planks.png
Assets/kit/buildings/gabled_house_1_planks.png.import
Assets/kit/buildings/gabled_house_1_plaster.png
Assets/kit/buildings/gabled_house_1_plaster.png.import
Assets/kit/buildings/gabled_house_1_shingle.png
Assets/kit/buildings/gabled_house_1_shingle.png.import
Assets/kit/buildings/gabled_house_1_stone_blocks.png
Assets/kit/buildings/gabled_house_1_stone_blocks.png.import
Assets/kit/buildings/gabled_house_1_tile.png
Assets/kit/buildings/gabled_house_1_tile.png.import
Assets/kit/buildings/gabled_house_2.glb
Assets/kit/buildings/gabled_house_2.glb.import
Assets/kit/buildings/gabled_house_2_leaf.png
Assets/kit/buildings/gabled_house_2_leaf.png.import
Assets/kit/buildings/gabled_house_2_planks.png
Assets/kit/buildings/gabled_house_2_planks.png.import
Assets/kit/buildings/gabled_house_2_plaster.png
Assets/kit/buildings/gabled_house_2_plaster.png.import
Assets/kit/buildings/gabled_house_2_shingle.png
Assets/kit/buildings/gabled_house_2_shingle.png.import
Assets/kit/buildings/gabled_house_2_stone_blocks.png
Assets/kit/buildings/gabled_house_2_stone_blocks.png.import
Assets/kit/buildings/gabled_house_2_tile.png
Assets/kit/buildings/gabled_house_2_tile.png.import
Assets/kit/buildings/inn.glb
Assets/kit/buildings/inn.glb.import
Assets/kit/buildings/inn_leaf.png
Assets/kit/buildings/inn_leaf.png.import
Assets/kit/buildings/inn_planks.png
Assets/kit/buildings/inn_planks.png.import
Assets/kit/buildings/inn_plaster.png
Assets/kit/buildings/inn_plaster.png.import
Assets/kit/buildings/inn_shingle.png
Assets/kit/buildings/inn_shingle.png.import
Assets/kit/buildings/inn_stone_blocks.png
Assets/kit/buildings/inn_stone_blocks.png.import
Assets/kit/buildings/inn_tile.png
Assets/kit/buildings/inn_tile.png.import
Assets/kit/buildings/warehouse.glb
Assets/kit/buildings/warehouse.glb.import
Assets/kit/buildings/warehouse_leaf.png
Assets/kit/buildings/warehouse_leaf.png.import
Assets/kit/buildings/warehouse_planks.png
Assets/kit/buildings/warehouse_planks.png.import
Assets/kit/buildings/warehouse_plaster.png
Assets/kit/buildings/warehouse_plaster.png.import
Assets/kit/buildings/warehouse_shingle.png
Assets/kit/buildings/warehouse_shingle.png.import
Assets/kit/buildings/warehouse_stone_blocks.png
Assets/kit/buildings/warehouse_stone_blocks.png.import
Assets/kit/buildings/workshop.glb
Assets/kit/buildings/workshop.glb.import
Assets/kit/buildings/workshop_leaf.png
Assets/kit/buildings/workshop_leaf.png.import
Assets/kit/buildings/workshop_planks.png
Assets/kit/buildings/workshop_planks.png.import
Assets/kit/buildings/workshop_plaster.png
Assets/kit/buildings/workshop_plaster.png.import
Assets/kit/buildings/workshop_shingle.png
Assets/kit/buildings/workshop_shingle.png.import
Assets/kit/buildings/workshop_stone_blocks.png
Assets/kit/buildings/workshop_stone_blocks.png.import
Assets/kit/props/barrel.glb
Assets/kit/props/barrel.glb.import
Assets/kit/props/barrel_planks.png
Assets/kit/props/barrel_planks.png.import
Assets/kit/props/basket_grain.glb
Assets/kit/props/basket_grain.glb.import
Assets/kit/props/basket_grain_cloth.png
Assets/kit/props/basket_grain_cloth.png.import
Assets/kit/props/basket_grain_wicker.png
Assets/kit/props/basket_grain_wicker.png.import
Assets/kit/props/bench.glb
Assets/kit/props/bench.glb.import
Assets/kit/props/bench_planks.png
Assets/kit/props/bench_planks.png.import
Assets/kit/props/bucket.glb
Assets/kit/props/bucket.glb.import
Assets/kit/props/bucket_planks.png
Assets/kit/props/bucket_planks.png.import
Assets/kit/props/crate.glb
Assets/kit/props/crate.glb.import
Assets/kit/props/crate_planks.png
Assets/kit/props/crate_planks.png.import
Assets/kit/props/crate_slatted.glb
Assets/kit/props/crate_slatted.glb.import
Assets/kit/props/crate_slatted_planks.png
Assets/kit/props/crate_slatted_planks.png.import
Assets/kit/props/drain_grate.glb
Assets/kit/props/drain_grate.glb.import
Assets/kit/props/drain_grate_stone_blocks.png
Assets/kit/props/drain_grate_stone_blocks.png.import
Assets/kit/props/fence_palisade.glb
Assets/kit/props/fence_palisade.glb.import
Assets/kit/props/fence_palisade_leaf.png
Assets/kit/props/fence_palisade_leaf.png.import
Assets/kit/props/fence_palisade_planks.png
Assets/kit/props/fence_palisade_planks.png.import
Assets/kit/props/fence_palisade_rope.png
Assets/kit/props/fence_palisade_rope.png.import
Assets/kit/props/fence_wattle.glb
Assets/kit/props/fence_wattle.glb.import
Assets/kit/props/fence_wattle_leaf.png
Assets/kit/props/fence_wattle_leaf.png.import
Assets/kit/props/fence_wattle_planks.png
Assets/kit/props/fence_wattle_planks.png.import
Assets/kit/props/gate.glb
Assets/kit/props/gate.glb.import
Assets/kit/props/gate_leaf.png
Assets/kit/props/gate_leaf.png.import
Assets/kit/props/gate_planks.png
Assets/kit/props/gate_planks.png.import
Assets/kit/props/grain_sack.glb
Assets/kit/props/grain_sack.glb.import
Assets/kit/props/grain_sack_cloth.png
Assets/kit/props/grain_sack_cloth.png.import
Assets/kit/props/grain_sack_rope.png
Assets/kit/props/grain_sack_rope.png.import
Assets/kit/props/grain_spill.glb
Assets/kit/props/grain_spill.glb.import
Assets/kit/props/grain_spill_cloth.png
Assets/kit/props/grain_spill_cloth.png.import
Assets/kit/props/grain_spill_wicker.png
Assets/kit/props/grain_spill_wicker.png.import
Assets/kit/props/handcart.glb
Assets/kit/props/handcart.glb.import
Assets/kit/props/handcart_planks.png
Assets/kit/props/handcart_planks.png.import
Assets/kit/props/log_pile.glb
Assets/kit/props/log_pile.glb.import
Assets/kit/props/log_pile_planks.png
Assets/kit/props/log_pile_planks.png.import
Assets/kit/props/notice_post.glb
Assets/kit/props/notice_post.glb.import
Assets/kit/props/notice_post_cloth.png
Assets/kit/props/notice_post_cloth.png.import
Assets/kit/props/notice_post_planks.png
Assets/kit/props/notice_post_planks.png.import
Assets/kit/props/sign_bread.glb
Assets/kit/props/sign_bread.glb.import
Assets/kit/props/sign_bread_planks.png
Assets/kit/props/sign_bread_planks.png.import
Assets/kit/props/sign_tankard.glb
Assets/kit/props/sign_tankard.glb.import
Assets/kit/props/sign_tankard_planks.png
Assets/kit/props/sign_tankard_planks.png.import
Assets/kit/props/stall_plain.glb
Assets/kit/props/stall_plain.glb.import
Assets/kit/props/stall_plain_cloth.png
Assets/kit/props/stall_plain_cloth.png.import
Assets/kit/props/stall_plain_leaf.png
Assets/kit/props/stall_plain_leaf.png.import
Assets/kit/props/stall_plain_planks.png
Assets/kit/props/stall_plain_planks.png.import
Assets/kit/props/stall_striped.glb
Assets/kit/props/stall_striped.glb.import
Assets/kit/props/stall_striped_cloth.png
Assets/kit/props/stall_striped_cloth.png.import
Assets/kit/props/stall_striped_leaf.png
Assets/kit/props/stall_striped_leaf.png.import
Assets/kit/props/stall_striped_planks.png
Assets/kit/props/stall_striped_planks.png.import
Assets/kit/props/stall_striped_wicker.png
Assets/kit/props/stall_striped_wicker.png.import
Assets/kit/props/tree_a.glb
Assets/kit/props/tree_a.glb.import
Assets/kit/props/tree_a_leaf.png
Assets/kit/props/tree_a_leaf.png.import
Assets/kit/props/tree_a_planks.png
Assets/kit/props/tree_a_planks.png.import
Assets/kit/props/tree_b.glb
Assets/kit/props/tree_b.glb.import
Assets/kit/props/tree_b_leaf.png
Assets/kit/props/tree_b_leaf.png.import
Assets/kit/props/tree_b_planks.png
Assets/kit/props/tree_b_planks.png.import
Assets/kit/props/trough.glb
Assets/kit/props/trough.glb.import
Assets/kit/props/trough_planks.png
Assets/kit/props/trough_planks.png.import
Assets/kit/props/trough_water.png
Assets/kit/props/trough_water.png.import
Assets/kit/props/well.glb
Assets/kit/props/well.glb.import
Assets/kit/props/well_planks.png
Assets/kit/props/well_planks.png.import
Assets/kit/props/well_rope.png
Assets/kit/props/well_rope.png.import
Assets/kit/props/well_stone_blocks.png
Assets/kit/props/well_stone_blocks.png.import
Assets/kit/props/well_water.png.import
docs/dev/ink_model_contract.md
docs/work/look/A_district.png
docs/work/look/A_district_pair.png
docs/work/look/A_look.png
docs/work/look/A_look_pair.png
docs/work/look/B_district.png
docs/work/look/B_district_pair.png
docs/work/look/B_look.png
docs/work/look/B_look_pair.png
docs/work/look/C_district.png
docs/work/look/C_district_pair.png
docs/work/look/C_look.png
docs/work/look/C_look_pair.png
docs/work/look/D_district.png
docs/work/look/D_district_pair.png
docs/work/look/D_look.png
docs/work/look/D_look_pair.png
docs/work/look/E_district.png
docs/work/look/E_district_pair.png
docs/work/look/E_look.png
docs/work/look/E_look_pair.png
docs/work/look/F_district.png
docs/work/look/F_district_pair.png
docs/work/look/F_look.png
docs/work/look/F_look_pair.png
docs/work/look/G_district.png
docs/work/look/G_district_pair.png
docs/work/look/G_look.png
docs/work/look/G_look_pair.png
docs/work/look/after1.log
docs/work/look/after1500.log
docs/work/look/before1.png
docs/work/look/before1500.log
docs/work/look/before1500.png
docs/work/look/decay.log
docs/work/look/decay.png
docs/work/look/district_pair.png
docs/work/look/engine.log
docs/work/look/final1.log
docs/work/look/final1.png
docs/work/look/final1500.log
docs/work/look/final1500.png
docs/work/look/final1500_repeat.log
docs/work/look/final1500_repeat.png
docs/work/look/hud_floor.png
docs/work/look/kit_import.log
docs/work/look/look_v2_report.md
docs/work/look/look_y1.log
docs/work/look/look_y1.png
docs/work/look/perf1500_repeat.log
docs/work/look/perf1_repeat.log
docs/work/look/profile.log
docs/work/look/proof.log
docs/work/look/proof.png
docs/work/look/props_pair.png
docs/work/look/y2.log
docs/work/look/y2.png
docs/work/look/y2_pair.png
scenes/game/district.tscn
scenes/lookdev/lookdev.tscn
scripts/lookdev/lookdev.gd
scripts/lookdev/lookdev.gd.uid
scripts/style/ink.gd
scripts/style/ink_style.gd
scripts/world/chimney_smoke.gd
scripts/world/ground_scatter.gd
shaders/ink/ink_surface.gdshader
shaders/ink/page.gdshader
shaders/ink/smoke_wisp.gdshader
shaders/ink/smoke_wisp.gdshader.uid
shaders/swarm_rat_vat.gdshader
tools/blender/kit_buildings.py
tools/blender/kit_generate.py
tools/blender/kit_props.py
tools/blender/kit_review.py
tools/blender/kit_textures.py
tools/look_metrics.py
tools/paper_texture.py
tools/smoke_wisps.py
tools/wash_texture.py
```

</details>

## Round 1

The fresh-page captures meet the revised ground, mean value, saturation and masked-darkness targets. The three house-row bands came from paired box meshes in `GroundScatter._ruts` at street Z −13.2, 0 and +13.2. The vertical street ends are kit fences and gates. The thin ornamental line around the screen belongs to the HUD.

[Look-dev](G_look.png) · [District Y0](G_district.png) · [District Y2](y2.png) · [Full Decay](decay.png)

[Buildings with E05](G_look_pair.png) · [Well and trough with E06b](props_pair.png) · [District with E02](district_pair.png)

### Image measurements

“Before” means the original Look v2 phase G. HF is the standard deviation of native-resolution Rec. 709 luma minus its six-pixel Gaussian blur, in 8-bit display units. The blur runs on the whole image before cropping. The same fixed ground rectangles listed above apply throughout. The District dark share excludes the ultrawide frame and HUD rectangles from both numerator and denominator in both rounds. V and S still describe the whole frame.

| Image | Paper RGB | Ground SD | HF SD | Mean V | Dark share | Mean S |
|---|---|---:|---:|---:|---:|---:|
| E05 | `#e0be96` | 5.88 | 5.44 | .746 | 5.66% | .375 |
| E06b | `#e8c397` | 9.20 | 9.11 | .810 | 4.27% | .394 |
| E02 | `#e5c39a` | 18.53 | 18.08 | .708 | 5.77% | .398 |
| Look-dev before | `#e8c79e` | 27.30 | 25.41 | .716 | .18% | .362 |
| Look-dev round 1 | `#e6c69d` | 12.35 | 9.92 | .743 | .18% | .355 |
| District Y0 before | `#e2c39b` | 26.32 | 24.55 | .712 | .26% | .356 |
| District Y0 round 1 | `#e3c39b` | 14.81 | 10.66 | .735 | .27% | .350 |
| District Y2 before | `#e2c39b` | 26.32 | 24.52 | .691 | .27% | .363 |
| District Y2 round 1 | `#e3c49b` | 11.81 | 10.65 | .716 | .27% | .360 |

### Drawing changes and remaining differences

- Lower paper gain and a broad world-space wash separate the ground pigment from the pen marks. Clustered oval pebbles and dashes occupy 5.14% of the generated tile, with additional tufts along walls and fences. The tan paper, cast-shadow hatching and black well shaft carry through both years. The full-Decay frame ages to mean V .541.
- The wheel ruts now use two tapered strokes per track. Wattle has wider weaving rods, lighter post caps and an upper rail. At gameplay zoom the end-on weave still merges along some perimeter spans.
- Common roof UVs carry the lines across facets. The gabled house has about twelve front courses, staggered joints, pale repair shingles, a capped ridge timber and a dark eave. The workshop uses the same brown shingle treatment. Mean V in the first gabled house's front and back interior patches is .476 and .360. Their normalized bounds are (.073,.255,.135,.280) and (.072,.200,.135,.226). The E05 shingles have more varied widths and tilted joints.
- The cottage has directional straw bundles, ridge pegs, a wavy eave and textured brick and straw repairs. Mean saturation is .426 in the roof rectangle (.22,.20,.32,.355), versus .559 in E05's (.38,.21,.56,.34). The repeated scallops in the straw remain more conspicuous and the front wash is paler than E05.
- Individual cream well blocks have wider joints, shaded lower edges and leaf sprigs. The trough has corner blocks, plank sides and light dashes over blue water. E06b has thinner masonry outlines and a more prominent crossbeam and rope. Perimeter cobbles disperse into small irregular clusters. The paved streets in Y2 still cover much more area than E02's broken patches.

### Files and checks

Edited `shaders/ink/{ink_surface,page}.gdshader`, `scripts/style/{ink,ink_style}.gd`, `scripts/world/ground_scatter.gd`, `tools/{look_metrics,wash_texture}.py`, `tools/blender/kit_{buildings,mesh,props,textures}.py` and `docs/dev/ink_model_contract.md`. Rebuilt the wash, shingle, tile and thatch textures under `Assets/ink/textures`, all six building GLBs, the well, trough and wattle GLBs, and their Godot-imported texture copies under `Assets/kit`. The seven review PNGs above replace the phase G review frames. All 29 kits passed the GLB palette, texture, anchor and triangle-budget audit. Godot imported the assets and rendered all four views. The sandbox reported certificate-store and user-cache warnings.

### Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. The final six nine-second District runs used the order 1500, 1, 1500, 1, 1500, 1. The preflight process list contained PIDs 3060 and 14772 from the other project’s headless tests. Both ran untouched. These are contended measurements. The one-rat comparison uses the original measured 238 FPS baseline.

Each FPS run median uses every two-second report, including the first. The opt-in `--gpu-perf` switch enables main-viewport GPU timestamps and samples the measured milliseconds each frame. Each GPU run figure is the median of the four two-second frame medians. The case result is the median of its three runs. GPU timings exclude CPU simulation. The page now reuses its silhouette depth samples for edge pooling, saving four depth reads per pixel.

| Starting colony | Run FPS medians | Median FPS | Baseline FPS | Change | Run GPU medians (ms) | Median GPU (ms) |
|---:|---|---:|---:|---:|---|---:|
| 1500 | 120, 123, 123 | 123 | 121.5 | +1.2% | 1.823, 1.788, 1.792 | 1.792 |
| 1 | 343.5, 331.5, 341.5 | 341.5 | 238 | +43.5% | 1.606, 1.607, 1.609 | 1.607 |

The six raw logs are `r1_perf_{1,2,3}_{1500,1}.log`. The process list is in `r1_contention.log`. Reproduce with the District command above, adding `--perf --gpu-perf`, setting the screenshot delay to 9 and alternating the two starting counts.

## Round 2

[Look-dev](G_look.png) · [District Y0](G_district.png) · [District Y2](y2.png) · [Full Decay](decay.png)

[Buildings beside E05](G_look_pair.png) · [Well and trough beside E06b](props_pair.png) · [District beside E02](district_pair.png)

[Roofs at gameplay scale](roofs_1x_pair.png) · [The same pixels at 2×](roofs_2x_pair.png)

The top row of each roof pair comes directly from the 3440 × 1440 Y0 District frame with 250 starting rats. Each house occupies its original framebuffer pixels in the 1× pair. Only the E05 drawings beneath them were resized to match house width. The 2× pair magnifies both rows with nearest-neighbour sampling. Run `python tools/look_review_pairs.py` after capturing the frames to reproduce all five comparisons.

### Image measurements

The boxes, six-pixel blur and District HUD mask are the same as in Round 1. The fresh-page frames meet the revised ground SD, high-frequency SD, value, saturation and dark-share targets. Full Decay reaches mean V .543, compared with .541 in Round 1.

| Frame | Paper | Ground SD | High-frequency SD | Mean V | Dark share | Mean S |
|---|---|---:|---:|---:|---:|---:|
| E05 | #e0be96 | 5.88 | 5.44 | .746 | 5.66% | .375 |
| E06b | #e8c397 | 9.20 | 9.11 | .810 | 4.27% | .394 |
| E02 | #e5c39a | 18.53 | 18.08 | .708 | 5.77% | .398 |
| Look-dev R1 | #e6c69d | 12.35 | 9.92 | .743 | .18% | .355 |
| Look-dev R2 | #e6c69d | 8.83 | 7.54 | .747 | .19% | .350 |
| District Y0 R1 | #e3c39b | 14.81 | 10.66 | .735 | .27% | .350 |
| District Y0 R2 | #e3c49b | 7.26 | 6.18 | .740 | .27% | .349 |
| District Y2 R1 | #e3c49b | 11.81 | 10.65 | .716 | .27% | .360 |
| District Y2 R2 | #e3c49b | 11.50 | 10.41 | .718 | .28% | .360 |

### Comparison with the sheets

- **Shingles.** A 12-metre drawing spans the longest roof. Each course has its own offset, width distribution and sag. Shingles carry short grain strokes, chipped corners and independent tones. The stepped tan repairs have separate plank grain and edge strokes. The verge and eave carry a heavier nib. In the first gabled house the front and back samples measure V .465 and .353, versus .476 and .360 in Round 1. The front averages S .272. The broader roof rectangle (220,275)–(583,512), including the chimney and repairs, averages .284. The shaded sample is browner at S .329. E05 has a more oblique stroke direction and more pronounced changes in the angle of adjacent shingles.
- **Thatch.** Curved, overlapping straw strokes cover both slopes over a grooved ochre wash. The cottage has a ragged front edge, crossed ridge pegs and stitched, outlined patches. Native-size comparison still shows a stronger front/back division and straighter ridge in the game. E05's bundles spread farther sideways around the corners.
- **Ground.** The wash drawing has 100 marks, down from 200. Most are small specks, with occasional larger, irregular pebbles shaded along the underside. Street cluster attempts are halved and follow tracks and paving edges. Short grass and stones sit along walls and fences. E02 has more isolated pen flourishes between the buildings. The District keeps larger open stretches between clusters.
- **Well and market.** The cream well ring has narrower joints. The shaft and ripples sit inside it, with an open stave bucket at its foot. The trough retains its corner blocks and carries finer lengthwise dashes. A central water sample reads RGB (126,150,182), close to the requested (125,151,184). The cart bed and barrel lid have additional board strokes. Both awnings droop between seams and carry fold lines and a dark hem. Crates retain their boarded sides, grain, nails and cross-braces. The E06b well has thinner line weights around the rim and more substantial paving at its foot. The blue awning's folds remain subtler than its silhouette at District scale.

### Files and checks

Edited `scripts/style/ink.gd`, `shaders/ink/ink_surface.gdshader`, `scripts/world/ground_scatter.gd`, `tools/wash_texture.py`, `tools/blender/kit_textures.py`, `kit_mesh.py`, `kit_buildings.py`, `kit_props.py`, `kit_review.py` and `docs/dev/ink_model_contract.md`. Added `tools/look_review_pairs.py`. Rebuilt the wash, shingle and thatch PNGs in `Assets/ink/textures`, the six building GLBs, and the well, trough, plain and striped stalls, handcart and barrel GLBs in `Assets/kit`. Godot refreshed their extracted textures during import. The nine linked PNGs above are the review outputs.

All 29 kits passed the embedded texture, palette, anchor and triangle-budget audit. The largest visible building variant has 3,152 triangles. The larger stall has 792 against the 800-triangle prop limit. Godot imported the assets and rendered the four review frames. Its logs include sandbox certificate-store and cache-write errors.

### Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Six nine-second District runs alternated 1,500 and one starting rat. Each run median includes all four two-second FPS samples, including startup. The result is the median of the three run medians, using the Round 1 method. Two other Godot processes (PIDs 10316 and 28580) were present at preflight. These measurements include that contention.

| Starting rats | Round 1 FPS | Round 2 run medians | Round 2 FPS | Original baseline FPS | Change from baseline | Median GPU time |
|---:|---:|---|---:|---:|---:|---:|
| 1,500 | 123 | 115, 104.5, 115 | 115 | 121.5 | −5.3% | 1.816 ms |
| 1 | 341.5 | 324.5, 344.5, 328.5 | 328.5 | 238 | +38.0% | 1.605 ms |

Both medians clear the 10% performance threshold. One 1,500-rat run fell below it. Raw samples are in `r2_final_{1,2,3}_{1500,1}.log` and the process check is in `r2_contention.log`.

## Round 3

The District's large wooden slope now reads darker than the strip above its ridge. The front sample measures hue 27.8 degrees and V .396, close to 29.5 degrees and .390 on E05. The back is lighter than the sampled drawing, but close in value to the requested light timber swatch.

[Gameplay roof comparison](roofs_1x_pair.png) · [Same pixels at 2x](roofs_2x_pair.png) · [Look-dev](G_look.png) · [Buildings beside E05](G_look_pair.png)

[Well and paving beside E06b](props_pair.png) · [District Y0](G_district.png) · [District Y2](y2.png) · [District beside E02](district_pair.png) · [Full Decay](decay.png)

### Roof colour and value

The Round 2 Y0 front sample averaged RGB (129,112,101), H 23.7 degrees, V .508. The back averaged (91,74,62), H 25.1 degrees, V .355. The lavender impression came from a relatively grey, bright front against the warmer paper. Both measured hues were brown. The named wood wash was grey-brown (#9a897f), and the surface shader multiplied the front pigment by 1.18 and the back by .455 before drawing the ink. Round 3 warms the wood pigment and weights the two planes separately. The page multiply samples scalar paper grain. The correction is in the kit material and surface rendering.

Measurements use the native Y0 District capture and the native E05 sheet. Boxes below are pixel coordinates (left, top, right, bottom). H is the hue of the mean display RGB. V is the mean of the per-pixel HSV values, including ink within the box.

| Roof and slope | E05 box | E05 mean RGB | E05 H / V | District box | District mean RGB | District H / V |
|---|---|---|---|---|---|---|
| Shake front | 128,284,298,337 | 99,80,62 | 29.5° / .390 | 2233,232,2384,282 | 101,83,67 | 27.8° / .396 |
| Shake back | 132,232,299,256 | 108,87,66 | 29.7° / .425 | 2229,163,2387,196 | 126,102,81 | 28.3° / .493 |
| Straw front | 680,265,780,312 | 182,134,81 | 31.3° / .713 | 2720,246,2820,282 | 189,144,99 | 29.9° / .740 |
| Straw back | 656,211,800,225 | 173,128,80 | 30.9° / .677 | 2718,167,2847,196 | 174,130,88 | 29.3° / .683 |

### Drawing changes and remaining differences

- The shingle drawing averages 31 pixels across by 43 pixels along each shake. Each course varies in width, offset and sag, with a shadow stroke at the lap, tilted joints and two to four grain strokes per shake. Capped ridge timber, pale verge boards and a dark eave frame the stepped repairs. The game's front still has less local value variation than E05 (8.6 versus 21.0 display levels of standard deviation in the measured patches). Its courses read straighter at 2x.
- The thatch wraps over both gables. Wavy horizontal grooves cross the two slopes, the eave rolls over a dark undercut, and curved staples straddle a single ridge pole. Outlined cloth repairs follow the curved roof in small panels with stitches along their edges. E05 has finer individual straw tips around the eave, a less regular scallop rhythm and a more bowed pole.
- The well uses two courses of curved cream blocks, shaded lower lips, dark radial joints and five leaf sprigs. Rounded paving blocks carry a bevel, variations in pigment and a shaded edge. Around the perimeter, roughly one in three candidate blocks survives as a smaller, darker loose stone within 0.65 m of its original position along the outward axis. The look-dev frame uses the same paving as the District. The game well still shows more of its front wall than E06b, and the paving courses are more even.
- The blue canopy has wider tapering fold marks and a thicker dark hem. The folds are visible in Y0 at native resolution. The striped canopy still separates its panels more clearly from a distance.

### Frame checks

The fresh-page measurements use the Round 1 ground boxes, six-pixel blur and District HUD mask. The three captures fall within the Round 1 limits for ground SD (6–18), high-frequency SD (5.44–18.08), V (.70–.78), masked dark share (at most 1.6%) and S (.34–.40).

| Frame | Paper | Ground SD | HF SD | Round 2 V | Round 3 V | Dark share | Mean S |
|---|---|---:|---:|---:|---:|---:|---:|
| Look-dev | #e6c69d | 8.83 | 7.54 | .747 | .744 | .19% | .359 |
| District Y0 | #e3c49b | 7.26 | 6.18 | .740 | .740 | .27% | .354 |
| District Y2 | #e3c49b | 7.26 | 6.15 | .718 | .713 | .28% | .388 |
| Full Decay | #b0906f | 5.70 | 2.92 | .543 | .543 | .04% | .450 |

### Files and validation

Edited `tools/blender/kit_{textures,mesh,buildings,props}.py`, `scripts/style/ink.gd`, `shaders/ink/ink_surface.gdshader`, `scripts/world/ground_scatter.gd`, `scripts/lookdev/lookdev.gd`, `docs/dev/ink_model_contract.md` and this report. Regenerated `Assets/ink/textures/{shingle,thatch}.png`, all six building GLBs and `Assets/kit/props/{well,stall_plain}.glb`. Godot imported the embedded drawings and refreshed their kit texture copies and import metadata. The nine linked PNGs are the review outputs.

Godot 4.6.3 rendered all four 3440 × 1440 views. All 29 GLBs passed the texture, swatch, anchor and triangle checks. The largest visible building variant has 3,732 triangles and the well has 797 against the 800-triangle prop limit. Import and render logs recorded sandbox certificate-store and cache-write warnings.

### Performance

Six nine-second District runs alternated 1,500 and one starting rat at 3440 x 1440 on the RTX 3070. Each run median includes its four two-second samples. The comparison uses the median of the three run medians. Two other Godot processes (996 and 36672) were present at preflight, so the figures include contention.

| Starting rats | Round 2 FPS | Round 3 run medians | Round 3 FPS | Baseline FPS | Change | Median GPU ms |
|---:|---:|---|---:|---:|---:|---:|
| 1,500 | 115 | 125.5, 123, 120.5 | 123 | 121.5 | +1.2% | 1.815 |
| 1 | 328.5 | 319, 340.5, 320 | 320 | 238 | +34.5% | 1.601 |

Both colony sizes cleared the 10% performance threshold. The six raw logs are `r3_perf_{1,2,3}_{1500,1}.log`. The process list is in `r3_contention.log`.

## Round 4

### Cottage thatch

The straw drawing now places short brown pen strokes densely in the grooves and sparsely across the crowns. Only the ochre body materials use the stronger ink mix and negative mip bias. Tapered straw tips project from the rolled eaves and hips. A narrow strip draws the undercut. Six timber segments form a shallow bow under the seven hoops. At 1× the front slope resolves into individual marks. At 2× its waves repeat more regularly than E05's, the lit crowns are brighter, and the page contour still joins some tips at the hips.

[Gameplay roof crop](roofs_1x_pair.png) · [The same pixels at 2×](roofs_2x_pair.png) · [Buildings beside E05](G_look_pair.png)

The boxes and display-RGB method are the same as Round 3. Hue is in degrees. V includes pen marks.

| Straw slope | E05 H / V | Round 3 H / V | Round 4 H / V |
|---|---:|---:|---:|
| Front | 31.3 / .713 | 29.9 / .740 | 34.0 / .740 |
| Back | 30.9 / .677 | 29.3 / .683 | 33.1 / .679 |

### Paving and well

The Slums paving and look-dev preview subdivide the slab batches into staggered courses with variable widths, short fragments and missing stones. The fraction of surviving stones drops from 96% in the interior to 56% and then 14% towards the rim. A screen-width ink line follows each rounded perimeter. The paving material carries its own cream pigment and bypasses the street-dust tint. Year 2 uses this drawing over a much larger paved area.

The well drum has twelve blocks per course, with three curved-wall facets per block. Each joint follows the whole block's UV boundary so the extra facets introduce no internal seams. On the front central block, the look-dev cap sample measures V .828 and the wall below it .706. The silhouette reads round at 1×. The fixed camera shows more wall than E06b, and the game's two horizontal joints are straighter.

[Props beside E06b](props_pair.png) · [District beside E02](district_pair.png)

| Paving sample | Face RGB | Hue | Saturation | Native stone width |
|---|---|---:|---:|---:|
| E06b beside well | 227, 188, 143 | 32.3° | .368 | 38–41 px |
| E02 beside well | 222, 190, 153 | 31.8° | .312 | 20 px |
| Look-dev beside well | 220, 187, 142 | 35.1° | .355 | 17–18 px |
| District Y0 beside well | 236, 205, 158 | 36.4° | .328 | 14 px |

Widths are horizontal joint-to-joint spans of intact stones in the original frames. At District y=810 the joints fall at x=1761, 1775, 1789 and 1803. At y=746 the front cap stone spans x=1703–1736. A paver is thus 42% of the cap stone's projected width. The corresponding paving checks use y=844, x=528–563 in look-dev, y=215, x=96–175 on E06b, and y=597, x=667–707 on E02. The sheets draw at different scales. Their chipped outlines and transitions into bare paper remain more varied than the rounded game mesh.

Colour uses pooled face-interior pixels in native display RGB, then converts their mean to HSV. District uses three 7 × 5 patches starting at (1764,808), (1778,808) and (1792,808). Look-dev uses (531,841,543,847), (549,841,559,847) and (539,853,551,859). E06b uses (102,209,126,224), (293,207,312,220) and (112,488,122,497). E02 uses (649,595,663,600), (681,595,690,600) and (699,606,709,611).

### Frame checks

All three fresh-page frames meet the Round 1 limits. Full Decay is included separately as the aged-page check. Values use the same ground boxes, six-pixel blur and HUD mask as Round 3.

| 3440 × 1440 frame | Paper | Ground SD | HF SD | V (R3 → R4) | Dark share | S (R3 → R4) |
|---|---|---:|---:|---|---:|---|
| [Look-dev](G_look.png) | #e6c69d | 8.83 | 7.54 | .744 → .744 | .19% | .359 → .359 |
| [District Y0](G_district.png) | #e3c49b | 7.26 | 6.18 | .740 → .740 | .27% | .354 → .354 |
| [District Y2](y2.png) | #e3c49b | 7.26 | 6.15 | .713 → .718 | .28% | .388 → .358 |
| [Full Decay](decay.png) | #b0906f | 5.70 | 2.92 | .543 → .543 | .04% | .450 → .449 |

### Files and validation

Edited `tools/blender/kit_textures.py`, `kit_buildings.py`, `kit_props.py`, `scripts/style/ink.gd`, `shaders/ink/ink_surface.gdshader`, `scripts/world/ground_scatter.gd`, `docs/dev/ink_model_contract.md` and this report. Regenerated `Assets/ink/textures/thatch.png`, `Assets/kit/buildings/cottage.glb` and `Assets/kit/props/well.glb`. Godot refreshed the extracted cottage straw texture and import metadata. The nine linked PNGs are the review frames and pairs. All 29 GLBs passed the kit audit. Cottage Y0 uses 3,692 visible triangles and the well uses 749. The build, import and capture logs are under `r4_*.log`. Godot logged its certificate-store and cache-write errors during the checks.

### Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Six nine-second District runs alternated the two starting counts. Each run includes all four FPS samples. The table reports the median of three run medians for both FPS and GPU time. One other Godot process was present at preflight. Both colony sizes clear the 10% threshold. Raw samples are in `r4_perf_{1,2,3}_{1500,1}.log`.

| Starting rats | Run medians (FPS) | Round 4 FPS | Baseline FPS | Change | Median GPU ms |
|---:|---|---:|---:|---:|---:|
| 1,500 | 136.5, 138.5, 135 | 136.5 | 121.5 | +12.3% | 1.827 |
| 1 | 345.5, 356, 341 | 345.5 | 238 | +45.2% | 1.622 |

## Round 5

### Roofs and the inn wing

The inn gains drawn terracotta courses in Years 1 and 2. Both gabled houses gain overlapping warm-grey slate in Year 2. The new drawings span the roof in ridge and slope coordinates. Each course has staggered joints, individual face tones and short pen strokes. Clay lips curve and slate corners break at an angle. Both materials use the timber verge, capped ridge, dark eave and a darker front slope. The cottage, workshop and warehouse retain their existing roof treatments across the three stages.

The third building in look-dev is the L-shaped inn. Its right wing slope had inward face winding and exposed the plaster below. Both wing slopes and the triangular hip now carry courses oriented to their own ridge. The fourth building is the warehouse.

E05 supplies the clay inn and chapel slate references. E04 also uses red-brown tile over the river, and E02 uses warm low-chroma roofs around the market. The game clay is less orange than the E05 inn and the slate is warmer than the chapel. Course widths and edge chips remain more regular than the pen drawing. The larger game tiles have fewer fine scratches. [Year 1 and 2 buildings beside E05](r5_look_sheets.jpg) · [Year 2 roofs at native resolution](r5_y2_roofs_1x.png) · [The same pixels at 2×](r5_y2_roofs_2x.png)

| Surface | Lit RGB | Lit S | Front RGB | Front S |
|---|---|---:|---|---:|
| Year 2 slate | 119, 109, 100 | .155 | 95, 85, 76 | .203 |
| Year 2 clay | 168, 126, 110 | .346 | 132, 100, 87 | .340 |

Values include the ink. RGB is the mean over the native look-dev crop, followed by RGB-to-HSV conversion. Slate lit/front bounds are (295,284,475,322) and (295,380,475,490). Clay bounds are (1520,282,1550,320) and (1320,380,1500,490). E05 front samples give RGB (135,81,55) on the inn at (1120,250,1240,298) and (104,103,110) on the chapel at (624,690,780,770).

### Year 2 square

The broad fill came from the stage-specific rectangles in District's `slum_paving()`. The kit uses them to emit visual slab batches and District passes them to decoration and scatter. Round 5 changes only which stones the Slums dressing draws. A winding route in each street meets intermittent frontage patches and the well apron. Surviving stones use the Round 4 geometry, cream pigment, edge ink and small tone variations. E02 still has larger uninterrupted stretches of dirt and more individually placed stones. [District Years 1 and 2 beside E02](r5_district_sheets.jpg)

The drawn stones cover **43.6%** of the central 20 × 28 m square. This measures the union of the final transformed stone outlines in plan view, clipped to x = −10…10, z = −14…14, on a 5 mm raster. Overlapping batches count once. Coverage measures the ground surface before occlusion by people, props or roofs.

### Frame checks

The Round 4 Year 0 look-dev image and the new capture match pixel-for-pixel across the building and prop rows outside the inn wing. The comparison includes every pixel above y = 995 except the wing box (1250,120,1640,345). The lower row contains moving actors. In the live Year 0 District capture, 96.08% of all pixels match exactly. The frame metrics match Round 4 at the reported precision. I retained the approved straw pigment. [Year 0 look-dev difference, absolute channel maximum amplified 5×](r5_y0_diff.png)

| Native frame | Paper | Ground SD | HF SD | Mean V | Dark share | Mean S |
|---|---|---:|---:|---:|---:|---:|
| [Look-dev Y0](r5_look0.png) | #e6c69d | 8.83 | 7.54 | .744 | .19% | .360 |
| [Look-dev Y1](r5_look1.png) | #e6c69d | 8.83 | 7.54 | .745 | .19% | .360 |
| [Look-dev Y2](r5_look2.png) | #e6c69d | 8.83 | 7.54 | .745 | .19% | .354 |
| [District Y0](r5_district0.png) | #e3c49b | 7.26 | 6.18 | .740 | .27% | .354 |
| [District Y1](r5_district1.png) | #e3c49b | 7.26 | 6.15 | .736 | .27% | .355 |
| [District Y2](r5_district2.png) | #e3c49b | 7.26 | 6.15 | .731 | .28% | .351 |
| [Full Decay](r5_districtdecay.png) | #b0906f | 5.70 | 2.92 | .543 | .04% | .449 |

All six fresh-page captures meet the Round 1 targets. District Y2 moved from Round 4 V .718 and S .358 to V .731 and S .351. Full Decay retains the Round 4 paper and frame metrics.

### Files and validation

Edited `tools/blender/kit_buildings.py`, `kit_mesh.py`, `kit_textures.py`, `kit_review.py`, `scripts/style/ink.gd`, `scripts/world/ground_scatter.gd` and the ink model contract. Regenerated the tile drawing, added the slate drawing and rebuilt the inn and both gabled-house GLBs plus their imported textures. All 29 assets passed the embedded texture, palette, UV, anchor and triangle-budget audit. Godot 4.6.3 Forward+ rendered the seven requested frames at 3440 × 1440. The build and render logs include host temp, certificate and cache-write warnings.

### Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Each cell gives the median of three nine-second run medians, including all four FPS samples per run. Two other Godot processes were present at preflight. The historic reference is 238 FPS at one starting rat and 121.5 at 1,500. The 90% floors are 214.2 and 109.35 FPS. Raw samples are in `r5_final_{run}_{year}_{count}.log`.

| Stage | FPS at 1 rat | GPU ms | FPS at 1,500 | GPU ms |
|---|---:|---:|---:|---:|
| Y0 | 328.5 | 1.634 | 112.0 | 1.849 |
| Y1 | 322.5 | 1.728 | 99.5 | 1.939 |
| Y2 | 331.5 | 1.812 | 121.5 | 2.393 |

**Y1 at 1,500 missed the historical floor in the first sweep.** Run medians were 120.5, 89.5 and 99.5 FPS. Three additional 30-second Y1 runs had medians of 104, 60 and 54 FPS as the outdoor population and draw-call count rose. A background project copy and headless import overlapped part of that diagnostic. The longer workload differs from the nine-second acceptance test.

An isolated same-stage control restored the previous roof geometry, tile UVs, 512 × 512 drawing and Round 4 roof washes. Both builds use the same Y1 paving. Three nine-second comparisons used control/current, current/control, then control/current order. Control run medians were 118, 125 and 121 FPS. Current run medians were 111, 126.5 and 141.5 FPS. The matched medians are **121 versus 126.5 FPS (+4.5%)**, with GPU time of 1.878 versus 1.919 ms. This comparison clears the 10% regression limit for the changed art. Absolute Y1 FPS varied substantially. Raw results are in `r5_matched_{run}_{control,current}.log` and `r5_sustained_y1_{run}.log`.


## Round 6

### Chapel slate and inn clay

Both gabled houses now use blue slate in Years 1 and 2. The inn has orange-red clay in both years, including the clipped rear wing. Slate faces are rectangular, taller than wide and staggered. The clay drawing has 69 tiles across 12 ridge metres and 17 courses across four slope-UV metres, up from 48 and 13. Each front tile or slate carries five to seven fine strokes running downhill. The back atlas uses one or two lighter strokes per unit. The slate and clay ink inputs are `#1f2433` and `#3a1d12`.

The inn ridge and three wing seams use overlapping curved clay caps, ink joints and rounded terminal and junction pieces. One stepped group of pale clay tiles repairs the main front slope. The timber verges and dark eaves follow the Round 5 geometry. The inn uses 3,655 visible triangles in each upgraded year, below the 4,000 limit. All 29 GLBs passed the palette, embedded image, UV, node and triangle audit.

[Native roof comparison](r6_y2_roofs_1x.png) · [Nearest-neighbour 2×](r6_y2_roofs_2x.png) · [Stage 2 look-dev](r6_look2.png)

### Measured roof colour

Each entry uses the mean display RGB of a native rectangular sample, including its strokes, then converts that RGB to HSV. Hue is in degrees. The four game boxes are the Round 5 boxes. E05 boxes, in table order, are (700,640,854,666), (624,690,780,770), (1120,186,1240,223) and (1120,250,1240,298).

| Material and slope | E05 RGB | E05 H / S / V | Game RGB | Game H / S / V |
|---|---|---|---|---|
| Slate, lit back strip | 106, 104, 107 | 282.9° / .033 / .420 | 95, 104, 122 | 220.1° / .221 / .478 |
| Slate, front | 104, 103, 110 | 243.2° / .057 / .430 | 86, 91, 106 | 224.3° / .190 / .414 |
| Clay, lit back strip | 140, 85, 58 | 19.7° / .590 / .551 | 162, 91, 59 | 18.5° / .636 / .637 |
| Clay, front | 135, 81, 55 | 19.3° / .589 / .528 | 146, 84, 56 | 18.7° / .621 / .574 |

The chapel's ink-inclusive strip averages are nearly neutral. On its back strip the strongest and weakest channels differ by about four levels, so small sample shifts have a large effect on hue. I kept a discernible blue in the game slate. Both game roofs have more contrast between slopes than the sheet. The clay hue is within 1.2° on both slopes, with the largest remaining value difference on the back strip (+.086). The game's strokes and cap joints repeat more evenly than E05's pen marks.

### Square paving and Year 0

Year 2 uses a 0.34 m target width when subdividing the dressing slabs, up from 0.29 m. The native Y2 well sample at y=808 has joints at x=1770, 1783 and 1797, giving **13 and 14 px** against the approved Y0 sample of 14 px. Perimeter fragments are smaller. The union of transformed stone outlines covers **43.4%** of the central 20 × 28 m rectangle on a 5 mm raster, against 43.6% in Round 5. The winding paths, patch falloff and dressing seed are the same.

The [Year 0 look-dev frame](r6_look0.png) has **zero differing pixels** against Round 5 across all 3,440 columns of the first 995 rows, including the inn wing. The actor row varies. [Live District Y0](r6_district0.png) matches at **96.54%** of all pixels. The remaining differences cluster at moving actors, effects and UI. The well paving rectangle (1750,796,1820,840) matches exactly. [Native District difference, maximum channel delta amplified 5×](r6_district0_diff.png)

### Native frame metrics

Same camera, 3440 × 1440, Round 5 ground boxes, six-pixel blur and District HUD mask. All listed frames meet the fresh-page targets.

| Frame | Paper | Ground SD | HF SD | Mean V, R5 → R6 | Dark share | Mean S, R5 → R6 |
|---|---|---:|---:|---:|---:|---:|
| Look-dev Y0 | #e6c69d | 8.83 | 7.54 | .744 → .744 | .19% | .360 → .360 |
| Look-dev Y2 | #e6c69d | 8.83 | 7.54 | .745 → .747 | .20% | .354 → .362 |
| District Y0 | #e3c49b | 7.26 | 6.18 | .740 → .740 | .27% | .354 → .354 |
| [District Y1](r6_district1.png) | #e3c49b | 7.26 | 6.15 | .736 → .738 | .27% | .355 → .356 |
| [District Y2](r6_district2.png) | #e3c49b | 7.26 | 6.15 | .731 → .735 | .28% | .351 → .356 |

Edited the building, mesh, texture and audit scripts in `tools/blender`, the roof washes in `scripts/style/ink.gd`, the Y2 slab subdivision in `scripts/world/ground_scatter.gd` and the ink model contract. Rebuilt the two gabled-house GLBs, the inn GLB and their roof drawings and imports.

### Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Each cell is the median of three nine-second run medians, with all four samples included. Historical floors are 214.2 and 109.35 FPS for the two starting-colony settings. Two existing Godot processes were present. One Y0 high-population run overlapped review work and measured 59 FPS. The other two measured 119.5 and 137.5. The Y1 and Y2 table uses the separate final sweep after the art and captures were finished.

| Stage | FPS at 1 | GPU ms | FPS at 1,500 | GPU ms |
|---|---:|---:|---:|---:|
| Y0 | 301.0 | 1.632 | 119.5 | 1.821 |
| Y1 | 283.0 | 1.746 | 116.5 | 1.937 |
| Y2 | 319.5 | 1.814 | 116.0 | 2.061 |

All six FPS medians clear their respective historical floors. Raw Y0 logs use `r6_perf_{run}_0_{count}.log`. Final Y1 and Y2 logs use `r6_final_{run}_{year}_{count}.log`.

## Round 7

### Slate and clay ink

The front courses now carry seven to ten downhill strokes per unit. The nib varies between one and two atlas pixels, with a shared lean per tile and small changes in length and direction within each group. The back strips carry three to five finer strokes. Course starts and individual joints both shift around the stagger. Slate uses a grey-violet pen so that increasing its coverage takes saturation out of the blue. The base washes are the Round 6 colours. The lighter ink weighting on the inn’s seven replacement tiles keeps the repair legible. The ridge caps and knobs retain their Round 6 material and geometry.

The pairs use the same native game crops and E05 panels as Round 6. [Native roof pair](r7_y2_roofs_1x.png) · [Nearest-neighbour 2×](r7_y2_roofs_2x.png) · [Stage 2 look-dev](r7_look2.png) · [District Y1](r7_district1.png) · [District Y2](r7_district2.png)

| Surface | E05 S / V | Round 6 S / V | Round 7 S / V | Round 7 minus E05, S / V |
|---|---|---|---|---|
| Chapel slate, back | .033 / .420 | .221 / .478 | .181 / .473 | +.148 / +.053 |
| Chapel slate, front | .057 / .430 | .190 / .414 | .102 / .392 | +.045 / −.038 |
| Inn clay, back | .590 / .551 | .636 / .637 | .634 / .594 | +.043 / +.043 |
| Inn clay, front | .589 / .528 | .621 / .574 | .587 / .500 | −.002 / −.028 |

Measurements use HSV of the mean display RGB in the four Round 6 sample boxes on each image, including the ink. Both fronts meet the .05 S and .04 V tolerances. Back minus front V is .081 on slate and .094 on clay, within the requested .08–.12 interval. The E05 sample rectangles themselves give −.010 and +.023 respectively. The game’s slate back remains visibly bluer than the near-neutral chapel sample. At native size the game’s strokes form shorter, more tightly grouped marks than E05’s longer pen lines.

### Year 0 and frame checks

A separate project copy used a fixed 60 fps simulation and RNG seed 423 before placing actors. I rendered Year 0 with the final art, restored the Round 6 generator and material settings in that copy, rebuilt and reimported the three buildings, and rendered again. **All 4,953,600 pixels match**, including the actor row. The rebuilt control also reproduces every pixel in the upper 995 rows of the archived Round 6 stage-2 frame. [Round 6 control](r7_control_look0.png) · [Round 7 Year 0](r7_look0.png)

The independent [live District Y0 capture](r7_district0.png) matches 96.44% of the archived Round 6 pixels. Actors and HUD time vary between live runs. The approved well paving sample matches exactly.

Source changes are in `tools/blender/kit_textures.py`, the tile material settings in `scripts/style/ink.gd`, and the minimum grey level for slate and clay in `tools/blender/kit_review.py` (54/255). Regenerated the slate and tile PNGs, the two gabled-house GLBs and the inn GLB with their extracted roof textures. All 29 assets passed the kit audit.

| Native frame | Paper | Ground SD | HF SD | V, R6 → R7 | Dark share | S, R6 → R7 |
|---|---|---:|---:|---|---:|---|
| Look-dev Y0 | #e6c69d | 8.83 | 7.54 | .744 → .744 | .19% | .360 → .360 |
| Look-dev Y2 | #e6c69d | 8.83 | 7.54 | .747 → .745 | .20% | .362 → .359 |
| District Y0 | #e3c49b | 7.26 | 6.18 | .740 → .740 | .27% | .354 → .354 |
| District Y1 | #e3c49b | 7.26 | 6.15 | .738 → .737 | .27% | .356 → .353 |
| District Y2 | #e3c49b | 7.26 | 6.15 | .735 → .733 | .28% | .356 → .354 |

All five frames meet the fresh-page targets with the Round 6 sampling rectangles and District HUD mask.

### Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Values are medians of three nine-second District runs for each stage and colony size, using all four FPS and GPU samples per run. The historical floors are 214.2 and 109.35 FPS. All six case medians clear them. Some runs overlapped the independent Year 0 control build and captures. The first sweep began before the final repair-tile ink adjustment. Raw samples are in `r7_perf_{run}_{stage}_{count}.log`.

| Stage | 1 rat FPS, R6 → R7 | R7 GPU ms | 1,500 rats FPS, R6 → R7 | R7 GPU ms |
|---|---|---:|---|---:|
| Y0 | 301 → 271.5 | 1.636 | 119.5 → 124.5 | 1.825 |
| Y1 | 283 → 336 | 1.726 | 116.5 → 111.5 | 1.958 |
| Y2 | 319.5 → 332 | 1.796 | 116 → 126.5 | 2.055 |

## Round 8

### Slate and clay roofs in Years 1 and 2

Slate now has three to six face strokes per unit and clay has four to seven, down from seven to ten. Each pen line spans 63–116% of a course height before overlap. Wider gaps, more single-pixel nibs and occasional strokes that run past the lower lip break up the groups. Thinning the drawing lifts both fronts into the E05 value tolerance. A small adjustment to the pen colours keeps the Round 7 front saturations within .002 in both years. The front base washes are the Round 7 colours.

The slate back uses a near-neutral wash. The inn back strip, wing slopes and end hip use tile rows with lighter joints, a narrower range of face tones and zero to two fine marks per tile. Each side of the main ridge now has its own texture coordinate at the crest. This removes the streak of compressed courses beside the chimney that remained after thinning the back drawing.

[Native roof comparison](r8_y2_roofs_1x.png) · [Nearest-neighbour 2×](r8_y2_roofs_2x.png) · [District Y1](r8_district1.png) · [District Y2](r8_district2.png)

### Roof samples

HSV of the mean display RGB, including ink, in the same native rectangles as Round 7. The wing rows add samples on the two side slopes and the clipped end. Left and right refer to screen position within each image.

| Surface | E05 S / V | Round 7 Y2 S / V | Round 8 Y1 S / V | Round 8 Y2 S / V |
|---|---|---|---|---|
| Slate back | .033 / .420 | .181 / .473 | .078 / .433 | .078 / .433 |
| Slate front | .057 / .430 | .102 / .392 | .101 / .425 | .101 / .425 |
| Clay back | .590 / .551 | .634 / .594 | .597 / .566 | .597 / .565 |
| Clay front | .589 / .528 | .587 / .500 | .589 / .522 | .588 / .522 |
| Clay wing, left | .584 / .567 | .610 / .481 | .605 / .535 | .605 / .535 |
| Clay wing, right | .590 / .495 | .605 / .472 | .606 / .536 | .606 / .536 |
| Clay end hip | .583 / .486 | .645 / .580 | .617 / .513 | .617 / .513 |

Wing sample bounds in table order are (1290,210,1360,265), (1420,210,1490,265) and (1378,171,1416,181) in look-dev. E05 bounds are (1340,318,1395,366), (1435,268,1468,354) and (1397,432,1430,445).

Both fronts are within .006 V of E05. At 2×, the game strokes still tend to run more vertically and the clay course spacing is more uniform. The slate front retains more blue than the chapel. The inn wing slopes read equally light in game, while the sheet has a distinctly darker right plane.

### Frame and asset checks

The final [Year 0 render](r8_look0.png) matches the archived [Round 7 render](r7_look0.png) at all 4,953,600 pixels, including actors. The look-dev check used seed 423 and a fixed 60 fps simulation. The decoded RGB buffers share SHA-256 `83dac9083a372351d5186287390229da53e098babb3faf411313fd3a9571eb31`.

| Frame | Paper | Ground SD | HF SD | Mean V | Dark share | Mean S |
|---|---|---:|---:|---:|---:|---:|
| Look-dev Y0 | #e6c69d | 8.83 | 7.54 | .744 | .19% | .360 |
| [Look-dev Y1](r8_look1.png) | #e6c69d | 8.83 | 7.54 | .746 | .20% | .359 |
| [Look-dev Y2](r8_look2.png) | #e6c69d | 8.83 | 7.54 | .746 | .20% | .358 |
| District Y1 | #e3c49b | 7.26 | 6.15 | .738 | .27% | .352 |
| District Y2 | #e3c49b | 7.26 | 6.15 | .733 | .28% | .353 |

All five native frames meet the fresh-page thresholds with the established ground boxes and District HUD mask. All 29 kit assets passed the audit. The upgraded inn still uses 3,655 visible triangles. Edits are in `tools/blender/kit_textures.py`, `kit_mesh.py`, `kit_buildings.py` and `scripts/style/ink.gd`. Rebuilt the slate and clay drawings, the two gabled-house GLBs and the inn GLB, including their imported textures.

### Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Three final nine-second District runs per case, each with four two-second samples. Values are medians of run medians. All six clear the historical floors of 214.2 FPS at one starting rat and 109.35 FPS at 1,500. Raw logs use `r8_perf_{3,4,5}_{stage}_{count}.log`.

| Stage | FPS at 1 | GPU ms | FPS at 1,500 | GPU ms |
|---|---:|---:|---:|---:|
| Y0 | 330 | 1.636 | 133 | 1.828 |
| Y1 | 326.5 | 1.731 | 138.5 | 1.877 |
| Y2 | 323 | 1.797 | 135.5 | 2.156 |
