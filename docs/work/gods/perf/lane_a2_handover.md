# Lane A through A2, 15 December 2026

Worktree `gods-perfa`, branch `gods-perf2a`, base `2bd408a5`. Uncommitted. No A3–A5 work or art. Nothing needs drawing.

**Keep A1 and A2 for integration.** All four course signatures from the untouched build match the audit and every subsequent repeat. A1 removed most of the navigation spike. A2 saved time in target snapshots, area pulses and the native step, with little further change in frame tails. The final Late medians are **14.00 / 17.10 ms** and **18.43 / 21.71 ms** at p95 / p99. Compared with the audit medians, those are reductions of 10.7% / 16.2% and 9.2% / 11.1%. Lane A through A2 misses both the 50% goal and the standing 8 / 11 ms target. These measurements exclude the parallel lane.

## How to reproduce

Build with `./native/build.ps1 -Target both`. From this worktree run `pwsh -NoProfile -File docs/work/gods/perf/perf_run.ps1 pack`, then substitute `laps_street_fixed` and `laps_late_fixed` alternately three times on that export. One runner job at a time, hidden desktop, seed 43, 1920×1080, 144 fixed frames per simulated second, two 1,440-frame laps of 600 physics ticks. Fixed inputs replenish to 440 people and 100 or 660 followers. Late grants the staged kit and exercises Surge. All timings below use elapsed wall time. This is a replay under replenishment, with pinned streaming.

**Export limitation.** Every pack finished savepack and staged the release DLL, PCK and executable. The runner marked each export FAIL for the Windows root certificate store error, including with the temporary Git CA file. The untouched pair also had that diagnostic, with both gameplay summaries clean. For the instrumented laps I appended the Git CA setting to the packed private override and restored its bytes after each job. Headless checks used the temporary worktree override. All 18 instrumented runs passed the runner. No release certification implied. The final staged and working release DLLs both hash to `9A7B7BF407A52E7AF7AE486B168A6F272A1D348955172A516410C371E6C50185` (SHA-256).

## Commit groups and decisions

Paths are relative to the worktree. Endless scripts below are under `scripts/modes/endless/`. Native files are under `native/src/`. Both tracked `bin/plaag_native.windows.template_{debug,release}.x86_64.dll` files are the final A2 build. For separate buildable commits rebuild the pair at each source boundary. SConstruct already globs new .cpp files. Stage only lane files. The export generated an untracked playground_elites.gd.uid in the excluded Elites directory, left alone.

### A0

- `street_walk.{h,cpp}` brackets the actual Callable dispatches in advance. `crowd.gd` submits act, draw (script drawing callbacks including held and plate), remaining callbacks, native loop remainder, people copy, look and volleys. Fall timing includes synchronous retirement. No steering or drawing logic moved.
- `scripts/game/nav_field.gd` times bake and join. `scripts/game/colony.gd` times parameter sync. `crowd_infection.gd` covers active meter ticks including Prey, which uses the same class. `street_arms.gd` separates indexing and body, and `effects.gd` brackets pulse, payout and birth. All feed PerfCounters. Keep timer brackets when staging later replacements. No benchmark edits.
- The report multiplies every value by 0.001. I supplied 1,000 per call or hit so counts read directly as calls or hits per frame. The *_us keys therefore print **ms per frame**. The all group includes idle and zero-cost frames. P95 and p99 groups are conditional means on slow whole frames. Nested spans overlap. In particular, do not add fall, payout, birth or sync to pulse or arms. The Crowd split omits construction of the tick dictionary. Per-callback instrumentation adds some overhead. A single untouched pair is a reference for equality only.

### A1

