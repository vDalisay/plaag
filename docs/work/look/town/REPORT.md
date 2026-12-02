# Town streets and yards

## Second pass · 2 December 2026

The waterfront is pale under the Colony again. Short pen strokes distinguish turf from scuffed earth, and tufts, pebbles and broken wheel marks carry across the four-ink conversion. The churchyard and quay keep a little extra pigment close to stone and water. The market has setts through the centre row, with strips of missing and sunken setts extending different distances at each end. The grate sits beside a short kerb.

| Windowed 1920 × 1080 frame | What to look for |
| --- | --- |
| [Prospect](after2_prospect.png) | The extra line spans neighbouring gables above the garden. A dovecote and two straw hives stand by the herb bed. The cart holds sheaves and the pen still has its pig. |
| [Endless](after2_endless.png) | Fish hang on drying racks above the bank. Opposite the quay, a stone forge, anvil, quench tub and firewood sit beside the workshop lean-to. A loaded cart stands clear of the wheel tracks. |
| [Market](after2_market.png) | Pottery and cloth flank the well and stalls. Casks, sacks, a fish rack and a loaded handcart extend the stalls into the adjoining yards. The Lead Rat crosses the middle of the paving. |
| [Churchyard](after2_churchyard.png) | A bier and a handcart carry tied shrouds between the houses and graves. A cross-marked service door sits against the gable. The working entrance remains on the street. |

The square has a well, bucket and trough across from its stocks. Both workshops and households store goods against their walls. The dense static goods, including detached shop stock, share a mesh per lot plan. The first instance builds the mesh in lot coordinates and subsequent chunks place it in either facing. The existing Endless warm-up covers all nine themes. Laundry, pennons and hens retain their separate wind bindings. All added models use the decorative placement path.

Across one instance of each theme, loose shop goods and yard models increased from **162 to 352 (2.17×)**. The alley went from 28 to 56, riverside from 21 to 48, market from 16 to 35 and churchyard from 11 to 33. Counting all kit props, including existing wall fittings and solid landmarks, the same nine chunks went from 307 to 497. These counts come from building the actual lots with batching disabled. A pair of hives on one bench counts as one model.

Six new Blender exports passed the kit audit alongside the first-pass assets. The beehives use 700 indexed triangles, the pottery shelf 640, the fish rack 564, the dovecote 472, the forge hearth 352 and the boarded service door 120. The audit passed all 57 GLBs, including year-specific building budgets, palette values, embedded drawings, UVs and PBR factors.

[First and second passes at 125% zoom](after2_details.png) · [Palette and Year comparison](after2_palettes.jpg)

### Rendering and navigation checks

The four delivery frames use the first pass’s windowed Godot 4.6.3 capture setup, Dummy audio and isolated player data. All four PNGs measure 1920 × 1080. The launch seed was 43. Prospect Zone 1 used its authored seed 3719, as in the baseline. Market and churchyard use the original Endless lead positions (−56, −56) and (−28, −28).

Inspected all 27 combinations of Prospect, Endless and Candle, Years 0–2, and Decay 0, 0.5 and 1. Each Year used a fresh playable round. The capture froze the scene for the three Decay settings and read back the active page shader value. Candle used its Ambient Decay component. The two chunk rounds used that same component on the capture node to exercise the page and fog at fixed values. Even at full Decay the quay and grass keep distinct outlines, though the deepest grey loses much of the fine ground drawing.

Built all nine themes in both facings at all three Year stages against the first-pass sources. Blocker transforms and extents, door coordinates, and both NavField grid hashes matched in all 54 comparisons. All **210/210** door samples had 0.25 m obstacle clearance and a four-neighbour route from the chunk centre on a 0.25 m grid. Two Year 2 merchant doors sit 0.5 m from the chunk seam, inside the single-chunk prop placement margin. Their clearance was also checked with the adjoining merchant chunks present. A separate footprint check found a first-pass sheaf, pennon, cooper’s frame and trestle too close to door points in some layouts. The second pass moves them clear.

