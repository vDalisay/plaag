# Lane A through A5, 15 December 2026

Worktree `gods-perfa`, branch `gods-perf2a`, starting from `4da79b12` with the Harbour and Elites changes. Everything is uncommitted. No Lane B, boss, test, shader or art edits.

## Outcome

At 1920×1080, the final Late lap 2 moved from 18.02/21.89 to **16.74/19.27 ms p95/p99** against the untouched merge, a 7.1% and 12.0% reduction. Late lap 1 went from 13.69/16.91 to 12.49/15.65 ms. Street lap 2 improved to 8.34/9.84 ms. Street lap 1 regressed from 8.16/10.22 to 8.34/10.92 ms with a 1.02/1.42 ms spread in the final series. Street meets the 11 ms p99 goal on both medians and misses 8 ms p95. Late misses both. Against audit2's earlier 20.30/24.43 ms, Late lap 2 is 17.5% and 21.1% lower. That comparison includes earlier and other lanes' changes. The 50% goal remains open.

The largest measured local saving was Crowd on Late lap 2, from 2.739 to 1.952 ms per tick. The full tick frame averaged 14.474 ms before and 13.248 ms after. On the final slowest 1% of frames, median callback, process and draw means were 8.450, 8.671 and 4.106 ms. Arms body work still averaged 3.728 ms on those frames, area pulses 3.140 ms and falls 1.701 ms. These are nested timings. Treat synchronous hit and death work and process spikes as the remaining places to look. No hit moved to a later frame.

All 84 lap signatures in the seven series matched, all eight final captures were byte-identical to their respective references and all 12 check routes passed. The runner flagged the Windows certificate store on every export. The usable packs and validation are documented below.

## Results by step and what to keep

- A3 on Late lap 2 cut tick Crowd time from 2.739 to 2.062 ms. The all-frame decision cost fell from 0.234 to 0.063 ms with the same decision count. Adding native plates brought Crowd to 1.957 ms. In that additional trial script draw calls fell from 40.158 to 4.478 per frame and draw hook cost in the p99 frames fell from 0.259 to 0.059 ms. The tick mean moved from 13.776 to 13.730 ms, though both frame percentiles were worse than with the first port alone. Kept for the reduction in work at the measured hot spot.
- A4 took Late lap 2 Sim from 1.354 to 1.206 ms. Worker time was about 0.307 ms per tick, with about 0.103 ms spent waiting. These are scaled from the all-frame counters. Measured tick native time went from 0.489 to 0.320 ms, including launch and join and excluding overlapped work. The original Street sizes stay synchronous. Worker contention can still affect a frame. We did not parallelise individual rats or put scene operations on another thread.
- A5 loops took Late lap 2 Motes from 0.284 to 0.041 ms per tick, and tick callbacks from 6.085 to 5.980 ms. Whole-frame p95/p99 on that lap rose from 16.78/19.90 to 16.98/20.27 ms. Process and draw rose from 2.914/3.720 to 3.012/3.914 ms per tick frame. Prey improved on Street from 0.298/0.268 to 0.249/0.248 ms on laps 1/2. Late lap 2 Prey was flat to worse at 0.208 to 0.215 ms. Native movement and pose work together measured 0.007 ms per rendered frame there. This leaves population, special hooks, pool management and the rest of the Prey callback. Bodies cost 0.036 ms per frame in that trial, about 0.43 ms per 12 Hz pass. The old tick sampler misses the process loop, so there is no isolated Bodies speedup claim. Kept the loop port for the Motes and Street gains.

- Kept the A5 rim for the repeatable Late GPU gain. End-of-lap primitive counts fell from 2,728,768 to 2,480,694 and 2,702,013 to 2,455,281. Draw counts remained 2,067 and 2,188. GPU p95 fell from 3.70 to 3.62 ms and 3.97 to 3.88 ms. The two Late wall p95s also improved in this trial, while Street wall p95 rose by 0.17 and 0.19 ms. At 100 followers, Street saved 32,600 primitives and showed no measurable GPU time improvement. Wall time includes unrelated CPU and scheduling costs. The visual proof below rules out the first material-copy version.
- The Final series repeats the build after exposing the native door approach to the Foundations route. The split trial and the final runs use separate fresh packs. The extra binding is outside the fixed lap path. There were no full-step reversions. The small extra cost of material handling, the remaining callbacks and the limited worker overlap are intentional tradeoffs for preserving the picture and event order.

## Commit groups

The script names below are in `scripts/modes/endless/` unless otherwise noted. Native sources are in `native/src/`. `native/SConstruct` already picks up new C++ sources. The two tracked `bin/plaag_native.windows.template_{debug,release}.x86_64.dll` files are the final build. For independent buildable commits, build both targets at each boundary. In `endless/colony.gd` the `_send_corpses` hunk is A4 and all other hunks are A5. The final native shelter binding and its script wrapper both belong to A3.

### A3 · Crowd

- `street_walk.{h,cpp}`, new `street_minds.cpp`, `crowd.gd`, `crowd_person.gd`, `crowd_minds.gd`, `crowd_paths.gd`, `crowd_doors.gd`. The two A3 measurement rows are cumulative. The second additionally moves armour plate placement, including the shared slot cursor and last-transform cache used by resident shields.
- StreetWalker exposes the additional timers, slot, goals, held transform and fight eligibility to both sides. A reusable vector takes the current turn order once, before anyone acts. The actors are pooled. Warnings use the **live** people array in order, even after a departure. No sorting or swap-removal of people. The original stagger and the fast paths for waiting people remain.
- StreetWalk now owns march, mill, warnings, panic, flee scoring, charge, the Watch line and flanks, fire avoidance, short detours, boss clearance and wall resolution. The paths worker publishes its completed grid on the original beat. The eight-neighbour search preserves tie and corner rules. Door choice checks live bars and destruction against the original sampled house order. Crossing, hiding and emerging still run in script.
- The same RandomNumberGenerator supplies each draw in place, including the conditional per-open-direction roll, the neighbour alarm roll and its subsequent override. Separate statements sequence the X and Z draws. Combat callbacks still execute inline. POST, area abilities, escorts, blindness, arming, fetching the Lead Rat's damage point and consequences of hits remain on their original hosts.
- Native pose packing now handles first Bite, flash copies, ordinary held people, the ordered reverse flight loop and plate writes. The landing frame still uses the airborne pose. Impact effects and meal-generation checks run on the original turn. Archer and Elite renderers and crew work poses still use their own script assets. No changes to the poses, render clocks, cut materials or caps.
- Lifetime assumptions matter. The vector is valid because the Crowd retires into a pool. Do not free actors synchronously in a decision hook. CutFigures and StreetWalk must continue to agree on the two plate pool keys and their slot history. A final scan found that the Foundations check drives `CrowdDoors.approach` directly. The final build exposes that entry point as a call into the same native shelter method. The ordinary Crowd tick already calls it from C++.

### A4 · Colony

- `colony_step.{h,cpp}`, `colony_sim.{h,cpp}`, `town_targets.{h,cpp}`, `scripts/game/colony.gd`, `colony.gd`. No process priority changes. `begin_step` starts the flow refresh, rat spatial hash, Follow plan, neighbour forces and King pushes on a native WorkerThreadPool task at 400 or more rats. Smaller flocks use the same math synchronously. The cutoff is an implementation choice. The two presets exercise opposite sides.
- The main thread collects living townsfolk and food while the worker runs. House and zone snapshots are ready before launch. The worker sees only plain simulation data. No worker reads a Node, a Godot array being edited, or a rendering resource. The grid owner stays in ColonySim until the job joins. The destructor waits before its members can be released.
- `finish_step` joins, installs the ordered target and meal buffers, and runs target indexing, movement, bites and pose packing in their original rat order. Upload and flush remain on the main thread. Each public simulation query or mutation also checks the barrier, including grid replacement, counts, food and spatial queries. Keep this check on new entry points. Snapshot construction must remain independent of the simulation. The shipped getters read scene state only. Starting earlier in the scene or postponing the flush through Crowd/Effects would move observable events, so the overlap ends within the original tick.
- TownTargets retains corpse group order, checks for exits and pooled replacements even at equal count, reads current meal counts and positions, skips the Lead Rat's meal and masks the same two thirds when feasting. Equal distances choose the last eligible corpse. The fixed kit rarely sends meals to followers. Treat the corpse port as covered principally by gameplay checks, with no isolated timing claim.
- Native bite dispatch walks the already detached event arrays. It resolves the infection again for each hit, applies its current Breed scale, calls the existing Infection synchronously and returns to script for the counters, Breed signal, grown state and VFX before considering the next hit. This retains recursive flush behaviour. No hit or cascade is budgeted over frames.
- The initial rendered smoke (`20261215-105038-39704-1f8223cb`) found the boss dependency on `Colony.FAR_OFF` after the native move. Restored the shared constant in the base Colony. The successful repeat is the first pixel reference below. No boss source changed.

