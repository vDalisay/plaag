# Lane B, second performance round

15 December 2026 · gods-perfb · gods-perf2b from `2bd408a5` · uncommitted

## Result for Opus

Keep B0 instrumentation, B1 streaming, the preconverted building meshes and the empty WorldOverlay guard. I rejected the wind and scatter batches. The wind version changed pixels. The scatter version saved draws and cost more GPU time. No C++, settings, art, timing of hits, Crowd order, RNG policy or resident AI changes. Nothing needs drawing.

| Median p95 / p99 in ms | B0 measured start | Handover | Handover p95 / p99 range widths |
|---|---:|---:|---:|
| Street 1 | 10.12 / 17.57 | 8.47 / 10.42 | 0.42 / 0.40 |
| Street 2 | 11.17 / 18.05 | 9.08 / 10.61 | 0.47 / 1.84 |
| Late 1 | 14.19 / 18.10 | 14.09 / 17.50 | 3.09 / 6.64 |
| Late 2 | 19.41 / 22.91 | 18.43 / 21.21 | 3.66 / 6.90 |

The Late 2 process interval on the worst 1% shrank by 55%. The overall 50% frame-time goal and Late 8/11 ms targets remain open. After merging, check StreetArms, physics callbacks and the remaining synchronous nav joins. Check cold load and memory on the lowest supported machine. All 12 timed laps matched the four reference signatures. Nine headless routes and an unpinned rendered run passed. The export runner reported a certificate error even though it wrote a working pack. Full-frame image equality remains unproven in a region that also varies in repeat captures.

**Commit grouping.** Use B0 for counters, the phase probe and optional capture. Use B1 for chunk scheduling, teardown, worker, footprint query, kit material retention, the WideStreet count cap and reuse when already inked. Use B2 for the remaining overlay hunks, `_kit_draws`, `kit_draw_mesh`, the building additions to `_keep_inks`, and the matching base lookup and comparisons in WideStreet. Files overlap, so stage by hunk. Include this document with B2. Leave the generated Elite UID to its owning lane.

## Reproduction and untouched reference

Windows, Godot 4.6.3, Vulkan Forward+, RTX 3070, 1920×1080. From this worktree use `pwsh -NoProfile -File docs/work/gods/perf/perf_run.ps1 pack`, then replace `pack` with `laps_street_fixed` and `laps_late_fixed` alternately. Hidden desktop, isolated app data, Dummy audio, 600 s lock limit. Seed 43, 45 m view, 1440 rendered frames and 600 physics ticks per lap. The driver refills 440 Crowd and 100 or 660 followers before input, turns four times and uses the existing 20 Perks, Rat Wheel and Surge on Late. Elapsed times use the wall clock. Logs below are `builds/test-runs/20261215-<id>/endless/godot.log` or `release_pack/godot.log` for exports.

The untouched pack was `085055-47640-9b75537d`. The export editor reported `ERROR: Failed to read the root certificate store.` so the runner flagged the export FAIL. Savepack completed and the staged release template, PCK and DLL ran. I temporarily appended Git’s CA bundle to each isolated packed scene override and restored its bytes after use. Old pack binaries and shader caches are disposable. The logs are retained. The export generated `scripts/modes/endless/elites/playground_elites.gd.uid` in the reserved lane. Leave it out of these commits.

One run each before touching source. Both match the audit’s signatures, with zero missed populations. These are the required single reference samples. Frame p95 and p99 below are in ms.

| Preset | Run (s including lock) | L1 p95 / p99 | L2 p95 / p99 | L1 / L2 signatures |
|---|---|---|---|---|
| Street | 085316-7324-7d9e094f (84.95) | 12.33 / 22.54 | 15.12 / 23.92 | 2577598181 / 2763012653 |
| Late | 085442-35668-c5a4a1a6 (115.22) | 16.84 / 22.15 | 21.07 / 27.35 | 2154779250 / 2938553636 |

```text
LAP_TOP lap=1 rank=1 index=1175 tick=false frame=40.09 callbacks=0.00 process=34.81 draw=4.96
LAP_TOP lap=2 rank=1 index=1175 tick=false frame=89.42 callbacks=0.00 process=84.67 draw=4.40
LAP_TOP lap=1 rank=1 index=184 tick=true frame=47.85 callbacks=5.32 process=37.29 draw=4.46
LAP_TOP lap=2 rank=1 index=148 tick=true frame=53.55 callbacks=10.76 process=37.58 draw=4.29
```

## B0 · Process attribution

Group `tests/rites_flow.gd`, `scripts/town/chunk_round.gd`, `scripts/modes/endless/{wide_street,plates,print_budget}.gd`, `scripts/style/ink_style.gd`, `scripts/vfx/vfx.gd` and `scripts/ui/world_overlay.gd` timing hunks. No live scheduling changes in B0. Time reads for the new counters are gated by `PerfCounters.on`. The existing lap node runs last at priority 1000000. Queue its deferred marker there so it follows jobs requested by process callbacks. A marker queued at process_frame can precede them. The last interval includes nested deferred calls, timers, tweens, deletion and server sync. It cannot isolate a driver stall. The p99 cutoff now matches LAP_PHASE including ties (previously 15 printed of 16). LAP_TOP prints raw *_count values, LAP_COUNTERS reports means in ms or thousands. LAP_PEAK gives frames with a key and the maximum in µs or raw counts.

Stage and kind timers are included in chunk_step, itself inside stream. Printing includes Foundry. A lap-only pair brackets StreetArms in scene order. arms_body is its existing timer when ticks advances and arms_front is the residual including indexing, early returns, preparation and dispatch. Only Lane A can time the exact _index call. Components can overlap. Sum only the three process windows. The optional `--lap-census` diagnostic walks the tree halfway through lap 2 and saves lossless post-draw PNGs on both laps. Omit those runs from speed comparisons. Counts are visible-in-tree surface candidates before frustum and render pass decisions.

First probe export `085742-44392-a7cb1846`, run `085752-27488-1e6246a1`, failed to parse a moved super call and timed out. Restored the override and moved the probe to the streaming caller.

Corrected pack `090443-46928-edf23043`. Three alternating pairs in order (Street then Late), with a separate diagnostic between pairs 1 and 2. Each row gives the median of three and the range width (max minus min). S = Street, L = Late. Process and nav are conditional means on the 16 worst frames per lap, CPU and GPU are render p95. Draws and primitives are the end samples. All times in ms. Suffixes identify logs uniquely.

```text
S1 66af4ce2,e7d36f25,1704b1e9 2577598181 p95=10.12 (2.44) p99=17.57 (2.2) process=18.077 (3.869) nav=10.975 (2.023) cpu=2.29 (0.8) gpu=2.29 (0.2) draws=1515 (0) prims=1191772 (0)
S2 66af4ce2,e7d36f25,1704b1e9 2763012653 p95=11.17 (1.17) p99=18.05 (1.23) process=19.409 (1.26) nav=13.513 (0.998) cpu=2.5 (0.51) gpu=2.35 (0) draws=1656 (0) prims=1211383 (0)
L1 6a35e566,24c6145d,be56c652 2154779250 p95=14.19 (0.39) p99=18.1 (0.55) process=14.153 (0.543) nav=6.621 (0.028) cpu=2.24 (0.13) gpu=3.68 (0.02) draws=2067 (0) prims=2728768 (0)
L2 6a35e566,24c6145d,be56c652 2938553636 p95=19.41 (0.6) p99=22.91 (2.57) process=18.201 (0.643) nav=9.607 (0.925) cpu=2.67 (0.36) gpu=3.95 (0.01) draws=2188 (0) prims=2702013 (0)
```

The first pair confirms joins on 13 and 16 of Street’s tail frames and 9 and 12 of Late’s. On Late 2, five nav joins overlap 8–10 ms WideStreet joins, all granary or chapel. Only one of those 16 frames retired a chunk. A second spike outside the audit’s named stages was riverside furnishing, 20.99 ms on Street frame 151 and 20.03 ms on Late frame 157. The first canal builds stone and water caches including per-vertex distance to the banks. This layout is absent from the initial wards. A single residual spike on Street 1 frame 742 has 9.54 ms in callbacks with no large named timer. Other late spikes include the synchronous arms body. They remain with Lane A.

First pair, same frames in descending frame cost. Dashes mean no call. Columns after frame are process, nav, wide join, arms body, chunk step, ink flush, deferred, delete/sync in ms and retire count. The raw LAP_TOP rows include the stage/kind tags.

