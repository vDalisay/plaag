---
type: handover
title: Astra · third performance audit
description: Frozen Endless measurements, source attribution and implementation priorities for two lanes.
---

# Astra · Endless at 1080p · 15 December 2026

**All four replay signatures held on all three original pairs.** Every fixed job reached RITES_FLOW with zero failed game checks (10 Late, 9 Street). The runner returned **1** because Godot logged `ERROR: Failed to read the root certificate store.` at startup. This is a timing data set with a runner failure. No certificate/config workaround, rebuild, tracked edit or artwork.

**Decision.** Put one lane on ordinary Infection contacts and the work each death causes, the other on instrumenting draw, then the HUD and chunk furnishing. **48 of 48** original Late 2 p99-tail frames carried a physics tick. The Colony worker wait was only .06 ms there. The primary three Late runs gave **20.52 / 27.30 ms** p95 / p99. Substituting a repeat for the clearest outlier gives **19.34 / 24.39**, still very noisy. I can't certify 50% or 8 / 11. Even on the brief's faster 15.30 / 17.61 reference my planning case with the three approvals plus the next six trials is **13.70 / 15.11**. On the locally observed 19.34 / 24.39, equal absolute savings would instead give **17.74 / 21.89**. Re-establish quiet controls before spending the estimates.

## 1 · Baseline

Frozen `gods-audit3` at `443094fb`, Godot 4.6.3, Vulkan Forward+, RTX 3070, thread model 1. Reused the existing pack `20261215-143156-35832-e9249d21/release_pack` under `builds/test-runs`. PCK SHA-256 starts `dc6999b2ea50e58a`, staged and checkout release DLLs both `6860b7a19f05989f`. All IDs below omit **20261215-**. Full timing log for each is **`builds/test-runs/20261215-<id>/endless/godot.log`**, status in sibling run root `summary.txt`. Seconds include machine lock waits. Local log index and reader in `astra_notes/runs.txt` and `astra_notes/stats.py`.

Ran `pwsh -NoProfile -File docs/work/gods/perf/perf_run.ps1 laps_late_fixed` alternating with `laps_street_fixed`, hidden, isolated, lock wait 600 s. Pairs below are **p95 / p99 wall ms**. Seed 43, 1920×1080, pinned Town, 45 m view, 440 Crowd, 660 followers with 20 Perks, Bloaters, Rat Wheel and repeated Surge for Late, 100 without the kit for Street. Every lap has 1,440 frames, 600 single ticks, zero misses. The 144 Hz input clock fixes the replay, not real throughput. The warning in docs/testing.md applies to the separate wall-clock course.

| Run | ID | s | L1 | signature | L2 | signature | L2 CPU render p95 / GPU p95 |
|---|---|---:|---:|---:|---:|---:|---:|
| L1 | 143310-33620-32a7c331 | 66.71 | 14.02 / 16.77 | 2154779250 | 18.91 / 24.39 | 2938553636 | 4.69 / 5.81 |
| S1 | 143418-26648-756785d0 | 89.03 | 9.33 / 11.40 | 2577598181 | 9.85 / 12.43 | 2763012653 | 2.45 / 3.12 |
| L2 | 143549-15428-95b12276 | 110.72 | 15.32 / 18.95 | 2154779250 | 25.67 / 32.35 | 2938553636 | 6.83 / 6.53 |
| S2 | 143741-40988-0acd83a9 | 98.53 | 11.37 / 13.77 | 2577598181 | 10.80 / 13.26 | 2763012653 | 2.86 / 3.75 |
| L3 | 143921-35100-8fecbd25 | 278.82 | 15.81 / 19.71 | 2154779250 | 20.52 / 27.30 | 2938553636 | 5.46 / 6.05 |
| S3 | 144402-29860-16fb050d | 155.09 | 13.63 / 16.55 | 2577598181 | 10.71 / 14.34 | 2763012653 | 3.08 / 3.25 |
| Late raw median | | | **15.32 / 18.95** | | **20.52 / 27.30** | | |
| Late spread | max − min | | 1.79 / 2.94 | | 6.76 / 7.96 | | |
| Street raw median | | | **11.37 / 13.77** | | **10.71 / 13.26** | | |
| Street spread | max − min | | 4.30 / 5.15 | | 0.95 / 1.91 | | |

Do not infer a code regression from this series. L2's second lap has **9.25 ms mean idle** vs 7.40 in L1. At index 686 the same 23 arms hits, 26 pulse contacts and 24 falls cost 25.54 vs 42.09 ms across L1/L2. Even S3 lap 1 is 4.30 ms slower at p95 than S1, render CPU p95 3.56 vs 2.17, with the same signature. Treat the first series as contention evidence, especially L2 and S3. I exclude disturbed observations from gain estimates. The lock protects runner jobs but cannot identify other load.

### Replacement controls and exclusions

Repeated the identical packed runner arguments directly via `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` (see `astra_notes/measure.ps1`, control and streetCtl). Same engine, resolution, rate, PCK, lock and game checks.

| Run | ID | s | L1 | signature | L2 | signature | L2 CPU render p95 / GPU p95 |
|---|---|---:|---:|---:|---:|---:|---:|
| L4 | 150856-46312-11d91a9b | 88.33 | 16.33 / 20.14 | 2154779250 | 19.34 / 23.70 | 2938553636 | 4.36 / 4.17 |
| S4 | 151025-36412-fd0f43a3 | 57.46 | 10.15 / 12.08 | 2577598181 | 11.27 / 13.58 | 2763012653 | 2.86 / 2.47 |
| L5, discard | 151123-9200-f188645b | 110.43 | 26.66 / 31.52 | 2154779250 | 33.74 / 39.84 | 2938553636 | 7.50 / 7.31 |

**Working subset** after excluding whole disturbed jobs L2, S3 and L5. L4 and S4 replace the affected originals. Median (range width) for Late L1/L3/L4 is lap 1 **15.81 (2.31) / 19.71 (3.37)**, lap 2 **19.34 (1.61) / 24.39 (3.60)**. Street S1/S2/S4 is lap 1 **10.15 (2.04) / 12.08 (2.37)**, lap 2 **10.80 (1.42) / 13.26 (1.15)**. This is a sensitivity check under load, still too variable to distinguish tenths of a millisecond.