### A5 · Motes, bodies and Prey

- New `blight_field.{h,cpp}`, `street_body.{h,cpp}`, `prey_walker.{h,cpp}`, plus `register_types.cpp`, `street_pose_buffer.cpp`, `blight_motes.gd`, `bodies.gd`, `prey.gd`.
- BlightField holds the motes and pickup flights. Script still draws every scatter roll even at the cap. The nearest unpulled merge keeps the first tie and slot-zero fallback. A reverse pass gathers the same pickup points, then one native follower query precedes the original reverse swap and immediate payout sequence. The colour-only buffer uses the existing 16-float row comparison. Settled flicks and pickup drawings use 12 Hz. Pops, motion, blinking and membership changes can require a write in between. Holding all positions to a global 12 Hz beat would change the picture.
- StreetBody keeps the exposed ring entries the Drowned God reads. Every 12 Hz pass retains role and slot order, handles meal generation and wear before culling and packs changed transforms through StreetPoseBuffer. Stamping and unstamping both halves, stains, gore, and the Open Wide movement remain script actions. No expiry, cap or view changes.
- PreyWalker shares the active Creature nodes, moves the ordered tick, timers, wandering, flock movement, integration and visible pose loop into C++. Special hunts, pounces, landings, guarding, warning strips, flight drawings and carcasses stay in script. The same dice and pose pools are used in order, with flight and flash callbacks inline. Existing movement between drawings remains visible in closer views. At ward scale the original 12 Hz gate is unchanged.

### A5 · Rim

- `colony_cut.gd` and the remaining changes in `colony.gd`. The two surfaces are the full body and an indexed rim restricted to the hide and limbs. This layout preserves the order of every original body triangle and prevents an extra marks draw. It keeps the original shared normals and pose column IDs. The second surface omits only triangles for which all three corners fail the rim shader's role test. No shader edits.
- The ordinary single-surface resource and ink API stay available to other callers. The rendered Endless Colony converts each batch on the existing deferred spawn, after Round applies its overrides, using a private mesh and the actual body and rim materials. Late dressing uses the current Adult parameters. Rage updates both Adult and Breed surfaces. If undressed batches still share an override, they share its converted mesh. Pups keep their own ink. Headless keeps the original path. No `round.gd` edit needed.
- Ensure future swarm material changes target the surfaces after spawn. The unused `scripts/game/fallen_rats.gd` still assumes it can duplicate the adult node override. If reintroduced, it would need to read the surfaces too. There is a small extra mesh cache and one-time duplication cost per batch. A first smoke (`20261215-112304-42960-2e266dde`) rejected the narrow ArrayMesh dictionary key. It now accepts the Mesh type exposed by MultiMesh.

## Method and coverage

- Start from the untouched merged tip. Run `pwsh -NoProfile -File docs/work/gods/perf/perf_run.ps1 pack` once per row group, then alternate `laps_street_fixed` and `laps_late_fixed` three times on that group's own export, in the shared runner with a 600 s lock limit. The groups below are cumulative. Run IDs and excerpts are at the end. Each run has two 1,440-frame laps at 144 fixed fps and 600 physics ticks. The table shows medians of the reported percentiles, without pooling samples across runs. Concurrent machine load varied. The spread matters, especially on p99.
- Every pack was marked **FAIL** by the wrapper for the Windows root certificate store read. The export completed and staged a fresh executable, PCK and release DLL each time. This is a runner error, so the pack jobs are excluded from the passing check count. The six packed gameplay jobs per group passed cleanly. The temporary CA bundle setting used the Git PEM in the worktree override during source jobs and in the private packed override during each replay. Both restored afterwards. All launches used the project wrappers.
- Earlier quick passes were `20261215-102649-47412-e9a2e36c`, `20261215-105005-44040-a041f0fb` and `20261215-111053-37112-1bd96820`. In addition to the FAR_OFF failure above, the rendered smoke `20261215-111141-35304-f1e1cfcc` found `tests/town_flow.gd` still calls `TownTargets.nearest_slot`. Restored the entry point before the A5 series. Both failures preceded the respective clean measurement sets. No changes to tests.

## Fixed laps

Each timing is the median of three runs in ms. Parentheses give the full range, maximum minus minimum. Frames are wall time. GPU p95 comes from LAP_COST. The two components are means over tick frames only.

| Build | Lap | p95 (range) | p99 (range) | GPU p95 (range) | Crowd | Sim | Signature |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Base | Street 1 | 8.16 (0.29) | 10.22 (0.53) | 2.29 (0.01) | 1.341 | 0.372 | 2577598181 |
| Base | Street 2 | 8.99 (0.71) | 11.63 (1.65) | 2.36 (0.02) | 1.476 | 0.438 | 2763012653 |
| Base | Late 1 | 13.69 (1.46) | 16.91 (2.62) | 3.69 (0.01) | 2.374 | 1.253 | 2154779250 |
| Base | Late 2 | 18.02 (0.83) | 21.89 (1.39) | 3.95 (0.02) | 2.739 | 1.344 | 2938553636 |
| A3 decisions | Street 1 | 8.09 (2.77) | 11.30 (4.47) | 2.29 (0.01) | 1.005 | 0.373 | 2577598181 |
| A3 decisions | Street 2 | 8.54 (3.71) | 10.00 (6.49) | 2.37 (0.00) | 1.128 | 0.436 | 2763012653 |
| A3 decisions | Late 1 | 12.75 (0.98) | 16.02 (1.74) | 3.69 (0.02) | 1.762 | 1.223 | 2154779250 |
| A3 decisions | Late 2 | 17.19 (0.24) | 19.69 (0.43) | 3.95 (0.01) | 2.062 | 1.346 | 2938553636 |
| A3 + plates | Street 1 | 8.40 (2.07) | 10.06 (2.98) | 2.30 (0.00) | 1.042 | 0.383 | 2577598181 |
| A3 + plates | Street 2 | 8.88 (3.72) | 10.88 (5.37) | 2.37 (0.06) | 1.164 | 0.440 | 2763012653 |
| A3 + plates | Late 1 | 12.79 (0.30) | 16.14 (0.80) | 3.69 (0.05) | 1.703 | 1.240 | 2154779250 |
| A3 + plates | Late 2 | 17.54 (0.62) | 20.83 (1.67) | 3.97 (0.03) | 1.957 | 1.354 | 2938553636 |
| A4 | Street 1 | 8.04 (1.25) | 10.82 (2.15) | 2.30 (0.04) | 1.012 | 0.373 | 2577598181 |
| A4 | Street 2 | 8.46 (0.55) | 9.87 (1.04) | 2.37 (0.05) | 1.143 | 0.446 | 2763012653 |
| A4 | Late 1 | 12.61 (1.40) | 15.61 (2.64) | 3.68 (0.03) | 1.719 | 1.137 | 2154779250 |
| A4 | Late 2 | 16.78 (0.93) | 19.90 (1.10) | 3.95 (0.03) | 1.951 | 1.206 | 2938553636 |
| A5 loops | Street 1 | 7.76 (0.24) | 9.65 (0.50) | 2.29 (0.01) | 0.988 | 0.367 | 2577598181 |
| A5 loops | Street 2 | 8.51 (0.06) | 10.18 (0.50) | 2.36 (0.00) | 1.135 | 0.443 | 2763012653 |
| A5 loops | Late 1 | 13.11 (0.12) | 16.79 (0.45) | 3.70 (0.04) | 1.780 | 1.161 | 2154779250 |
| A5 loops | Late 2 | 16.98 (0.85) | 20.27 (1.64) | 3.97 (0.01) | 1.983 | 1.224 | 2938553636 |
| A5 + rim | Street 1 | 7.93 (0.30) | 10.02 (0.78) | 2.30 (0.03) | 1.017 | 0.369 | 2577598181 |
| A5 + rim | Street 2 | 8.70 (0.81) | 10.39 (1.40) | 2.37 (0.03) | 1.145 | 0.447 | 2763012653 |
| A5 + rim | Late 1 | 12.50 (0.23) | 16.04 (0.43) | 3.62 (0.01) | 1.754 | 1.141 | 2154779250 |
| A5 + rim | Late 2 | 16.62 (0.27) | 19.41 (0.67) | 3.88 (0.01) | 1.962 | 1.198 | 2938553636 |
| Final | Street 1 | 8.34 (1.02) | 10.92 (1.42) | 2.31 (0.01) | 1.055 | 0.397 | 2577598181 |
| Final | Street 2 | 8.34 (0.78) | 9.84 (1.52) | 2.38 (0.00) | 1.137 | 0.443 | 2763012653 |
| Final | Late 1 | 12.49 (2.32) | 15.65 (2.59) | 3.63 (0.06) | 1.740 | 1.159 | 2154779250 |
| Final | Late 2 | 16.74 (1.66) | 19.27 (1.45) | 3.89 (0.01) | 1.952 | 1.214 | 2938553636 |