- `nav_field_ops.{h,cpp}`, registration in `register_types.cpp` and `scripts/game/nav_field.gd` move static bake and row joins into native code. Scalar extents and margins stay double, transform inputs and outputs round through Godot vectors. Last blocker wins, including push_z, coarse cells sample their centre and unfilled regions stay closed. The public bake and join signatures and the script queries are unchanged.
- `nav_grid.h`, `colony_sim.{h,cpp}`, `street_walk.{h,cpp}`, `scripts/game/colony.gd` and `crowd_minds.gd` share the packed data. ColonySim holds the immutable publication while the core reads its buffers. StreetWalk retains only the packed wall mask, which already shared storage in the old setter. Each consumer owns its BFS scratch. The empty field at startup needs no installed grid.
- Dynamic stamps remain in script. A clone shares packed storage until a write detaches it. A publication replaces the per-cell patch API. Preserve owner order, invalidate the goal and empty spatial snapshots on an edit. Workers can keep the previous masks. A frequently rewritten dynamic field can pay a full copy on write, which the Town laps do not isolate. Before threading the Colony, keep the grid owner alive across the entire step.

### A2

- `target_grid.h`, `town_targets.{h,cpp}`, `sim_core.{h,cpp}`, `combat.cpp`, the bite-grid reset in `colony_sim.cpp`, `street_arms.gd` and `effects.gd` use one native 4 m grid implementation with **two time-specific views**. The Colony needs every living outdoor target at the physics step. The arms view must remain stale for 0.12 s, cap at 520 within 46 m and append indoor targets only with forms. Sharing one current membership list would change who can be hit. TownTargets shares the Infection lookup cache, and the Colony groups its original 0.85 m rejection cells by centre with the old exact bounds check. Reverse insertion preserves tie order. Open Grave still gets first-seen dictionary order on demand.
- Native nearest, pulse and sweep walk cells x then z and read live positions. Sweeps count rejected tests, preserve flat distance and share budgets with nested hits. Effects and Breeds already converge on pulse. One native pulse at a time calls catch_plague in order, preserving the six-area budget, spread, mend, depth, kill attribution, visual events and RNG. Native sweeps call the existing _hit on the same frame. No hit, signal or reward was deferred. Re-index only outside traversal, as the current callers do.
- `crowd_infection_sim.{h,cpp}`, `register_types.cpp`, `crowd.gd` and `crowd_infection.gd` use one physics child immediately before the first Person. Slot order follows permanent child creation. Newly scheduled meters wait for the next physics step. The native loop computes ordinary slow gains and calls back for damage numbers and value changes before the next slot. Capped meters use the existing ward and Cleanse logic. Prey keeps its callback. A guard explicitly re-enabled by its owner skips the batch to prevent a double step. Keep suspension, renewal and rate updates together. The native path assumes the ordinary Crowd's zero base, bonus and Cleanse rates. The batch timer includes iteration and dispatch that the old per-node timer excluded. No isolated DoT saving is established.
- `crowd.gd` and `crowd_person.gd` use increasing admission tickets and binary search for immediate ordered removal. Tail movement remains linear. A swap would alter the next turn and tie order. `scripts/components/infection_component.gd` caches the Round's sole StreetArms recipient and calls it before died. `scripts/game/colony.gd` checks the four birth-sensitive values before resyncing and caches the Run reference. A mid-step tuning change still takes effect immediately. Probe._stock independently requests a full sync on replenishment. The cap and litter allowance reject most attempted births before add_rat.
- No whole step was reverted. A2 earns its place on the measured component reductions below. Arms body, births and the standalone DoT bracket show no convincing improvement. I ruled out swap removal, a single fresh membership snapshot, deferred strikes and combined payouts on ordering grounds. The remaining synchronous work dominates busy frames. No claim of an independent speedup for each hunk. The initial headless Endless trial caught a typed empty indoor list error even though all assertions passed. Corrected before the A2 pack and final suite.

## Equality and measurements

The fixed signature covers the Lead course, tick presence, Crowd, follower count, deaths and Crowd RNG. It cannot prove every actor field or pixel. No rendering, art, pose or rule changes were intended. End counts below precede the next refill. Every lap had zero missed stock frames. Visible means, distances, end counts, draws and primitives agreed across all builds.