L5's mean idle doubled to 14.84 vs L4's 7.65 and the same 63.66 contacts/frame cost 1.19 vs .67. S3 lap 1 index 1429 is a **238.72 ms** outlier, 194.88 inside VFX vs peaks .491/.482/.307 for the other three Street runs. S3 lap 2 index 718 is 85.75 with 80.55 callbacks. At index 577 Prey movement alone is 21.53 vs .127/.125/.364 peaks elsewhere. These are elapsed brackets that include descheduling. I would not optimize these one-offs as though the engine spent the entire interval computing.

After exclusions the Late 2 means are **7.65 (.55)** idle and **15.86 (.95)** tick, tail means **22.29 (2.34) / 28.32 (4.03)**. Tail callbacks 8.95 / 10.61, process 5.88 / 7.64 and draw 7.33 / 8.93. Worker wait .07 / .08. Pulse 2.34 / 3.16, Arms body 2.11 / 3.28 and death 1.51 / 2.19. These support the same ranking as the full requested series in §2. L4's actual p99 frame, index 1135, is 23.70 with 8.26 callbacks, 8.05 process, 6.47 draw, 261 pulse contacts, 26 Arms hits, 30 falls and 29 rests.

## 2 · Where the Late lap 2 frame goes

The first series explains why the machine matters. These are medians of **conditional means** from the requested three pairs, with full range widths in parentheses. They document the noisy measurements, not a clean speed prediction. `tests/rites_flow.gd:59–173,578–645` partitions the same post-draw intervals. Only means within **one run and group** add. A tick means a physics step, idle still runs process and draw.

| ms | 840 idle | 600 tick | slowest 73 | slowest 16 |
|---|---:|---:|---:|---:|
| Whole frame | 7.94 (1.86) | 16.27 (2.97) | 24.52 (7.54) | 29.57 (6.82) |
| Driver / front | .21 / .31 | .08 / .30 | .12 / .39 | .13 / .40 |
| Physics callbacks | 0 | 6.48 (1.00) | 9.49 (2.44) | 11.46 (1.14) |
| Colony native bracket | 0 | .316 | .367 | .407 |
| Flush / servers | 0 | .105 / .069 | .165 / .081 | .153 / .087 |
| Process | 2.76 (.47) | 3.62 (.67) | 5.88 (2.37) | 7.85 (4.22) |
| ↳ nodes / deferred / delete+sync | 1.98 / .66 / .13 | 2.42 / 1.05 / .15 | 4.32 / 1.28 / .28 | 5.91 / 1.46 / .30 |
| Draw | 4.66 (1.29) | 5.30 (1.18) | 8.03 (2.48) | 9.04 (1.26) |

**Cutoffs.** 217/219 frames at or above p95 and 48/48 at or above p99 carried a tick. Sorting by wall time gives descending ranks 73 and 16. Only rank 16 is printed. The run with both median thresholds, L3, has rank 16 at index 1099, 27.30 ms including callbacks 11.98, process 6.77, draw 7.17, 312 pulse hits, ten arms hits and eleven falls. L1 and L2 hit their boundaries at 1183 and 693. Rank 73's individual breakdown is unknowable here. Print it directly. LAP_COST median / p95 was 15.43 / 24.55 physics, 7.23 / 13.95 idle. Neither pair is the global percentile.

**Ownership.** The main thread executes scripts, synchronous native work, signals and engine calls. The tick averages include Crowd 2.19, Effects 1.57, Sim 1.35 including targets .30 and the native step, residents .34 including fear, Prey .26, Breeds .21 and motes .05. Arms is a **process** callback sampled also on tick frames. The callbacks row subtracts just the Colony launch and finish, not every native call. The servers row is an upper bound including transition. GPU median / p95 3.80 / 6.05 and viewport CPU 2.80 / 5.46 are overlapping viewport measurements with no tail-frame join. Draw spans pre- to post-draw, including engine submission and possible waits. No per-thread CPU utilization or exact VM/native/driver split follows. The GPU alone doesn't explain the tick gap. Late 2 ended at 2,187 draws and 2,455,281 primitives vs Street 2 at 1,656 and 1,178,783. End snapshots aren't frame averages.

`scripts/game/colony.gd:509–532` launches after houses/zones, samples live people and meals, joins before event application. `native/src/colony_step.cpp:118–173` prepares flow, spatial hash, Follow and neighbour work off-thread, then finishes ordered movement on main. Worker / join wait / step wall means are .35 / .06 / .76 on the 5% tail, .38 / .06 / .83 on the 1% tail. Wait is inside finish. Even perfect overlap buys little here. Chunk scenery, paths and foundry workers have no equivalent start-to-wake breakdown. Pinned `crowd_paths.gd:17–31` waits on the next refresh.

| Nested spans in LAP_COUNTERS | All frames | ≥p95 | ≥p99 | Median of lap peaks |
|---|---:|---:|---:|---:|
| Pulse ms (contacts) | .68 (63.66) | 2.47 (167) | 3.16 (202) | 7.62 (542) |
| Arms body ms (hits) | .54 (2.32) | 2.11 (7.95) | 3.28 (11.25) | 9.67 (26) |
| ↳ outer strike | .42 | 1.93 | 3.05 | 9.26 |
| Colony Bite event application | .20 | .64 | .67 | 1.52 |
| Death events | .37 | 1.51 | 2.19 | 5.78 |
| Fall / rest | .19 / .15 | .75 / .59 | 1.15 / .81 | 3.03 / 2.06 |
| Payout / birth | .12 / <.01 | .50 / .02 | .74 / .02 | 2.03 / .29 |
| Crowd look / volleys | .04 / .07 | .21 / .25 | .34 / .31 | 2.61 / 1.40 |
| Act / C++ walk remainder | .07 / .10 | .23 / .36 | .28 / .40 | .53 / 1.11 |
| Overlay process / draw callback | .08 / .35 | .13 / .48 | .19 / .58 | .90 / 1.10 |
| Stream / chunk stages | .20 / .12 | .37 / .30 | .42 / .37 | 3.30 / 3.15 |