The kit audit passed. The project quick check recorded two assertions, zero failures in 160 ms. Its strict runner exited 1 on the Windows root-certificate-store startup error also present in the control. The engine logs and individual measurements are under `builds/test-runs/town-pass/`. The quick-check log is under `builds/test-runs/20261201-234753-40576-602c6cb7/`.

### Playable frame times

The control used the uncommitted first-pass layout and rendering sources. Both versions ran from the same isolated project with identical imported assets, Godot 4.6.3 Forward+, an RTX 3070 and VSync off. The sampler took the median wall-clock frame interval, viewport GPU time and draw calls over seven seconds after a two-second settling period. Each paired launch used seed 43. The walking case held right in god mode.

| 1920 × 1080 case | Frame ms, first → second | GPU ms, first → second | Draw calls, first → second |
| --- | ---: | ---: | ---: |
| Prospect start | 4.106 → 3.925 | 0.980 → 0.988 | 1,437 → 1,387 |
| Endless start | 1.907 → 2.549 | 0.917 → 0.932 | 938 → 935 |
| Endless, 1,500 followers | 2.433 → 3.300 | 1.162 → 1.201 | 1,419 → 1,474 |
| Endless, walking east | 3.140 → 3.071 | 0.976 → 1.114 | 1,045 → 1,005 |

These are adjacent control/delivery pairs, one for Prospect and two in reversed order for each Endless case. Across three delivery launches, the individual Prospect frame medians were 3.878, 6.967 and 3.925 ms. Earlier first-pass control launches ranged from 1.922 to 2.081 ms. Other engine workloads were active on the machine, disk space repeatedly fell below 300 MB, and an intermediate timing batch exhausted the drive. The table excludes that batch. The live comparison **does not establish the requested few-percent frame-time budget**. The two stationary Endless cases measured 34–36% slower in wall time, with GPU increases of 1.7% and 3.4%.

The cache removes repeated geometry assembly when Endless returns to a theme. Wall torch brackets also share one iron mesh per mount. In the two paired walking runs, the dressed round loaded three chunks and travelled 43–46 m. Its worst frames were 14.5 and 28.9 ms, so a streamed frame can still miss 60 Hz.

At 3440 × 1440, the Candle Year 0 one-follower spot check measured 7.745 → 7.734 ms wall time and 1.744 → 2.719 ms GPU. The historical densification measurement was 1.657 ms GPU. An attempted 1,500-follower Candle launch failed in the engine allocator under host memory pressure. After clearing temporary rendering caches, the retry monitor observed other Godot workloads and available Windows commit headroom as low as 0.06 GiB. It could not obtain a quiet window for the high-count Candle retry or a supplemental same-window rendering comparison. The Candle high-count result remains open.

### What still reads weakly

The forge and fish rack give the quay a clearer silhouette. Individual fish, the painted cross on the boarded gable and the dovecote openings are small at gameplay zoom. At full Decay the four-ink view loses some separation between the smallest goods. An adjacent chunk with the same theme and facing still repeats its yard arrangement.


## First pass · 1–2 December 2026

Implemented on `horde` against `a830df4`, December 1–2, 2026. Prospect and Endless use the same nine dressed chunk themes. House slots, frontage rotations, resident seeds, chunk dimensions and gameplay obstacle placement were retained.

## What changed on screen

| View | Before | After |
| --- | --- | --- |
| Prospect, The Alleys | Rectangles of outlined paving joined the shop doors and filled both back lanes. [Baseline](before_prospect.png) | A pale wheel track runs between the fronts. Grass pen marks give way to scuffed earth at the thresholds. A tub sits below the washing line, hens feed by two vegetable beds and a pig stands in a wattle return with straw and bound sheaves. [Frame](after_prospect.png) |
| Endless, riverside | Paving filled the waterfront and the water occupied an empty strip between the banks. [Baseline](before_endless.png) | A flat-bottomed punt lies alongside the quay. A fish board faces it across the bank. Timber trestles, an anvil and a quench tub occupy the work yards. A rutted road approaches the existing plank bridge. [Frame](after_endless.png) |
| Churchyard | — | A candle shrine marks the end of the low wall. A cart with tied shrouds stands outside the grave rows. Sage wash and grass marks surround the stones. [Frame](after_churchyard.png) |
| Merchant row | — | Close-set stone survives along the trade route, with kerb fragments, a central gutter and a grate. A cooper's partly staved barrel, timber trestle, cloth cart and forked pennon identify the trade. [Frame](after_merchant_row.png) |
| Market | — | Stalls flank the broken paving. The fish board, cloth bolts and spilled grain extend individual displays. The yard well has an earth approach and a wet apron. [Frame](after_market.png) |