| Lap | Signature | Followers | Crowd | Visible | Metres | Draws | Primitives |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Street 1 | 2577598181 | 100 | 440 | 394.3 | 49.2 | 1515 | 1191772 |
| Street 2 | 2763012653 | 100 | 440 | 314.6 | 47.5 | 1656 | 1211383 |
| Late 1 | 2154779250 | 659 | 437 | 348.9 | 45.9 | 2067 | 2728768 |
| Late 2 | 2938553636 | 660 | 440 | 417.2 | 43.2 | 2188 | 2702013 |

Three-run medians with spread (maximum minus minimum) in parentheses, in ms. The process and join columns are conditional phase means on the 16 p99 frames. Join is included in process.

| Stage | Lap | p95 | p99 | p99 process | p99 join | Tick callbacks |
| --- | --- | --- | --- | --- | --- | --- |
| A0 | Street 1 | 9.49 (1.66) | 16.87 (2.50) | 18.36 (3.70) | 11.67 (2.10) | 2.88 (0.30) |
| A0 | Street 2 | 9.25 (0.75) | 18.57 (0.50) | 18.50 (1.06) | 12.89 (1.00) | 3.05 (0.27) |
| A0 | Late 1 | 14.67 (0.21) | 19.30 (1.49) | 15.42 (3.85) | 7.01 (3.85) | 5.42 (0.13) |
| A0 | Late 2 | 20.17 (3.45) | 28.96 (7.88) | 18.99 (5.06) | 10.64 (5.48) | 7.40 (0.86) |
| A1 | Street 1 | 8.54 (0.22) | 11.10 (0.85) | 6.59 (0.44) | 0.05 (0.01) | 2.66 (0.02) |
| A1 | Street 2 | 9.21 (0.72) | 10.74 (1.23) | 4.89 (0.19) | 0.04 (0.03) | 3.08 (0.23) |
| A1 | Late 1 | 14.07 (1.06) | 17.27 (1.11) | 8.17 (1.60) | 0.03 (0.02) | 5.35 (0.26) |
| A1 | Late 2 | 18.39 (0.71) | 21.80 (1.58) | 8.37 (0.62) | 0.04 (0.00) | 7.21 (0.10) |
| A2 | Street 1 | 8.59 (1.38) | 10.80 (2.90) | 6.46 (0.98) | 0.05 (0.02) | 2.60 (0.27) |
| A2 | Street 2 | 9.20 (0.46) | 11.17 (1.55) | 5.05 (0.90) | 0.04 (0.01) | 3.04 (0.12) |
| A2 | Late 1 | 14.00 (0.56) | 17.10 (0.92) | 8.28 (1.17) | 0.03 (0.01) | 5.33 (0.22) |
| A2 | Late 2 | 18.43 (0.39) | 21.71 (0.72) | 8.80 (1.61) | 0.04 (0.00) | 6.92 (0.05) |

Late lap 2, medians (spread) in ms. The first six rows are tick-frame means from LAP_PHASE. Arms p95 is sampled on physics frames by LAP_COST. Remaining rows are all-frame means from LAP_COUNTERS.