The counters divide by 1,000 including names ending in `_us`. LAP_PEAK gives frames with a key and raw maxima, many event counts scaled ×1,000. Peaks in one row can be different frames. Arms body includes strike, pulse and Bite may pay for death, death for falls and payouts, full flight pools for immediate rest. Overlay drawing is inside the process-to-pre-draw interval. The two arms body keys time the same work. Use inclusive times as bounds. For example p99 arms body has 4.78 ms spread vs pulse .42. In these 48 top frames, 13 reached the 26-hit arms cap, 12 had zero arms hits, 17 had at least 200 pulse contacts. Index 261 in L1 and L3 had 370 pulse hits, 26 arms hits, 38 falls and 36 landings, callbacks 9.14 both times, wall 24.66 / 29.98. Index 1281 in those runs had 198 pulse hits, **zero** arms hits and falls, yet callbacks 14.89 / 13.41. A plan aimed only at spills misses the second case.

Paths for bare game filenames below are under `scripts/modes/endless/`. The phase names and timing caveats above apply throughout.

### Street trace and image repeatability

A/A with the same Late pack and `--lap-street-trace`, IDs **150523-45448-36364def** (78.32 s) and **150642-45520-aa0bb33d** (132.67 s). Both retained 2154779250 / 2938553636. Exclude all timing, including the hundreds of ms spent on readback and PNG output. `tests/rites_flow.gd:558–591,667–699` records full frames at 0, 360, 720, 744, 780, 1190 **per lap**, and the isolated street one frame later.

* **12/12 LAP_TRACE lines identical** including door, pose, scrap, ambient, lamp and jolt fields. Lap 2 index 1191 ended at [3957621963, 1947446636, 3348460095, 941856985, 0], jolts 53. A zero lamp field supplies little evidence for active lighting.
* **12/12 isolated PNGs byte-identical**, zero changed RGB pixels. **0/12 full PNGs identical**. Matched 1920×1080 frame pairs differed by 6,426–30,978 pixels, median 23,941. This is measured A/A variation, never a blanket allowance to change those pixels. I preserved all SHA-256 values and the per-frame differences in `astra_notes/traces.txt` before removing my 48 temporary captures for disk space. `traces()` and `pixels()` in the reader require a fresh capture pair.
* The one mid-lap-2 census in each run matched exactly. LAP_MESH nodes / surfaces / shadow / next were Other 1446/1748/634/80, Wind 243/814/55/0, Wide 67/255/111/0, Ground 80/80/0/0, Crowd 30/36/23/1, Arms 6/10/8/5, Colony 4/8/0/0. These are potential submissions **before** pass culling. A large unclassified group makes a precise shadow or geometry forecast premature. Split Other by nearest owning scene, skinned vs static and effective material in a census-only run before another batching trial.

## 3 · What I would build after the approved changes

**Start at the ordinary contact, then the death it can trigger.** One area can touch hundreds of meters. A native loop still pays for script properties, signals, the pending number and all the synchronous work observers do. Optimizing only the worker or only the 26 Arms hits leaves most of that fan-out intact. In parallel, measure the HUD and the part of draw the engine owns. The winning combination needs to improve slow ticks **and** the cost common to every frame.

### Acceptance and timing for every row

The following are **engineering estimates of marginal wall ms saved on Late 2, p95 / p99**, ordered by p99 then p95. Zero is possible on every trial. They are hypotheses for a quiet machine after the approved changes. Credit a row only after the following comparison.

* Fix a baseline per approved ruleset. Before those changes require the four exact signatures above. After them, require identical twins with each new optimization disabled and enabled on that ruleset. Review any intended signature change from hit timing or AI separately, explain the first divergent event and freeze the accepted reference before optimizing. Shorter shadows alone must preserve all four. Keep a comparison with the frozen rules where practical. The hash in `tests/rites_flow.gd:603–605` covers only a few results. Also compare ordered contacts and life IDs, gain, RNG state, HP, timing, deaths, payouts, births, meals and held state, hash once per tick and inspect the first mismatch. Tie process events to frame and physics tick.
* Use existing isolated `run_checks` then the affected seed-43 `endless` flow checks under `--endless-check`. Reuse the production scene and existing checks named per row. Only add a tiny invariant check if an important race or order error cannot be seen in play. Follow with rendered play through the changed interaction, including a real unpinned `laps_late_live` and the relevant fight or lesson. Watch audio, input and motion as well as end state.
* Time separate release packs under the same runner, using the two fixed presets in §1. Verify the selected PCK and DLL on each switch. Alternate baseline and candidate, reverse order next block, get at least three clean pairs per route. Log every lap, frame mix, misses, signature, absolute spread, paired deltas, affected counter and control cost. Include unchanged A/A interleaves. Reject blocks with unrelated simultaneous shifts in idle, CPU render, GPU or background work, repeat them and retain the evidence. Keep only a repeated gain outside paired A/A noise with no other course or tail regression. Rebase after each win. Repeat with optional timing hooks off. Never time a capture or compare a new run to one fast historical run to claim a saving.
* Separate untimed runs with `--lap-street-trace` on both fixed routes. Compare same indices and resolutions between identical builds first, then A/B. Require equal trace prefixes and street pixels for unaffected paths. For full frames, distinguish reproducible changes from the swarm's A/A variation with layer-isolated captures, pixel counts and bounding boxes. Require exact equality on deterministic affected layers, including UI, shadow and rim, then Opus review on actual output. The earlier rim trial showed that even material duplication can matter. No new drawing, cadence or LOD in this plan.

### 1 · Make the ordinary Infection state directly accessible to the native callers — 0.35–0.80 / 0.55–1.10 ms, medium-low

`native/src/street_strikes.cpp:52–166` already contains native catch and Bite. Count the dynamic reads and writes for ordinary tests, gain, flash, value, death, slow rate and scheduling. There are over twenty on a common successful catch before counting all the Hit fields and callbacks. The 5% tail sees about 167 pulse contacts per frame. Saving even 2–4 µs on the common path there would be worth .33–.67 ms **on those frames** if they were all ordinary. Instrument that fraction and exclusive time first. A6's `strike_numbers` is scoped by `street_arms.gd:626–648,725–732`. It is not a census of all printed or pending hits.