```text
66af4ce2
l  idx frame  proc   nav  wide  arms stage  ink  def sync r
1 1058 40.55 35.07 18.91 11.55  0.00  0.81 0.20 0.58 0.07 -
1 1088 36.80 28.25 20.90  1.31  0.00  1.08 0.34 0.75 0.11 -
1 1175 35.76 31.97 16.12 11.19  0.00  0.62 0.25 0.73 0.09 -
1  188 31.57 24.15 10.78  9.70  0.00  0.77 0.18 0.54 0.08 -
1 1103 28.26 23.48 17.61  0.80  0.00  0.72 0.14 0.60 0.07 -
1 1073 26.89 21.99 16.37  0.45  0.00  1.01 0.22 0.66 0.10 -
1 1130 26.77 22.51 16.18  1.09  0.00  0.95 0.21 0.58 0.09 -
1  151 26.46 23.02     -     -  0.00 20.99 0.32 0.56 0.07 -
1 1145 25.92 21.03 15.85  0.39  0.00  0.69 0.16 0.48 0.08 -
1  440 25.41 18.44 13.65  0.80  0.00  0.73 0.14 0.45 0.07 -
1 1116 24.44 20.84 17.12     -  0.00     - 0.03 0.30 0.23 -
1 1190 24.36 19.85 15.06  0.67  0.00  0.70 0.12 0.37 0.07 -
1 1160 24.27 18.06 13.79  0.33  0.00  0.61 0.14 0.40 0.07 -
1  425 23.12 18.23 13.74  0.33  0.00  0.81 0.16 0.47 0.06 -
1 1066 21.58  7.99     -     -  0.00  3.33 0.57 2.95 0.12 -
1  742 18.69 10.56     -     -  0.00     -    - 0.99 0.03 -
2  188 38.76 31.40 17.12  9.97  0.00  0.63 0.17 0.48 0.07 -
2 1175 36.47 32.48 18.44  8.28  0.00  0.47 0.16 1.73 0.46 -
2  158 30.99 25.19 19.30  0.50  0.00  1.13 0.21 0.62 0.09 -
2  914 28.54 24.70 12.33  8.92  0.00  0.66 0.14 0.43 0.07 -
2 1160 23.13 17.09 13.20  0.31  0.00  0.43 0.14 0.50 0.07 -
2   84 23.00 17.91 15.20     -  0.00     -    - 0.29 0.08 -
2  440 22.59 17.05 13.25  0.66  0.00  0.56 0.12 0.35 0.04 -
2  959 22.53 19.41 13.98  0.65  0.00  0.47 0.12 2.12 0.05 -
2  944 22.45 16.96 13.21  0.64  0.00  0.62 0.13 0.35 0.04 -
2  470 21.43 18.36 14.40  0.38  0.00  0.55 0.13 0.41 0.05 -
2  173 21.38 17.91 13.76  0.33  0.00  0.58 0.16 0.46 0.07 -
2  453 20.32 17.46 14.34  0.29  0.00  0.45 0.11 0.34 0.04 -
2  710 20.21 13.82 11.45     -  0.00     -    - 0.33 0.07 -
2  929 19.82 16.45 13.12  0.28  0.00  0.51 0.13 0.37 0.05 -
2 1130 19.15 15.96 11.98  0.65  0.00  0.48 0.11 0.41 0.06 -
2 1145 19.15 16.22 12.67  0.33  0.00  0.51 0.12 0.40 0.06 -

6a35e566
l  idx frame  proc   nav  wide  arms stage  ink  def sync r
1  184 38.28 28.06 10.07  9.29  3.84  0.54 0.25 2.15 0.13 -
1 1178 29.50 17.83 13.52  0.53  0.08  0.61 0.11 0.68 0.08 -
1 1167 28.69 24.91 13.05  8.16  0.07  0.55 0.14 0.64 0.06 -
1 1156 27.76 17.96 13.06  0.31  0.45  0.58 0.11 1.45 0.06 -
1  157 26.35 22.30     -     -  0.13 20.03 0.33 0.73 0.11 -
1  962 25.23  9.58     -     -  7.47     -    - 0.58 0.22 -
1  407 24.69 15.79 10.59  0.38  0.08  0.62 0.11 0.54 1.58 1
1  170 21.94  7.61     -     -  5.44  0.71 0.27 0.61 0.08 -
1  943 20.84  3.32     -     -  1.91     -    - 0.41 0.09 -
1 1394 20.53  7.58     -     -  6.10     - 0.22 0.64 0.07 -
1 1134 19.63 15.94 11.72  0.40  0.18  0.50 0.12 0.64 0.05 -
1 1145 19.53 16.08 12.07  0.28  0.67  0.50 0.13 0.59 0.05 -
1  387 19.26 15.60 11.69  0.18  0.09  0.50 0.14 0.56 0.25 -
1 1288 18.85  6.34     -     -  3.57     -    - 1.66 0.07 -
1  955 18.45  2.49     -     -  0.89     -    - 0.44 0.09 -
1  404 18.32 15.05 10.17     -  0.07  0.70 0.06 0.42 0.45 -
2  148 41.15 25.84 12.39  8.26  0.08  0.62 0.13 2.04 0.06 -
2  329 38.80 33.79 14.75  9.22  5.50  0.66 0.18 0.77 0.11 -
2  256 36.20 25.27 12.43  8.34  0.09  0.58 0.12 1.41 0.07 -
2  285 34.38 20.74 13.27  0.27  2.69  0.67 0.13 0.76 0.07 -
2 1281 32.18  4.26     -     -  0.09     -    - 0.63 0.09 -
2 1156 31.98 19.56 13.22  0.23  0.13  0.61 0.14 2.81 0.07 -
2 1167 31.80 26.70 13.10  9.07  0.12  0.70 0.16 0.77 0.10 -
2  307 31.42 16.67 12.61  0.24  0.12  0.66 0.12 0.62 0.07 -
2  866 30.82 16.91 12.68  0.41  0.07  0.56 0.12 0.72 0.06 -
2  398 29.45 16.37 12.41  0.38  0.10  0.57 0.11 0.61 0.08 -
2  407 28.89 17.12 13.11  0.20  0.06  0.51 0.12 0.73 0.19 -
2  846 28.64 23.81 11.57  8.32  0.16  0.46 0.13 0.79 0.07 -
2  376 26.95 15.90 11.33  0.17  0.10  0.58 0.12 1.54 0.06 -
2  261 26.44 10.06     -     -  4.36  1.36 0.26 0.91 1.96 1
2 1135 25.57  9.27     -     -  6.44     - 0.08 0.79 0.07 -
2  343 25.41  8.95     -     -  7.06     -    - 0.63 0.13 -
```

Diagnostic run `090805-40732-a71012b3`, Late. Reproduce via the runner with the packed fixed arguments plus `--lap-census`. The counters for wind and ground are before culling and count only original nodes, including ones hidden from the camera by distance. Use RITES_STREET for actual renderer totals.

```text
LAP_MESH category=other nodes/surfaces/shadow/next=[1446, 1748, 634, 80]
LAP_MESH category=colony nodes/surfaces/shadow/next=[4, 4, 0, 4]
LAP_MESH category=wind nodes/surfaces/shadow/next=[243, 814, 55, 0]
LAP_MESH category=ground nodes/surfaces/shadow/next=[80, 80, 0, 0]
LAP_MESH category=wide nodes/surfaces/shadow/next=[67, 255, 111, 0]
LAP_MESH category=arms nodes/surfaces/shadow/next=[6, 10, 8, 5]
LAP_MESH category=crowd nodes/surfaces/shadow/next=[30, 36, 23, 1]
```

## B1 · Streaming

Group the remaining B1 hunks of `scripts/town/{chunk_round,chunk,kit_builder}.gd`, `scripts/world/ground_scatter.gd` and `scripts/modes/endless/wide_street.gd`. No NavField, C++, attack, resident AI or settings edits. The kit and canal caches only reuse existing assets and builders.

* After stock, pinned streaming starts one speculative join of the immutable regions including the current chunk. The original dirty frame still reindexes and installs. Compare the rectangle and ordered region references before accepting it. Unloads or rebuilt walls invalidate a prediction. Wait for the worker and fall back to the original synchronous join if needed. No machine-dependent publication or skipped updates. The live game already has a single coalescing worker, and keeps that schedule. Web retains its synchronous path. Neither path postpones collision changes. Across every repeated pair, 17/19, 16/22, 12/14 and 25/33 publications respectively use the prepared result. The remaining unload or changed-field joins can still stall until Lane A. No change to the number of publications.
* On streaming Town houses, snapshot lot values, doors, bounds and footprint dictionaries at the last house. Compute scatter from the same private seed and original footprint predicate on WorkerThreadPool. Join at the original dressing stage and upload the full set together. Recompute if footprints changed. Exit drains the task. Loading, web and other Area layouts keep synchronous generation. This does not spread visible dressing across several frames. Across 12 laps the largest reported ground stage fell from 1.776 to 0.470 ms.
* Warm the actual canal end combinations during Town loading. Peak riverside furnishing across 12 laps fell from 20.990 to 2.703 ms. This moves work to cold load. Do not warm guessed yards or paving for all themes. The first true lot chooses cached paths from its doors and yard goods from frontage. Round trims lots by Colony size and reservations. Seeding those caches from a full fabricated street can change the look. The observed ground and scenery stages were under 1.8 ms on B0. Keep the existing lazy caches.
* Hold converted kit materials with their PackedScenes until clear_warm_kit. Leave procedural inks weak, water alone, and preserve the deferred pass for overrides and rigs. Peak InkStyle flush across the 12 laps was 0.602 then 0.442 ms. This is a small comparison inside the whole B1 change.
* Retire the unchanged gameplay subtree at the same time. In the deferred queue detach Town house visual roots and free one per light frame. Drain them on exit. Deleting a resident later would keep it valid to gameplay. Detach cost peaked at 0.124 ms. Across the 12 laps the median of peak delete/sync fell from 2.644 to 2.021 ms, median peak deferred from 3.170 to 2.782 ms. Neither interval is a pure deletion timer. Short-lived memory retention and a longer queue after large unloads are tradeoffs.
* WideStreet still drains setup. While streaming it admits up to two pending roots per light frame and live play keeps the previous time ceiling too. Unjoined roots render directly. The original mesh can be shared when all its surface materials already match, notably Yard. The median of lap maxima for wide_join fell from 9.305 to 6.416 ms. Remaining copies are expensive. B1 has one extra end draw on Late with unchanged primitive counts. The cap can extend the direct-draw period for new off-screen fittings.

