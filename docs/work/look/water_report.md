# Ink water in the Market Square

![Gameplay-scale well and trough beside E06b](water_pair_1x.png)

The shaft uses a warm near-black wash, a dark inner rim and fine, broken grey-blue arcs. The bucket interrupts the swirl. The trough has a slate-blue centre, shaded inside edges and a mixture of pale and dark lengthwise dashes. The water follows the original cap and trough height. A submerged liner preserves the bounds Godot uses to pack the well's timber vertices.

The native gameplay crop is on the left. Only the E06b crop was resized for comparison. The enlargement doubles the same pixels. [2x comparison](water_pair_2x.png)

## Motion and ageing

![Six successive water poses](water_motion.png)

The strip samples one District run five render frames apart at a fixed 60 FPS. Its labels give elapsed time from the first drawing. The shaft rotates slowly, the trough lines drift along U, and ambient rings expand and fade on both surfaces at 12 poses per second. Rings use a shared pool of transparent horizontal quads. Their placement is ambient.

The opaque material prefix `Water_` selects the procedural drawing. `Water_INK` selects the round shaft and `Water_BLUE` selects shallow water. UV0 covers the entire pool. Decay mixes in green-brown pigment, raises the threshold for a visible dash and dulls its ink. Deep pools also take floating blotches from the district-wide plague stain. [Model contract](../../dev/ink_model_contract.md)

| District capture | Native frame |
|---|---|
| Year 0 | [3440 x 1440](water_y0.png) |
| Year 2 | [3440 x 1440](water_y2.png) |
| Year 0, full Decay | [3440 x 1440](water_decay.png) |

## Year 0 pixel comparison

All 4,738,214 pixels outside the water and moving-object masks match the densify Year 0 frame exactly in RGB. Of 45,147 changed pixels, 12,602 fall on the water and its screen-space edge, and 32,545 fall in regions containing animated townsfolk, rats, rotating pickups or their shadows. The native difference plate colours changed water pixels blue and moving-object pixels amber.

The comparison used the original gameplay camera, a fixed 60 FPS simulation, the normal three-second capture delay and fresh in-memory round progress with seed 86603. A diagnostic render identified the visible water material. Its mask extends two pixels around the visible water to include antialiased and inked boundaries. Moving objects and their shadows used rectangular bounds inspected against both captures. [Native difference plate](water_y0_diff.png) · [Densify reference](densify/final_y0.png)

## Performance

Godot 4.6.3, Forward+, RTX 3070, 3440 x 1440. Three interleaved nine-second runs per case used the District FPS counter and the main viewport GPU timer. Each run value is the median of its two-second reports. Each case value is the median of its three runs. The user's game was running during the benchmark. Benchmark scenes loaded the current run progression, which also varied during the playtest. The 5% regression target was missed under contention in all four cases. Opus will repeat the comparison after the playtest. [Final densify medians](densify_report.md#performance)

| Year | Followers | Run 1 FPS / GPU ms | Run 2 FPS / GPU ms | Run 3 FPS / GPU ms | Median FPS / GPU ms | Densify FPS / GPU ms | Change FPS / GPU time |
|---|---:|---:|---:|---:|---:|---:|---:|
| Y0 | 1 | 213.5 / 2.024 | 212.5 / 2.050 | 228.5 / 2.017 | 213.5 / 2.024 | 389.5 / 1.657 | -45.2% / +22.2% |
| Y0 | 1,500 | 124 / 2.011 | 116 / 4.212 | 113.5 / 5.027 | 116 / 4.212 | 179 / 1.827 | -35.2% / +130.5% |
| Y2 | 1 | 219 / 2.261 | 208 / 4.620 | 203.5 / 4.510 | 208 / 4.510 | 391.5 / 1.808 | -46.9% / +149.4% |
| Y2 | 1,500 | 106.5 / 4.050 | 128 / 2.409 | 112.5 / 5.223 | 112.5 / 4.050 | 169 / 2.053 | -33.4% / +97.2% |

## Remaining differences

E06b draws finer, more tapered marks, with small returning curls at the ends of the trough. The game draws waves in one lengthwise field. Its shaft arcs still share a clearer centre than the sheet's arcs, and the timber crossbar covers more of the upper water. E04's river uses longer dark strokes than either small pool.
