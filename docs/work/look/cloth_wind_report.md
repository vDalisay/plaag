# Wind and cloth in the Market Square

A gust travels east and slightly south at 6.6 metres per second. Near the houses, the linen lifts, the shop awnings swell between their supports, and hanging boards tilt under their brackets. Farther downwind the same gust bends the foliage and carries chimney wisps away from their pots. The overview samples the town every 1.25 seconds from 8 to 21.75 seconds of game time. [Whole-square gust sequence](cloth_gust_sequence.png)

## Motion at the gameplay pitch

Each strip contains twelve consecutive drawings, 1/12 second apart, from a fixed diagnostic view of the live district. Calm and gust windows were selected from the travelling field at the subject. Calm retains the base breeze. The three district frames below use the gameplay camera. [Year 0](cloth_y0.png) · [Year 2](cloth_y2.png) · [Full Decay](cloth_decay.png)

| Subject | What to watch | Calm | Gust |
|---|---|---|---|
| Linen shop awning | Fixed wall edge and bracket tips, swelling belly and rippling lip. Madder and indigo use the same pin rule. | [Strip](cloth_motion_awning_calm.png) | [Strip](cloth_motion_awning_gust.png) |
| Striped stall | Sloping panels rise inside the frame. The loose valance flutters past the support. The plain stall shares the deformation. | [Strip](cloth_motion_stall_calm.png) | [Strip](cloth_motion_stall_gust.png) |
| Laundry | The subdivided sheet curves across its width and lifts below its fixed top row. Eight non-solid lines span gaps beside houses. | [Strip](cloth_motion_laundry_calm.png) | [Strip](cloth_motion_laundry_gust.png) |
| Tree | The outer leaves flutter around a slower canopy sway. Only foliage surfaces bend. Shrubs, flowering weeds and grass use the same field. | [Strip](cloth_motion_tree_calm.png) | [Strip](cloth_motion_tree_gust.png) |
| Chimney | Ink curls rise, lean and accumulate downwind travel during their lifetime. | [Strip](cloth_motion_smoke_calm.png) | [Strip](cloth_motion_smoke_gust.png) |

InkStyle supplies one pausable clock, base strength, direction and motion scale. The shader samples smooth spatial noise at the object anchor and holds each drawing for a twelfth of a second, with an offset per anchor. Reduce Motion multiplies wind displacement by 0.3. Up to four small paper scraps appear during local gusts.