The square also gets stocks, a notice and a stall. The well landmark has a washing bench, loose cloth and a puddle beside the trough. The granary cart carries sheaves with hens foraging beside the sacks. The chapel has a wayside shrine and a herb bed.

The upper row shows the supplied baselines and the lower row shows the same areas at native pixel size. From left to right, the crops cover the pig run, the kitchen garden and the quay. [Detail comparison](detail_comparison.png)

Each lot plan shares a coloured ground mesh. The path mask follows the actual door positions, softens at chunk edges and selects between two mipmapped pen drawings. Paving uses one MultiMesh per paved chunk. Scatter meshes are shared, static shop goods and yard props use the scenery batch, and Endless warms missing themes before movement starts. The hen pecks twice per cycle, holding each drawing at 12 Hz. The shader takes its time and Reduce Motion setting from the existing wind system. Pennons use the cloth binding and keep their timber support fixed.

## Kit audit

Blender 4.4 generated the following 15 GLBs. Counts are indexed triangles in the exports.

| Prop | Triangles | Prop | Triangles | Prop | Triangles |
| --- | ---: | --- | ---: | --- | ---: |
| Smith's anvil | 156 | Wash tub and board | 82 | Plank trestle | 96 |
| Bound hay sheaves | 354 | Hen | 336 | Pig | 456 |
| Vegetable bed | 540 | Votive shrine | 168 | Stocks | 144 |
| Cloth bolts | 168 | Cooper's frame | 300 | River punt | 240 |
| Tied shrouds | 304 | Market pennon | 176 | Fish board | 360 |

`python tools/blender/kit_review.py --audit-only` passed all 51 exports. It checked the indexed geometry budgets, palette values, embedded drawings, UVs and PBR factors. The largest new prop uses 540 of the 800 allowed triangles.

## Gameplay and visual checks

- Captured the ground pass, the furnished yards and the motion pass in the actual game with Godot 4.6.3 Forward+, Dummy audio and isolated user data. The five delivery frames are windowed 1920 × 1080 captures. The launch flag was `--seed=43`. Endless uses it directly. Prospect Zone 1 uses its authored seed 3719 in both baseline and delivery. A temporary capture node hid the Prospect HUD because that mode overrides the common HUD creation method. The additional Endless lead positions were (−28, −28), (28, −28) and (−56, −56).
- Built every theme in both facings before and after the pass. All 18 sets of blocker transforms, extents, door coordinates, fine wall-grid hashes and coarse flow-grid hashes matched. The combined comparison digest was `b645971021349281f034fbbfbebdd14a84a610d388fb7c7b2408a46cc96a8151`. All 70 door samples had 0.25 m clearance and all 70 were reachable from their chunk centre by four-neighbour search on a 0.25 m grid.
- Froze the scene and compared the same garden hens at two wind-clock phases. The neck and bill change silhouette while the feet, garden frame and soil stay registered. Inspected full frames and native-pixel crops of the pen, hens, shop doors, gutters and wash tub.
- `./tests/run_tests.ps1 -Check run_checks` reported two assertions and zero failures in 146 ms on the final run. The strict runner returned failure because Godot logged a Windows root-certificate-store error at startup. The same error appeared in the control and rendered launches. The slot directory was redirected to the writable test-run directory after Windows denied the runner access to its default temp directory.

## Frame time and streaming

The control used the original gameplay sources at `a830df4` and the same imported game resources. Both chunk-town builds ran windowed at 1920 × 1080 on the RTX 3070 with VSync off. A child of the playable scene sampled wall-clock frame intervals and the main viewport GPU timer for seven seconds after a two-second settling period. The two starting views use the median of three run medians. The high-count and moving cases each use one run per build.