* Prototype a registered native Node base for `scripts/components/infection_component.gd:14–71` with the same authoritative fields, exported names, defaults, precision and observable properties. Move a small set together, starting with value, slow rate, gain, flags and flash stamps. Keep the script API, special branches, signal types, life allocator and reset behavior. Change only the Infection child type in `scenes/game/{townsperson,terrier}.tscn`, `scenes/modes/endless/bosses/hunt.tscn:17` and `scenes/modes/endless/first_night/gatewarden.tscn:20`, coordinating those last two one-line changes with the drawing lanes. If the scene type trial is too invasive, start with the Hit below.
* Cast the existing object once at the ordinary branch, read and write its members directly on main, and include hot readers in `native/src/{crowd_infection_sim,street_walk,town_targets}.cpp`. Leave mixed types on the exact fallback. No worker, parallel mirror or deferred event list. The discarded native RefCounted behind GDScript accessors (A6 handover, line 211) improved pulse .608→.549 but **raised** p95 16.38→16.59, DoT .052→.072 and tick 13.097→13.205. Stop this trial too if whole-tick or script-reader cost rises.
* Keep `number → struck → recompute gain → value_changed → first infection → death` for plague with live reads across callbacks, resume only as today, and retain Bite's own gain snapshot and post-death bitten. `crowd.gd:1134–1164` sets flash membership, first wound and armour. Never suppress these listeners or precompute a victim list across deaths. Verify with Town, Surge, Glutton, boss review and First Night checks plus armour, re-entry, held, capped, shared, Cleansed and reused lives. Compare ordinary and fallback counts, exclusive µs/contact, pulse, DoT, Crowd, total tick and both fixed tails.

### 2 · Cut hot death and landing work at emission — 0.15–0.40 / 0.25–0.65 ms, low

The p99 cohort spends 2.19 ms in death, .81 in rest, with overlap. This forecast needs roughly 10–30% of that death span or an equivalent saving across the overlapping and separate landings. `crowd.gd:1938–1949,1966–2048` already pools meals and uses native flights. At 72 flights it lands immediately. `bodies.gd:54–90` and `_rest` transform the two halves again. `gnaws.gd:17–56` and `scripts/game/colony.gd:622–645` lead to already-native particles through a script burst. `scripts/vfx/vfx_recipes.gd:118–128,341–359,1015–1044` fans out multiple calls per bite. Timing the later update misses emission.

* Break out landing support, stain, Gnaws, recipe and overflow time. Share the exact transformed endpoints in the same landing call. Cache validated hot receivers per scene. Keep meal selection, generation, immediate support queries, stain order, jolt gap, random draws and callbacks in place. If recipe dispatch dominates, give the existing ordinary burst a single synchronous native entry, passing the existing parameters, pools and quality choice. Emit in the original order, including interleaved random draws for seeds and axes. Keep other recipes in script. No art changes.
* Only if saturation is frequent, replace the full-pool scan per particle in `native/src/ink_motes.cpp:109–175` with a lazy maximum tournament keyed by **age/life, lowest index on ties**. Build after repeated overflow within an update, repair the replaced leaf after pre-aging, invalidate on update, swap-compaction, clear or limit change. Skip it at low occupancy. Keep writes and flush on main. A small scan may still win.
* Town, Surge and Glutton checks, then force a rendered packed pile, full flights, pool reuse and reduced effects. Compare ordered RNG, meal generations, both supports, landing indices, R8 stain bytes, particle buffer, jolt times and layer pixels. Reject any RNG drift even for apparently cosmetic effects. Look for falls in exclusive rest and emission, death and Arms cost across both fixed laps, with no transfer to upload or draw.

### 3 · Pay once per number window, once per printed label — 0.15–0.35 / 0.20–0.50 ms, medium-low

`scripts/ui/world_overlay.gd:32–35,61–78,127–143,218–269,478–505` accumulates before death, closes in insertion order, follows the still-living target, then culls and formats. **24 visible labels doesn't bound pending work.** At every impact `StreetStrikes::number` does dynamic property calls even for windows that will be suppressed. At every redraw the overlay measures each string and submits an outline and fill. Overlay draw alone averages .48 / .58 on Late tails vs .10 / .11 Street. Several things differ between those routes, so this is a scale estimate only.

* Give the existing script Hit a native RefCounted base with bound, directly writable fields. Keep the same object in the same typed dictionary, including for script hits. A native cast on the common path replaces the per-field property dispatch, preserving the `street_arms.gd:116` setup contract. Alternatively keep the script Hit if measured savings are all in draw. No second pending queue or late merge. Keep live settings, non-finite rejection, held offset, exact double addition order, first-open time, last anchor, Swipe OR and latest resistance even across different sources. The count cap and neighbour priority stay in script.
* On final formatting, cache width and if helpful an equivalent shaped text run with the label. Invalidate for font, scale, size, locale or theme change. Replay outline and fill at exactly the current projected and focus-shifted coordinates, same order, alpha and flags. No new view cadence, clipping or thread. If shaping changes rasterization, retain only the width cache. Measure ingestion, closing and drawing separately and compare normal fixed runs. Use `--no-numbers` solely as a diagnostic bound including all layers.
* Verify Town, Glutton and boss review, then in motion cover multi-source and fatal first hit, reuse within .35 s, moving and held victims, Swipe beating an ordinary neighbour, Cleanse fractions, toggling numbers off and .7 s expiry. Compare each pending and displayed record plus full-scale glyph and bar crops, including reduced motion. `scripts/components/bite_component.gd:12–30,51–76`, `scripts/game/colony.gd:364–373` and `native/src/street_strikes.cpp:194–246` already implement the automatic 1.2 s, 144°, base 1.6 m Swipe with modifiers and an ordered group snapshot. Preserve the whole arc and print last. Don't substitute Arms' capped, potentially stale grid. No separate Swipe span exists. `scripts/ui/hud_marks.gd:30–40` caps boss bars at two. `world_overlay.gd:343–367,462–468` still has Journeyman treatment and machine wear. I found no reason to budget for another pass removing Crowd bars.

### 4 · Reduce periodic Crowd scans without changing who sees whom — 0.07–0.18 / 0.10–0.30 ms, low