### Rejected variants and controls

Trial pack `092043-1836-e007256c`, Street `092145-47452-4bc3fa2b`, Late `092403-47940-c2e76af2`, capture `092505-29160-0c39a238`. A strict single stage even near the camera changed Street to 2172347637 / 905670286 and Late to 987431187 / 4016229298. First image already differed on 81,802 pixels. Restored the deterministic second step for approaching streets and kept live catch-up. Also prevented speculative work starting on an already dirty frame after seeing two joins collide at index 404. No speed claim from the divergent runs. Initial headless quick `091805-36532-5df6ee12` and Town `091943-43396-ecf24b5e` passed despite this difference.

Corrected pack `092701-36588-52059fd6`, Street `092747-47700-89e92c6e`, Late `092827-34608-dfb4b533`, capture `093011-14572-530fda43`. All signatures matched. Removed the shared one-start PrintBudget trial. It bounded starts but peak printing still reached 3.910 ms on Late 1 compared with at most 2.567 ms throughout B0. On B0 the peak number of starts was only two on the first diagnostic Street run and one on its second lap, including an empty death poll. A single token can starve other producers, and SiteArt skips missing drawings. Preserve on-demand and original background behaviour. No claim from this single pair.

### B1 measurements

Pack `093141-44424-e791f7be`, three alternating pairs. Same conventions as B0.

```text
S1 a5dbb1ab,3d896329,9e867941 2577598181 p95=8.38 (0.84) p99=10.82 (0.61) process=5.106 (0.06) nav=1.224 (0.009) cpu=1.59 (0.36) gpu=2.29 (0.04) draws=1515 (0) prims=1191772 (0)
S2 a5dbb1ab,3d896329,9e867941 2763012653 p95=9.43 (0.4) p99=11.45 (0.13) process=7.437 (0.358) nav=4.246 (0.046) cpu=1.85 (0.19) gpu=2.35 (0.03) draws=1656 (0) prims=1211383 (0)
L1 6d3d2821,4a060a07,547d2bcd 2154779250 p95=14.09 (0.46) p99=17.2 (0.54) process=7.254 (1.475) nav=1.531 (0.079) cpu=2.29 (0.09) gpu=3.67 (0.02) draws=2068 (0) prims=2728768 (0)
L2 6d3d2821,4a060a07,547d2bcd 2938553636 p95=18.72 (0.59) p99=21.05 (0.44) process=7.674 (1.129) nav=1.59 (0.777) cpu=2.67 (0.19) gpu=3.95 (0.03) draws=2189 (0) prims=2702013 (0)
```

B1 captures Late `093302-36148-ee814ce7` and `093659-43116-13e297f6`, Street `093541-47052-b750f675`. Across builds Late first frames B0 to B1 differed on 14,429 RGB pixels in (814,326)–(1099,760) near the swarm. Repeating the very same B1 pack differed on 14,399 pixels in the same box. On Late lap 1 frames 720 and 744 the same-pack repeat differed on 29,423 and 30,813 pixels. This does not establish exact full-frame Late equality. The Street controls below test the proposed batches separately.

## B2 · Street draws and empty overlays

### Rejected wind trial and ground control

Trial pack `094618-41800-aace9df5`, Street captures with both `93e9c4ed`, ground only `e198b262` and wind only `1a18fe08`, preceding Town check `2dbda1bd`. B1 Street control `b750f675`. All three trial pairs kept the two Street signatures. Timing includes PNG readbacks and the census. Use these runs for visuals and draw counts only.

I tried registering leaf WindMesh nodes with their existing per-surface wind materials and cull margin, uploading their world transforms every frame, leaving fixed children alone. This took the mid-lap count from 272 to 77 individual wind nodes and 908 to 336 candidate surfaces. Actual draws at lap ends only fell from 1515 / 1656 to 1491 / 1636. The wind version fails the pixel gate. I dropped the whole change. In live play the original nodes, phase and world-space motion stay in effect.

I used Pillow ImageChops.difference on the 1920×1080 post-draw PNGs in RGB mode and counted pixels with any channel different. Boxes are half-open. The ground-only control showed variation confined to the swarm region. Even *outside* its entire difference box, the wind-only run changed 21–104 pixels on every one of twelve frames. This does not isolate a phase error from precision or draw order. It rules out claiming equality.

| Street lap 1 | Wind-only difference | Box | Outside ground-only difference box |
|---|---:|---|---:|
| Initial 0 | 16,076 | 157,2–1890,1076 | 68 |
| Moving 720 | 25,529 | 189,140–1742,1079 | 44 |
| Moving 744 | 26,759 | 192,140–1749,1069 | 48 |

Grouping by source mesh and material identity alone did nothing for actual Street draws (1515 / 1656) and added 12,480 submitted primitives per end sample. GroundScatter fixes the mesh and wash for each kind, but Props owns separate identical material resources in each chunk. WornSetts already shares its mesh and material. This first ground design is out.

### Second trial

Pack `095305-44164-9ed7817c`. With only the Colony hidden, `ad50ae25` original → `08bcba6a` combined reduced visible source candidates by 60, adding four batches. Actual end draws were 1503 → 1475 and 1644 → 1616. Broader batch bounds added 84,258 submitted primitives on each sample. A change to the Colony alone did not remove the capture variation. The two first frames still differed by 16,229 RGB pixels in (735,317)–(1178,721). I therefore isolated the four types in the real lap to test the graphics change directly.

The first B2 trial also logged repeat duplicates of imported warehouse and gabled house roofs and timbers after their batches had been pruned. In `wide_street.gd` I tried keeping a single baked mesh per imported building mesh until round exit. Only identical full keys can reuse one (resource, shadow setting, layers and every converted surface material). Every instance keeps its existing transform, order and visibility logic. This trades bounded round memory for avoiding another mesh readback and copy in live as well as pinned play. On the second trial Street lap 2 wide_join peaks were 0.344 / 0.569 ms with no copies recorded. Cold first use still costs several ms.

### Overlay

In `scripts/ui/world_overlay.gd` skip a camera or 12 Hz invalidation only after the previous draw cleared the canvas and the current inputs are still empty. Keep the world anchors updating whenever any number, flight, vignette, boss, siege, Piper lane, edge mark, Hide or Raid prompt can be drawn. Direct additions and removals can still request a redraw between samples. This is intentionally conservative about off-screen actors. Future overlay elements must join this predicate. There is no 0.5 px deadband in `chain_marks.gd`. The current crown consumes an unrounded position in draw_set_transform, including a separate count. Suppressing a fractional move would change placement. No `project.godot`, MSAA, shader, art, gameplay or B3/B4 changes.

### Four scatter types · reverted after measurement

The second `scripts/modes/endless/wide_street.gd` trial collected the fixed stone, tuft, cart rut and WornSetts draws. I grouped them by mesh and kind and concatenated their original 12-float world transforms without a matrix round trip. All have identity parents, no shadows, no instance colour, no custom data and a fixed material per shape. The material comes from GroundScatter’s shared shape table or StreetGround’s static sett material. Different meshes stay separate. If the art gains per-lot overrides, revisit this key. Refresh on arrival, removal and visibility changes only. During play the close view releases to the original per-chunk nodes. Straw, scraps and all wind props keep their original paths. Upload work is on the main thread. The cost is extra memory for active combined buffers and more geometry surviving frustum culling.

For the pixel proof I used diagnostic pack `095714-40816-3d5270b5`. Rendered the actual 45 m Street lap, original `94a6b942` vs grouped `77125c37`. On the sampled pre-draw frames I selected only instances of these four kinds and their replacements on camera layer 19, with the canvas masked out. Both runs warned about 2D MSAA without 2D content, as expected. No MSAA setting was changed. The temporary switches, layer selection and visibility overrides are removed from the code. The PNG files remain in the two run folders.

* Both laps at frames 0, 360, 720, 744, 780 and 1190 each had **0 different RGB pixels, maximum channel error 0** (24,883,200 pixels compared). These are two-colour coverage images. The first lap initial, 720 and 744 captures have 40,276, 92,373 and 92,954 non-background pixels. This proves projected geometry on those frames. The material argument above and full-scene control are separate evidence for shading.
* Both run logs show 32 draws and 234,962 primitives before, 4 and 319,220 after, at both lap ends. Most captures saw four grouped sources. At lap 1 frame 1190 three originals were also present while the ward was joining. Both signatures match, with no population misses. Do not compare elapsed time on these diagnostic runs.

### B2 with ground batching · three alternating pairs

Pack `100714-46064-5598c453`, with the per-round copy cache and overlay guard. Export reported the same root certificate error and completed savepack. Same conventions as B0. All six fixed runs passed. The third Street sample has a slow CPU tail, including a 19.36 ms nav fallback on lap 1 frame 1116. I kept it in the spread.

