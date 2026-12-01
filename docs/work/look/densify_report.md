# Market Square dressing

All 18 E07 slots now have shopfronts. E02 reads as a single enclosed court, while the playable district keeps three east–west avenues and four house rows. The closest match is at the southeast edge, where a second roofline closes the view.

The supplied project has a 62° default in the follow script and a 65° override in the District scene. All images and timings use the existing scene override.

## Frames

Each plate shows E02, the working-tree District immediately before dressing, and the final District. The linked native frames are 3440 × 1440. Both captures use a fixed 60 FPS simulation, the normal starting colony and the normal screenshot delay. Edge captures use the existing lead-position flag at (−31, −32) and (31, 32).

### Year 0

![E02, before and after](densify/y0_comparison.jpg)

The awnings now pick out the inner shops on either side of the stalls. The broad east–west lane still dominates the middle. [Before](densify/before_y0.png) · [After](densify/after_y0.png)

### Year 1

![E02, before and after](densify/y1_comparison.jpg)

The cloth and goods remain distinct against the upgraded roofs and paving. E02 carries more detail along both side walls. [Before](densify/before_y1.png) · [After](densify/after_y1.png)

### Year 2

![E02, before and after](densify/y2_comparison.jpg)

The tile and slate add stronger roof colours than the predominantly brown E02. The stone paths remain legible through the square. [Before](densify/before_y2.png) · [After](densify/after_y2.png)

### Full Decay

![E02, before and after](densify/decay_comparison.jpg)

The same frontage silhouettes survive the darker paper. Small signs and weeds lose contrast first. [Before](densify/before_decay.png) · [After](densify/after_decay.png)

### Northwest edge

![E02, before and after](densify/nw_comparison.jpg)

Fence returns, log stacks and shrubs break up the gaps between northern houses. The north camera clamp leaves only a narrow strip of the second row at the frame border. [Before](densify/before_nw.png) · [After](densify/after_nw.png)

### Southeast edge

![E02, before and after](densify/se_comparison.jpg)

The second row fills the bare paper beyond the southern cottages. The workshop rows and roof ridges remain straighter than the hand-drawn concept. [Before](densify/before_se.png) · [After](densify/after_se.png)

## Pieces and placement

- Six new generator entries comprise three five-panel canvas awnings (linen, madder stripes and indigo), a fish sign, a shrub and a flowering weed tuft. The awnings have a front rail, two timber brackets, a bowed cloth profile and a low scalloped hem. Each awning is 160 triangles. The sign is 444, the shrub 240 and the weeds 318. All 35 kit assets pass the [export audit](densify/audit.log).
- Each front carries a sign and one or two displays drawn from barrels, baskets, slatted crates, grain sacks and benches. The baker keeps its bread board and the inn its tankard. Fittings follow the house cutaway. Goods sit beside windows or at the corners.
- Seven short wattle returns, five timber stacks and four gap shrubs bring neighbouring gables together. Four more shrubs and two additional trees thicken the corners. Each house gets a patch of flowering weeds.
- One loaded handcart sits beside the western inner row. A second notice post and two barrel-and-crate groups line the boundary fences.
- Twenty detached roof meshes use the current Year variant. Their footprints start beyond the northern and southern bounds. Only the roof is retained from each building scene. Low eaves and staggered setbacks keep the slopes visible at the southern frame edge. All new dressing is visual only. The roof row and small edge pieces cast no shadows.

## Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Three interleaved nine-second runs per case with the District FPS and viewport GPU timers. Each result is the median of three run medians. Starting counts use the same flag as Round 8, which counts followers separately from the Lead Rat.

| Stage | Starting count | Run medians, FPS | Round 8 FPS | Final FPS | Change | Round 8 GPU ms | Final GPU ms | GPU change |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| Y0 | 1 | 404, 384, 364.5 | 330 | 384 | +16.4% | 1.636 | 1.644 | +0.5% |
| Y0 | 1,500 | 181, 60.5, 179.5 | 133 | 179.5 | +35.0% | 1.828 | 1.816 | -0.7% |
| Y2 | 1 | 395.5, 397.5, 389.5 | 323 | 395.5 | +22.4% | 1.797 | 1.804 | +0.4% |
| Y2 | 1,500 | 176.5, 167.5, 169 | 135.5 | 169 | +24.7% | 2.156 | 2.051 | -4.9% |