| Late 2 | A0 | A1 | A2 |
| --- | --- | --- | --- |
| crowd | 2.808 (0.336) | 2.727 (0.037) | 2.759 (0.023) |
| sim | 1.538 (0.147) | 1.498 (0.020) | 1.360 (0.023) |
| targets | 0.344 (0.032) | 0.339 (0.015) | 0.227 (0.006) |
| effects | 1.930 (0.218) | 1.898 (0.030) | 1.692 (0.002) |
| breeds | 0.224 (0.027) | 0.222 (0.007) | 0.204 (0.003) |
| arms | 0.925 (0.049) | 0.858 (0.028) | 0.855 (0.012) |
| arms p95 | 5.270 (0.140) | 5.050 (0.100) | 4.990 (0.250) |
| act_us | 0.239 (0.029) | 0.232 (0.003) | 0.237 (0.001) |
| arms_body_us | 0.553 (0.038) | 0.517 (0.016) | 0.517 (0.006) |
| arms_index_us | 0.043 (0.005) | 0.041 (0.001) | 0.019 (0.001) |
| birth_us | 0.005 (0.001) | 0.004 (0.000) | 0.004 (0.000) |
| cpp_walk_us | 0.111 (0.017) | 0.107 (0.002) | 0.106 (0.002) |
| dot_us | 0.048 (0.007) | 0.047 (0.001) | 0.049 (0.001) |
| draw_us | 0.102 (0.010) | 0.100 (0.001) | 0.103 (0.001) |
| fall_us | 0.240 (0.016) | 0.230 (0.001) | 0.224 (0.002) |
| look_us | 0.035 (0.005) | 0.035 (0.001) | 0.036 (0.002) |
| nav_bake_us | 0.011 (0.001) | 0.001 (0.000) | 0.001 (0.000) |
| nav_join_us | 0.299 (0.082) | 0.005 (0.000) | 0.005 (0.000) |
| other_cb_us | 0.023 (0.002) | 0.022 (0.001) | 0.022 (0.001) |
| payout_us | 0.125 (0.011) | 0.119 (0.002) | 0.119 (0.003) |
| people_copy_us | 0.000 (0.000) | 0.000 (0.000) | 0.000 (0.000) |
| pulse_us | 0.847 (0.097) | 0.834 (0.014) | 0.741 (0.001) |
| sync_us | 0.013 (0.003) | 0.012 (0.000) | 0.012 (0.000) |
| volleys_us | 0.059 (0.007) | 0.057 (0.001) | 0.059 (0.001) |

Per-frame event means at the precision printed by LAP_COUNTERS, identical across the three repeats of each stage. The only change among shared count keys is sync_calls. A zero includes a counter absent from that lap.

| Mean per frame | Street 1 | Street 2 | Late 1 | Late 2 |
| --- | --- | --- | --- | --- |
| act_calls | 30.565 | 30.558 | 29.411 | 26.107 |
| arms_hits | 0.000 | 0.000 | 1.366 | 2.324 |
| arms_index_calls | 0.056 | 0.056 | 0.056 | 0.056 |
| birth_calls | 0.017 | 0.024 | 2.781 | 5.081 |
| dot_calls | 0.000 | 0.000 | 5.983 | 10.183 |
| draw_calls | 3.334 | 4.885 | 27.695 | 40.197 |
| fall_calls | 0.001 | 0.014 | 1.824 | 3.372 |
| nav_bake_calls | 0.012 | 0.013 | 0.009 | 0.018 |
| nav_join_calls | 0.013 | 0.015 | 0.010 | 0.023 |
| payout_calls | 0.029 | 0.049 | 3.849 | 6.803 |
| pulse_calls | 0.000 | 0.000 | 1.523 | 2.074 |
| sync_calls | 0.431 | 0.431 | 0.496 → 0.483 | 0.538 → 0.478 |

Late 2 has roughly 24.44 active meter steps per tick (10.183 × 1,440 / 600). The audit estimate of 200–400 active meters was too high. A1 to A2 tick callbacks fell by about 0.29 ms. The time in the arms body remained close to 0.52 ms per drawn frame, with around 5 ms at its sampled p95. Budgeting hits into later frames would change play.

## Run ledger

IDs are local under `builds/test-runs/<id>/`. Use release_pack/godot.log or endless/godot.log. Superseded pack binaries and lap shader caches were removed. Frame pairs are p95 / p99 in ms. Both presets ended with RITES_FLOW checks=9 failed=0 for Street and checks=10 failed=0 for Late.

| Stage | Pack ID |
| --- | --- |
| Untouched | 20261215-085055-26928-bc7b4094 |
| A0 | 20261215-085619-40028-e40ee9dc |
| A1 | 20261215-091510-25056-2fa22300 |
| A2 | 20261215-092752-46368-0715ed23 |