```text
S1 6ab7c597,a75a1e99,33a810b4 2577598181 p95=8.55 (1.98) p99=10.96 (4.67) process=5.497 (1.796) nav=1.211 (0.011) cpu=1.61 (1.08) gpu=2.38 (0.02) draws=1487 (0) prims=1276030 (0)
S2 6ab7c597,a75a1e99,33a810b4 2763012653 p95=9.01 (3.89) p99=10.73 (5.93) process=6.894 (1.311) nav=3.95 (2.441) cpu=1.72 (1.46) gpu=2.43 (0.01) draws=1628 (0) prims=1295641 (0)
L1 506ee1f6,ff49b1cf,d528ac37 2154779250 p95=14.28 (0.3) p99=17.51 (0.97) process=6.656 (1.523) nav=1.292 (0.029) cpu=2.42 (0.15) gpu=3.83 (0) draws=2044 (0) prims=2845792 (0)
L2 506ee1f6,ff49b1cf,d528ac37 2938553636 p95=18.56 (0.38) p99=21.19 (0.95) process=6.708 (1.326) nav=0.757 (0.782) cpu=2.78 (0.17) gpu=4.1 (0.06) draws=2160 (0) prims=2714629 (0)
```

The gain in draws is real. The cost in GPU p95 repeats across all presets and laps, including both Late laps at 3.83 / 4.10 ms compared with B1’s 3.67 / 3.95. Late render CPU medians were also higher, and neither Late p99 improved. Combined upload reached 1.257 ms. The GPU penalty tracks the increased geometry. No attempt to crop to a guessed camera margin, which could miss a fast pan. **Reverted the street-wide scatter batches**. The worker placement stays, with the original per-chunk culling and draw buffers in both live and pinned play.

Unpinned `laps_late_live` integration run `773cb374` with that trial passed `RITES_FLOW checks=5 failed=0`, p95/p99 16.85/21.73 and 20.33/33.71, 1148 and 989 frames. Population and input timing are variable. This is a functional check only. These nine isolated headless runs also passed before the reversion.

### Trial checks

All checks ran serially through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with isolated user data and lock wait 600 s. Use `-Check run_checks` or `-Check endless -Arguments @('--endless-check','--seed=43', ...)` with the extra arguments below. Durations include contention for the shared lock. Run_checks keeps its log under `run_checks` instead of `endless`.

| Run | Route or extra arguments | Result line | Runner s |
|---|---|---|---:|
| b053b879 | run_checks | `CHECKS_QUICK checks=138 failures=0 elapsed_ms=595` | 94.90 |
| 71a25fa4 | Endless | `ENDLESS_FLOW checks=357 failed=0` | 36.28 |
| 04039f2d | --boss-review | `BOSS_REVIEW checks=126 failed=0` | 31.64 |
| 9cd601b9 | --town-check | `TOWN_FLOW checks=28 failed=0` | 52.29 |
| 8133cdd7 | --first-night=0 --first-night-check | `FIRST_NIGHT_CHECK checks=61 failed=0` | 55.38 |
| d2873971 | --rites-check --trade-check | `RITES_FLOW checks=14 failed=0` | 47.79 |
| 44051ce2 | --glutton-check | `ENDLESS_GLUTTON checks=10 failed=0` | 28.23 |
| af427616 | --surge-check | `SURGE_POINT checks=4 failed=0` | 22.70 |
| ecd9cc2e | --areas-check --area=countryside | `ENDLESS_AREAS checks=54 failed=0` | 72.35 |


### Building draws retained for handover

The per-round cache removed repeat copies from the second lap but left up to 9.420 ms of `wide_copy` on first visits. I extended the B1 kit walk in `scripts/town/chunk_round.gd` to prepare multi-surface meshes of the six imported buildings with the same converted materials while loading the kit. `scripts/modes/endless/wide_street.gd` uses that base, checks each active surface and makes a private duplicate only when the active materials differ. Single-surface parts still get their original override. No source mesh is mutated. The base is retained until clear_warm_kit alongside its source. Live pays extra startup time and bounded memory for the imported copies. It avoids doing those mesh copies on the first arrival as well as after the final instance unloads. This replaces the per-round cache.

## Handover build · three alternating pairs

Final export `102749-38156-968a8e1f` (31.78 s) had exactly the certificate-store error above, exit 1. Its log ends in `[ DONE ] savepack`. The PCK is 96,356,740 bytes. These are fresh packed runs from that export. Same median (range width) convention and tags as B0. All six timed runs passed, Street `RITES_FLOW checks=9 failed=0` and Late `RITES_FLOW checks=10 failed=0` on each pair. Exactly 1440 frames, 600 ticks and zero population misses on all 12 laps. All four simulation signatures match the untouched game and audit in all three pairs.

```text
S1 a21b0f93,ac14cd9f,59997bae 2577598181 p95=8.47 (0.42) p99=10.42 (0.4) process=4.98 (0.528) nav=1.241 (0.454) cpu=1.63 (0.11) gpu=2.28 (0.03) draws=1515 (0) prims=1191772 (0)
S2 a21b0f93,ac14cd9f,59997bae 2763012653 p95=9.08 (0.47) p99=10.61 (1.84) process=7.092 (1.571) nav=4.418 (1.595) cpu=1.76 (0.33) gpu=2.35 (0.05) draws=1656 (0) prims=1211383 (0)
L1 624b244e,2487e994,141526bc 2154779250 p95=14.09 (3.09) p99=17.5 (6.64) process=7.201 (0.29) nav=1.299 (0.398) cpu=2.3 (1.39) gpu=3.67 (0.11) draws=2067 (0) prims=2728768 (0)
L2 624b244e,2487e994,141526bc 2938553636 p95=18.43 (3.66) p99=21.21 (6.9) process=8.247 (4.394) nav=1.626 (1.677) cpu=2.75 (1.41) gpu=3.97 (0.12) draws=2187 (0) prims=2702013 (0)
```

| Pair | Street run and runner s | Late run and runner s | Street L1, L2 p95 / p99 | Late L1, L2 p95 / p99 |
|---|---|---|---|---|
| 1 | a21b0f93 · 47.59 | 624b244e · 100.12 | 8.77 / 10.50, 9.08 / 10.43 | 17.13 / 23.65, 22.05 / 27.82 |
| 2 | ac14cd9f · 204.62 | 2487e994 · 113.06 | 8.47 / 10.42, 9.52 / 12.27 | 14.09 / 17.50, 18.43 / 20.92 |
| 3 | 59997bae · 47.58 | 141526bc · 59.16 | 8.35 / 10.10, 9.05 / 10.61 | 14.04 / 17.01, 18.39 / 21.21 |

**Interpretation.** On the same measured tree, B0 → final cut worst-one-percent mean process on Late 2 from 18.201 to 8.247 ms (55%). Whole-frame p95 fell from 19.41 to 18.43 ms and p99 from 22.91 to 21.21 (5% and 7%). The first Late sample was slow across multiple phases. Its render CPU p95 was 4.15 ms vs 2.74 and 2.75 ms, so do not claim a precise small speedup. Compared with the earlier audit’s Late 2 medians of 20.30 and 24.43 ms these results are 9% and 13% lower. Neither a 50% whole-frame cut nor Late’s 8/11 ms targets are met. Street reaches the p99 goal on both medians, and misses p95 on both. The fixed lap is pinned. The live game already had an asynchronous NavField join. Expect less improvement there.

* No measured `wide_copy` in any of the twelve laps. Median lap maximum `wide_join` fell from B0’s 9.305 to 0.347 ms, maximum 0.553. The final primitive totals match B0, end draws are equal except for one fewer on Late 2. There is no general draw-call win. The overlay never reported an empty skip on either fixed route. This is a conservative guard for quiet live frames with no proven lap gain.
* Max riverside furnishing 3.621 ms, ground 0.571 ms, InkStyle 0.585 ms, printing 2.691 ms, detach 0.141 ms, delete/sync 2.535 ms. No clear separate win from the small InkStyle timer. Material reuse also supplies the preconverted kit surfaces. The extra load cost has not been measured in isolation.
* The remaining tails are split. On Late 2 of `141526bc`, 14/16 have a physics step, callbacks average 8.806 ms, arms body 3.902, nav join 1.623 and WideStreet join 0.015. On `624b244e` index 710 the arms body alone costs 11.60 ms. Lane A should recheck those after the native work. On Street 2 of `a21b0f93` frame 84 was still 15.41 ms in nav. Late 1 of `141526bc` had 10.68 ms there on frame 407. Unpredicted region changes still require immediate service. No hit, event or simulation publication was moved to cover these costs.

## Final verification

The same nine routes on the final files. Runner times include lock wait.

| Run | Route or extra arguments | Result line | Runner s |
|---|---|---|---:|
| d5751930 | run_checks | `CHECKS_QUICK checks=138 failures=0 elapsed_ms=428` | 79.63 |
| 8cac1486 | Endless | `ENDLESS_FLOW checks=357 failed=0` | 50.91 |
| 933515cf | --boss-review | `BOSS_REVIEW checks=126 failed=0` | 77.05 |
| 51a17606 | --town-check | `TOWN_FLOW checks=28 failed=0` | 62.67 |
| dadd112e | --first-night=0 --first-night-check | `FIRST_NIGHT_CHECK checks=61 failed=0` | 102.60 |
| 40ee5389 | --rites-check --trade-check | `RITES_FLOW checks=14 failed=0` | 62.37 |
| 54b0e99d | --glutton-check | `ENDLESS_GLUTTON checks=10 failed=0` | 49.31 |
| 1272fec2 | --surge-check | `SURGE_POINT checks=4 failed=0` | 74.90 |
| a0c0554f | --areas-check --area=countryside | `ENDLESS_AREAS checks=54 failed=0` | 38.73 |


### Live play and final rendering