`crowd.gd:1269–1309,1418–1514` builds Dictionaries, updates Band properties per person and collects contacts roughly every .2 s. `crowd_minds.gd:40–68` scans again for pressure. Look alone is .04 all but .34 on the 1% tail and peaks near 2.61. Its small duty cycle limits the percentile gain.

Use stable Band slots and a reusable scratch array in StreetWalk. On main perform just the ordered reductions for alive, position sum, bitten, hostile and near, and return compact per-band totals and ordered references for contact work. Apply before existing contact weighing, rout decisions, host checks and RNG, with the original float accumulation order. Leave scripted exceptions on the current path. **Do not fuse the scans** across direct, fill, march or volleys. Use a second native count at the later pressure point if still hot. Keep Hourglass and held exclusions. Only then consider moving the `_flashed.keys()` loop at `crowd.gd:2085–2095` into the existing native flash path with ordered expiry. Compare pre/post Band snapshots, rout and volley choices, flash frames and input response under Town, Surge and areas checks plus both fixed courses. Track look cost on frames where it runs, all-tick cost and the ranks these frames actually occupy.

### 5 · Reuse the tail meter's math inside one drawing — 0.03–0.12 / 0.05–0.20 ms, low, test first on Street

**34 of the 48** original Street 2 top frames have index modulo 12 equal to 10 at 144 fps. All 48 carried a tick. Deferred work is .40 (.04 spread) on average, 1.69 (.53) on that 1% tail. This is a lead, not attribution. The tick cadence, Crowd poses, meter and other 12 Hz drawings can coincide. The overlay's .11 ms alone cannot explain this.

Instrument `meter.gd:90–116,154–189,216–241`, `chain_marks.gd:122–146` and other HUD draw callbacks separately. If confirmed, snapshot reduced motion, growth, wave constants and thickness once per draw. `_wave` currently repeats growth and `calm()` along the track and each segment. `scripts/ui/ui_kit.gd:167–175` resolves settings. Compute segment transforms once and replay unchanged for rim then ink, preserving all sample positions and draw order. Main GDScript only. This avoids repeating math on the same drawing. Keep redraw, beat and input timing. Check level gain, shedding, clock, Chain, calm and resizing in the rendered HUD, compare paired pixel crops and require less deferred time in that phase of **both** presets. A hidden-HUD diagnostic can also remove other UI work. It cannot identify this function.

### 6 · Remove temporary scenery construction — 0–0.08 / 0.03–0.15 ms, medium for individual peaks, low for Late percentiles

See §5 for the build and proof. This ranks much higher for worst-frame comfort. The isolated chunk peaks are too sparse to claim them as a flat tail saving.

### What that buys

Use the brief's prior **15.30 / 17.61** as a planning anchor, not as a result reproduced by the noisy first series. That already saves 24.6% / 27.9% against audit 2. A reasonable working allowance for the three in flight together is **.70 / 1.10**, leaving **14.60 / 16.51**. For the six trials together I would budget another **.90 / 1.40**, leaving **13.70 / 15.11**. This assumes a real win on contacts, plus some UI and landing savings. I discounted overlapping work, wins that only affect rare frames and movement of other frames into the tail. These are scenario deltas, not sums of profiler percentiles.

That is about **33% / 38%** off 20.30 / 24.43. It still needs **3.55 / 2.91** to make 10.15 / 12.2 and **5.70 / 4.11** to make 8 / 11. Even an optimistic combined 2.70 / 4.00 saving on the previous build gives 12.60 / 13.61. On any different clean baseline subtract the illustrative 1.60 / 2.50 once. If the trials fail, remeasure before allocating the rest. There is no measured route to a 50% reduction yet. In particular even whole-frame Street p95 was above 8 in the brief, without the Late kit. Investigate engine submission and draw waits in parallel from day one.

## 4 · Review of changes already in flight

These are independent estimates relative to the build measured here. No implementations of the three were installed for this audit.

1. **Hit carry, .30–.90 / .60–1.50 ms, low.** This assumes the busiest eligible bursts actually move and there is spare time on the next tick. Shifting a quarter of a ~3 ms pulse on a heavy frame is plausible. With consecutive overload, cost moves to another tail frame or grows. If only a few capped Arms hits qualify, book zero. `street_arms.gd:626–648,672–732` resets its 26-hit budget per **process** call. `titan.gd:88–101,150–182` can add a Wheel burst. At 144 Hz a physics-only counter can miss idle frames or charge multiple resets. `effects.gd:41,198–208,404–414,469–480` and `native/src/town_targets.cpp:291–351` already limit due areas to six, with extra direct pulses and live ordered visits. Preserve area cadence.

   Stamp eligible hits with the authoritative tick, stable sequence, life ID as well as object, source, direction/impact, generation, depth, cause, blast and relevant power state. Drain prior debt first at a defined live tick phase, never push it again even if over budget. Count stale lives explicitly and never strike the replacement. Preserve immediate Lead Rat incoming hits, boss blows, own Swipe and Bite including nested calls. Keep the existing Arms admission cap distinct from the deferral queue. Watch signals, appointments created during a callback, first infection, armour, no double reward, post-death bitten and RNG (`native/src/street_strikes.cpp:167–194`, `scripts/components/infection_component.gd:279–307`, `scripts/game/round_director.gd:438–453,472–484`). Measure maximum debt age, two-tick cost and same-frame multiple physics steps, pause, slow motion and Hourglass. One simulation tick need not be 16.7 ms on a wall clock.