| Stage | Preset | Run ID | Lap 1 | Lap 2 |
| --- | --- | --- | --- | --- |
| Untouched | Street | 20261215-085309-10744-36c61105 | 10.04 / 17.61 | 10.81 / 18.60 |
| Untouched | Late | 20261215-085353-13244-14a2c79b | 21.89 / 27.03 | 22.40 / 29.18 |
| A0 | Street | 20261215-090451-46644-a56c289e | 9.49 / 16.87 | 10.00 / 18.82 |
| A0 | Late | 20261215-090540-46448-d602cba6 | 14.71 / 19.30 | 19.78 / 23.52 |
| A0 | Street | 20261215-090713-32280-bd7e7386 | 10.16 / 18.05 | 9.25 / 18.32 |
| A0 | Late | 20261215-090951-28804-c0eb78e6 | 14.67 / 20.35 | 23.23 / 31.40 |
| A0 | Street | 20261215-091132-33856-661fab14 | 8.50 / 15.55 | 9.25 / 18.57 |
| A0 | Late | 20261215-091251-33624-cc9dd3e4 | 14.50 / 18.86 | 20.17 / 28.96 |
| A1 | Street | 20261215-091609-5936-41af4dc6 | 8.40 / 11.22 | 9.21 / 10.74 |
| A1 | Late | 20261215-091701-43508-1a7da9ea | 13.91 / 17.06 | 18.12 / 20.72 |
| A1 | Street | 20261215-091942-46284-b9e9897a | 8.62 / 11.10 | 9.59 / 11.63 |
| A1 | Late | 20261215-092126-16572-645f390e | 14.07 / 17.27 | 18.39 / 22.30 |
| A1 | Street | 20261215-092235-24084-fc1bc0eb | 8.54 / 10.37 | 8.87 / 10.40 |
| A1 | Late | 20261215-092324-18452-b7225071 | 14.97 / 18.17 | 18.83 / 21.80 |
| A2 | Street | 20261215-092909-41396-754fb922 | 8.59 / 10.15 | 9.20 / 11.17 |
| A2 | Late | 20261215-093204-47268-a29014c9 | 13.73 / 16.69 | 18.43 / 21.71 |
| A2 | Street | 20261215-093256-19340-64ea2450 | 8.51 / 10.80 | 9.01 / 10.44 |
| A2 | Late | 20261215-093340-38044-18799da6 | 14.29 / 17.10 | 18.45 / 21.78 |
| A2 | Street | 20261215-093617-41800-713669e5 | 9.89 / 13.05 | 9.47 / 11.99 |
| A2 | Late | 20261215-093738-13484-deb5268e | 14.00 / 17.61 | 18.06 / 21.06 |

## Raw examples

Late lap 2 from the run with the median p95 at each stage. The p99 split is for the slowest whole frames, including idle frames. LAP_TOP below shows the largest recorded join in A0 and the slowest frame afterwards. Each full log has all 15 ranked lines per lap.

A0 20261215-091251-33624-cc9dd3e4