The unpinned release check was `laps_late_live` run `103809-23108-26f3f93c`, 101.34 s including lock. `LAP_BUILD` reported `pinned=false`. Both 10 s street passes completed with Rat Wheel, 660 followers, camera travel and ongoing combat. They covered 49.3 and 45.7 m. Stream p95 was 0.16 / 0.19 ms. Frame p95/p99 was 14.57/19.15 and 14.32/18.94 ms. This route samples variable populations, so it checks live operation without establishing a speed delta.

```text
RITES_STREET rites=true lap=1 frames=1323 wall_ms=10002.22 fps=132.27 p95_ms=14.57 followers=660 crowd=174 visible_mean=351.6 metres=49.3 sites=3 primitives=2650711 draws=1936
RITES_STREET rites=true lap=2 frames=1152 wall_ms=10000.93 fps=115.19 p95_ms=14.32 followers=660 crowd=289 visible_mean=328.3 metres=45.7 sites=3 primitives=2590098 draws=2012
RITES_FLOW checks=5 failed=0
```

Packed Late census `103951-38768-6e542947`, 62.20 s including lock. Both signatures matched, `RITES_FLOW checks=10 failed=0`. The seven category counts exactly match the B0 census above. The original ground and wind rendering paths are present. For the final full-frame comparison against B0 `a71012b3`, the initial, 720 and 744 images on lap 1 differed on 13,701, 28,936 and 30,305 RGB pixels. Across all twelve frames there were **270,094 different pixels**. To bound the uncertainty I took the per-frame difference boxes of the two repeats of the same B1 pack (`ee814ce7`, `13e297f6`) and expanded each side by 16 pixels for moving edges. Outside those boxes **0 of 22,481,659 pixels differed** between B0 and final. Inside the boxes (2,401,541 pixels) this method cannot separate repeat variation from a regression. The comparison is evidence for the visible street outside the centre, with no claim of whole-frame identity.

`git diff --check` passed. The temporary root override is gone, the packed override is restored, and only the last EXE/PCK remain. All quoted PNGs and logs stay in the local test runs. No commits.

## Selected raw lines

Rank 1 of each lap and the lap 2 conditional means for that same run. The whole tails, p95 and all-frame groups remain in each log. The slower first Late run and the third one are both shown. Timing counters overlap, see B0.

### B0 · Street · `66af4ce2`

```text
LAP_TOP lap=1 rank=1 index=1058 tick=false frame=40.55 callbacks=0.00 process=35.07 draw=5.11 proc_nodes=34.43 stream=20.86 nav_join=18.91 wide_join=11.55 chunk_index=1.06 chunk_step=0.81 chunk_resident_granary=0.81 proc_deferred=0.58 ink_flush=0.20 vfx=0.14 overlay_draw=0.10 proc_delete_sync=0.07 printing=0.02 ink_count=12 overlay=0.01 arms_front=0.01 foundry=0.01 bodies=0.00 print_slot_count=1 arms_body=0.00
LAP_PROCESS_PHASE lap=2 group=p99 frames=16 mean_ms nodes=19.214 deferred=0.600 delete_sync=0.085
LAP_PHASE lap=2 group=p99 frames=16 ticks=4 mean_ms frame=24.369 driver=0.055 front=0.186 callbacks=0.656 native=0.022 flush=0.011 servers=0.018 process=19.899 draw=3.523
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k chunk_scenery_alley=0.000 chunk_stock_alley=0.000 chunk_wander_alley=0.000 chunk_resident_alley=0.035 chunk_furnish_alley=0.000 chunk_pave_alley=0.000 chunk_ground_alley=0.000 chunk_house_alley=0.000 chunk_house_square=0.000 chunk_scenery_riverside=0.000 chunk_stock_riverside=0.000 chunk_resident_chapel=0.030 chunk_wander_chapel=0.000 stream=15.735 ink_flush=0.121 ink_count=0.008 overlay=0.009 nav_join=14.234 chunk_index=0.886 schedule=0.000 retire_count=0.000 chunk_step=0.504 print_slot_count=0.001 vfx=0.137 wide_draw=0.000 wide_join=2.011 foundry=0.004 printing=0.012 bodies=0.005 chunk_scenery_chapel=0.000 chunk_house_chapel=0.000 chunk_pave_chapel=0.000 chunk_furnish_chapel=0.000 chunk_ground_chapel=0.000 chunk_stock_chapel=0.000 chunk_wander_market=0.000 chunk_resident_market=0.028 chunk_furnish_market=0.000 chunk_pave_market=0.000 chunk_ground_market=0.000 chunk_resident_merchant_row=0.133 chunk_house_market=0.000 chunk_pave_merchant_row=0.000 chunk_scenery_merchant_row=0.000 chunk_stock_merchant_row=0.000 chunk_ground_merchant_row=0.000 chunk_furnish_merchant_row=0.000 chunk_wander_merchant_row=0.000 chunk_wander_square=0.000 chunk_furnish_square=0.000 chunk_pave_square=0.000 chunk_ground_square=0.000 chunk_scenery_well=0.000 chunk_stock_well=0.000 chunk_resident_granary=0.081 chunk_stock_granary=0.000 chunk_wander_granary=0.000 chunk_pave_granary=0.000 chunk_ground_granary=0.000 chunk_wander_well=0.000 chunk_house_merchant_row=0.000 chunk_house_granary=0.000 chunk_stock_square=0.000 chunk_furnish_well=0.000 chunk_pave_well=0.000 chunk_scenery_market=0.000 chunk_ground_well=0.000 chunk_resident_square=0.032 chunk_resident_well=0.063 chunk_scenery_square=0.000 chunk_scenery_granary=0.000 chunk_house_riverside=0.000 chunk_house_well=0.000 chunk_wander_riverside=0.000 chunk_resident_riverside=0.103 chunk_ground_riverside=0.000 chunk_pave_riverside=0.000 chunk_stock_market=0.000 chunk_furnish_riverside=0.000 chunk_furnish_granary=0.000 overlay_draw=0.094 arms_front=0.005 arms_body=0.000 proc_delete_sync=0.085 proc_deferred=0.600 proc_nodes=19.214
LAP_TOP lap=2 rank=1 index=188 tick=true frame=38.76 callbacks=3.03 process=31.40 draw=3.82 proc_nodes=30.85 stream=18.78 nav_join=17.12 wide_join=9.97 chunk_index=0.94 chunk_step=0.63 chunk_resident_granary=0.63 proc_deferred=0.48 ink_flush=0.17 vfx=0.10 overlay_draw=0.08 proc_delete_sync=0.07 ink_count=12 printing=0.01 overlay=0.01 arms_front=0.01 foundry=0.01 bodies=0.00 arms_body=0.00
```

### B0 · Late · `6a35e566`

```text
LAP_TOP lap=1 rank=1 index=184 tick=true frame=38.28 callbacks=5.21 process=28.06 draw=4.26 proc_nodes=25.78 stream=11.19 nav_join=10.07 wide_join=9.29 arms_body=3.84 proc_deferred=2.15 chunk_step=0.54 chunk_resident_granary=0.54 chunk_index=0.53 overlay_draw=0.30 ink_flush=0.25 proc_delete_sync=0.13 vfx=0.12 overlay=0.07 ink_count=14 arms_front=0.01 printing=0.01 foundry=0.00 bodies=0.00
LAP_PROCESS_PHASE lap=2 group=p99 frames=16 mean_ms nodes=16.963 deferred=1.034 delete_sync=0.204
LAP_PHASE lap=2 group=p99 frames=16 ticks=13 mean_ms frame=31.256 driver=0.054 front=0.233 callbacks=7.437 native=0.440 flush=0.082 servers=0.055 process=18.201 draw=4.755
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k stream=10.712 ink_flush=0.119 ink_count=0.009 overlay=0.094 nav_join=9.554 chunk_index=0.571 schedule=0.000 retire_count=0.000 chunk_step=0.534 print_slot_count=0.000 vfx=0.153 wide_draw=0.079 wide_join=2.819 foundry=0.004 printing=0.008 bodies=0.003 chunk_resident_merchant_row=0.071 chunk_scenery_merchant_row=0.000 chunk_stock_merchant_row=0.000 chunk_wander_merchant_row=0.000 chunk_furnish_merchant_row=0.000 chunk_ground_merchant_row=0.000 chunk_pave_merchant_row=0.000 chunk_house_alley=0.000 chunk_scenery_granary=0.000 chunk_stock_granary=0.000 chunk_pave_market=0.000 chunk_ground_market=0.000 chunk_house_market=0.000 chunk_house_merchant_row=0.000 chunk_stock_market=0.000 chunk_resident_granary=0.145 chunk_wander_granary=0.000 chunk_scenery_well=0.000 chunk_scenery_square=0.000 chunk_stock_square=0.000 chunk_furnish_granary=0.000 chunk_pave_granary=0.000 chunk_resident_square=0.042 chunk_scenery_market=0.000 chunk_house_square=0.000 chunk_resident_well=0.038 chunk_wander_riverside=0.000 chunk_resident_riverside=0.078 chunk_ground_square=0.000 chunk_wander_well=0.000 chunk_stock_well=0.000 chunk_house_granary=0.000 chunk_ground_granary=0.000 chunk_wander_square=0.000 chunk_scenery_riverside=0.000 chunk_stock_riverside=0.000 chunk_resident_market=0.032 chunk_wander_market=0.000 chunk_pave_square=0.000 chunk_house_well=0.000 chunk_house_riverside=0.000 chunk_furnish_square=0.000 chunk_ground_well=0.000 chunk_pave_well=0.000 chunk_furnish_well=0.000 chunk_furnish_market=0.085 chunk_pave_riverside=0.000 chunk_ground_riverside=0.000 chunk_furnish_riverside=0.000 chunk_resident_alley=0.000 chunk_pave_alley=0.000 chunk_furnish_alley=0.000 chunk_ground_alley=0.000 chunk_wander_alley=0.000 overlay_draw=0.320 arms_front=0.005 arms_body=1.697 proc_delete_sync=0.204 proc_deferred=1.034 proc_nodes=16.963 chunk_furnish_chapel=0.000 chunk_pave_chapel=0.000 chunk_scenery_alley=0.000 chunk_stock_alley=0.000 chunk_resident_chapel=0.044 chunk_wander_chapel=0.000 chunk_stock_chapel=0.000 chunk_house_chapel=0.000 chunk_scenery_chapel=0.000 chunk_ground_chapel=0.000
LAP_TOP lap=2 rank=1 index=148 tick=true frame=41.15 callbacks=10.09 process=25.84 draw=4.37 proc_nodes=23.74 stream=13.81 nav_join=12.39 wide_join=8.26 proc_deferred=2.04 chunk_index=0.75 chunk_step=0.62 chunk_resident_granary=0.62 overlay_draw=0.30 vfx=0.16 ink_flush=0.13 overlay=0.12 arms_body=0.08 proc_delete_sync=0.06 ink_count=12 printing=0.01 arms_front=0.01 foundry=0.00 bodies=0.00
```