2. **Alternating decisions, −.15 to +.10 / −.20 to +.15 ms, low.** Book zero pending a precise inventory. `crowd.gd:37,1322–1326` has THINK=6. `native/src/street_walk.cpp:448,513–531` staggers by order and scales decision delta by period. The current average is about 63 acts per tick (26.1 per rendered frame × 1440/600). Six to two would **triple** eligibility. Combining two modulo gates can starve the same actors. `native/src/sim_core.h:27–28` and `native/src/colony_step.cpp:185–199,314,418,439,574` already slice four ways, including danger, target, feeding and Bite opportunities. A global four-to-two switch also changes combat. Only cohort expensive, genuinely every-tick planning. Retain the existing slower clocks, elapsed-time accounting, ready checks and ordered collision, avoidance, movement and hit resolution. Track per-actor decision gaps across reuse, swaps, Surge and reversals. Even halving .28 ms of tail act time buys .14 on those frames. Colony wait is only .06.
3. **Edge shadows, .05–.25 / .05–.30 ms, low.** `crowd_figures.gd:84–88,324–337,385–403` binds shared batches by role, already with lying bodies off. Shadow state is per instance node, not per MultiMesh slot. New groups may cost draws and uploads, and a shader discard may leave vertex work intact. Measure actual casters and passes. Keep fills ordered and capacities sufficient, handle carried props, camera travel between drawings, low-sun reach and zoom. Compare a protected centre mask including shadows cast inward by edge figures, ensure bosses, Lead and buildings stay unchanged, review boundary shimmer with Opus. Measure both CPU and GPU as well as wall times. Disabling **all** sun shadows in `scripts/game/district.gd:472–473` is only a sensitivity experiment.

## 5 · Hitches and the rest of the game

### Recurring spikes and startup

The following are medians of **per-run maxima** on the first three pairs, with range widths, in ms. These are useful locations to probe even when the magnitude is unstable.

| Location | Observation | Implication |
|---|---|---|
| Street lap 1, index 1066 | Riverside furnish 2.78 / 3.84 / 3.69, median 3.69 (1.06). Whole frame 14.88 / 18.18 / 23.93, median 18.18 (9.05) | Same stage each time, only part of the hitch. |
| Street lap 1 | Alley furnish 5.02 (.27), Well 3.14 (.65), Foundry 2.89 (.80) | Alley is a more reproducible hotspot than most total-frame maxima. |
| Late lap 1 | Chunk step 6.19 (1.54), Alley in L1 and Well in L2/L3. Foundry .98 (.87) | Cold furnishing matters on entry. |
| Late lap 2 | 252 chunk-step frames, Riverside peak 3.15 (1.58), total stream 3.30 (.82), nav join .64 (.08), Wide join .40 (.25), Foundry .12 (.11) | Old nav and printing problems are poor first bets for this lap. |
| Late lap 2 tree | Detach .16 (.17), process delete/sync 3.12 (.93), deferred 4.36 (.67) | 27 retire frames, 50 shell frames. End-of-process spikes are not established tree deletion cost. Deferred also contains drawing callbacks. |

**Build and pipelines.** LAP_DEVICE build Late 6585 / 5752 / 6612 ms, median 6585 (860), Street 5875 / 6469 / 6948, median 6469 (1073). This is load latency. LAP_PIPELINES draw stayed **zero**. Mesh 36, surface 187→189 by ready, canvas 6→7 by settled. Ready → L1 → L2 background specializations 121→129→129 Late, 107→113→115 Street. These samples bracket phases. They neither assign a first-use stall to a given frame nor rule one out in a different fight. No evidence to retry broad shader warm-up, the drawing-step manager or thread model 2. B3/B4 found texture errors and replay changes with the latter.

**Furnishing fix for row 6.** `scripts/town/chunk.gd:312–372,385–422,665–704` builds temporary meshes, gathers surfaces, joins arrays on a worker and adds surfaces on main, then frees intermediates. Riverside alone makes 15 deck parts and 18 strips plus posts and barrels. First time separate `_prop`, Sway/Ripples setup, lamp, gather, join wait, commit, disposal. For the repeated static parts feed immutable source arrays, material keys and identical ordered local transforms directly into the existing join instead of making and dismantling nodes. Cache only invariant arrangements by kind, facing, stage, end choices and any seed-dependent inputs. Keep varying water, doors, collisions, lamps, Rites, seeded decorations, wind and moving actors in place. Keep Resource access, scene changes and upload on main, generation-check results and drain at exit. Avoid extra total mesh copies. Measure memory and startup too.

Keep `scripts/town/chunk_round.gd:246–283,362–455` publication and teardown order and `round.gd:445–493,891–909` warm/dress order. A strict new stage cap previously changed replay. Avoid the rejected wind merge (pixels) and scatter merge (GPU). Compare Town and areas checks, door states, recruitment, blockers, lamp energy, vertices, normals, draw order, bounds, seeds and all isolated street pixels. Run live travel, reversals and zoom transitions. Aim first at 1–2 ms off an affected stage with no later spike, verify recurrence and peaks on both fixed courses. Judge the small p99 estimate separately.

### Fights and First Night

Separate runner probes, same run ID convention and startup certificate failure as §1. `astra_notes/measure.ps1` records switches. Common flags `--endless-probe --god --seed=43 --profile-1080 --profile-from=8 --limit=26`, rendered 1920×1080 without fixed FPS. Playground is editor-only here (`round.gd:189–194`). The 80-rat fights reached PLAYGROUND PASS at 26.02 s, game clock 0, Crowd 0. First Night used the release pack with `--first-night=7 --walk --measure-from=8` (one extra second of settling). These are process-to-process samples from `probe.gd:816–867,989–1000,1055–1082`, excluding pauses or modal gaps where the probe resets. Each pair is a replication, too small to separate subtle improvements from noise.

| Job | Run ID (runner s) | Frames | p50 | p95 / p99 | CPU / GPU p95 | Worst ms @ game s |
|---|---|---:|---:|---:|---:|---:|
| Gravedigger Captain, barrage,ward | 145618-5012-2b8d49d1 (74.45) | 2966 | 5.99 | 8.03 / 8.97 | .83 / 2.13 | 14.94 @ 11.58 |
| repeat | 150146-48852-28eb8de0 (68.82) | 2971 | 6.10 | 7.05 / 7.51 | .63 / 2.24 | 9.23 @ 8.57 |
| Archangel, free | 145734-11568-5785e6ae (99.81) | 2960 | 6.03 | 8.00 / 9.28 | .73 / 2.74 | 12.91 @ 12.95 |
| repeat | 150256-36524-cd7e7b82 (69.87) | 2970 | 6.11 | 7.36 / 7.80 | .66 / 2.27 | 8.84 @ 18.55 |
| First Night lesson 7 | 150018-13252-f00e1580 (87.97) | 9311 | 1.82 | 3.42 / 4.35 | .60 / 1.89 | 7.23 @ 25.61 |
| repeat | 150407-18868-3365ff9b (74.97) | 10813 | 1.61 | 2.60 / 3.28 | .47 / 1.50 | 6.49 @ 8.03 |