The signatures cover the Lead Rat course, Crowd count, followers, death toll and Crowd RNG state. For each preset, both lap signatures matched the untouched values on every repeat. The tick count, follower and Crowd counts, misses and withdrawals also matched for every repeat of a lap. No simulation step was accepted on a changed signature.

The all-frame event counters also agree to the precision logged on each repeat of each build. These are counts per rendered frame, with an absent counter treated as zero. They complement the signatures. Neither measure covers every rare branch or proves equivalence for all seeds.

| Lap | Decisions | DoT | Falls | Births | Payouts | Pulses | Arms hits | Syncs |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Street 1 | 30.565 | 0.000 | 0.001 | 0.017 | 0.029 | 0.000 | 0.000 | 0.431 |
| Street 2 | 30.558 | 0.000 | 0.014 | 0.024 | 0.049 | 0.000 | 0.000 | 0.431 |
| Late 1 | 29.411 | 5.983 | 1.824 | 2.781 | 3.849 | 1.523 | 1.366 | 0.483 |
| Late 2 | 26.107 | 10.183 | 3.372 | 5.081 | 6.803 | 2.074 | 2.324 | 0.478 |

## Where the time went

Median of three per-frame means in ms, using the Late replay. Counts are per rendered frame. LAP_COUNTERS includes idle frames. LAP_PHASE components average only the 600 frames with a physics tick. The two denominators differ by 2.4. Timers overlap, particularly when callbacks start cascades or the worker is running.

| Build | Lap | Decisions | act | Draw calls | draw | C++ walk | Other callbacks | Copy | Tick callbacks | Tick native |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Base | 1 | 29.411 | 0.250 | 27.695 | 0.071 | 0.100 | 0.026 | 0.000 | 5.196 | 0.446 |
| Base | 2 | 26.107 | 0.234 | 40.197 | 0.102 | 0.106 | 0.022 | 0.000 | 6.862 | 0.486 |
| A3 decisions | 1 | 29.411 | 0.074 | 27.029 | 0.054 | 0.093 | 0.024 | – | 4.542 | 0.443 |
| A3 decisions | 2 | 26.107 | 0.063 | 40.158 | 0.081 | 0.100 | 0.021 | – | 6.160 | 0.486 |
| A3 + plates | 1 | 29.411 | 0.075 | 2.185 | 0.019 | 0.077 | 0.025 | 0.017 | 4.512 | 0.444 |
| A3 + plates | 2 | 26.107 | 0.062 | 4.478 | 0.032 | 0.081 | 0.021 | 0.018 | 6.116 | 0.489 |
| A4 | 1 | 29.411 | 0.076 | 2.185 | 0.019 | 0.080 | 0.025 | 0.017 | 4.552 | 0.314 |
| A4 | 2 | 26.107 | 0.063 | 4.478 | 0.032 | 0.083 | 0.021 | 0.017 | 6.085 | 0.320 |
| A5 loops | 1 | 29.411 | 0.079 | 2.185 | 0.019 | 0.082 | 0.025 | 0.017 | 4.461 | 0.317 |
| A5 loops | 2 | 26.107 | 0.063 | 4.478 | 0.032 | 0.083 | 0.021 | 0.017 | 5.980 | 0.321 |
| A5 + rim | 1 | 29.411 | 0.078 | 2.185 | 0.019 | 0.079 | 0.025 | 0.017 | 4.396 | 0.313 |
| A5 + rim | 2 | 26.107 | 0.063 | 4.478 | 0.032 | 0.082 | 0.021 | 0.017 | 5.841 | 0.325 |
| Final | 1 | 29.411 | 0.078 | 2.185 | 0.019 | 0.080 | 0.025 | 0.018 | 4.391 | 0.319 |
| Final | 2 | 26.107 | 0.063 | 4.478 | 0.032 | 0.082 | 0.021 | 0.017 | 5.887 | 0.326 |

The act timer spans the same decisions before and after the move. Script host time is inside it. Draw counts cover dispatch to script for bodies, held figures and plates before the port, then the remaining special renderers. The native walk remainder includes native drawing. A3 decisions folded the turn snapshot into the native walk. The plate run restored separate timing for that copy. Counts and durations may round to zero.

| Build | Lap | Targets | Worker | Wait | Finish | Step wall | Corpse inputs | Bites | Motes | Prey | Bodies |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Base | 1 | 0.196 | – | – | – | – | – | – | 0.278 | 0.209 | – |
| Base | 2 | 0.220 | – | – | – | – | – | – | 0.277 | 0.206 | – |
| A3 decisions | 1 | 0.186 | – | – | – | – | – | – | 0.283 | 0.207 | – |
| A3 decisions | 2 | 0.225 | – | – | – | – | – | – | 0.284 | 0.208 | – |
| A3 + plates | 1 | 0.185 | – | – | – | – | – | – | 0.280 | 0.207 | – |
| A3 + plates | 2 | 0.222 | – | – | – | – | – | – | 0.282 | 0.208 | – |
| A4 | 1 | 0.183 | 0.117 | 0.046 | 0.128 | 0.209 | 0.000 | 0.187 | 0.284 | 0.205 | – |
| A4 | 2 | 0.217 | 0.128 | 0.043 | 0.130 | 0.227 | 0.000 | 0.191 | 0.284 | 0.208 | – |
| A5 loops | 1 | 0.193 | 0.117 | 0.045 | 0.129 | 0.213 | 0.000 | 0.190 | 0.040 | 0.218 | 0.023 |
| A5 loops | 2 | 0.227 | 0.129 | 0.042 | 0.131 | 0.229 | 0.000 | 0.193 | 0.041 | 0.215 | 0.036 |
| A5 + rim | 1 | 0.184 | 0.117 | 0.046 | 0.128 | 0.210 | 0.000 | 0.187 | 0.040 | 0.214 | 0.023 |
| A5 + rim | 2 | 0.215 | 0.127 | 0.045 | 0.133 | 0.225 | 0.000 | 0.189 | 0.040 | 0.209 | 0.036 |
| Final | 1 | 0.188 | 0.118 | 0.046 | 0.130 | 0.213 | 0.000 | 0.190 | 0.040 | 0.212 | 0.023 |
| Final | 2 | 0.222 | 0.130 | 0.044 | 0.133 | 0.230 | 0.000 | 0.192 | 0.040 | 0.212 | 0.036 |

Targets, Motes and Prey are tick means. Worker through Bites and Bodies are all-frame counters. A dash means no counter was emitted. Worker measures only parallel preparation. Wait measures the join inside Finish. Step wall includes snapshot, join, ordered movement and upload. Tick native covers main-thread launch and finish in A4 onward. The Bodies counter measures the actual 12 Hz loop in _process. Use this in preference to the tick sampler for bodies.

| Build | Lap | p99 callbacks | p99 process | p99 draw | p99 act | p99 draw hooks | p99 falls | p99 pulses | p99 arms body | p99 payouts |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Base | 1 | 5.898 | 8.152 | 3.708 | 0.555 | 0.168 | 1.275 | 0.961 | 3.239 | 0.564 |
| Base | 2 | 9.395 | 8.442 | 4.712 | 0.633 | 0.302 | 1.528 | 3.025 | 3.828 | 0.689 |
| A3 decisions | 1 | 4.987 | 8.564 | 3.631 | 0.169 | 0.113 | 1.386 | 1.115 | 3.723 | 0.637 |
| A3 decisions | 2 | 9.271 | 7.533 | 4.424 | 0.164 | 0.259 | 1.357 | 2.963 | 3.053 | 0.657 |
| A3 + plates | 1 | 5.039 | 8.604 | 3.632 | 0.191 | 0.047 | 1.360 | 1.034 | 3.365 | 0.577 |
| A3 + plates | 2 | 8.594 | 8.588 | 4.771 | 0.163 | 0.059 | 1.214 | 3.158 | 2.528 | 0.609 |
| A4 | 1 | 5.134 | 8.367 | 3.561 | 0.172 | 0.047 | 1.389 | 1.000 | 3.555 | 0.628 |
| A4 | 2 | 8.405 | 8.353 | 4.215 | 0.158 | 0.064 | 1.493 | 2.954 | 3.488 | 0.682 |
| A5 loops | 1 | 5.918 | 7.674 | 4.179 | 0.192 | 0.055 | 1.279 | 1.193 | 2.620 | 0.519 |
| A5 loops | 2 | 8.231 | 8.060 | 4.611 | 0.162 | 0.056 | 1.509 | 2.984 | 3.344 | 0.594 |
| A5 + rim | 1 | 4.863 | 8.590 | 3.564 | 0.178 | 0.046 | 1.447 | 0.931 | 3.692 | 0.571 |
| A5 + rim | 2 | 8.425 | 8.212 | 4.079 | 0.161 | 0.064 | 1.617 | 3.047 | 3.597 | 0.633 |
| Final | 1 | 4.838 | 8.818 | 3.551 | 0.187 | 0.052 | 1.517 | 1.082 | 3.744 | 0.615 |
| Final | 2 | 8.450 | 8.671 | 4.106 | 0.158 | 0.052 | 1.701 | 3.140 | 3.728 | 0.673 |