### B1 · Street · `a5dbb1ab`

```text
LAP_TOP lap=1 rank=1 index=742 tick=true frame=16.37 callbacks=3.40 process=10.03 draw=2.44 proc_nodes=9.01 proc_deferred=0.99 wide_draw=0.11 overlay_draw=0.08 vfx=0.07 proc_delete_sync=0.04 stream=0.02 printing=0.01 overlay=0.01 arms_front=0.00 foundry=0.00 bodies=0.00 arms_body=0.00
LAP_PROCESS_PHASE lap=2 group=p99 frames=16 mean_ms nodes=6.523 deferred=0.850 delete_sync=0.063
LAP_PHASE lap=2 group=p99 frames=16 ticks=10 mean_ms frame=14.108 driver=0.034 front=0.166 callbacks=2.972 native=0.076 flush=0.170 servers=0.050 process=7.437 draw=3.203
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k stream=4.927 ink_flush=0.057 ink_count=0.010 overlay=0.008 nav_join=4.246 nav_ready_count=0.000 chunk_index=0.292 schedule=0.059 retire_count=0.000 shell_count=0.000 chunk_step=0.283 print_slot_count=0.000 vfx=0.113 detach=0.000 wide_draw=0.071 wide_join=0.617 wide_copy=0.580 wide_roots_count=0.001 foundry=0.003 printing=0.009 bodies=0.015 chunk_furnish_chapel=0.000 chunk_pave_chapel=0.000 wide_slow_Kit_gabled_house_2_0=0.298 chunk_stock_chapel=0.000 chunk_scenery_chapel=0.000 chunk_wander_market=0.000 chunk_resident_market=0.000 chunk_furnish_market=0.000 chunk_pave_market=0.000 chunk_ground_market=0.000 chunk_house_market=0.000 chunk_resident_merchant_row=0.000 chunk_scenery_merchant_row=0.000 chunk_stock_merchant_row=0.000 chunk_pave_merchant_row=0.000 chunk_ground_merchant_row=0.000 chunk_furnish_merchant_row=0.000 chunk_wander_merchant_row=0.000 chunk_house_well=0.000 chunk_wander_square=0.000 chunk_furnish_riverside=0.143 chunk_pave_riverside=0.000 chunk_ground_riverside=0.000 chunk_ground_square=0.000 chunk_pave_square=0.000 chunk_resident_riverside=0.000 chunk_scenery_riverside=0.000 chunk_stock_riverside=0.000 chunk_wander_riverside=0.000 chunk_house_square=0.000 chunk_resident_well=0.000 chunk_wander_well=0.000 chunk_resident_square=0.000 chunk_stock_market=0.000 chunk_furnish_well=0.061 chunk_pave_well=0.000 chunk_scenery_square=0.000 chunk_scenery_well=0.000 chunk_stock_well=0.000 chunk_house_granary=0.000 wide_slow_Kit_warehouse_0=0.306 chunk_house_merchant_row=0.043 chunk_scenery_granary=0.000 chunk_stock_granary=0.000 chunk_wander_granary=0.000 chunk_resident_granary=0.035 chunk_stock_square=0.000 chunk_ground_well=0.000 chunk_pave_granary=0.000 chunk_ground_granary=0.000 chunk_scenery_market=0.000 overlay_draw=0.076 arms_front=0.005 arms_body=0.000 proc_delete_sync=0.063 proc_deferred=0.850 proc_nodes=6.523 chunk_scenery_alley=0.000 chunk_stock_alley=0.000 chunk_wander_alley=0.000 chunk_resident_alley=0.000 chunk_furnish_alley=0.000 chunk_pave_alley=0.000 chunk_ground_alley=0.000 chunk_house_alley=0.000 chunk_house_riverside=0.000 chunk_furnish_square=0.000 chunk_furnish_granary=0.000 chunk_ground_chapel=0.000 chunk_house_chapel=0.000 chunk_resident_chapel=0.000 chunk_wander_chapel=0.000
LAP_TOP lap=2 rank=1 index=84 tick=false frame=16.44 callbacks=0.00 process=13.26 draw=3.03 proc_nodes=12.96 stream=12.08 nav_join=11.37 chunk_index=0.67 proc_deferred=0.24 vfx=0.09 overlay_draw=0.07 proc_delete_sync=0.07 bodies=0.04 printing=0.01 overlay=0.01 arms_front=0.01 foundry=0.00 print_slot_count=1 arms_body=0.00
```

### B1 · Late · `6d3d2821`

```text
LAP_TOP lap=1 rank=1 index=407 tick=true frame=30.77 callbacks=5.57 process=20.15 draw=4.08 proc_nodes=17.58 stream=15.77 nav_join=14.40 proc_delete_sync=1.75 proc_deferred=0.83 chunk_step=0.68 chunk_resident_merchant_row=0.68 chunk_index=0.63 overlay_draw=0.19 ink_flush=0.16 detach=0.12 vfx=0.09 arms_body=0.08 overlay=0.08 wide_join=0.05 ink_count=8 arms_front=0.01 printing=0.01 bodies=0.00 foundry=0.00 wide_roots_count=2 retire_count=1 shell_count=1
LAP_PROCESS_PHASE lap=2 group=p99 frames=16 mean_ms nodes=6.884 deferred=0.605 delete_sync=0.184
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=22.265 driver=0.040 front=0.185 callbacks=9.523 native=0.508 flush=0.090 servers=0.064 process=7.674 draw=4.180
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k ink_flush=0.050 ink_count=0.005 overlay=0.090 nav_join=0.820 nav_ready_count=0.000 chunk_index=0.041 schedule=0.021 retire_count=0.000 shell_count=0.000 chunk_step=0.182 print_slot_count=0.000 vfx=0.141 detach=0.002 wide_draw=0.094 wide_join=0.346 wide_copy=0.325 wide_roots_count=0.001 foundry=0.003 printing=0.008 bodies=0.080 chunk_resident_merchant_row=0.028 chunk_scenery_merchant_row=0.000 chunk_stock_merchant_row=0.000 chunk_house_alley=0.000 chunk_ground_merchant_row=0.000 chunk_wander_merchant_row=0.000 chunk_furnish_merchant_row=0.000 chunk_pave_merchant_row=0.000 chunk_wander_market=0.000 chunk_ground_well=0.000 chunk_pave_well=0.000 chunk_furnish_well=0.000 chunk_furnish_riverside=0.000 chunk_pave_riverside=0.000 chunk_resident_market=0.000 chunk_ground_riverside=0.000 chunk_furnish_market=0.075 chunk_house_riverside=0.056 chunk_resident_well=0.000 chunk_wander_square=0.000 chunk_scenery_well=0.000 chunk_stock_well=0.000 chunk_house_square=0.000 chunk_wander_well=0.000 chunk_pave_market=0.000 chunk_house_market=0.000 wide_slow_Kit_warehouse_0=0.338 chunk_pave_granary=0.000 chunk_resident_square=0.000 chunk_ground_granary=0.022 chunk_scenery_market=0.000 chunk_scenery_square=0.000 chunk_wander_granary=0.000 chunk_scenery_granary=0.000 chunk_house_merchant_row=0.000 chunk_stock_market=0.000 chunk_house_granary=0.000 chunk_ground_market=0.000 chunk_resident_granary=0.000 chunk_furnish_granary=0.000 chunk_stock_square=0.000 chunk_furnish_square=0.000 chunk_pave_square=0.000 chunk_scenery_riverside=0.000 chunk_resident_riverside=0.000 chunk_ground_square=0.000 chunk_wander_riverside=0.000 chunk_house_well=0.000 chunk_stock_riverside=0.000 chunk_pave_alley=0.000 chunk_furnish_alley=0.000 chunk_ground_alley=0.000 chunk_resident_alley=0.000 chunk_stock_granary=0.000 overlay_draw=0.282 arms_front=0.005 arms_body=3.999 proc_delete_sync=0.184 proc_deferred=0.605 proc_nodes=6.884 stream=1.101 chunk_furnish_chapel=0.000 chunk_pave_chapel=0.000 chunk_scenery_alley=0.000 chunk_stock_alley=0.000 chunk_wander_alley=0.000 wide_slow_Kit_gabled_house_2_0=0.000 chunk_scenery_chapel=0.000 chunk_ground_chapel=0.000 chunk_wander_chapel=0.000 chunk_resident_chapel=0.000 chunk_stock_chapel=0.000 chunk_house_chapel=0.000
LAP_TOP lap=2 rank=1 index=261 tick=true frame=24.79 callbacks=9.38 process=10.32 draw=4.06 proc_nodes=7.62 arms_body=4.81 proc_delete_sync=1.78 stream=1.25 chunk_step=1.21 chunk_furnish_market=1.21 proc_deferred=0.91 wide_draw=0.40 overlay_draw=0.31 ink_flush=0.27 vfx=0.22 overlay=0.14 ink_count=29 detach=0.03 wide_join=0.02 printing=0.01 arms_front=0.01 foundry=0.00 bodies=0.00 wide_roots_count=2 retire_count=1
```