Median (spread) p95 / p99 for Captain **7.54 (.98) / 8.24 (1.46)**, Archangel **7.68 (.64) / 8.54 (1.48)**, lesson **3.01 (.82) / 3.815 (1.07)**. Median worst frames 12.085 (5.71), 10.875 (4.07), 6.86 (.74). Startup build medians 6167.5 (325), 6291.5 (411), 5857 (1244) ms. Fights hover near 165 fps, the straight walk disables the cap. No cold-spawn inference or like-for-like release comparison from these fights. The two worst fight frames did not repeat at the same age. Stream was under .1 ms on them. Neither a named attack nor a shader stall is established.

Both fights spawned at age .017. Captain initiated Barrage at 2.567 and Ward at 7.450 both times. These timings sample Ward and later play. A dig stress should separately count candidate trials, blockers and time in `bosses/gravedigger_captain.gd:231–286`. The pocket test already goes through a native field overlay (`scripts/game/nav_field.gd:140–153`). Reuse unchanged blocker inputs for one search if necessary, retain candidate order and the full safety checks. Time the oversized thrown token's first pose and draw separately. For heavy blows log contact, camera lunge, time scale and actual present intervals. `scripts/game/impact.gd:26–44` and `scripts/game/game_feel.gd:85–115` can produce intentional movement and hitstop without a CPU hitch. God mode isn't evidence for ordinary Lead Rat damage.

Both First Night runs logged lesson 7 and page taken, distance 65.65 m, zero measured Crowd and kills. Count only the **lesson sample**, not a verified Warden fight or completed tutorial. `first_night/first_night.gd:162–205,457–481` builds the tree, yard and road before the sample and only loads, instantiates and adds the Warden after pickup, deal and approach. Mark those four boundaries in the existing First Night check and include the actual Watch, rain, pause and transition. If cold resource load dominates, request the same scene during the earlier approach, validate completion and instantiate at the same trigger with synchronous fallback. Keep payouts and first input frame unchanged. The full `first_night` preset drives the functional check, not STREET_PROFILE (`round.gd:440–443`).

### Drawing on first use

`plates.gd:86–96,319–338` already asks for the local roster, token and hound. `bosses/foundry.gd:52–121,126–160` runs a worker, walking poses first, then the others including aimed quarters, masters before Journeymen. The check for a completed key isn't a reservation. The main thread can repeat work already in progress. `print_budget.gd:12–34` admits up to four starts on idle frames before the clock millisecond changes. It cannot interrupt a long commit. `bosses/figure.gd:68–85,114–149` asks for walk1 immediately. Its empty warm call cannot start more work. A requested drawing uses synchronous **now** even if there is no idle budget. This is the risk on a cold encounter. The whole roster isn't normally cut synchronously on spawn.

**Small fix after measurement.** In `bosses/foundry.gd` prioritize the next known roster entry's first walk, entrance, warning, required token and imminent aimed key within the existing queue. Include a generation-aware per-key state for requested, preparing, ready and committed. Publish only immutable prepared data under the lock, do Godot mesh/material commit on main, deduplicate completion and drain at teardown. Never block main on the entire queue. Preserve an immediate exact fallback for an unexpectedly early draw. Don't hold the lock while cutting or committing. Keep priority changes outside the gameplay RNG and drawing functions. Review the equivalent requests at `bosses/marks.gd:87,122` and `elites/stage.gd:155,241,269,329` separately. No proposal to edit the masters. Verify cold and warm starts, interrupted exit, aimed quarters, attached tokens, warning readability, attack order, first-frame pixels and input in live fights. Measure how often demand misses and wall time saved on **that** frame. Budget zero routine Late gain.

**Evidence for the risk, not fresh frame timings.** `docs/work/gods/anim/harbour.md:365–369` recorded 57 Quarantine Master keys including aimed variants, 797.6 ms total, 19.9 worst, and 52 Net-Caster keys, 629.3 total, 19.6 worst. `anim/pits.md:279` recorded 8.0 worst for the Gravedigger Captain, `anim/countryside.md:264,278,291` 7.3 / 7.3 / 6.0 for its three, `anim/elites.md:388` 2,070 ms for 244 drawings, only a mean of 8.5. The latter is a different gallery path. `journeymen_film.gd:96–99,120–152` calls Foundry.now on each key and times it, including already prepared or cached cases. The roster falls back to master keys where no dedicated Journeyman exists. If a 19.9 ms key actually misses on main it alone exceeds the 11 ms budget. No inference that one did during these fights.

## 6 · Needs approval

Ranked by plausible Late 2 p99 upside after the three approved changes. These are exploratory **p95 / p99 wall ms**, low confidence. Some could regress. Each needs its own control, including a new rules reference for a changed simulation. None is in §3's arithmetic.

| Rank | Trial | Estimated gain | Cost of permission and test |
|---|---|---|---|
| 1 | Fewer due plague areas per tick | .25–.65 / .40–1.00 | Six to four can remove at most a third of a full due batch right there. Direct pulses remain. Reverse traversal, radius growth, mend, newly queued bursts, expiry and the next due time all depend on the resolution tick. Measure oldest debt, damage and survival over minutes. Overlaps hit carry. |
| 2 | 30 Hz physics | −.50 to +.50 / −1 to +.80 | High risk. At 144 Hz a lap would still have 300 tick frames, far more than 73 or 16. The overall p95 samples around tick p76 instead of p88 under clean separation. Double delta and accumulated events can make those ticks slower. Rework input, interpolation, collisions, cooldowns and progression before treating any average throughput gain as tail relief. |
| 3 | Mobile renderer | 0–.45 / 0–.60 | Separate pack. Check all four inks, normal/depth effects, lights, shadow reach, water and UI. A viewport GPU win may be hidden on CPU-heavy ticks. |
| 4 | Crowd/body LOD bias, then Colony LOD separately | .05–.30 / .05–.40 | 2.46M end primitives warrants a per-pass census first. `crowd_figures.gd:400` uses 3 / 1.5. Check silhouettes, rim, held actors, distance transitions and close bosses. |
| 5 | Disable 2D MSAA | 0–.25 / 0–.30 | `project.godot:131–134` has 2D at 2, 3D already 0. Compare thin HUD diagonals, danger cues and resizing. Saves no Infection work. |
| 6 | 12 Hz Crowd, Prey or effect movement | 0–.15 / 0–.25 | Existing pose gating already reduces redraw. Beware bunching work, stepped motion, stale targeting and skipped contacts. Trial separately, never combine to make a bigger number. |
| 7 | Shorter corpse retention | 0–.05 / 0–.10 | `bodies.gd:10` has 90–98 s. The two ten-second laps hardly test that horizon. Distinguish the 112 per-role slots, separate meal lifetime and support history. Use a long live pile and backtrack before assigning any benefit. |