```text
LAP_PHASE lap=2 group=tick frames=600 ticks=600 mean_ms frame=15.559 driver=0.042 front=0.193 callbacks=7.396 native=0.539 flush=0.080 servers=0.061 process=3.309 draw=3.939
LAP_PHASE lap=2 group=p95 frames=73 ticks=58 mean_ms frame=25.051 driver=0.057 front=0.240 callbacks=8.100 native=0.473 flush=0.087 servers=0.058 process=11.280 draw=4.755
LAP_PHASE lap=2 group=p99 frames=16 ticks=13 mean_ms frame=33.303 driver=0.053 front=0.253 callbacks=8.524 native=0.476 flush=0.066 servers=0.059 process=18.550 draw=5.323
LAP_PHASE lap=2 group=components tick_frame_mean_ms crowd=2.808 sim=1.538 targets=0.344 effects=1.930 breeds=0.224 motes=0.288 prey=0.208 residents=0.274 arms=0.925 stream=0.373 bodies=0.002
LAP_COUNTERS lap=2 group=all frames=1440 mean_ms_or_k nav_join_calls=0.023 nav_join_us=0.299 nav_bake_calls=0.018 nav_bake_us=0.011 sync_calls=0.538 sync_us=0.013 arms_hits=2.324 arms_body_us=0.553 arms_index_calls=0.056 arms_index_us=0.043 fall_calls=3.372 fall_us=0.240 cpp_walk_us=0.111 other_cb_us=0.023 draw_us=0.102 draw_calls=40.197 act_us=0.239 act_calls=26.107 people_copy_us=0.000 volleys_us=0.059 look_us=0.035 dot_us=0.048 dot_calls=10.183 birth_us=0.005 birth_calls=5.081 pulse_calls=2.074 pulse_us=0.847 payout_calls=6.803 payout_us=0.125
LAP_COUNTERS lap=2 group=p95 frames=73 mean_ms_or_k nav_join_calls=0.329 nav_join_us=4.452 nav_bake_calls=0.000 nav_bake_us=0.000 sync_calls=1.247 sync_us=0.037 arms_hits=11.562 arms_body_us=3.118 arms_index_calls=0.014 arms_index_us=0.011 fall_calls=15.767 fall_us=1.273 cpp_walk_us=0.291 other_cb_us=0.052 draw_us=0.276 draw_calls=92.918 act_us=0.584 act_calls=55.808 people_copy_us=0.001 volleys_us=0.164 look_us=0.115 dot_us=0.049 dot_calls=10.630 birth_us=0.031 birth_calls=23.753 pulse_calls=4.877 pulse_us=2.447 payout_calls=28.534 payout_us=0.604
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k nav_join_calls=0.625 nav_join_us=9.152 nav_bake_calls=0.000 nav_bake_us=0.000 sync_calls=1.625 sync_us=0.055 arms_hits=10.188 arms_body_us=3.381 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=13.813 fall_us=1.314 cpp_walk_us=0.318 other_cb_us=0.032 draw_us=0.282 draw_calls=79.500 act_us=0.634 act_calls=57.063 people_copy_us=0.001 volleys_us=0.153 look_us=0.001 dot_us=0.083 dot_calls=15.188 birth_us=0.052 birth_calls=20.750 pulse_calls=4.125 pulse_us=2.116 payout_calls=24.813 payout_us=0.667
LAP_TOP lap=2 rank=14 index=1145 tick=false frame=30.29 callbacks=0.00 process=25.90 draw=4.00 nav_join_us=21.32 nav_join_calls=1.00 arms_body_us=0.13 arms_hits=0.00
```

A1 20261215-092126-16572-645f390e

```text
LAP_PHASE lap=2 group=tick frames=600 ticks=600 mean_ms frame=14.821 driver=0.037 front=0.177 callbacks=7.208 native=0.528 flush=0.076 servers=0.059 process=2.956 draw=3.780
LAP_PHASE lap=2 group=p95 frames=73 ticks=72 mean_ms frame=20.724 driver=0.032 front=0.188 callbacks=9.418 native=0.544 flush=0.095 servers=0.067 process=6.145 draw=4.236
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=24.526 driver=0.034 front=0.216 callbacks=10.879 native=0.532 flush=0.090 servers=0.064 process=8.249 draw=4.463
LAP_PHASE lap=2 group=components tick_frame_mean_ms crowd=2.727 sim=1.498 targets=0.339 effects=1.898 breeds=0.224 motes=0.285 prey=0.205 residents=0.269 arms=0.858 stream=0.156 bodies=0.002
LAP_COUNTERS lap=2 group=all frames=1440 mean_ms_or_k nav_join_calls=0.023 nav_join_us=0.005 nav_bake_calls=0.018 nav_bake_us=0.001 sync_calls=0.538 sync_us=0.012 arms_hits=2.324 arms_body_us=0.517 arms_index_calls=0.056 arms_index_us=0.041 fall_calls=3.372 fall_us=0.230 cpp_walk_us=0.107 other_cb_us=0.022 draw_us=0.101 draw_calls=40.197 act_us=0.232 act_calls=26.107 people_copy_us=0.000 volleys_us=0.057 look_us=0.035 dot_us=0.047 dot_calls=10.183 birth_us=0.004 birth_calls=5.081 pulse_calls=2.074 pulse_us=0.835 payout_calls=6.803 payout_us=0.119
LAP_COUNTERS lap=2 group=p95 frames=73 mean_ms_or_k nav_join_calls=0.041 nav_join_us=0.009 nav_bake_calls=0.014 nav_bake_us=0.000 sync_calls=1.301 sync_us=0.030 arms_hits=15.397 arms_body_us=3.470 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=20.630 fall_us=1.452 cpp_walk_us=0.340 other_cb_us=0.056 draw_us=0.370 draw_calls=140.781 act_us=0.633 act_calls=69.329 people_copy_us=0.001 volleys_us=0.168 look_us=0.197 dot_us=0.084 dot_calls=18.000 birth_us=0.023 birth_calls=31.041 pulse_calls=6.041 pulse_us=2.951 payout_calls=35.466 payout_us=0.661
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k nav_join_calls=0.188 nav_join_us=0.042 nav_bake_calls=0.000 nav_bake_us=0.000 sync_calls=1.375 sync_us=0.032 arms_hits=15.750 arms_body_us=3.455 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=21.500 fall_us=1.618 cpp_walk_us=0.262 other_cb_us=0.065 draw_us=0.212 draw_calls=77.000 act_us=0.595 act_calls=64.063 people_copy_us=0.001 volleys_us=0.256 look_us=0.327 dot_us=0.147 dot_calls=30.438 birth_us=0.031 birth_calls=32.375 pulse_calls=6.438 pulse_us=3.920 payout_calls=35.188 payout_us=0.718
LAP_TOP lap=2 rank=1 index=523 tick=true frame=31.26 callbacks=20.82 process=2.30 draw=6.44 draw_calls=286.00 act_calls=69.00 dot_calls=61.00 pulse_calls=8.00 payout_calls=6.00 birth_calls=6.00 pulse_us=5.59 fall_calls=4.00 look_us=1.93 volleys_us=1.16 sync_calls=1.00 draw_us=0.92 act_us=0.83 cpp_walk_us=0.70 dot_us=0.48 payout_us=0.28 fall_us=0.16 other_cb_us=0.11 arms_body_us=0.10 sync_us=0.03 birth_us=0.01 people_copy_us=0.00 arms_hits=0.00
```