The Blender meshes carry pin weights in UV2. The procedural laundry reads the attachment distance from its subdivided quad UVs. The shared surface shader draws the original washes and ink using normals reconstructed from the deformed triangles. The sign artwork moves with the board. Static kit surfaces still enter the district batcher. The CPU updates the laundry transforms when a line folds or unfolds and recycles smoke instances at emission. [Model contract](../../dev/ink_model_contract.md#wind-and-cloth)

## Gameplay and kit checks

Both Year 0 and Year 2 reached **18 of 18 doors** from the square on a four-neighbour 0.25 m grid with 0.25 m clearance. A hash of the blocker transforms and extents, the fine obstacle grid and the coarse flow obstacle grid was identical before and after in both years.

`e74e76f25b12af8fc2456337d91d27ffff4f62ed8e6597e8203b26570edc006b`

Headless bot runs used 250 starting followers, god mode and a 5,580-frame budget at fixed 60 FPS. Both reached the Exterminator victory condition. The renderer-backed fold check moved the Lead Rat under the first line and back into the square with Reduce Motion enabled. Its sampled sheet moved out of view and returned to its original hanging height. The Blender kit audit passed. All three exported shop awnings have zero displacement weight along the wall edge.

## Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Each run lasted nine simulation seconds. Each pass interleaved all four cases, with three passes total. The table gives the median of each run’s two-second samples, then the median across runs. FPS and viewport GPU time are measured independently. The previous water benchmark reported contention from an active playtest, so the difference between sessions includes machine load. [Water benchmark](water_report.md#performance)

| Stage | Followers | Run 1 FPS / ms | Run 2 FPS / ms | Run 3 FPS / ms | Median FPS / ms | Water FPS / ms | FPS change | GPU time change |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Y0 | 1 | 347.5 / 1.692 | 360 / 1.698 | 354.5 / 1.699 | 354.5 / 1.698 | 213.5 / 2.024 | +66.0% | -16.1% |
| Y0 | 1,500 | 160.5 / 1.871 | 150 / 2.205 | 152 / 1.879 | 152 / 1.879 | 116 / 4.212 | +31.0% | -55.4% |
| Y2 | 1 | 379 / 1.834 | 374.5 / 1.844 | 367 / 1.836 | 374.5 / 1.836 | 208 / 4.510 | +80.0% | -59.3% |
| Y2 | 1,500 | 172 / 2.109 | 153.5 / 2.070 | 149 / 2.076 | 153.5 / 2.076 | 112.5 / 4.050 | +36.4% | -48.7% |

All four cases cleared the 5% regression limit for both measures.

## Remaining visual differences

97.45% of the native Year 0 frame matches the water reference exactly in RGB. The comparison includes moving actors, ambient effects and the added laundry. The stall has a coarser grid than the laundry, so its broad folds look more angular at close range. Cottage roof repairs remain sewn to the thatch. The Market Square kit contains no free-hanging wall sacks or flags.

## Round 1 fixes

The Year 0 trough now reads as grey slate blue. Both measurements use the native rectangle from (2080, 628) to (2145, 801), excluding the right and bottom edges. The mask selects hue 0.52–0.68, saturation above 0.15 and 8-bit RGB sum above 200. Each column reports its own median. [Before and after at 2×](trough_pair_2x.png)

| Year 0 trough | Selected pixels | RGB | HSV saturation | HSV value |
|---|---:|---|---:|---:|
| Before | 2,988 | `#7d96b5` | 0.319 | 0.710 |
| After | 2,927 | `#677282` | 0.197 | 0.510 |

The pale dashes and ambient rings use a cooler shallow-water pigment. In the central water rectangle (2101, 657) to (2121, 752), the brightest Year 0 pixel by RGB sum was `#8c96a3`. At full Decay the unfiltered median of that same interior fell to `#574939`. The well retains its original shaft, dash and ring pigments. [Year 0](cloth_y0.png) · [Year 2](cloth_y2.png)

Both stall variants now use one broad travelling fold. The shader bends the vertex normals with the fold and interpolates them across the canopy. Displacement uses the exported UV2 weights and the shared 12 fps clock. Both laundry strips centre the same sheet at the gameplay pitch and magnification. Each strip shows twelve successive poses. [Stall gust](cloth_motion_stall_gust.png) · [Laundry calm](cloth_motion_laundry_calm.png) · [Laundry gust](cloth_motion_laundry_gust.png)

Year 0 and Year 2 each reached **18/18 doors** from the square on the four-neighbour 0.25 m grid with 0.25 m clearance. Both matched the previous blocker and navigation grid SHA-256 digest, `e74e76f25b12af8fc2456337d91d27ffff4f62ed8e6597e8203b26570edc006b`.

At 3440 × 1440 in Forward+, Year 0 ran with 1,500 followers for three nine-second runs. A separate Godot 4.6.1 Mono process pair appeared during preparation and exited on its own. The process check was clear before each benchmark launch.

| Y0, 1,500 followers | Run 1 | Run 2 | Run 3 | Median | Previous | Change |
|---|---:|---:|---:|---:|---:|---:|
| FPS | 187 | 178.5 | 186 | **186** | 152 | +22.4% |
| Viewport GPU time (ms) | 1.890 | 1.890 | 1.888 | **1.890** | 1.879 | +0.6% |

Both measures passed the 5% regression limit.