These are means on the worst 1% of frames in each run, then medians across the three runs. They describe the tail in each build. The frames making up that tail change.

## Render proof

The probe used a temporary post-draw capture in the Endless Colony, removed before packing. It saved the viewport as lossless PNG on post-draw callbacks 9, 17, 26 and 33 after connecting on first physics. Run with `-Check endless -Rendered -Resolution 1920x1080 -FixedFps -FixedFpsRate 30` and `--endless-probe --endless-check --god --perf-adults=220 --seed=43 --frames=36 --frames-zoom=1:0.22`. The start cap leaves 100 followers. The second probe additionally called `print_rage(1.0)`, dressed Breeds 1 to 4, and set each rat's Breed to its ID modulo 5 after draw 3. It called `print_rage` with 1, 2, 0, 0 after draws 8, 16, 25 and 32. The log shows 20 visible in each of the five Adult batches.

Each cell below is the first 16 hex digits of the file SHA-256. Files are in each run's `endless` directory under `proof_NN.png` or `breed_NN.png`. Compared all RGB pixels as well as file bytes. The two sets have their own references. The Adult mesh reports one surface before and two after. These are sampled frames. They cover calm, Rage and strike, including late dressing, without exhausting other views, equipment or scene transitions.

| Probe | Run ID | 09 | 17 | 26 | 33 | Changed pixels |
| --- | --- | --- | --- | --- | --- | --- |
| proof A4 | 20261215-105208-39404-1d100c58 | 29d4af298cc5e7ee | bcb2d8ebfbcfdc75 | d5708cbe768bd539 | c4565309a195db36 | 0 / 0 / 0 / 0 |
| proof A5 loops | 20261215-111249-45028-51866776 | 29d4af298cc5e7ee | bcb2d8ebfbcfdc75 | d5708cbe768bd539 | c4565309a195db36 | 0 / 0 / 0 / 0 |
| proof Initial split | 20261215-112525-26640-d9189fd5 | 29d4af298cc5e7ee | bcb2d8ebfbcfdc75 | d5708cbe768bd539 | c4565309a195db36 | 0 / 0 / 0 / 0 |
| proof Final split | 20261215-112824-42600-53b42f12 | 29d4af298cc5e7ee | bcb2d8ebfbcfdc75 | d5708cbe768bd539 | c4565309a195db36 | 0 / 0 / 0 / 0 |
| breed A5 loops | 20261215-112147-42680-fa7eb35f | bcf0d6fcc6ccf979 | b7ac1c5aa77f25df | 7cdcca567f12f9fd | 3ee951da4f8447ed | 0 / 0 / 0 / 0 |
| breed Initial split | 20261215-112416-37356-efcf2dbe | bcf0d6fcc6ccf979 | a1bbbdd215451081 | 7b87f192e4c3bc8e | 3ee951da4f8447ed | 0 / 4 / 4 / 0 |
| breed Reuse materials | 20261215-112620-36408-3e4b3e3f | bcf0d6fcc6ccf979 | b7ac1c5aa77f25df | 7cdcca567f12f9fd | 3ee951da4f8447ed | 0 / 0 / 0 / 0 |
| breed Final split | 20261215-112735-13412-ebadb78a | bcf0d6fcc6ccf979 | b7ac1c5aa77f25df | 7cdcca567f12f9fd | 3ee951da4f8447ed | 0 / 0 / 0 / 0 |

Rejected the first split. Duplicating the materials gave identical plain frames but changed four pixels each in mixed frames 17 and 26. Reusing the original resources on the private surfaces restored equality. The final variant also handles a shared override in scenes without Round. All eight final captures match their references byte for byte. No art or poses need drawing.

## Final checks