### B2 trial with ground · Late · `506ee1f6`

```text
LAP_TOP lap=1 rank=1 index=407 tick=true frame=23.05 callbacks=4.59 process=14.85 draw=2.81 proc_nodes=12.87 stream=11.55 nav_join=10.38 proc_delete_sync=1.44 chunk_step=0.57 chunk_resident_merchant_row=0.57 chunk_index=0.55 proc_deferred=0.54 overlay_draw=0.15 ink_flush=0.11 arms_body=0.08 vfx=0.07 overlay=0.06 wide_join=0.04 detach=0.04 ink_count=8 printing=0.01 arms_front=0.00 foundry=0.00 wide_roots_count=2 bodies=0.00 retire_count=1 shell_count=1
LAP_PROCESS_PHASE lap=2 group=p99 frames=16 mean_ms nodes=6.753 deferred=0.632 delete_sync=0.173
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=22.318 driver=0.043 front=0.189 callbacks=9.627 native=0.505 flush=0.089 servers=0.060 process=7.558 draw=4.246
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k chunk_furnish_chapel=0.000 chunk_pave_chapel=0.000 chunk_scenery_alley=0.000 chunk_stock_alley=0.000 chunk_wander_alley=0.000 chunk_scenery_chapel=0.034 chunk_ground_chapel=0.000 chunk_wander_chapel=0.000 chunk_resident_chapel=0.000 chunk_stock_chapel=0.000 chunk_house_chapel=0.000 stream=1.073 ink_flush=0.075 ink_count=0.009 overlay=0.079 nav_join=0.757 nav_ready_count=0.000 chunk_index=0.041 schedule=0.021 retire_count=0.000 shell_count=0.000 chunk_step=0.213 print_slot_count=0.000 vfx=0.130 detach=0.002 wide_draw=0.109 ground_upload=0.049 wide_join=0.006 wide_roots_count=0.001 foundry=0.003 printing=0.007 bodies=0.081 chunk_resident_merchant_row=0.031 chunk_scenery_merchant_row=0.000 chunk_stock_merchant_row=0.000 chunk_house_alley=0.000 chunk_ground_merchant_row=0.000 chunk_wander_merchant_row=0.000 chunk_furnish_merchant_row=0.000 chunk_pave_merchant_row=0.000 chunk_wander_market=0.000 chunk_ground_well=0.000 chunk_pave_well=0.000 chunk_furnish_well=0.000 chunk_furnish_riverside=0.000 chunk_pave_riverside=0.000 chunk_resident_market=0.000 chunk_ground_riverside=0.000 chunk_furnish_market=0.077 chunk_house_riverside=0.050 chunk_resident_well=0.000 chunk_wander_square=0.000 chunk_scenery_well=0.000 chunk_stock_well=0.000 chunk_house_square=0.000 chunk_wander_well=0.000 chunk_pave_market=0.000 chunk_house_market=0.000 chunk_pave_granary=0.000 chunk_resident_square=0.000 chunk_ground_granary=0.022 chunk_scenery_market=0.000 chunk_scenery_square=0.000 chunk_wander_granary=0.000 chunk_scenery_granary=0.000 chunk_ground_market=0.000 chunk_house_merchant_row=0.000 chunk_stock_market=0.000 chunk_house_granary=0.000 chunk_resident_granary=0.000 chunk_furnish_granary=0.000 chunk_stock_square=0.000 chunk_furnish_square=0.000 chunk_pave_square=0.000 chunk_scenery_riverside=0.000 chunk_resident_riverside=0.000 chunk_ground_square=0.000 chunk_wander_riverside=0.000 chunk_house_well=0.000 chunk_stock_riverside=0.000 chunk_pave_alley=0.000 chunk_furnish_alley=0.000 chunk_ground_alley=0.000 chunk_resident_alley=0.000 chunk_stock_granary=0.000 overlay_draw=0.285 arms_front=0.005 arms_body=4.224 proc_delete_sync=0.173 proc_deferred=0.632 proc_nodes=6.753
LAP_TOP lap=2 rank=1 index=710 tick=true frame=24.68 callbacks=7.14 process=10.51 draw=6.09 proc_nodes=9.74 arms_body=8.80 proc_deferred=0.71 overlay_draw=0.32 vfx=0.08 proc_delete_sync=0.06 stream=0.02 printing=0.01 overlay=0.01 arms_front=0.01 foundry=0.00 bodies=0.00
```

### Final · Street · `a21b0f93`

```text
LAP_TOP lap=1 rank=1 index=1116 tick=false frame=19.69 callbacks=0.00 process=17.24 draw=2.35 proc_nodes=16.88 stream=16.20 nav_join=15.12 chunk_index=0.70 schedule=0.28 proc_deferred=0.21 proc_delete_sync=0.15 vfx=0.07 overlay_draw=0.05 bodies=0.03 ink_flush=0.02 wide_join=0.01 printing=0.01 overlay=0.01 ink_count=5 arms_front=0.00 foundry=0.00 wide_roots_count=2 print_slot_count=1 arms_body=0.00
LAP_PROCESS_PHASE lap=2 group=p99 frames=16 mean_ms nodes=7.543 deferred=0.903 delete_sync=0.072
LAP_PHASE lap=2 group=p99 frames=16 ticks=10 mean_ms frame=14.589 driver=0.030 front=0.144 callbacks=2.541 native=0.066 flush=0.135 servers=0.048 process=8.519 draw=3.106
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k stream=6.625 nav_join=5.786 nav_ready_count=0.000 chunk_index=0.253 schedule=0.061 retire_count=0.000 shell_count=0.000 chunk_step=0.470 print_slot_count=0.000 vfx=0.093 detach=0.000 ink_flush=0.094 ink_count=0.013 overlay=0.007 wide_draw=0.085 wide_join=0.010 wide_roots_count=0.001 foundry=0.003 printing=0.007 bodies=0.015 chunk_furnish_chapel=0.000 chunk_pave_chapel=0.000 chunk_stock_chapel=0.064 chunk_scenery_chapel=0.000 chunk_wander_market=0.000 chunk_resident_market=0.000 chunk_furnish_market=0.000 chunk_pave_market=0.000 chunk_ground_market=0.000 chunk_house_market=0.000 chunk_resident_merchant_row=0.000 chunk_scenery_merchant_row=0.000 chunk_stock_merchant_row=0.000 chunk_pave_merchant_row=0.000 chunk_ground_merchant_row=0.000 chunk_furnish_merchant_row=0.000 chunk_wander_merchant_row=0.000 chunk_house_well=0.000 chunk_wander_square=0.000 chunk_furnish_riverside=0.127 chunk_pave_riverside=0.000 chunk_ground_riverside=0.000 chunk_ground_square=0.000 chunk_pave_square=0.000 chunk_resident_riverside=0.000 chunk_scenery_riverside=0.000 chunk_stock_riverside=0.000 chunk_wander_riverside=0.071 chunk_house_square=0.000 chunk_resident_well=0.000 chunk_wander_well=0.000 chunk_resident_square=0.000 chunk_furnish_well=0.055 chunk_pave_well=0.000 chunk_scenery_market=0.000 chunk_scenery_square=0.000 chunk_scenery_well=0.000 chunk_stock_well=0.000 chunk_house_granary=0.035 chunk_house_merchant_row=0.073 chunk_scenery_granary=0.000 chunk_stock_granary=0.000 chunk_wander_granary=0.000 chunk_resident_granary=0.000 chunk_stock_square=0.000 chunk_pave_granary=0.000 chunk_ground_granary=0.000 chunk_stock_market=0.000 chunk_ground_well=0.000 overlay_draw=0.066 arms_front=0.004 arms_body=0.000 proc_delete_sync=0.072 proc_deferred=0.903 proc_nodes=7.543 chunk_scenery_alley=0.000 chunk_stock_alley=0.000 chunk_wander_alley=0.000 chunk_resident_alley=0.045 chunk_furnish_alley=0.000 chunk_pave_alley=0.000 chunk_ground_alley=0.000 chunk_house_alley=0.000 chunk_house_riverside=0.000 chunk_furnish_square=0.000 chunk_furnish_granary=0.000 chunk_ground_chapel=0.000 chunk_house_chapel=0.000 chunk_resident_chapel=0.000 chunk_wander_chapel=0.000
LAP_TOP lap=2 rank=1 index=84 tick=false frame=20.56 callbacks=0.00 process=17.44 draw=2.91 proc_nodes=17.14 stream=16.29 nav_join=15.41 chunk_index=0.83 proc_deferred=0.24 vfx=0.09 overlay_draw=0.08 proc_delete_sync=0.07 bodies=0.04 printing=0.01 overlay=0.01 arms_front=0.01 foundry=0.00 print_slot_count=1 arms_body=0.00
```