All four FPS medians cleared the Round 8 regression floor. One Y0 run at 1,500 followers fell to 60.5 FPS against 181 and 179.5 in its other runs. Its GPU samples also varied widely. The cause was not isolated.

Raw logs use `densify/perf_{2,3,4}_{stage}_{count}.log`. [Round 8 measurements](look_v2_report.md#performance)

## Bot and door checks

A temporary test scene inherited the playable District and ran `--bot --god --start-colony=250` for 94 seconds per stage. Its probe extended the in-memory candle timer and resumed physics after a boss victory so the results screen could not consume the test time. The shipped District uses its normal round rules. Once per second the probe sampled the lead position and townsfolk movement. Every ten seconds it counted outdoor followers with nonzero velocity (threshold 0.1 m/s in horizontal component sum).

| Stage | Sampled lead travel at 90 s | Distinct moving townsfolk | Moving outdoor followers at 90 s | Log |
|---|---:|---:|---:|---|
| Y0 | 268.2 m | 86 | 265/265 | [Smoke log](densify/smoke_final_0.log) |
| Y2 | 308.0 m | 84 | 263/266 | [Smoke log](densify/smoke_2.log) |

The blocker transforms and extents, fine obstacle grid and coarse flow obstacle grid have identical combined SHA-256 fingerprints with dressing enabled and disabled in both years (`e74e76f25b12af8fc2456337d91d27ffff4f62ed8e6597e8203b26570edc006b`). All 18 door points have 0.25 m clearance. A four-neighbour search from the square on a 0.25 m grid reached every door. On the game's coarser one-metre flow grid, two exact door coordinates round into blocked cells in both layouts. The bot telemetry covers movement across the district and cannot identify every individual pause. [Y0 door paths](densify/doors_0.log) · [Y2 door paths](densify/doors_2.log) · [Dressing-disabled control](densify/control_0.log)

The graphical runs logged the same Windows root-certificate and shader-cache write errors present in the before captures and Round 8 logs. The headless door checker also reported unsupported HUD keyboard-prompt queries. No dressing-related load or script error appeared.

## Remaining differences from E02

E02 groups its stalls into deeper displays and turns side buildings inward to frame the well. The existing house facings and playable avenues leave more uninterrupted paper, particularly east and west of the well. The camera and eaves hide some southern shopfront details and most of the north back row. The southeast pan shows the back row most clearly.

## Round 1

All 18 shopfronts now carry a 2.30 m wide canvas over one window bay. Two timber brackets support the outer corners. From the wall to the lip, the cloth drops 0.69 m over 1.48 m (25°). The attachment is recessed 0.26 m from the plinth line, under the eave. The stitched panels sag between seams. Tapered fold strokes, inked stripe edges and a scalloped dark hem break up the top surface. The linen uses the requested warm cream `#e6d6b4` with small ochre stains. Ground hatching is drawn into the kit mesh. The three awnings use 348–354 triangles apiece. [35-asset export audit](densify/r1_audit.log)

Each display groups three or four sacks, baskets, barrels and slatted crates. The taller goods sit beside the canvas or project beyond the lip. The baker’s fourth item sits behind the counter to clear its offset doorway.

### Frames

Each comparison shows E02, the shopfronts submitted for review, and Round 1. Native frames retain the gameplay camera and HUD.

| View | Native frame | Comparison |
|---|---|---|
| Year 0 | [3440 × 1440](densify/r1_y0.png) | [E02 and both passes](densify/r1_y0_comparison.jpg) |
| Year 1 | [3440 × 1440](densify/r1_y1.png) | [E02 and both passes](densify/r1_y1_comparison.jpg) |
| Year 2 | [3440 × 1440](densify/r1_y2.png) | [E02 and both passes](densify/r1_y2_comparison.jpg) |
| Full Decay | [3440 × 1440](densify/r1_decay.png) | [E02 and both passes](densify/r1_decay_comparison.jpg) |
| Northwest | [3440 × 1440](densify/r1_nw.png) | [E02 and both passes](densify/r1_nw_comparison.jpg) |
| Southeast | [3440 × 1440](densify/r1_se.png) | [E02 and both passes](densify/r1_se_comparison.jpg) |

![E02 and gameplay at double native pixel size, upper linen shop and lower indigo shop](densify/r1_shopfronts_2x.png)

The northwest linen shop exposes the hem, fold strokes and grouping beside the door. At the default start, the bottom-row indigo shop shows its outer edge behind the roof silhouette. E02 exposes more of the southern canvas and uses wider, less regular folds. Its wares also fill raised counters, and the side buildings enclose a single court. The game keeps its open avenues, with more ground visible around each display.

### Door clearance and movement

The transformed mesh bounds of all 63 display items extend at most 2.20 m from the street-facing plinth. The smallest lateral gap between a display and its doorway opening is 0.38 m. A four-neighbour search on a 0.25 m grid with 0.25 m clearance reached all 18 doors from the square in both years. The blocker and fine/coarse obstacle-grid SHA-256 matches the previous pass and both dressing-disabled controls. [Y0 doors](densify/r1_doors_0.log) · [Y2 doors](densify/r1_doors_2.log) · [Y0 control](densify/r1_control_0.log) · [Y2 control](densify/r1_control_2.log)

The graphical bot runs used god mode, 250 starting followers and 94 seconds of telemetry. The temporary probe extended the candle timer and resumed physics after a round-end pause. Lead travel sums one-second position samples. The last column counts outdoor followers above the movement threshold at 94 s.

| Stage | Lead travel | Distinct moving townsfolk | Moving outdoor followers |
|---|---:|---:|---:|
| [Y0](densify/r1_smoke_0.log) | 293.0 m | 84 | 258/258 |
| [Y2](densify/r1_smoke_2.log) | 301.2 m | 86 | 262/262 |

These aggregate samples can detect a district-wide stall. Short pauses by individual actors remain possible. The graphical logs include the previously recorded Windows certificate and shader-cache errors. The headless door probes also report unsupported HUD keyboard-prompt queries.

### Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Each cell summarizes three interleaved nine-second runs using the median of the three run medians. Raw FPS medians link to the run logs.

| Stage | Starting followers | Run medians (FPS) | Round 8 FPS | Round 1 FPS | Change | Round 8 GPU ms | Round 1 GPU ms | Change |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| Y0 | 1 | [392.5](densify/r1_perf_1_0_1.log), [383](densify/r1_perf_2_0_1.log), [394](densify/r1_perf_3_0_1.log) | 330 | 392.5 | +18.9% | 1.636 | 1.658 | +1.3% |
| Y0 | 1,500 | [174.5](densify/r1_perf_1_0_1500.log), [173](densify/r1_perf_2_0_1500.log), [173](densify/r1_perf_3_0_1500.log) | 133 | 173 | +30.1% | 1.828 | 1.848 | +1.1% |
| Y2 | 1 | [392.5](densify/r1_perf_1_2_1.log), [395.5](densify/r1_perf_2_2_1.log), [381.5](densify/r1_perf_3_2_1.log) | 323 | 392.5 | +21.5% | 1.797 | 1.810 | +0.8% |
| Y2 | 1,500 | [177.5](densify/r1_perf_1_2_1500.log), [177.5](densify/r1_perf_2_2_1500.log), [180](densify/r1_perf_3_2_1500.log) | 135.5 | 177.5 | +31.0% | 2.156 | 2.040 | -5.4% |

All four cases met the 10% regression limit for both FPS and GPU time. [Round 8 reference](look_v2_report.md#performance)

## Final residuals

All five targets pass. The measurements below use the E05 chapel and inn, the two E02 shops on the crop plate and the final gameplay renders. Y1 and Y2 slate and wing values agree to three decimal places.

| Target | Sheet | Previous game | Final game | Result |
|---|---|---|---|---|
| Slate front, S / V | E05 .057 / .430 | .101 / .425 | .053 / .424 | Pass. The slate retains a cool tint. |
| Clay tile width CV | E05 .273 | .162 | .240 | Pass. 12.2% below E05. |
| Clay course spacing CV | E05 .126 | .102 | .126 | Pass. 0.2% below E05 using unrounded values. |
| Inn wing V, left / right, and drop | E05 .567 / .495, drop .073 from unrounded samples | .535 / .536, drop −.001 | .528 / .454, drop .074 | Pass. The difference between the two drops is .002 V. |
| Awning cloth | E02 shows one continuous canvas on each of the two sampled fronts, with broad slack between corner fixings and diagonal folds | Five repeated panels per variant | Two unequal swags within one sheet and seven tapered lines fanning from the fixings, on all three variants | Pass. The madder stripes follow the cloth across the folds. |
| Raised wares | The upper E02 shop has one bread trestle in one window bay. The brief calls for about 9 of 18 fronts and a maximum depth of about .90 m. | 0 dedicated wares counters | 9 of 18 fronts, 1.68 m wide × .794 m deep, with bread and red produce in shallow baskets | Pass. The nearest counter ends 1.31 m laterally from a 1 m doorway opening. |

The HSV figures use the mean native display RGB in the Round 8 rectangles, with all ink included. On the right wing the denser strokes use the front half of the existing clay drawing with the wing pigment. Both wing values still run about .04 below their respective E05 samples. The clay front measures S .587 / V .518 against E05 .589 / .528. [Roof plate at 1×](r8_y2_roofs_1x.png) · [Roof plate at 2×](r8_y2_roofs_2x.png)

Tile measurements are population standard deviation divided by mean. The two front-slope patches start at (790,762) for E05 and (750,228) for the game on the 2× plate. Each spans 310 pixels across. Three transects through complete tiles give 33 E05 widths averaging 24.30 pixels and 41 game widths averaging 20.10 pixels. The ticks mark visually traced joints on E05. For the game, projected atlas joints locate each seam among the pen strokes, then the darkest vertical strip within one native pixel locates the seam in the render. For course spacing, twelve adjacent 24-pixel-wide strips each supply distances between consecutive visible laps. The local lap is the darkest two-pixel row within four pixels of its traced course centre. The 60 E05 spacings average 26.17 pixels and the 120 game spacings average 26.48 pixels. Ink and edge selection affect these estimates. [Marked joint samples](densify/final_clay_joint_traces.png)

The awnings span 2.30 m at a 25° corner-to-corner pitch. Linen projects 1.25 m, madder 1.37 m and indigo 1.48 m. The unequal spans of each catenary meet beneath the middle wall tie. Bracket-supported corners, tapered diagonal pen marks and a curved hem carry the drawing across the width. Counter backs stand .023 m from the wall, and their front edges reach .817 m. Alternating house slots carry a counter under the outer part of the awning. This exposes one basket from above and leaves the doorway side free. E02 shows more of the tabletop and both ends of the trestle. The southern eaves still hide much of the shopfront at the fixed gameplay angle. [E02 and all three gameplay canvases at 2×](densify/r1_shopfronts_2x.png)

### District frames

| View | Native 3440 × 1440 frame | E02, Round 1 and final |
|---|---|---|
| Y0 | [Frame](densify/final_y0.png) | [Comparison](densify/final_y0_comparison.jpg) |
| Y1 | [Frame](densify/final_y1.png) | [Comparison](densify/final_y1_comparison.jpg) |
| Y2 | [Frame](densify/final_y2.png) | [Comparison](densify/final_y2_comparison.jpg) |
| Decay | [Frame](densify/final_decay.png) | [Comparison](densify/final_decay_comparison.jpg) |
| Northwest | [Frame](densify/final_nw.png) | [Comparison](densify/final_nw_comparison.jpg) |
| Southeast | [Frame](densify/final_se.png) | [Comparison](densify/final_se_comparison.jpg) |

The Y0 look-dev building, roof, ground and prop rows match Round 8 at all 3,422,800 pixels through y = 994. The full-frame comparison has 4,847 differing pixels, confined to the animated character row from y = 1079. The District retains its wider avenues, fixed house facings and open centre. [Y0 preservation frame](final_look0.png) · [Y1 look-dev](final_look1.png) · [Y2 look-dev](r8_look2.png)

The fixed District ground patch gives the same luma SD and high-frequency SD as Round 1 in every default-stage comparison. Y0 and Y1 both measure 5.30 / 3.96, and Y2 measures 9.35 / 8.53. The old fresh-page lower bounds were 6.00 / 5.44. The edge captures place different scenery in that screen rectangle. [Frame measurements](densify/final_frame_metrics.log)

### Kit, door and movement checks

All 36 GLBs passed the kit audit, including embedded drawing checks. The linen, madder and indigo meshes contain 528, 564 and 524 triangles respectively. The stocked counter contains 637. Source changes are in the slate wash and ink in `scripts/style/ink.gd`, the market dressing in `scripts/game/district.gd`, and `kit_textures.py`, `kit_buildings.py`, `kit_props.py` and `kit_review.py` under `tools/blender/`. Rebuilt assets comprise the clay drawing, the inn, the three awnings and the new stocked counter with its imported drawings. [Kit audit](densify/final_audit.log)

The transformed bounds of all 72 display pieces reach at most 2.198 m from the wall segment, including distance around the gable ends. A four-neighbour search on a .25 m grid with .25 m clearance connected all 18 doors to the square in both years. Both dressing-disabled controls reached 18 as well. The combined SHA-256 of the blocker transforms and extents and both obstacle grids was `e74e76f25b12af8fc2456337d91d27ffff4f62ed8e6597e8203b26570edc006b` in all four runs, identical to Round 1. [Y0](densify/final_doors0.log) · [Y2](densify/final_doors2.log) · [Y0 control](densify/final_control0.log) · [Y2 control](densify/final_control2.log)


Both graphical bot runs used god mode, 250 starting followers and 94 seconds of simulated play. The probe kept the candle lit and resumed physics after a victory pause. Travel sums one-second lead positions. The townsfolk count uses distinct actors observed moving, and the last column uses outdoor follower velocities at the final sample.

| Stage | Seconds | Lead travel | Moving townsfolk | Moving outdoor followers |
|---|---:|---:|---:|---:|
| [Y0](densify/final_smoke0.log) | 94 | 314.2 m | 82 | 267/267 |
| [Y2](densify/final_smoke2.log) | 94 | 278.7 m | 85 | 243/243 |

### Performance

Godot 4.6.3 Forward+, RTX 3070, 3440 × 1440. Three interleaved nine-second runs per case use the median of the run medians. FPS and GPU time both meet the 10% regression limit in all four cases. The run-median links open the raw FPS and viewport GPU samples.

| Stage | Followers | Run FPS medians | Round 8 → final FPS | Change | Round 8 → final GPU ms | Change |
|---|---:|---|---|---:|---|---:|
| Y0 | 1 | [389.5](densify/final_perf_2_0_1.log), [372](densify/final_perf_3_0_1.log), [395](densify/final_perf_4_0_1.log) | 330 → 389.5 | +18.0% | 1.636 → 1.657 | +1.3% |
| Y0 | 1,500 | [180](densify/final_perf_2_0_1500.log), [164.5](densify/final_perf_3_0_1500.log), [179](densify/final_perf_4_0_1500.log) | 133 → 179 | +34.6% | 1.828 → 1.827 | -0.1% |
| Y2 | 1 | [386.5](densify/final_perf_2_2_1.log), [396.5](densify/final_perf_3_2_1.log), [391.5](densify/final_perf_4_2_1.log) | 323 → 391.5 | +21.2% | 1.797 → 1.808 | +0.6% |
| Y2 | 1,500 | [178](densify/final_perf_2_2_1500.log), [165](densify/final_perf_3_2_1500.log), [169](densify/final_perf_4_2_1500.log) | 135.5 → 169 | +24.7% | 2.156 → 2.053 | -4.8% |

At 1,500 followers in Y0, one run measured 2.173 ms GPU against 1.825 and 1.827 ms in the other two. The three-run median met the budget.

The graphical logs contain the previously observed Windows root-certificate and shader-cache errors. The headless probes also logged HUD keyboard queries, and the editor could not write its user settings and help cache during import. The gameplay renders loaded the rebuilt assets and the kit audit verified their embedded drawings.