| Chunk-town case | Frame ms, control → dressed | Change | GPU ms, control → dressed | Median draw calls, control → dressed |
| --- | ---: | ---: | ---: | ---: |
| Prospect, default colony | 2.499 → 2.142 | −14.3% | 0.978 → 0.937 | 1,494 → 1,439 |
| Endless, default colony | 1.475 → 1.425 | −3.4% | 0.896 → 0.876 | 963 → 938 |
| Endless, 1,500 followers | 1.835 → 1.816 | −1.0% | 1.161 → 1.146 | 1,472 → 1,415 |
| Endless, walking east | 1.644 → 1.504 | −8.5% | 0.916 → 0.875 | 1,143 → 1,068 |

The Prospect measurements were noisy. The final paired control run medians were 2.499, 15.074 and 2.249 ms. The dressed medians were 2.191, 2.114 and 2.142 ms. An earlier unpaired dressed repeat ranged from 2.323 to 3.509 ms. The draw counts and GPU times give a more consistent read than the magnitude of the wall-clock improvement.

The walking test held right in the real Endless round with god mode. The control travelled 47.7 m, loaded four chunks and unloaded three over the nine-second run. The dressed run travelled 47.5 m, loaded six and unloaded three. Its 99th-percentile frame was 3.92 ms with a 40.93 ms maximum. The corresponding control values were 22.57 and 184.66 ms. A streaming hitch can still exceed a 60 Hz frame.

### Historical District comparison

The densification report measured the classic District at 3440 × 1440. Its final Year 0 GPU medians were 1.657 ms with one follower and 1.827 ms with 1,500. Both were lower than the measurements from this checkout. [Historical measurements](../densify_report.md#final-residuals)

For the one-follower case, separate project folders gave a large, inconsistent difference. A second comparison used the same project folder and imported assets, alternating the four shared rendering and furnishing source files between original and current versions. The actual capture raster was verified at 3440 × 1440.

| Classic Year 0, one follower | Original horde, two runs | Current shared code, two runs |
| --- | ---: | ---: |
| Median frame interval per run | 2.803, 2.762 ms | 3.015, 2.841 ms |
| Median GPU time per run | 1.793, 1.754 ms | 1.817, 1.797 ms |

Across those repeats the classic GPU time was 1.9% higher and the frame interval was 5.2% higher. In the 1,500-follower spot check, the original and current frame intervals were 6.690 and 5.689 ms, with GPU times of 5.016 and 4.416 ms. The chunk-town cases met the requested frame-time budget. The ultrawide classic runs leave a wider margin of uncertainty and did not reproduce the historical absolute timings.

## Files

| Area | Changed files |
| --- | --- |
| Streaming and placement | `scripts/town/chunk.gd`, `scripts/town/kit_builder.gd`, `scripts/town/street_ground.gd`, `scripts/world/ground_scatter.gd`, `scripts/modes/endless/round.gd` |
| Ink and motion | `shaders/ink/town_ground.gdshader`, `shaders/ink/ink_surface_shared.gdshaderinc`, `shaders/ink/ink_cloth.gdshader`, `tools/town_ground_drawing.py`, `Assets/ink/textures/town_ground.png` |
| Model source and audit | `tools/blender/kit_yard.py`, `kit_props.py`, `kit_mesh.py` and `kit_review.py` in the same directory |
| Game assets | The 15 named GLBs under `Assets/kit/props/`, their extracted line textures, Godot import metadata and new script/shader UIDs |
| Review evidence | This report, five `after_*.png` frames and `detail_comparison.png`. Local intermediate frames, probes and raw engine logs are under `builds/test-runs/town-pass/`. |

## What still reads weakly

The four-ink conversion gives wet mud and grass similar grey values. The churchyard reads most clearly from the crosses, wall and shrine, and the quay from the punt and bridge. The fish on the board and the candles in the shrine are easier to distinguish in a crop than during play. The lane centres and several rear corners still have open stretches. Yard arrangements repeat when adjacent chunks draw the same theme and facing.