## 7 · Assignment for two Astra lanes

Freeze the post-approval reference together. Keep the lanes' changes independently switchable until the last paired measurement. Opus reviews the same authored poses, warning frames, particles, shadows and HUD. **Nothing new to draw.**

| In order | A · sole native builder | B · measurement, presentation and streaming |
|---|---|---|
| 0 | All `native/` including registration. Add opt-in aggregate exclusive timers by source and life result in StreetStrikes, TownTargets, CrowdInfectionSim and InkMotes. Add timed spans for listener, landing, occupancy and overflow in A's scripts. Return one per-frame block to main. | Own `tests/rites_flow.gd`, `scripts/game/perf_counters.gd`, `probe.gd` and capture analysis. Add the rank, attribution, upload and A/A probes in §8. Define the flat counter schema with A. Check overhead first. |
| 1 | Row 1, including `scripts/components/infection_component.gd`, `crowd_infection.gd`, `street_arms.gd`, `effects.gd`, `scripts/game/{colony,round_director}.gd` and the four scene child declarations named there. Stage the two boss-area scene type edits only with those owners. | Rows 3 and 5 in `scripts/ui/{world_overlay,hud_marks}.gd`, `meter.gd`, `chain_marks.gd`. Start with width caching and meter arithmetic. Keep the current script Hit fields and dictionary contract until A delivers the optional native base. |
| 2 | Row 2 in `crowd.gd`, `bodies.gd`, `stains.gd`, `gnaws.gd`, `scripts/vfx/` plus native. Then supply row 3's native Hit base and common cast. A alone builds both DLLs. | Row 6 in `scripts/town/{chunk,chunk_round,kit_builder}.gd`, `wide_street.gd` and `round.gd`. Baseline on the same DLL before testing the integrated Hit change. |
| 3 | Row 4, including `crowd_minds.gd` and StreetWalk. Recheck gains after B's work. | `plates.gd`, `playground.gd`, `print_budget.gd`. Only the small named `bosses/foundry.gd` demand timers and key priority change if justified. Time Gate and Elite entry from the caller first. No drawing folder sweep. |

One integration owner (B) records selected packs, runs paired rendered verification and reports each landing plus the combined result. A hands off builds and matching hashes. No shared source edits or simultaneous rebuilds.

## 8 · Missing evidence and the smallest useful additions

* **Cutoff frames and exclusive work.** In the existing lap collector store frame index, physics tick count and the ordered phase spans in a preallocated buffer. After the lap print ranks 73 and 16 and their neighbours, plus p50/p95/p99 by tick class. Preserve the current means. Track source and nesting depth so an area → strike → death → payout chain is timed once per exclusive scope. Count actual Swipe scans, accepted targets, per-source number attempts, closes, suppressions, labels drawn, signal calls, active bars and post-approval carry age. Sample or aggregate locally, avoid a mutex and time query per victim. A/A with counters off determines observer cost.
* **Main, worker, engine and GPU.** Record enqueue, worker start/end, main join start/end, wait and commit with task and source-frame IDs, including chunk and path jobs. Attribute a sample to its task, not whichever frame wins the counter lock. Capture a separate engine CPU sample with script stacks, render submission, resource frees, present waits and GPU pass timestamps against the same frame IDs. Only read back asynchronously. Distinguish engine cull/submit from GPU fill and blocked presentation. Per-pass draw, primitive and caster counts after culling would tell whether reworking submission can plausibly close several ms.
* **Spikes.** Add a small rolling buffer around scene spawn, chunk publish/retire, group registration, deferred work, hitstop and first visible pose. Include frame zero, tree add/remove counts, load/instantiate/ready times, pending printer depth, duplicate preparations, cold vs ready vs committed key, cut/prepare/commit µs, actual pipeline deltas and first take of input. Log after the encounter. Include each lesson and the worst unpaused frame beside intentional pauses. Cover real multi-boss waves and a 90+ s body revisit, then run on lower-end hardware. Neither pinned laps nor debug arenas establish whole-game acceptance on their own.

### Execution limits

Each of the 17 completed runner jobs above logged the same certificate-store error and failed at runner level. I found no other engine error in these logs. The 18 timed fixed laps and four additional trace laps reached the expected game checks with zero failures and identical reference signatures. The two editor fights and the release lesson used separate probes. No Godot run was visible. All writes outside the report and its notes were the runner's isolated artifacts.

Shared free space fell from over 21 GiB to below 10 during the audit. I cancelled only my own waiting runner **144640-42072-bd2a9c22** before Godot, then resumed after recovery. Free space fell below the floor again during L5. I stopped launches, kept the logs, removed only my generated pipeline-cache files and temporary trace captures, and left the shader directories alone after automatic review rejected recursive cache removal. My completed run trees together occupied about **97 MiB** after cleanup. The queue exited at 16:18 local with **7.55 GiB** free on C:. Even removing all my runs could not restore the shared disk margin. No other auditor's files or processes were used for cleanup.

This prevented the optional Harbour crowd walk, fresh per-key drawing repeats and independent `--no-numbers`, `--no-shadows` and Street `--no-hud` diagnostics. Their switches in the notes are recipes, **not results**. I have not assigned the entire overlay span to numbers, the Street periodicity to the meter, or a historical cut time to an observed spawn. When space permits, repeat those diagnostics interleaved with controls before choosing the lower-confidence trials. No code change, native build, pack replacement, settings override or art work in this audit.
