# Phase 0 verification

Godot 4.6.3, Windows, Vulkan Forward+, NVIDIA GeForce RTX 3070. All measured runs used seed 23. The title offers Candle through New Plague and Continue, alongside Prospect and Endless. Both new modes use the existing results panel. Phase 1 can supply its own Upgrade Tree, Perks, HUD controls and results from the mode-owned directories. [Phase 1 hooks](phase0_hooks.md) · [Mode captures](phase0_modes.png)

## Candle image comparison

The baseline was captured from the working tree before the builder refactor. Both pairs use the District scene, fixed 60 Hz, a 0.2 s capture delay, 1280 × 720 and the same stage override. The strip contains the original images, their replacements and a full-resolution difference image. The same 17 rectangles cover animated actors and their cast shadows in both comparisons. White marks changed pixels, amber marks excluded regions and red would mark a change outside those regions. [Pixel comparison](phase0_candle_diff.png)

| Candle stage | Pixels in frame | Pixels compared outside masks | Changed outside masks | Changed inside masks |
| --- | ---: | ---: | ---: | ---: |
| Y0 | 921,600 | 722,320 | 0 | 11,050 |
| Y2 | 921,600 | 722,320 | 0 | 10,909 |

## Round flow and save isolation

- Candle ran headless with `--bot --god` for 120.02 s of simulation at fixed 60 Hz. It reached the results panel at 75.017 s, banked the Round and continued into the next one. The logs showed the Year 1347 Vigilance ramp, eight spawn gates and the normal townsfolk mix.
- Prospect ran for 120.02 s under the same conditions on a bounded nine-chunk Zone. Two Candles expired at 45.017 s each. Both opened results and the next Round started with the existing tree stats.
- With a Candle save present, an automated title-menu check found Continue, New Plague, Prospect and Endless. It opened and cancelled the New Plague confirmation, then pressed each new mode button in a separate process and verified the loaded scene and Candle save checksum.
- A separate check wrote a Candle wallet into an isolated v2 save, saved different balances in both new slots, compared the Candle file's SHA-256 after each write, and reloaded the original balance. Lead Rat death opened the existing results UI in both new modes. Endless rejected timer and Exterminator victory as end reasons.
- Godot emitted its Windows root-certificate-store error before and after the change. The final mode smoke runs emitted no gameplay script errors. The separate repository suite returned 147 passes and one failure. Its “Finished corpse triggers dissolve & queue_free() cleanup” assertion expects immediate removal where the existing townsfolk implementation enters its skeleton stage.

## Chunk ownership and traversal

The shared builder constructs the Candle kit and the new 28 m chunks. Each chunk owns its House bodies, residents, Scraps, scenery, ambient nodes and baked nav region. Streaming stages construction and retirement across frames. Source scenes are warmed at Round start, and a worker joins the loaded nav regions. The first nine chunks build during scene entry.

Both starting patches passed the line-of-travel, physical ray and flow-direction checks across all 12 internal seams. In each mode a live townsperson walked from x = 13 to beyond x = 18, and a follower crossed from x = 12 to beyond x = 22, through the street opening at x = 14. A separate streaming test moved from the origin to chunk (7, −5) and back. The old chunk was freed, nine chunks remained after settling, and the regenerated kind, orientation and House identifier matched. The kit audit covered all 36 existing assets.

## Swarm performance

The pre-change 3,501-rat profile fell to 5–7 FPS, with sampled physics averages reaching 33 ms. The sim now reuses spatial buckets when looking up Bite targets. Candle keeps its movement cadence. Distant followers in large Endless Colonies stagger steering over five ticks. The renderer shows up to 384 followers, reports the remaining visible followers as `+N stacked`, and keeps the entire Colony in the simulation.

Each table cell reports an exclusive-fullscreen 3440 × 1440 run. The Lead Rat stood still with the requested total Colony, including the Lead Rat. Each process ran for eight seconds. FPS divides the measured frame count by wall time after the first second. The last two columns give the median across runs of their steady-state GPU and sampled physics times.

| Mode | Rats | Run 1 FPS | Run 2 FPS | Run 3 FPS | Median FPS | GPU ms | Physics ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Candle | 1 | 370.4 | 371.2 | 346.6 | 370.4 | 1.73 | 2.1 |
| Candle | 1,500 | 219.5 | 217.4 | 216.9 | 217.4 | 2.14 | 6.8 |
| Endless | 1,500 | 347.6 | 349.9 | 345.8 | 347.6 | 1.48 | 6.1 |
| Endless | 3,000 | 237.4 | 233.5 | 229.1 | 233.5 | 1.47 | 10.2 |

The project’s earlier Y0 benchmark recorded 133 FPS at 1,500 rats. It used nine-second FPS samples including startup, so the comparison gives historical context. All three current Candle runs exceeded 100 FPS and all three 3,000-rat Endless runs exceeded 60 FPS. [Previous District benchmarks](../look/look_v2_report.md)

## Five-minute Endless walk

At 3440 × 1440, the Lead Rat held the ordinary movement input at its base 6 m/s speed. After one stationary second at scene entry, the probe measured every moving frame for 300.00 s. The starting Colony was the default size. This was a separate workload from the stationary high-count benchmarks.

| Distance | Average FPS | Median frame | Worst frame | Frames above 33 ms |
| ---: | ---: | ---: | ---: | ---: |
| 1,799.5 m | 466.0 | 2.025 ms | 11.515 ms | 0 |