A2 20261215-093204-47268-a29014c9

```text
LAP_PHASE lap=2 group=tick frames=600 ticks=600 mean_ms frame=14.607 driver=0.040 front=0.177 callbacks=6.916 native=0.493 flush=0.078 servers=0.059 process=2.994 draw=3.850
LAP_PHASE lap=2 group=p95 frames=73 ticks=72 mean_ms frame=20.460 driver=0.045 front=0.197 callbacks=9.129 native=0.495 flush=0.106 servers=0.064 process=6.036 draw=4.388
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=24.031 driver=0.032 front=0.206 callbacks=9.473 native=0.472 flush=0.100 servers=0.061 process=9.219 draw=4.468
LAP_PHASE lap=2 group=components tick_frame_mean_ms crowd=2.768 sim=1.360 targets=0.227 effects=1.693 breeds=0.204 motes=0.280 prey=0.205 residents=0.272 arms=0.858 stream=0.161 bodies=0.002
LAP_COUNTERS lap=2 group=all frames=1440 mean_ms_or_k nav_join_calls=0.023 nav_join_us=0.005 nav_bake_calls=0.018 nav_bake_us=0.001 sync_calls=0.478 sync_us=0.012 arms_hits=2.324 arms_body_us=0.519 arms_index_calls=0.056 arms_index_us=0.019 fall_calls=3.372 fall_us=0.225 cpp_walk_us=0.108 other_cb_us=0.023 draw_us=0.103 draw_calls=40.197 act_us=0.237 act_calls=26.107 people_copy_us=0.000 volleys_us=0.059 look_us=0.037 dot_calls=10.183 dot_us=0.050 pulse_us=0.741 pulse_calls=2.074 payout_calls=6.803 payout_us=0.119 birth_us=0.004 birth_calls=5.081
LAP_COUNTERS lap=2 group=p95 frames=73 mean_ms_or_k nav_join_calls=0.041 nav_join_us=0.010 nav_bake_calls=0.014 nav_bake_us=0.000 sync_calls=0.986 sync_us=0.030 arms_hits=14.849 arms_body_us=3.263 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=18.877 fall_us=1.303 cpp_walk_us=0.336 other_cb_us=0.069 draw_us=0.374 draw_calls=143.260 act_us=0.643 act_calls=69.301 people_copy_us=0.001 volleys_us=0.185 look_us=0.183 dot_calls=16.890 dot_us=0.083 pulse_us=2.697 pulse_calls=6.000 payout_calls=32.932 payout_us=0.610 birth_us=0.021 birth_calls=28.452
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k nav_join_calls=0.188 nav_join_us=0.045 nav_bake_calls=0.000 nav_bake_us=0.000 sync_calls=0.938 sync_us=0.029 arms_hits=16.313 arms_body_us=4.080 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=21.500 fall_us=1.625 cpp_walk_us=0.256 other_cb_us=0.074 draw_us=0.223 draw_calls=75.688 act_us=0.627 act_calls=64.813 people_copy_us=0.001 volleys_us=0.114 look_us=0.120 dot_calls=26.875 dot_us=0.135 pulse_us=3.004 pulse_calls=6.063 payout_calls=37.500 payout_us=0.719 birth_us=0.021 birth_calls=32.438
LAP_TOP lap=2 rank=1 index=148 tick=true frame=30.26 callbacks=9.16 process=15.60 draw=4.78 act_calls=69.00 dot_calls=46.00 birth_calls=8.00 payout_calls=7.00 pulse_calls=7.00 pulse_us=5.37 fall_calls=5.00 sync_calls=1.00 nav_join_calls=1.00 act_us=0.56 fall_us=0.24 nav_join_us=0.23 payout_us=0.19 dot_us=0.19 cpp_walk_us=0.13 arms_body_us=0.08 volleys_us=0.08 sync_us=0.02 other_cb_us=0.01 birth_us=0.00 look_us=0.00 arms_hits=0.00 draw_us=0.00 draw_calls=0.00 people_copy_us=0.00
```