Built the two targets with `./native/build.ps1 -Target both`. Headless via `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with `-LockWaitSeconds 600`. Quick used `-Check run_checks -TimeoutSeconds 240`. The other rows used `-Check endless -TimeoutSeconds 360` with `--endless-check --seed=43` plus the flags shown. Seconds include lock wait.

| Route | Run ID | Seconds | Result |
| --- | --- | --- | --- |
| run_checks | 20261215-114105-2888-43df885b | 29.84 | CHECKS_QUICK checks=138 failures=0 elapsed_ms=532 |
| Endless | 20261215-114136-33284-b6b7baaa | 122.65 | ENDLESS_FLOW checks=357 failed=0 |
| --boss-review | 20261215-114340-31336-17032a11 | 141.50 | BOSS_REVIEW checks=151 failed=0 |
| --town-check | 20261215-114602-11876-bd09b26a | 51.78 | TOWN_FLOW checks=28 failed=0 |
| --first-night=0 --first-night-check | 20261215-114655-4436-98eca35b | 76.16 | FIRST_NIGHT_CHECK checks=61 failed=0 |
| --rites-check --trade-check | 20261215-114811-47600-37f0b5e2 | 16.81 | RITES_FLOW checks=14 failed=0 |
| --glutton-check | 20261215-114829-14692-15ef9756 | 130.90 | ENDLESS_GLUTTON checks=10 failed=0 |
| --surge-check | 20261215-115040-47788-04dc9a13 | 46.68 | SURGE_POINT checks=4 failed=0 |
| --areas-check --area=countryside | 20261215-115128-47620-1039075c | 77.83 | ENDLESS_AREAS checks=54 failed=0 |
| --rites-check --colony-check | 20261215-115246-25120-27f77a8a | 45.00 | RITES_FLOW checks=13 failed=0 |
| --rites-check --beasts-check | 20261215-115332-5356-22ccd4f8 | 46.76 | RITES_FLOW checks=19 failed=0 |
| --foundations-check | 20261215-115420-15584-88ef9d23 | 56.17 | ENDLESS_FOUNDATIONS checks=15 failed=0 |

All twelve final checks passed the runner's error scan. The extra Colony, Beasts and Foundations routes cover feeding, Prey and off-turn shelter respectively. The final export logged `[ DONE ] savepack` and staged the same SHA-256 as the tracked release binary. The debug binary starts with `4604cdcf143dbd08`, release with `f87dae20fd0c1a7e`. Only the last pack retains its binaries. The worktree override was removed and the packed override restored. `git diff --check` passed.

## Run index

All IDs below omit the common 20261215- prefix. Read `builds/test-runs/<ID>/endless/godot.log` for both laps and all 15 LAP_TOP lines per lap. S means Street and L means Late. Jobs ran in the order shown. Only the last pack retains its binaries.

| Build | Pack | S1 | L1 | S2 | L2 | S3 | L3 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Base | 101721-43236-1a881aa4 | 101904-14136-747e9b40 | 102102-46696-fd231d9d | 102204-39564-49170f9d | 102331-36704-48ab3239 | 102453-43576-5bd4d05a | 102542-14460-49625b60 |
| A3 decisions | 102658-46528-c395e264 | 102816-22084-da68c650 | 102949-13068-44c71135 | 103155-48244-039574d0 | 103243-13916-7e0a24e2 | 103342-48852-cadf339c | 103515-39280-c308f99f |
| A3 + plates | 103908-4948-96853552 | 103958-21728-4ad12570 | 104143-37264-798575b6 | 104244-43236-bfdd206e | 104339-27340-b6178987 | 104507-46668-9aca1ba0 | 104759-48372-d55eaced |
| A4 | 105417-46136-adf5b224 | 105748-44884-a58b0064 | 105901-25412-d56129db | 110034-48552-6f3ab3b8 | 110726-37076-63d57f8a | 110827-44672-3c37acd6 | 110958-44548-4c66f3f4 |
| A5 loops | 111318-49132-daee8c63 | 111326-24244-7b287923 | 111409-22968-baf24d42 | 111556-14584-56c24e5c | 111712-48560-d9aca140 | 111851-38904-a6708be3 | 112008-45516-3853ff1a |
| A5 + rim | 112943-39752-7989015e | 113054-40012-dba2521e | 113340-44548-9c05a93f | 113519-19076-c52b34cd | 113641-46060-27b3287a | 113809-29744-dae12f38 | 113937-19716-472f2e12 |
| Final | 115517-47820-cf7f25bb | 115536-29436-a4763185 | 115710-18076-b86d0ed1 | 115807-25940-02ccec8e | 115858-27992-90c56eec | 115958-16288-ed8096cc | 120046-37516-a0475eaa |

## Representative raw lines

For each build, Late lap 2 from the run with the median p95, taking the earliest tie. Includes the highest-ranked tick frame from LAP_TOP. The logs also preserve the other frames and the Street splits.

### Base · 20261215-102542-14460-49625b60

~~~text
RITES_STREET rites=true lap=2 frames=1440 wall_ms=13438.64 fps=107.15 p95_ms=18.02 followers=660 crowd=440 visible_mean=417.2 metres=43.2 sites=3 primitives=2702013 draws=2188 fixed_fps=144 ticks=600 missed=0 withdrawn=5 signature=2938553636
LAP_PHASE lap=2 group=tick frames=600 ticks=600 mean_ms frame=14.474 driver=0.040 front=0.179 callbacks=6.862 native=0.486 flush=0.078 servers=0.059 process=2.944 draw=3.825
LAP_PHASE lap=2 group=p95 frames=73 ticks=72 mean_ms frame=20.241 driver=0.036 front=0.201 callbacks=9.075 native=0.487 flush=0.110 servers=0.066 process=5.900 draw=4.366
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=23.496 driver=0.038 front=0.212 callbacks=9.264 native=0.471 flush=0.089 servers=0.061 process=8.566 draw=4.794
LAP_PHASE lap=2 group=components tick_frame_mean_ms crowd=2.739 sim=1.344 targets=0.220 effects=1.698 breeds=0.201 motes=0.277 prey=0.202 residents=0.270 arms=0.843 stream=0.157 bodies=0.002
LAP_COUNTERS lap=2 group=all frames=1440 mean_ms_or_k nav_join_calls=0.023 nav_join_us=0.005 nav_bake_calls=0.018 nav_bake_us=0.001 sync_calls=0.478 sync_us=0.012 arms_hits=2.324 arms_body_us=0.514 arms_index_calls=0.056 arms_index_us=0.019 fall_calls=3.372 fall_us=0.224 cpp_walk_us=0.106 other_cb_us=0.022 draw_us=0.102 draw_calls=40.197 act_us=0.234 act_calls=26.107 people_copy_us=0.000 volleys_us=0.060 look_us=0.036 dot_calls=10.183 dot_us=0.050 pulse_us=0.742 pulse_calls=2.074 payout_calls=6.803 payout_us=0.120 birth_us=0.004 birth_calls=5.081
LAP_COUNTERS lap=2 group=p95 frames=73 mean_ms_or_k nav_join_calls=0.041 nav_join_us=0.010 nav_bake_calls=0.014 nav_bake_us=0.001 sync_calls=0.986 sync_us=0.027 arms_hits=14.767 arms_body_us=3.269 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=19.836 fall_us=1.328 cpp_walk_us=0.345 other_cb_us=0.051 draw_us=0.393 draw_calls=147.575 act_us=0.648 act_calls=69.370 people_copy_us=0.001 volleys_us=0.203 look_us=0.220 dot_calls=14.384 dot_us=0.066 pulse_us=2.589 pulse_calls=5.877 payout_calls=35.548 payout_us=0.647 birth_us=0.020 birth_calls=29.849
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k nav_join_calls=0.188 nav_join_us=0.047 nav_bake_calls=0.000 nav_bake_us=0.000 sync_calls=0.938 sync_us=0.026 arms_hits=17.500 arms_body_us=4.052 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=21.500 fall_us=1.528 cpp_walk_us=0.337 other_cb_us=0.034 draw_us=0.341 draw_calls=108.438 act_us=0.633 act_calls=65.563 people_copy_us=0.001 volleys_us=0.185 look_us=0.117 dot_calls=15.438 dot_us=0.067 pulse_us=2.553 pulse_calls=5.688 payout_calls=36.813 payout_us=0.689 birth_us=0.018 birth_calls=32.375
LAP_TOP lap=2 rank=1 index=148 tick=true frame=28.21 callbacks=9.12 process=14.27 draw=4.13 act_calls=69.00 dot_calls=46.00 birth_calls=8.00 pulse_calls=7.00 payout_calls=7.00 pulse_us=5.35 fall_calls=5.00 sync_calls=1.00 nav_join_calls=1.00 act_us=0.55 nav_join_us=0.33 fall_us=0.24 dot_us=0.19 payout_us=0.19 cpp_walk_us=0.14 volleys_us=0.08 arms_body_us=0.08 sync_us=0.02 other_cb_us=0.01 birth_us=0.00 look_us=0.00 people_copy_us=0.00 draw_us=0.00 draw_calls=0.00 arms_hits=0.00
~~~

### A3 decisions · 20261215-102949-13068-44c71135

~~~text
RITES_STREET rites=true lap=2 frames=1440 wall_ms=13056.69 fps=110.29 p95_ms=17.19 followers=660 crowd=440 visible_mean=417.2 metres=43.2 sites=3 primitives=2702013 draws=2188 fixed_fps=144 ticks=600 missed=0 withdrawn=5 signature=2938553636
LAP_PHASE lap=2 group=tick frames=600 ticks=600 mean_ms frame=13.776 driver=0.041 front=0.186 callbacks=6.160 native=0.486 flush=0.078 servers=0.058 process=2.931 draw=3.837
LAP_PHASE lap=2 group=p95 frames=73 ticks=70 mean_ms frame=19.188 driver=0.037 front=0.206 callbacks=7.939 native=0.472 flush=0.101 servers=0.061 process=6.124 draw=4.248
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=22.180 driver=0.035 front=0.219 callbacks=9.271 native=0.463 flush=0.120 servers=0.056 process=7.516 draw=4.500
LAP_PHASE lap=2 group=components tick_frame_mean_ms crowd=2.062 sim=1.346 targets=0.225 effects=1.664 breeds=0.200 motes=0.284 prey=0.208 residents=0.271 arms=0.830 stream=0.156 bodies=0.002
LAP_COUNTERS lap=2 group=all frames=1440 mean_ms_or_k arms_hits=2.324 arms_body_us=0.504 arms_index_calls=0.056 arms_index_us=0.019 fall_calls=3.372 fall_us=0.219 cpp_walk_us=0.100 other_cb_us=0.021 draw_us=0.083 draw_calls=40.158 act_us=0.063 act_calls=26.107 volleys_us=0.059 look_us=0.036 dot_calls=10.183 dot_us=0.048 pulse_us=0.728 pulse_calls=2.074 payout_calls=6.803 payout_us=0.118 birth_us=0.004 birth_calls=5.081 nav_join_calls=0.023 nav_join_us=0.005 nav_bake_calls=0.018 nav_bake_us=0.001 sync_calls=0.478 sync_us=0.012
LAP_COUNTERS lap=2 group=p95 frames=73 mean_ms_or_k arms_hits=14.699 arms_body_us=3.208 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=19.658 fall_us=1.297 cpp_walk_us=0.303 other_cb_us=0.052 draw_us=0.300 draw_calls=137.808 act_us=0.173 act_calls=67.219 volleys_us=0.196 look_us=0.184 dot_calls=16.219 dot_us=0.073 pulse_us=2.536 pulse_calls=5.890 payout_calls=33.521 payout_us=0.621 birth_us=0.018 birth_calls=29.575 nav_join_calls=0.068 nav_join_us=0.016 nav_bake_calls=0.014 nav_bake_us=0.000 sync_calls=0.959 sync_us=0.026
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k arms_hits=14.688 arms_body_us=3.053 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=20.125 fall_us=1.357 cpp_walk_us=0.308 other_cb_us=0.060 draw_us=0.297 draw_calls=119.063 act_us=0.183 act_calls=64.688 volleys_us=0.175 look_us=0.267 dot_calls=22.250 dot_us=0.092 pulse_us=2.985 pulse_calls=6.250 payout_calls=36.125 payout_us=0.657 birth_us=0.017 birth_calls=30.250 nav_join_calls=0.188 nav_join_us=0.046 nav_bake_calls=0.000 nav_bake_us=0.000 sync_calls=0.938 sync_us=0.031
LAP_TOP lap=2 rank=1 index=148 tick=true frame=28.30 callbacks=8.72 process=13.01 draw=5.81 act_calls=69.00 dot_calls=46.00 birth_calls=8.00 payout_calls=7.00 pulse_calls=7.00 pulse_us=5.33 fall_calls=5.00 sync_calls=1.00 nav_join_calls=1.00 nav_join_us=0.25 fall_us=0.24 payout_us=0.21 dot_us=0.18 cpp_walk_us=0.13 act_us=0.11 volleys_us=0.08 arms_body_us=0.08 sync_us=0.02 birth_us=0.00 look_us=0.00 other_cb_us=0.00 draw_us=0.00 draw_calls=0.00 arms_hits=0.00
~~~

### A3 + plates · 20261215-104759-48372-d55eaced

~~~text
RITES_STREET rites=true lap=2 frames=1440 wall_ms=13036.41 fps=110.46 p95_ms=17.54 followers=660 crowd=440 visible_mean=417.2 metres=43.2 sites=3 primitives=2702013 draws=2188 fixed_fps=144 ticks=600 missed=0 withdrawn=5 signature=2938553636
LAP_PHASE lap=2 group=tick frames=600 ticks=600 mean_ms frame=13.730 driver=0.041 front=0.179 callbacks=6.116 native=0.489 flush=0.077 servers=0.060 process=2.978 draw=3.790
LAP_PHASE lap=2 group=p95 frames=73 ticks=71 mean_ms frame=19.701 driver=0.047 front=0.221 callbacks=7.776 native=0.498 flush=0.104 servers=0.068 process=6.608 draw=4.379
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=22.668 driver=0.042 front=0.245 callbacks=8.887 native=0.488 flush=0.092 servers=0.066 process=8.078 draw=4.771
LAP_PHASE lap=2 group=components tick_frame_mean_ms crowd=1.957 sim=1.354 targets=0.222 effects=1.709 breeds=0.204 motes=0.282 prey=0.208 residents=0.271 arms=0.859 stream=0.162 bodies=0.002
LAP_COUNTERS lap=2 group=all frames=1440 mean_ms_or_k nav_join_calls=0.023 nav_join_us=0.005 nav_bake_calls=0.018 nav_bake_us=0.001 sync_calls=0.478 sync_us=0.012 arms_hits=2.324 arms_body_us=0.519 arms_index_calls=0.056 arms_index_us=0.019 fall_calls=3.372 fall_us=0.229 people_copy_us=0.018 cpp_walk_us=0.081 other_cb_us=0.021 draw_us=0.032 draw_calls=4.478 act_us=0.062 act_calls=26.107 volleys_us=0.058 look_us=0.037 dot_calls=10.183 dot_us=0.050 pulse_us=0.748 pulse_calls=2.074 payout_calls=6.803 payout_us=0.119 birth_us=0.004 birth_calls=5.081
LAP_COUNTERS lap=2 group=p95 frames=73 mean_ms_or_k nav_join_calls=0.068 nav_join_us=0.020 nav_bake_calls=0.014 nav_bake_us=0.001 sync_calls=0.973 sync_us=0.030 arms_hits=15.055 arms_body_us=3.446 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=19.753 fall_us=1.384 people_copy_us=0.049 cpp_walk_us=0.246 other_cb_us=0.045 draw_us=0.110 draw_calls=14.603 act_us=0.181 act_calls=68.740 volleys_us=0.181 look_us=0.155 dot_calls=17.068 dot_us=0.088 pulse_us=2.532 pulse_calls=5.726 payout_calls=33.630 payout_us=0.648 birth_us=0.019 birth_calls=29.712
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k nav_join_calls=0.250 nav_join_us=0.078 nav_bake_calls=0.000 nav_bake_us=0.000 sync_calls=0.938 sync_us=0.038 arms_hits=10.500 arms_body_us=2.528 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=16.125 fall_us=1.195 people_copy_us=0.059 cpp_walk_us=0.182 other_cb_us=0.022 draw_us=0.059 draw_calls=6.125 act_us=0.187 act_calls=65.313 volleys_us=0.141 look_us=0.231 dot_calls=27.063 dot_us=0.140 pulse_us=3.320 pulse_calls=5.563 payout_calls=28.125 payout_us=0.609 birth_us=0.023 birth_calls=24.313
LAP_TOP lap=2 rank=1 index=148 tick=true frame=26.81 callbacks=8.70 process=13.11 draw=4.30 act_calls=69.00 dot_calls=46.00 birth_calls=8.00 payout_calls=7.00 pulse_calls=7.00 pulse_us=5.46 fall_calls=5.00 sync_calls=1.00 nav_join_calls=1.00 fall_us=0.25 nav_join_us=0.21 payout_us=0.19 dot_us=0.19 act_us=0.11 cpp_walk_us=0.09 volleys_us=0.08 arms_body_us=0.08 people_copy_us=0.05 sync_us=0.02 birth_us=0.01 look_us=0.00 other_cb_us=0.00 draw_us=0.00 draw_calls=0.00 arms_hits=0.00
~~~

### A4 · 20261215-110726-37076-63d57f8a

~~~text
RITES_STREET rites=true lap=2 frames=1440 wall_ms=12692.07 fps=113.46 p95_ms=16.78 followers=660 crowd=440 visible_mean=417.2 metres=43.2 sites=3 primitives=2702013 draws=2188 fixed_fps=144 ticks=600 missed=0 withdrawn=5 signature=2938553636
LAP_PHASE lap=2 group=tick frames=600 ticks=600 mean_ms frame=13.373 driver=0.039 front=0.180 callbacks=6.062 native=0.325 flush=0.075 servers=0.058 process=2.913 draw=3.720
LAP_PHASE lap=2 group=p95 frames=73 ticks=70 mean_ms frame=18.724 driver=0.041 front=0.194 callbacks=7.320 native=0.319 flush=0.085 servers=0.063 process=6.611 draw=4.090
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=21.641 driver=0.038 front=0.205 callbacks=8.370 native=0.327 flush=0.071 servers=0.063 process=8.353 draw=4.215
LAP_PHASE lap=2 group=components tick_frame_mean_ms crowd=1.932 sim=1.206 targets=0.217 effects=1.680 breeds=0.199 motes=0.284 prey=0.208 residents=0.266 arms=0.835 stream=0.157 bodies=0.002
LAP_COUNTERS lap=2 group=all frames=1440 mean_ms_or_k nav_join_calls=0.023 nav_join_us=0.005 nav_bake_calls=0.018 nav_bake_us=0.001 bites_us=0.191 wait_us=0.046 worker_us=0.129 finish_us=0.133 step_wall_us=0.227 corpses_us=0.000 sync_calls=0.478 sync_us=0.011 arms_hits=2.324 arms_body_us=0.505 arms_index_calls=0.056 arms_index_us=0.019 fall_calls=3.372 fall_us=0.221 people_copy_us=0.017 cpp_walk_us=0.082 other_cb_us=0.021 draw_us=0.031 draw_calls=4.478 act_us=0.063 act_calls=26.107 volleys_us=0.058 look_us=0.036 dot_calls=10.183 dot_us=0.049 pulse_us=0.735 pulse_calls=2.074 payout_calls=6.803 payout_us=0.118 birth_us=0.004 birth_calls=5.081
LAP_COUNTERS lap=2 group=p95 frames=73 mean_ms_or_k nav_join_calls=0.082 nav_join_us=0.020 nav_bake_calls=0.014 nav_bake_us=0.000 bites_us=0.465 wait_us=0.111 worker_us=0.295 finish_us=0.312 step_wall_us=0.519 corpses_us=0.001 sync_calls=0.959 sync_us=0.025 arms_hits=16.260 arms_body_us=3.553 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=21.041 fall_us=1.398 people_copy_us=0.040 cpp_walk_us=0.222 other_cb_us=0.051 draw_us=0.096 draw_calls=13.315 act_us=0.160 act_calls=67.329 volleys_us=0.156 look_us=0.189 dot_calls=15.986 dot_us=0.074 pulse_us=2.432 pulse_calls=5.863 payout_calls=35.219 payout_us=0.653 birth_us=0.019 birth_calls=31.699
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k nav_join_calls=0.188 nav_join_us=0.040 nav_bake_calls=0.000 nav_bake_us=0.000 bites_us=0.458 wait_us=0.122 worker_us=0.295 finish_us=0.319 step_wall_us=0.518 corpses_us=0.001 sync_calls=0.938 sync_us=0.025 arms_hits=17.000 arms_body_us=3.616 arms_index_calls=0.000 arms_index_us=0.000 fall_calls=22.188 fall_us=1.493 people_copy_us=0.038 cpp_walk_us=0.182 other_cb_us=0.069 draw_us=0.064 draw_calls=8.750 act_us=0.158 act_calls=64.688 volleys_us=0.179 look_us=0.252 dot_calls=19.750 dot_us=0.083 pulse_us=2.832 pulse_calls=6.063 payout_calls=39.375 payout_us=0.682 birth_us=0.020 birth_calls=33.500
LAP_TOP lap=2 rank=1 index=148 tick=true frame=26.91 callbacks=8.76 process=13.40 draw=4.20 act_calls=69.00 dot_calls=46.00 birth_calls=8.00 pulse_calls=7.00 payout_calls=7.00 pulse_us=5.37 fall_calls=5.00 nav_join_calls=1.00 sync_calls=1.00 step_wall_us=0.47 bites_us=0.46 worker_us=0.25 fall_us=0.24 payout_us=0.21 nav_join_us=0.20 dot_us=0.19 finish_us=0.18 act_us=0.11 cpp_walk_us=0.10 volleys_us=0.08 arms_body_us=0.08 people_copy_us=0.04 sync_us=0.02 birth_us=0.00 look_us=0.00 wait_us=0.00 other_cb_us=0.00 draw_us=0.00 draw_calls=0.00 corpses_us=0.00 arms_hits=0.00
~~~

### A5 loops · 20261215-111712-48560-d9aca140

~~~text
RITES_STREET rites=true lap=2 frames=1440 wall_ms=12970.17 fps=111.02 p95_ms=16.98 followers=660 crowd=440 visible_mean=417.2 metres=43.2 sites=3 primitives=2702013 draws=2188 fixed_fps=144 ticks=600 missed=0 withdrawn=5 signature=2938553636
LAP_PHASE lap=2 group=tick frames=600 ticks=600 mean_ms frame=13.611 driver=0.042 front=0.201 callbacks=5.980 native=0.321 flush=0.080 servers=0.061 process=3.012 draw=3.914
LAP_PHASE lap=2 group=p95 frames=73 ticks=70 mean_ms frame=19.021 driver=0.043 front=0.210 callbacks=7.373 native=0.322 flush=0.090 servers=0.064 process=6.646 draw=4.274
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=21.941 driver=0.036 front=0.227 callbacks=8.558 native=0.292 flush=0.090 servers=0.067 process=8.060 draw=4.611
LAP_PHASE lap=2 group=components tick_frame_mean_ms crowd=1.983 sim=1.224 targets=0.227 effects=1.720 breeds=0.207 motes=0.041 prey=0.215 residents=0.275 arms=0.849 stream=0.159 bodies=0.002
LAP_COUNTERS lap=2 group=all frames=1440 mean_ms_or_k nav_join_calls=0.023 nav_join_us=0.005 nav_bake_calls=0.018 nav_bake_us=0.001 bites_us=0.193 wait_us=0.042 worker_us=0.130 finish_us=0.131 step_wall_us=0.229 corpses_us=0.000 sync_calls=0.478 sync_us=0.012 body_frames=0.083 bodies_us=0.036 arms_hits=2.324 arms_body_us=0.516 arms_index_calls=0.056 arms_index_us=0.020 mote_step_us=0.015 prey_pack_us=0.002 prey_move_us=0.005 fall_calls=3.372 fall_us=0.238 people_copy_us=0.017 cpp_walk_us=0.083 other_cb_us=0.021 draw_us=0.031 draw_calls=4.478 act_us=0.063 act_calls=26.107 volleys_us=0.062 look_us=0.037 dot_calls=10.183 dot_us=0.052 pulse_us=0.753 pulse_calls=2.074 payout_calls=6.803 payout_us=0.101 birth_us=0.004 birth_calls=5.081
LAP_COUNTERS lap=2 group=p95 frames=73 mean_ms_or_k nav_join_calls=0.068 nav_join_us=0.016 nav_bake_calls=0.000 nav_bake_us=0.000 bites_us=0.490 wait_us=0.105 worker_us=0.299 finish_us=0.315 step_wall_us=0.536 corpses_us=0.001 sync_calls=0.959 sync_us=0.027 body_frames=0.000 bodies_us=0.000 arms_hits=16.699 arms_body_us=3.675 arms_index_calls=0.000 arms_index_us=0.000 mote_step_us=0.032 prey_pack_us=0.005 prey_move_us=0.013 fall_calls=21.288 fall_us=1.529 people_copy_us=0.042 cpp_walk_us=0.232 other_cb_us=0.047 draw_us=0.102 draw_calls=13.425 act_us=0.167 act_calls=66.425 volleys_us=0.169 look_us=0.160 dot_calls=16.356 dot_us=0.080 pulse_us=2.547 pulse_calls=5.836 payout_calls=35.260 payout_us=0.603 birth_us=0.020 birth_calls=32.027
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k nav_join_calls=0.188 nav_join_us=0.044 nav_bake_calls=0.000 nav_bake_us=0.000 bites_us=0.503 wait_us=0.090 worker_us=0.276 finish_us=0.285 step_wall_us=0.495 corpses_us=0.001 sync_calls=0.938 sync_us=0.030 body_frames=0.000 bodies_us=0.000 arms_hits=16.313 arms_body_us=3.344 arms_index_calls=0.000 arms_index_us=0.000 mote_step_us=0.033 prey_pack_us=0.005 prey_move_us=0.012 fall_calls=21.938 fall_us=1.608 people_copy_us=0.041 cpp_walk_us=0.165 other_cb_us=0.055 draw_us=0.056 draw_calls=6.625 act_us=0.158 act_calls=64.938 volleys_us=0.160 look_us=0.318 dot_calls=23.750 dot_us=0.109 pulse_us=3.114 pulse_calls=6.125 payout_calls=36.125 payout_us=0.615 birth_us=0.019 birth_calls=33.000
LAP_TOP lap=2 rank=1 index=148 tick=true frame=28.29 callbacks=8.56 process=14.98 draw=4.21 act_calls=69.00 dot_calls=46.00 birth_calls=8.00 pulse_calls=7.00 payout_calls=7.00 pulse_us=5.40 fall_calls=5.00 nav_join_calls=1.00 sync_calls=1.00 bites_us=0.47 step_wall_us=0.47 fall_us=0.27 worker_us=0.25 nav_join_us=0.23 dot_us=0.19 finish_us=0.19 payout_us=0.15 act_us=0.11 cpp_walk_us=0.10 arms_body_us=0.08 volleys_us=0.08 people_copy_us=0.05 mote_step_us=0.03 sync_us=0.02 prey_move_us=0.01 prey_pack_us=0.01 birth_us=0.00 look_us=0.00 corpses_us=0.00 other_cb_us=0.00 draw_us=0.00 draw_calls=0.00 wait_us=0.00 arms_hits=0.00
~~~

### A5 + rim · 20261215-113937-19716-472f2e12

~~~text
RITES_STREET rites=true lap=2 frames=1440 wall_ms=12483.45 fps=115.35 p95_ms=16.62 followers=660 crowd=440 visible_mean=417.2 metres=43.2 sites=3 primitives=2455281 draws=2188 fixed_fps=144 ticks=600 missed=0 withdrawn=5 signature=2938553636
LAP_PHASE lap=2 group=tick frames=600 ticks=600 mean_ms frame=13.168 driver=0.040 front=0.175 callbacks=5.835 native=0.328 flush=0.076 servers=0.058 process=2.922 draw=3.735
LAP_PHASE lap=2 group=p95 frames=73 ticks=70 mean_ms frame=18.560 driver=0.040 front=0.182 callbacks=7.273 native=0.328 flush=0.082 servers=0.064 process=6.550 draw=4.042
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=21.234 driver=0.030 front=0.180 callbacks=8.070 native=0.308 flush=0.069 servers=0.060 process=8.439 draw=4.079
LAP_PHASE lap=2 group=components tick_frame_mean_ms crowd=1.957 sim=1.196 targets=0.215 effects=1.682 breeds=0.204 motes=0.040 prey=0.209 residents=0.268 arms=0.841 stream=0.159 bodies=0.002
LAP_COUNTERS lap=2 group=all frames=1440 mean_ms_or_k nav_join_calls=0.023 nav_join_us=0.005 nav_bake_calls=0.018 nav_bake_us=0.001 bites_us=0.189 wait_us=0.046 worker_us=0.129 finish_us=0.134 step_wall_us=0.228 corpses_us=0.000 sync_calls=0.478 sync_us=0.011 body_frames=0.083 bodies_us=0.035 arms_hits=2.324 arms_body_us=0.509 arms_index_calls=0.056 arms_index_us=0.018 mote_step_us=0.014 prey_pack_us=0.002 prey_move_us=0.005 fall_calls=3.372 fall_us=0.235 people_copy_us=0.017 cpp_walk_us=0.082 other_cb_us=0.021 draw_us=0.032 draw_calls=4.478 act_us=0.063 act_calls=26.107 volleys_us=0.058 look_us=0.036 dot_calls=10.183 dot_us=0.050 pulse_us=0.737 pulse_calls=2.074 payout_calls=6.803 payout_us=0.100 birth_us=0.004 birth_calls=5.081
LAP_COUNTERS lap=2 group=p95 frames=73 mean_ms_or_k nav_join_calls=0.068 nav_join_us=0.016 nav_bake_calls=0.014 nav_bake_us=0.000 bites_us=0.478 wait_us=0.117 worker_us=0.299 finish_us=0.321 step_wall_us=0.529 corpses_us=0.001 sync_calls=0.959 sync_us=0.024 body_frames=0.000 bodies_us=0.000 arms_hits=16.082 arms_body_us=3.558 arms_index_calls=0.000 arms_index_us=0.000 mote_step_us=0.032 prey_pack_us=0.005 prey_move_us=0.013 fall_calls=21.151 fall_us=1.505 people_copy_us=0.038 cpp_walk_us=0.230 other_cb_us=0.050 draw_us=0.099 draw_calls=13.863 act_us=0.165 act_calls=67.493 volleys_us=0.156 look_us=0.177 dot_calls=16.438 dot_us=0.077 pulse_us=2.565 pulse_calls=5.877 payout_calls=35.932 payout_us=0.590 birth_us=0.020 birth_calls=31.822
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k nav_join_calls=0.188 nav_join_us=0.048 nav_bake_calls=0.000 nav_bake_us=0.000 bites_us=0.439 wait_us=0.106 worker_us=0.281 finish_us=0.302 step_wall_us=0.508 corpses_us=0.001 sync_calls=0.938 sync_us=0.023 body_frames=0.000 bodies_us=0.000 arms_hits=17.250 arms_body_us=3.646 arms_index_calls=0.000 arms_index_us=0.000 mote_step_us=0.030 prey_pack_us=0.005 prey_move_us=0.012 fall_calls=22.625 fall_us=1.617 people_copy_us=0.036 cpp_walk_us=0.180 other_cb_us=0.059 draw_us=0.064 draw_calls=8.813 act_us=0.161 act_calls=64.375 volleys_us=0.137 look_us=0.185 dot_calls=23.625 dot_us=0.101 pulse_us=3.025 pulse_calls=6.125 payout_calls=38.313 payout_us=0.633 birth_us=0.025 birth_calls=34.125
LAP_TOP lap=2 rank=1 index=148 tick=true frame=27.34 callbacks=8.34 process=13.93 draw=4.48 act_calls=69.00 dot_calls=46.00 birth_calls=8.00 pulse_calls=7.00 payout_calls=7.00 pulse_us=5.31 fall_calls=5.00 nav_join_calls=1.00 sync_calls=1.00 step_wall_us=0.57 bites_us=0.46 worker_us=0.36 finish_us=0.30 fall_us=0.26 nav_join_us=0.24 dot_us=0.19 payout_us=0.15 act_us=0.11 wait_us=0.11 cpp_walk_us=0.09 arms_body_us=0.08 volleys_us=0.07 people_copy_us=0.04 mote_step_us=0.03 sync_us=0.02 prey_move_us=0.01 birth_us=0.01 prey_pack_us=0.01 corpses_us=0.00 look_us=0.00 other_cb_us=0.00 draw_us=0.00 draw_calls=0.00 arms_hits=0.00
~~~

### Final · 20261215-115858-27992-90c56eec

~~~text
RITES_STREET rites=true lap=2 frames=1440 wall_ms=12508.91 fps=115.12 p95_ms=16.74 followers=660 crowd=440 visible_mean=417.2 metres=43.2 sites=3 primitives=2455281 draws=2188 fixed_fps=144 ticks=600 missed=0 withdrawn=5 signature=2938553636
LAP_PHASE lap=2 group=tick frames=600 ticks=600 mean_ms frame=13.248 driver=0.039 front=0.169 callbacks=5.887 native=0.326 flush=0.075 servers=0.058 process=2.925 draw=3.767
LAP_PHASE lap=2 group=p95 frames=73 ticks=70 mean_ms frame=18.587 driver=0.042 front=0.178 callbacks=7.306 native=0.330 flush=0.091 servers=0.060 process=6.470 draw=4.109
LAP_PHASE lap=2 group=p99 frames=16 ticks=15 mean_ms frame=21.368 driver=0.035 front=0.180 callbacks=8.450 native=0.296 flush=0.071 servers=0.057 process=8.174 draw=4.106
LAP_PHASE lap=2 group=components tick_frame_mean_ms crowd=1.952 sim=1.214 targets=0.222 effects=1.701 breeds=0.203 motes=0.040 prey=0.212 residents=0.272 arms=0.842 stream=0.158 bodies=0.002
LAP_COUNTERS lap=2 group=all frames=1440 mean_ms_or_k nav_join_calls=0.023 nav_join_us=0.005 nav_bake_calls=0.018 nav_bake_us=0.001 bites_us=0.192 wait_us=0.044 worker_us=0.130 finish_us=0.133 step_wall_us=0.230 corpses_us=0.000 sync_calls=0.478 sync_us=0.011 body_frames=0.083 bodies_us=0.036 arms_hits=2.324 arms_body_us=0.512 arms_index_calls=0.056 arms_index_us=0.019 mote_step_us=0.014 prey_pack_us=0.002 prey_move_us=0.005 fall_calls=3.372 fall_us=0.234 people_copy_us=0.017 cpp_walk_us=0.082 other_cb_us=0.021 draw_us=0.031 draw_calls=4.478 act_us=0.063 act_calls=26.107 volleys_us=0.058 look_us=0.037 dot_calls=10.183 dot_us=0.050 pulse_us=0.743 pulse_calls=2.074 payout_calls=6.803 payout_us=0.101 birth_us=0.004 birth_calls=5.081
LAP_COUNTERS lap=2 group=p95 frames=73 mean_ms_or_k nav_join_calls=0.068 nav_join_us=0.015 nav_bake_calls=0.014 nav_bake_us=0.000 bites_us=0.468 wait_us=0.119 worker_us=0.310 finish_us=0.324 step_wall_us=0.536 corpses_us=0.001 sync_calls=0.959 sync_us=0.024 body_frames=0.000 bodies_us=0.000 arms_hits=16.082 arms_body_us=3.580 arms_index_calls=0.000 arms_index_us=0.000 mote_step_us=0.029 prey_pack_us=0.005 prey_move_us=0.013 fall_calls=21.055 fall_us=1.482 people_copy_us=0.040 cpp_walk_us=0.237 other_cb_us=0.054 draw_us=0.105 draw_calls=14.863 act_us=0.162 act_calls=67.315 volleys_us=0.158 look_us=0.193 dot_calls=16.192 dot_us=0.074 pulse_us=2.551 pulse_calls=5.904 payout_calls=35.479 payout_us=0.601 birth_us=0.019 birth_calls=31.685
LAP_COUNTERS lap=2 group=p99 frames=16 mean_ms_or_k nav_join_calls=0.188 nav_join_us=0.040 nav_bake_calls=0.000 nav_bake_us=0.000 bites_us=0.451 wait_us=0.097 worker_us=0.276 finish_us=0.289 step_wall_us=0.489 corpses_us=0.001 sync_calls=0.938 sync_us=0.027 body_frames=0.000 bodies_us=0.000 arms_hits=17.313 arms_body_us=3.609 arms_index_calls=0.000 arms_index_us=0.000 mote_step_us=0.028 prey_pack_us=0.004 prey_move_us=0.012 fall_calls=22.813 fall_us=1.640 people_copy_us=0.037 cpp_walk_us=0.163 other_cb_us=0.060 draw_us=0.052 draw_calls=7.063 act_us=0.153 act_calls=64.250 volleys_us=0.209 look_us=0.325 dot_calls=23.125 dot_us=0.097 pulse_us=3.140 pulse_calls=6.313 payout_calls=38.188 payout_us=0.661 birth_us=0.025 birth_calls=34.375
LAP_TOP lap=2 rank=1 index=148 tick=true frame=26.50 callbacks=8.38 process=13.55 draw=4.09 act_calls=69.00 dot_calls=46.00 birth_calls=8.00 pulse_calls=7.00 payout_calls=7.00 pulse_us=5.27 fall_calls=5.00 nav_join_calls=1.00 sync_calls=1.00 step_wall_us=0.46 bites_us=0.45 fall_us=0.25 nav_join_us=0.25 worker_us=0.25 dot_us=0.19 finish_us=0.18 payout_us=0.15 act_us=0.11 cpp_walk_us=0.09 arms_body_us=0.08 volleys_us=0.07 people_copy_us=0.04 mote_step_us=0.03 sync_us=0.02 prey_move_us=0.01 prey_pack_us=0.01 birth_us=0.00 look_us=0.00 corpses_us=0.00 other_cb_us=0.00 draw_us=0.00 draw_calls=0.00 wait_us=0.00 arms_hits=0.00
~~~