The Rat-catcher arrived at 240.0 s. The Round remained active through the walk, then ended with `lead_rat_died` when the probe disabled invulnerability and applied lethal damage.

## Reproducing the measurements

From the project root, use the Godot console executable in place of `godot`. The probe scene uses an isolated scratch save, repeats Rounds for the bot tests, and records wall-clock frame intervals. `--start-colony` counts followers. Use 0, 1499 or 2999 for the three total Colony sizes.

```text
godot --headless --fixed-fps 60 tests/modes/probe.tscn -- --seed=23 --mode=candle --bot --god
godot --headless --fixed-fps 60 tests/modes/probe.tscn -- --seed=23 --mode=prospect --bot --god
godot --resolution 3440x1440 tests/modes/probe.tscn -- --seed=23 --mode=endless --god --walk --perf
godot --resolution 3440x1440 tests/modes/probe.tscn -- --seed=23 --mode=endless --god --perf --gpu-perf --start-colony=2999
```

## Round 1

### Colony rendering and performance

The adult and Pup MultiMeshes now allocate to the simulation's current capacity, up to 3,500 followers. Every outdoor follower submits a transform, including on a staggered steering tick. The HUD shows the Colony count. House entry, hiding, Bite selection and Candle steering retain their existing behaviour. The five-tick distant steering cadence remains exclusive to Endless. The Surge capture recorded 2,999 visible follower instances plus the Lead Rat. [Endless horde](phase0_r1_horde.png)

Seed 23, stationary Lead Rat, exclusive-fullscreen 3440 × 1440, RTX 3070, three eight-second processes per case. FPS uses wall time after the first second. GPU and physics columns take the median of the per-run medians after the initial sample. The Godot process checks found no unrelated Godot instances.

| Mode | Rats | Run 1 FPS | Run 2 FPS | Run 3 FPS | Median FPS | GPU ms | Physics ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Candle | 1 | 354.6 | 349.3 | 368.8 | 354.6 | 1.72 | 2.2 |
| Candle | 1,500 | 211.6 | 207.3 | 214.7 | 211.6 | 2.23 | 7.3 |
| Endless | 1,500 | 252.9 | 252.9 | 247.3 | 252.9 | 2.00 | 7.1 |
| Endless | 3,000 | 129.5 | 131.3 | 128.6 | 129.5 | 2.53 | 12.6 |

### Streets and Landmarks

The 28 m chunks keep their four edge openings. Each House uses a street-facing door and a resident. Roof variants follow the Year. The layouts use the Market Square shopfront fittings, weathered ground marks, chimney smoke and street lamps. Alleys add washing lines, drains, puddles and service yards. Markets have two rows of stalls. Squares frame a tree and bench. Merchant row uses the Merchant District's two-storey modular buildings. The churchyard has graves, a low wall, a tree and belfry. The riverside quay has moorings, a net and a plank bridge over blocked shader water. The Landmark plazas feature a well and trough, a chapel bell tower and a granary with a delivery cart and sacks. Scraps remain on the street. The existing kit passed its 36-asset audit. [Nine gameplay views](phase0_r1_chunks.png) · [Prospect Zone overview](phase0_r1_zone.png) · [Prospect and Endless starts](phase0_r1_modes.png)

At the normal 1280 × 720 gameplay camera, the mean built footprint was **13.11% for Candle Market Square, 15.74% for Prospect and 14.88% for Endless**. That puts Prospect 20.1% and Endless 13.5% above Candle. The measurement projects House and solid prop footprints of at least 2 m² onto the image plane, excluding water, and counts their pixel union. It samples the centres of the nine starting chunks and the corresponding nine equal-area sections of Candle. Roof overhangs and small dressing are outside this footprint measure.

A separate visibility pass marked the base ground plane, hid the HUD and post-process overlay, and sampled 128 × 72 pixels per gameplay view. Sampling every 7 m between the nine starting chunk centres gave 81 views per patch. Maximum bare-ground shares were 33.1% in Prospect, 33.0% in Endless and 37.8% in a bounded patch containing all nine kinds.

### Gameplay and streaming verification

- Candle Y0 and Y2 matched the archived pre-Phase 0 images exactly across all 722,320 pixels outside the same 17 animated-actor and shadow masks. Fresh before/after comparisons at fixed 60 Hz and 0.2 s also had zero differences outside the masks. Inside them, 13,280 pixels changed at Y0 and 11,830 at Y2.
- Candle and Prospect each ran for 120.02 s of fixed-step bot play with invulnerability. Candle completed one 75 s Round and Prospect completed two 45 s Rounds. Both continued through results. The Windows root-certificate warning recurred. Neither bot logged gameplay script errors.
- Each starting neighbourhood passed nav line, physics ray and flow checks across all 12 internal seams. In each mode, a live townsperson walked across x = 14 from x = 13, and a follower crossed from x = 12. A separate patch with one of every kind passed the same seam checks and had 35 resident Houses with clear door positions.
- Streaming builds one House per stage, then ground dressing, paving, themed furniture and population on separate frames. Static furnishings use the mesh batcher. Merchant fronts share batched meshes per Year stage, and the joined nav field builds on a worker.
- The exclusive-fullscreen Endless walk measured **300.00 s, 1,799.5 m, 377.4 average FPS, 2.501 ms median and 19.494 ms worst, with 0 frames above 33 ms**. The Round remained active throughout the walk and ended on Lead Rat death after the probe applied lethal damage.