## Final checks

Built both targets with the worktree build script. Ran headless via `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with `-LockWaitSeconds 600`. Quick used `-Check run_checks -TimeoutSeconds 240`. The other rows used `-Check endless -TimeoutSeconds 360` with `--endless-check --seed=43` plus the flags shown. All nine exited successfully and passed the runner's error scan. Seconds include lock wait. Logs are in the named run's run_checks or endless directory.

| Route | Run ID | Seconds | Result |
| --- | --- | --- | --- |
| run_checks | 20261215-093936-24452-995e2714 | 24.48 | CHECKS_QUICK checks=138 failures=0 elapsed_ms=416 |
| Endless | 20261215-094002-31896-3e4e74a4 | 84.58 | ENDLESS_FLOW checks=357 failed=0 |
| --boss-review | 20261215-094127-42280-0b029b0c | 51.30 | BOSS_REVIEW checks=126 failed=0 |
| --town-check | 20261215-094219-9904-0a4b82cd | 29.75 | TOWN_FLOW checks=28 failed=0 |
| --first-night=0 --first-night-check | 20261215-094250-28188-e79698e2 | 66.81 | FIRST_NIGHT_CHECK checks=61 failed=0 |
| --rites-check --trade-check | 20261215-094358-42288-3496a4d3 | 150.43 | RITES_FLOW checks=14 failed=0 |
| --glutton-check | 20261215-094629-31084-f618fad5 | 53.22 | ENDLESS_GLUTTON checks=10 failed=0 |
| --surge-check | 20261215-094723-15660-c92b1f13 | 89.05 | SURGE_POINT checks=4 failed=0 |
| --areas-check --area=countryside | 20261215-094853-43348-089f8ee2 | 61.32 | ENDLESS_AREAS checks=54 failed=0 |

Town broke the line and fed on ratters and the mob. First Night reached lesson 7 and finished. The trade paid 66 Bloaters, and the Countryside walk continued into the Abbey. The packed runs supplied the rendered integration check. No visual comparison or live-worker timing claim. The earlier smoke runs were 20261215-092632-14460-4885cca4 (quick pass) and 20261215-092654-21212-523b20e7 (typed array error). Only the final export binaries remain. Worktree override removed, packed scene override restored. `git diff --check` passed.