### Final · Late · `624b244e`

```text
LAP_TOP lap=1 rank=1 index=1394 tick=true frame=39.02 callbacks=14.83 process=13.99 draw=8.79 proc_nodes=12.62 arms_body=11.10 proc_deferred=1.21 overlay_draw=0.44 ink_flush=0.44 vfx=0.21 proc_delete_sync=0.16 ink_count=67 stream=0.03 printing=0.01 overlay=0.01 arms_front=0.01 foundry=0.01 bodies=0.00
LAP_PROCESS_PHASE lap=2 group=p99 frames=16 mean_ms nodes=10.815 deferred=1.118 delete_sync=0.255
LAP_PHASE lap=2 group=p99 frames=16 ticks=13 mean_ms frame=30.332 driver=0.098 front=0.310 callbacks=10.193 native=0.564 flush=0.128 servers=0.056 process=12.188 draw=6.796
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k ink_flush=0.079 ink_count=0.007 overlay=0.081 nav_join=3.300 nav_ready_count=0.000 chunk_index=0.158 schedule=0.073 retire_count=0.000 shell_count=0.000 chunk_step=0.165 print_slot_count=0.000 vfx=0.156 detach=0.007 wide_draw=0.018 wide_join=0.020 wide_roots_count=0.001 foundry=0.004 printing=0.011 bodies=0.269 chunk_resident_merchant_row=0.035 chunk_scenery_merchant_row=0.000 chunk_stock_merchant_row=0.000 chunk_house_alley=0.000 chunk_ground_merchant_row=0.000 chunk_wander_merchant_row=0.000 chunk_furnish_merchant_row=0.000 chunk_pave_merchant_row=0.000 chunk_wander_market=0.000 chunk_ground_well=0.000 chunk_pave_well=0.000 chunk_furnish_well=0.000 chunk_furnish_riverside=0.000 chunk_pave_riverside=0.000 chunk_resident_market=0.000 chunk_ground_riverside=0.000 chunk_furnish_market=0.000 chunk_house_riverside=0.000 chunk_resident_well=0.000 chunk_wander_square=0.000 chunk_scenery_well=0.000 chunk_stock_well=0.000 chunk_house_square=0.000 chunk_wander_well=0.000 chunk_pave_market=0.000 chunk_house_market=0.000 chunk_pave_granary=0.000 chunk_resident_square=0.000 chunk_ground_granary=0.034 chunk_scenery_market=0.000 chunk_scenery_square=0.000 chunk_wander_granary=0.000 chunk_scenery_granary=0.000 chunk_ground_market=0.000 chunk_house_merchant_row=0.000 chunk_stock_market=0.000 chunk_house_granary=0.000 chunk_resident_granary=0.000 chunk_furnish_granary=0.000 chunk_stock_square=0.000 chunk_furnish_square=0.000 chunk_pave_square=0.000 chunk_scenery_riverside=0.000 chunk_resident_riverside=0.000 chunk_ground_square=0.000 chunk_wander_riverside=0.000 chunk_house_well=0.000 chunk_stock_riverside=0.000 chunk_pave_alley=0.000 chunk_furnish_alley=0.000 chunk_ground_alley=0.000 chunk_resident_alley=0.000 chunk_stock_granary=0.000 overlay_draw=0.447 arms_front=0.007 arms_body=5.164 proc_delete_sync=0.255 proc_deferred=1.118 proc_nodes=10.815 stream=3.745 chunk_furnish_chapel=0.000 chunk_pave_chapel=0.000 chunk_scenery_alley=0.000 chunk_stock_alley=0.000 chunk_wander_alley=0.000 chunk_scenery_chapel=0.047 chunk_ground_chapel=0.000 chunk_wander_chapel=0.000 chunk_resident_chapel=0.000 chunk_stock_chapel=0.000 chunk_house_chapel=0.049
LAP_TOP lap=2 rank=1 index=710 tick=true frame=36.36 callbacks=12.04 process=14.29 draw=8.72 proc_nodes=13.12 arms_body=11.60 proc_deferred=1.06 overlay_draw=0.49 vfx=0.14 proc_delete_sync=0.11 stream=0.03 printing=0.01 overlay=0.01 arms_front=0.01 foundry=0.01 bodies=0.00
```

### Final · Late · `141526bc`

```text
LAP_TOP lap=1 rank=1 index=407 tick=true frame=23.12 callbacks=4.22 process=15.13 draw=3.00 proc_nodes=13.17 stream=11.81 nav_join=10.68 proc_delete_sync=1.42 chunk_index=0.55 proc_deferred=0.55 chunk_step=0.53 chunk_resident_merchant_row=0.53 overlay_draw=0.15 ink_flush=0.12 arms_body=0.07 vfx=0.07 overlay=0.06 wide_join=0.04 detach=0.04 ink_count=8 printing=0.01 arms_front=0.00 foundry=0.00 wide_roots_count=2 bodies=0.00 retire_count=1 shell_count=1
LAP_PROCESS_PHASE lap=2 group=p99 frames=16 mean_ms nodes=7.427 deferred=0.610 delete_sync=0.211
LAP_PHASE lap=2 group=p99 frames=16 ticks=14 mean_ms frame=22.213 driver=0.045 front=0.189 callbacks=8.806 native=0.458 flush=0.078 servers=0.063 process=8.247 draw=4.327
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k stream=1.999 ink_flush=0.049 ink_count=0.005 overlay=0.080 wide_draw=0.077 wide_join=0.015 wide_roots_count=0.001 foundry=0.003 printing=0.008 bodies=0.160 nav_join=1.623 nav_ready_count=0.000 chunk_index=0.093 schedule=0.041 retire_count=0.000 shell_count=0.000 chunk_step=0.200 print_slot_count=0.000 vfx=0.145 detach=0.002 chunk_resident_merchant_row=0.034 chunk_scenery_merchant_row=0.000 chunk_stock_merchant_row=0.000 chunk_house_alley=0.000 chunk_ground_merchant_row=0.000 chunk_wander_merchant_row=0.000 chunk_furnish_merchant_row=0.000 chunk_pave_merchant_row=0.000 chunk_wander_market=0.000 chunk_ground_well=0.000 chunk_pave_well=0.000 chunk_furnish_well=0.000 chunk_furnish_riverside=0.000 chunk_pave_riverside=0.000 chunk_resident_market=0.000 chunk_ground_riverside=0.000 chunk_furnish_market=0.099 chunk_house_riverside=0.048 chunk_resident_well=0.000 chunk_wander_square=0.000 chunk_scenery_well=0.000 chunk_stock_well=0.000 chunk_house_square=0.000 chunk_wander_well=0.000 chunk_pave_market=0.000 chunk_house_market=0.000 chunk_pave_granary=0.000 chunk_resident_square=0.000 chunk_ground_granary=0.020 chunk_scenery_market=0.000 chunk_scenery_square=0.000 chunk_wander_granary=0.000 chunk_scenery_granary=0.000 chunk_ground_market=0.000 chunk_house_merchant_row=0.000 chunk_stock_market=0.000 chunk_house_granary=0.000 chunk_resident_granary=0.000 chunk_furnish_granary=0.000 chunk_stock_square=0.000 chunk_furnish_square=0.000 chunk_pave_square=0.000 chunk_scenery_riverside=0.000 chunk_resident_riverside=0.000 chunk_ground_square=0.000 chunk_wander_riverside=0.000 chunk_house_well=0.000 chunk_stock_riverside=0.000 chunk_pave_alley=0.000 chunk_furnish_alley=0.000 chunk_ground_alley=0.000 chunk_resident_alley=0.000 chunk_stock_granary=0.000 overlay_draw=0.283 arms_front=0.005 arms_body=3.902 proc_delete_sync=0.211 proc_deferred=0.610 proc_nodes=7.427 chunk_furnish_chapel=0.000 chunk_pave_chapel=0.000 chunk_scenery_alley=0.000 chunk_stock_alley=0.000 chunk_wander_alley=0.000 chunk_scenery_chapel=0.000 chunk_ground_chapel=0.000 chunk_wander_chapel=0.000 chunk_resident_chapel=0.000 chunk_stock_chapel=0.000 chunk_house_chapel=0.000
LAP_TOP lap=2 rank=1 index=261 tick=true frame=24.23 callbacks=9.18 process=10.09 draw=3.97 proc_nodes=7.56 arms_body=4.41 proc_delete_sync=1.65 stream=1.62 chunk_step=1.58 chunk_furnish_market=1.58 proc_deferred=0.88 vfx=0.33 overlay_draw=0.31 wide_draw=0.29 ink_flush=0.26 overlay=0.13 detach=0.03 ink_count=29 wide_join=0.02 arms_front=0.01 printing=0.01 foundry=0.00 bodies=0.00 wide_roots_count=2 retire_count=1
```
