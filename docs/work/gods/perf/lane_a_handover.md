# Lane A handover, 15 December 2026

## Decision for Opus

**The late street missed the 8/11 ms p95/p99 target.** Baseline laps were 12.70/18.95 and 15.53/20.94 ms. The first final pinned laps were 19.67/28.83 and 16.30/27.10 ms. That leaves 11.67/17.83 and 8.30/16.10 ms above target. A repeat on the same pack gave 16.40/24.35 and 17.31/26.65 ms (20261215-080141-46436-d87db92a (54.35s)). A separate final `laps_late_live` run with normal worker scheduling measured 17.59/22.48 and 16.91/19.73 ms (20261215-080031-40844-81982c70 (65.39s)). There is no paired live baseline.

The first final pinned run was 6.97/9.88 and 0.77/6.16 ms slower than baseline on p95/p99. The first lap p95 change exceeds the audit's usual spread. The second lap of F9 also had a conspicuously long tail. Both final runs were slower than baseline on both laps. The repeat's lap 1 ended at 284 Crowd members versus 164 in the preceding run. These laps are a regression risk, with different loads even on the same pack. I retained F4, F3, F7, F9 and the simulation part of F10 on measured local savings. These samples do not establish an overall frame win. I dropped the F2 trial and mote transform cache. No changes were committed. The file split and test evidence follow below.

## Step 0

One packed run per preset, two laps each. Baseline street 070458 and late 070542. Late residents including fear cost 0.21/0.30 and 0.23/0.32 ms median/p95. Fear alone was 0.01/0.04 and 0.01/0.03. Effects were the biggest newly timed script at 0.60/1.67 and 0.72/1.77, followed by motes 0.25/0.35 and 0.25/0.31, Prey 0.20/0.27 and 0.21/0.37 and Breeds 0.01/0.27 and 0.02/0.23. Bodies ran on render frames at 0/0.94 and 0/1.38. Street residents were 0.23/0.40 and 0.41/0.65, Prey 0.30/0.48 and 0.26/0.34. Street effects, breeds and motes each stayed below 0.05 ms p95. Street bodies measured 0/0.36 on both laps. This does not support replacing CharacterBody3D. Keep movement and fear rules intact.

The engine monitor is a periodically updated aggregate including scripts, never an additive server cost. Its street readings were 5.39/5.81 and 6.41/8.38 and late 8.78/15.81 and 9.32/10.15. Subtracting separately sampled medians cannot isolate the server. The late physics minus idle gap was 5.86 and 6.46 ms. The four previous medians total 2.78 and 2.69 and new non-overlapping script medians about 1.27 and 1.43, still leaving roughly 1.8 and 2.3 ms unassigned including other scripts, engine work and frame scheduling.

## Packed comparisons

One 1920×1080 run per preset in each row, two ten-second laps per run. Each pair is frame p95/p99 in ms. Compare each row to the preceding retained row. F2 was reverted, so F9 starts from F7. Times are not matched replays. The driver steers by wall time and replenishes a changing population. Treat small shifts within the audit’s 2–4 ms p95 spread as noise.

| Stage | Street L1 | Street L2 | Late L1 | Late L2 |
|---|---:|---:|---:|---:|
| Baseline | 11.74/29.01 | 9.21/16.56 | 12.70/18.95 | 15.53/20.94 |
| F4 | 10.85/23.90 | 8.49/12.91 | 16.17/25.03 | 15.96/25.65 |
| F3 | 10.46/24.17 | 9.15/18.84 | 20.13/30.25 | 25.18/32.98 |
| F7 | 8.70/25.31 | 8.48/11.36 | 16.20/26.11 | 14.40/23.60 |
| F2 trial | 13.05/24.79 | 10.29/21.47 | 15.89/27.14 | 16.92/24.65 |
| F9 | 12.10/23.97 | 10.83/20.51 | 16.81/25.63 | 28.42/49.46 |
| F10 | 11.42/22.97 | 9.57/20.78 | 19.67/28.83 | 16.30/27.10 |

Late subsystem median/p95 in ms, L1 then L2. Arms, bodies and streaming run on render frames. These are their samples on physics frames. The arms timer starts after indexing. Some base street L1 engine p95 samples retain the previous startup interval for over 5% of the lap. See the raw logs before interpreting that column.

| Stage | Crowd | Sim | Arms | Effects | Motes | Residents |
|---|---|---|---|---|---|---|
| Baseline | 1.37/3.17 · 1.27/3.48 | 1.23/1.77 · 1.23/1.91 | 0.16/2.46 · 0.17/3.52 | 0.60/1.67 · 0.72/1.77 | 0.25/0.35 · 0.25/0.31 | 0.21/0.30 · 0.23/0.32 |
| F4 | 1.54/3.40 · 1.48/3.28 | 1.19/1.79 · 1.23/1.96 | 0.15/3.74 · 0.17/3.33 | 0.61/2.19 · 0.50/1.46 | 0.30/0.42 · 0.27/0.40 | 0.22/0.31 · 0.21/0.32 |
| F3 | 1.60/3.78 · 1.91/4.59 | 1.27/2.00 · 1.38/2.07 | 0.10/5.07 · 0.10/3.22 | 0.51/1.58 · 0.92/2.41 | 0.28/0.42 · 0.29/0.41 | 0.24/0.38 · 0.26/0.50 |
| F7 | 1.52/3.66 · 1.43/3.72 | 1.13/1.75 · 1.20/1.80 | 0.08/3.26 · 0.07/2.09 | 0.71/2.25 · 0.52/1.66 | 0.31/0.42 · 0.27/0.38 | 0.20/0.35 · 0.17/0.24 |
| F2 trial | 1.54/3.42 · 1.71/4.18 | 1.18/1.78 · 1.31/1.99 | 0.07/3.68 · 0.08/3.88 | 0.65/1.70 · 0.60/1.70 | 0.30/0.40 · 0.30/0.38 | 0.22/0.30 · 0.28/0.41 |
| F9 | 1.61/3.50 · 1.61/3.74 | 1.23/1.88 · 1.34/2.06 | 0.09/3.47 · 0.11/3.44 | 0.55/1.70 · 0.79/2.18 | 0.30/0.45 · 0.30/0.47 | 0.23/0.35 · 0.24/0.52 |
| F10 | 1.73/3.74 · 1.42/3.55 | 1.25/2.02 · 1.25/1.95 | 0.11/3.98 · 0.09/2.31 | 0.78/2.08 · 0.46/1.36 | 0.33/0.54 · 0.29/0.38 | 0.24/0.38 · 0.21/0.34 |

Run IDs under `builds/test-runs/` with runner seconds including lock waits. Check `endless/godot.log` and `release_pack/godot.log`.

| Stage | Pack | Street | Late |
|---|---|---|---|
| Baseline | 20261215-070353-4388-fe70ce9e (56.38s) | 20261215-070458-26196-d7c4a4e8 (42.98s) | 20261215-070542-44684-8ec4c107 (68.61s) |
| F4 | 20261215-071041-45824-93ac9c83 (50.48s) | 20261215-071133-42908-f815a26d (41.15s) | 20261215-071215-46476-86b47705 (75.50s) |
| F3 | 20261215-071419-14928-11863acc (49.93s) | 20261215-071510-35988-34f08a2f (103.36s) | 20261215-071655-32644-baa8f902 (180.00s) |
| F7 | 20261215-072127-39260-fc23dcd1 (79.14s) | 20261215-072247-41528-5dbd9b9e (86.19s) | 20261215-072415-39272-f11f69a5 (72.53s) |
| F2 trial | 20261215-072625-8296-35fe2b9a (46.84s) | 20261215-072713-41848-26cc0117 (64.02s) | 20261215-072818-42304-74aee085 (89.26s) |
| F9 | 20261215-073048-31816-8785354b (14.22s) | 20261215-073104-36972-43fe0939 (71.61s) | 20261215-073219-44132-8c0622c6 (92.60s) |
| F10 | 20261215-075642-38356-4a11ec81 (62.29s) | 20261215-075746-28236-2db2fa54 (79.86s) | 20261215-075908-34344-87596e1d (82.22s) |

## Reading the results

I used `pwsh -NoProfile -File docs/work/gods/perf/perf_run.ps1` with `pack`, `laps_street` and `laps_late` in sequence for each row, on the runner’s hidden desktop with the shared lock. The late preset used seed 43, 20 Perks, Rat Wheel, Surge and approximately 660 followers. Street used 100 followers and no kit. I checked free space before jobs. I removed only old Lane A export copies of Plaag.exe and Plaag.pck when space ran low.

Every listed pack produced the PCK, staged the matching release DLL and copied the release template. **The export runner still returned FAIL** for the Windows root certificate store error. The temporary Git CA override handled normal runs but the export editor still logged it. For each packed run I temporarily added the CA setting to that export’s private override.cfg and restored its original bytes afterwards. The copies of Plaag.exe inherit the same template timestamp. I updated only the newest staged executable’s timestamp to make the preset’s LastWriteTime selection unambiguous. All timed rows use completed laps that passed their setup checks. An intermediate export (074928) failed to load street_arms in 075045 after a late change to keep the Lead hatch current. I cancelled the queued repeat (075259), typed the position as Vector3 and rebuilt. No timings from that export appear here. Treat the export diagnostics separately from the frame measurements.

## Changes in commit order

Paths starting with `endless/` below are relative to `scripts/modes/`. The native files are `native/src/colony_sim.h` and `native/src/colony_sim.cpp`. The two tracked DLLs are `bin/plaag_native.windows.template_debug.x86_64.dll` and `bin/plaag_native.windows.template_release.x86_64.dll`. The worktree contains the final pair built with `./native/build.ps1 -Target both`. To split native commits, stage the individual methods, declarations and bindings together and rebuild both DLLs per source snapshot.

1. **Step 0** uses `tests/rites_flow.gd`, `scripts/game/townsperson.gd` and `scripts/components/fear_component.gd`. Lap-only nodes bracket effects, breeds, motes, Prey and bodies in scene order. Resident timings include Townsperson’s own callback, including movement, plus Fear, which also has its own column. Other components, engine-level animation and the physics server are outside that resident measurement.
2. **F4** uses the native files and DLLs, `endless/crowd.gd`, `endless/crowd_minds.gd`, the revision hunks in `scripts/game/nav_field.gd` and `tests/town_flow.gd`. The contact call retains the existing follower-hash rejection and checks each eligible rat against each Band’s fighters in stable rat order. One contribution per Band, even in overlapping ranks. Pups, scattered Adults and Giants have different rules for blows and weight. Wall refresh checks field identity and revision. Native StreetWalk already retained a packed array, so the avoided call was smaller than the audit assumed. The fixed Town case compares the old nearest-slot calculation, counts, Adult IDs and Surge sum. A separate 100-pass 660-rat Surge-only comparison measured 40.88 to 5.23 µs per pass, equal totals (071354). This is a local saving only. The predicted multi-ms Crowd gain did not appear.
3. **F3** uses `endless/street_arms.gd` and `endless/effects.gd`. Sweeps, flight progression, cooldowns, job budgets and damage still execute at their original cadence. Budgets reset per render frame and Rat Wheel computes strikes on its own beats. A lower step rate or extra arc hits would change the hit set. The 12 Hz clock gates street figure batches only. Wrath also places the Drowned in Deep, which clears on every frame, so its callback still runs each frame. Nested damage can issue another query, so sweeps and pulses borrow separate scratch arrays until each iteration finishes. The index caches Infection components and still checks live death and membership. Median arms work fell on both laps, while synchronous hit cascades still dominate its tail. F3 alone had much worse overall tails. Do not infer frame improvement from the median.
4. **F7** uses the native files and DLLs, tuning and food hunks in `scripts/game/colony.gd`, `endless/colony.gd` and `endless/blight_motes.gd`. Directly editable values, live Follow knobs, Rage, Bell, Feast and pace are compared before reconfiguration. A retained scene-order list checks membership even on equal-count corpse replacement. Meal counts and positions remain live. Membership checks still scale with the number of corpses. The corpse list was measured together with sync and its independent benefit is unknown. Blight queries share one follower lookup batch with collections kept in reverse slot order. Unchanged sync averaged 32.91 to 5.52 µs over 2,000 calls (071354 and 072022). In 073017, 100 passes over 150 points took 15.04 µs scalar and 3.48 µs batched per pass with identical results. Total motes time remained close to 0.3 ms.
5. **F2 was reverted.** The wide street already disables hidden rigs and reads their gait and transform for its batches. Far idle residents already sleep, and Fear already runs staggered at 5 Hz. The trial skipped redundant calm hidden gait updates and used an empty-radius check before recounting. Neither preset showed a reliable resident gain. Pausing all hidden fear would change fleeing, and the measured cost did not justify replacing collision handling. Only step 0 instrumentation remains.
6. **F9** uses the native files and DLLs, navigation hunks in `scripts/game/colony.gd` and `scripts/game/nav_field.gd`. Trench and Siege callers keep their original choices and timing. A candidate overlay feeds a generation-stamped native flood with the original neighbour order, seed fallback, cap and reach thresholds. One working clone per static field with dynamic blockers replaces repeated clones. It restores the previous footprint, reapplies active owners in order, snapshots the flow mask for path workers and sends only the affected cells. The old empty spatial snapshot after a grid change is preserved. On the Town 84 m field, 100 pocket decisions averaged 328.78 to 100.40 µs each and 100 set/clear pairs averaged 199.06 to 145.11 µs per pair (071354 and 073017). Across 80 rotated placements, comparison with the old flood, full overlay grids, two overlapping owners and removal found zero mismatches. Standard Town laps do not isolate this boss work.
7. **F10** uses `scripts/components/contagion.gd` and `endless/bosses/bone_burner.gd`. Contagion reuses its own bucket storage and the Colony Infection cache, refreshes positions at roll time and checks healthy eligibility only in reach. The arms index omits distant people, admits indoor targets and has a cap. Using that snapshot directly would change who can catch plague. At 384 Crowd members with every tenth given plague and chance zero, the old and new 100-roll samples in 074012 averaged 1.336 and 1.257 ms per roll and finished at the same RNG state. With no source in the opening Town the grid can be skipped (26 µs vs 64–71 µs). The earlier full-roll variant was inconsistent and was replaced.

   The Bone-Burner retains at most 24 retired FirePatches, restoring the original overlap and damage state, random rim draw, light, age and ignition. A patch still in the Colony’s danger snapshot cannot be reused. In 074012, alternating 8 fresh and 7 pooled six-patch rings after warm-up gave median 440 and 213 µs per landing. Each warm landing took six spares. A trial that recreated the light and ring was discarded. Initial trials with eight physics steps retired the patches too early to exercise pooling. The comparison used 32 steps before clearing. The code depends on FirePatch’s child order, light setup and ignition duration. Revisit the reset alongside any changes to that component.

The isolated timings came from temporary instrumentation of the real Town check, removed before the final suite. Run IDs for 071354, 072022, 073017 and 074012 are `20261215-071354-3640-5d3804cc`, `20261215-072022-32308-a63c4703`, `20261215-073017-47960-b68320c1` and `20261215-074012-36936-8d7fe8f9`. Times are local costs, not expected frame savings. The per-slot mote transform cache used in the F7, F2 and F9 trials was removed before the final comparison because total mote times did not improve. The final row also includes the follower proximity gate when the Rat King has knotted the Giants. It keeps the Lead hatch position and the separate Wrath and Deep batches current between street drawings. This makes the last comparison a combined result.

## Remaining work

- Repeat the pinned and live late presets after merging Lane B. Use the same build and population for a comparison, and record more than one run if judging a small change. Check the export log first. The certificate failure still needs a clean pack on a host where the editor can read the certificate store.
- Profile the physics server separately from callbacks and sample the same frames across systems. The estimated 1.8–2.3 ms remainder is a typical-frame investigation budget. Even eliminating every measured resident callback in the baseline would save only 0.21–0.23 ms at median. I would leave resident physics intact.
- Split arms time into indexing, target enumeration, damage callbacks and deaths, and profile Crowd work outside contacts. A baseline late p95 sample cost 2.46–3.52 ms in arms and 3.17–3.48 ms in Crowd. These percentiles need not coincide. The tiny contact cost and change in the arms median explain why the audit's projected savings cannot be assumed. The final live run saw arms reach 5.27/3.56 ms p95 on L1/L2, even though medians were 0.09/0.09. No defensible additive frame estimate remains.
- Preserve attack timing in further work. Throttling hit queries would need equivalence cases for moving targets across the entire swept arc and for hit budget resets. Check new stat fields against both Colony snapshots. Check dynamic and static navigation together when adding another owner. Warm patch reuse depends on the base component’s reset behaviour.

## Art needed

None. All existing poses, sizes and assets were retained. Opus should visually check the stepped arms batches and a second fire volley. No film or visual parity claim. F5, Lane B sources, Town attack files and corpse lifetime were left alone. Export generated untracked UID sidecars for `picker_film.gd`, `rider_meshes.gd`, `boss_review.gd` and `boss_timeline.gd`. Keep these out of the Lane A commits alongside the pre-existing untracked brief and perf runner.

## Verification

Headless runs used `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with a 600-second lock limit. The quick route used `-Check run_checks`. Other headless runs used `-Check endless` with `--endless-check --seed=43` and the indicated route. Town, Surge and Glutton used their respective `--NAME-check` flags. First Night used `--first-night=0 --first-night-check`. The Pits hunt used `--area=pits --pits-hunt-check` and the area runs used `--areas-check --area=countryside` and `--areas-check --area=pits`. Both bosses used the rendered perf runner’s `boss_<kind>` preset with Barrage and Ward, 80 rats and god mode. Both reached the 45-second limit. Playground does not provide frame percentiles. The Pits streets route reported `PITS_TRENCH first=true second=false next=true sealed=false` at the plank. The final exported DLL and `bin/` release DLL had identical SHA-256 hashes.

| Route | Result | Run and seconds including lock |
|---|---|---|
| run_checks | PASS 138 checks | 20261215-074124-43464-5ec8612e (5.66s) |
| Endless before King correction | PASS 357 checks | 20261215-074131-40092-fe79c7c9 (79.70s) |
| Town | PASS 28 checks | 20261215-074252-47672-7b992ec0 (68.08s) |
| Surge | PASS 4 checks | 20261215-074400-29796-7529afa5 (23.27s) |
| Glutton | PASS 10 checks | 20261215-074424-42460-a68acf84 (17.59s) |
| First Night from lesson 0 | PASS 61 checks | 20261215-074443-12872-8fa7c1dc (59.74s) |
| Pits hunt | PASS 30 checks | 20261215-074544-37776-25c69a6a (50.57s) |
| Countryside areas | PASS 54 checks | 20261215-074635-44904-59b6962d (94.46s) |
| Bone-Burner | PASS 45 s | 20261215-074811-26528-546a99b0 (76.94s) |
| Gravedigger Captain | PASS 45 s | 20261215-073352-44480-db65707e (80.46s) |
| run_checks final | PASS 138 checks | 20261215-075349-44568-15397d1c (89.78s) |
| Endless final | PASS 357 checks | 20261215-075520-33780-d81c8463 (51.06s) |
| Pits streets | PASS 21 checks | 20261215-075611-4188-b0c1a7af (29.22s) |

## Fixed-step follow-up, 15 December 2026

**The fixed course repeated.** Across three runs per preset the largest p95 spread was 0.76 ms. All 12 laps passed the full-population and tick-count checks. The four combinations of preset and lap each reproduced their signature, end counts, distance, visible mean, primitives and draws. This is a new baseline on 5770d9d5 with instrumentation. The earlier wall-clock results cannot establish a frame-level win or regression.

**Opus decision.** Prioritize Crowd and Effects over a physics-server change. On Late lap 2 a tick frame costs an extra 9.27 ms on average. Physics callbacks excluding the native step account for 7.46 ms. The native call accounts for 0.54 ms. The window containing both server steps is just 0.06 ms. Separately, the slowest 1% spend more time between idle processing and pre-draw than in physics callbacks. Investigate both before moving work across frames.

### How to reproduce it

From this worktree use `pwsh -NoProfile -File docs/work/gods/perf/perf_run.ps1 pack` after code changes. Then alternate `laps_street_fixed` and `laps_late_fixed` with that same command in place of `pack`. The presets retain seed 43, pinned streaming, the rendered release build, 45 m view and 1920×1080. The ordinary wall-clock presets are still available. Keep these two series separate. Fixed laps continually replace losses and measure wall time for a set amount of simulation. They are a heavier workload than the old half-second top-ups, especially on Late lap 2.

- `docs/work/gods/perf/perf_run.ps1` adds the presets and selects the newest export by its run directory. Copied executables inherit the template timestamp. The script was untracked at the start of this follow-up and needs adding to the commit.
- `tests/run_tests.ps1` keeps the existing 30 FPS film default for `-FixedFps`. Only these presets request `-FixedFps -FixedFpsRate 144` with `--fixed-laps`. No new runner route or game code.
- `tests/rites_flow.gd` schedules warm-up, replenishment, turning and Surge against frame count. Both presets settled in 360 frames. Late grants the existing 20 Perks and waits its usual 120 physics ticks. The measurement starts on a post-draw boundary. Each lap is 1,440 frames, 360 per direction, with exactly 600 physics ticks. The original 1.1 s on / 1.7 s cycle for Surge is sampled on the fixed clock. Times, fps and percentiles still use actual microseconds between post-draw signals, including the driver. Never use simulated delta as the frame measurement.
- Every input frame starts with 440 Crowd members and the kit's follower cap (100 or 660). Live losses, movement, births and doors still run. The first attempt (080926) showed that filling to the cap alone failed the population assertion. People can return above the cap. The driver tracks its own injected extras by node and recruitment seed, yielding places only from unattached, uninfected extras. The end counts are sampled after the last frame's events, before refilling. The rolling signature covers every frame's tick presence, Lead position, pre-refill counts, death toll and Crowd RNG state. This checks the course and encounters. It is not a full state comparison.
- All six runs use pack `20261215-081147-41744-ab478bc1`. Its editor log again reported the Windows root certificate store error, so the pack check itself is marked FAIL. The staged executable, PCK and DLL ran successfully. I used the temporary Git CA override during the runs and restored the previous configuration. The headless Town route passed 28 checks in `20261215-080730-26012-12d9461b` before the population correction. Final headless `run_checks` passed 138 checks in `20261215-082304-43392-8740fe01` (102.88 s including lock). No film or visible runs. No new art or gameplay changes.

### Six packed runs at 1920×1080

Frame p95/p99 in real ms. Runner elapsed includes lock wait. Each run has two laps, in order. IDs are under `builds/test-runs`, with raw measurements in `endless/godot.log`.

| Run | ID | Elapsed | Lap 1 | Lap 2 |
| --- | ---: | ---: | ---: | ---: |
| Street 1 | `20261215-081356-43016-6aaca975` | 130.33s | 10.04/17.74 | 10.59/18.91 |
| Late 1 | `20261215-081609-45436-e2dc6b96` | 89.22s | 14.78/19.06 | 19.98/23.82 |
| Street 2 | `20261215-081741-46360-301dc5d9` | 86.45s | 9.38/17.03 | 10.26/19.49 |
| Late 2 | `20261215-081910-22896-086e20c2` | 93.56s | 15.34/19.36 | 20.34/25.24 |
| Street 3 | `20261215-082045-34020-e6e1616b` | 79.53s | 9.48/16.49 | 10.45/18.08 |
| Late 3 | `20261215-082207-8488-4a71d9e5` | 56.22s | 15.41/19.35 | 20.74/24.40 |

Median of the three run percentiles and spread (max minus min) in ms, kept separate by lap.

| Preset and lap | p95 median | p95 spread | p99 median | p99 spread |
| --- | ---: | ---: | ---: | ---: |
| Street 1 | 9.48 | 0.66 | 17.03 | 1.25 |
| Street 2 | 10.45 | 0.33 | 18.91 | 1.41 |
| Late 1 | 15.34 | 0.63 | 19.35 | 0.30 |
| Late 2 | 20.34 | 0.76 | 24.40 | 1.42 |

Population after the last frame, before any top-up. A single value means all runs agreed.

| Preset and lap | Crowd | Followers | Metres | Visible mean | Withdrawn | Signature | Primitives | Draws |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Street 1 | 440 | 100 | 49.2 | 394.3 | 12 | 2577598181 | 1192480 | 1523 |
| Street 2 | 440 | 100 | 47.5 | 314.6 | 0 | 2763012653 | 1211383 | 1663 |
| Late 1 | 437 | 659 | 45.9 | 348.9 | 6 | 2154779250 | 2728768 | 2076 |
| Late 2 | 440 | 660 | 43.2 | 417.2 | 5 | 2938553636 | 2702013 | 2216 |

### Timing boundaries and limits

The new `LAP_PHASE` rows partition the same frames, with additive means. `LAP_COST` retains medians and p95s. Do not subtract independent percentiles or sum the subsystem tails. The old `phys_engine` monitor includes script time and can still carry a startup reading.

- **Callbacks** run from `SceneTree.physics_frame` to a final high-priority-number physics node, less the separately timed native call. This covers the physics callback path, including engine dispatch, native helpers such as StreetWalk, immediate movement queries and signals invoked by scripts. It does not isolate GDScript interpreter time. `native` is the per-tick change in the Colony's existing `native_step_total_us`, covering `step_colony` plus its MultiMesh upload. The old `sim` column includes all of this plus snapshots, event handling and other Colony work.
- **Flush** runs from the last node through scene-tree cleanup, timers, transforms and navigation to a physics timer's deferred signal. **Server window** runs from that signal to `process_frame`. This is a wall-time upper bound on the two server steps together, including end-sync, the following queue flush, input and the transition to idle. The timer is emitted after the first scene-tree queue flush and delivered on the following flush just before the server steps. See Godot 4.6.3 [SceneTree processing](https://github.com/godotengine/godot/blob/4.6.3-stable/scene/main/scene_tree.cpp#L586-L657) and [main loop order](https://github.com/godotengine/godot/blob/4.6.3-stable/main/main.cpp#L4510-L4617). A release build does not expose a timer for just the internal 3D step here.
- **Other frame difference** includes driver work, front of frame (including pre-tick server sync and query delivery), idle processing to pre-draw including any render sync wait, and wall time through post-draw. Some accrue on both frame types. The draw interval is not a GPU execution timer. `arms`, `stream` and `bodies` are per-render-frame work sampled on tick frames and excluded from the callbacks breakdown.

### What a tick costs

Mean ms across all three runs. Each row represents 1,800 tick frames and 2,520 idle frames. The last five columns add to the tick minus idle difference within rounding.

| Preset and lap | Tick | Idle | Difference | Callbacks less native | Native step | Flush | Server window | Other frame difference |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Street 1 | 7.28 | 3.79 | 3.50 | 2.86 | 0.09 | 0.08 | 0.06 | 0.41 |
| Street 2 | 8.26 | 4.47 | 3.79 | 3.38 | 0.10 | 0.09 | 0.08 | 0.15 |
| Late 1 | 11.82 | 5.12 | 6.71 | 5.56 | 0.50 | 0.08 | 0.05 | 0.52 |
| Late 2 | 15.89 | 6.62 | 9.27 | 7.46 | 0.54 | 0.08 | 0.06 | 1.13 |

Inside callbacks, mean ms per tick. The target snapshot is already in Colony. Colony excludes the native step. The remainder includes other nodes, engine callbacks and dispatch.

| Preset and lap | Crowd | Colony | Of which targets | Effects | Breeds | Motes | Prey | Residents | Remainder |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Street 1 | 1.42 | 0.44 | 0.32 | 0.01 | 0.01 | 0.02 | 0.32 | 0.29 | 0.35 |
| Street 2 | 1.57 | 0.54 | 0.39 | 0.01 | 0.01 | 0.04 | 0.29 | 0.52 | 0.40 |
| Late 1 | 2.42 | 0.95 | 0.32 | 0.74 | 0.09 | 0.29 | 0.22 | 0.31 | 0.54 |
| Late 2 | 2.81 | 1.04 | 0.37 | 1.95 | 0.22 | 0.29 | 0.21 | 0.29 | 0.64 |

### Where the worst frames spend their time

Means of frames at or above each run’s own percentile in real ms. The numerator counts frames with ticks. Front-of-frame, driver and flush columns are omitted here and visible in the logs.

| Preset, lap, tail | Tick frames | Frame | Callbacks less native | Native step | Server window | Process to pre-draw | Draw |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Street 1 p95 | 171/219 | 13.78 | 3.02 | 0.08 | 0.05 | 7.13 | 3.07 |
| Street 1 p99 | 17/48 | 22.16 | 1.08 | 0.03 | 0.02 | 17.46 | 2.99 |
| Street 2 p95 | 165/219 | 14.55 | 3.36 | 0.08 | 0.06 | 7.27 | 3.42 |
| Street 2 p99 | 12/48 | 23.18 | 0.66 | 0.02 | 0.02 | 19.09 | 3.15 |
| Late 1 p95 | 187/219 | 18.26 | 6.71 | 0.45 | 0.05 | 6.66 | 3.94 |
| Late 1 p99 | 31/48 | 23.93 | 3.92 | 0.33 | 0.04 | 14.97 | 4.01 |
| Late 2 p95 | 172/219 | 23.65 | 7.64 | 0.43 | 0.05 | 10.66 | 4.50 |
| Late 2 p99 | 38/48 | 30.89 | 6.74 | 0.42 | 0.06 | 18.74 | 4.60 |

Variation in phase means across runs, max minus min in ms. The last three columns use the 5% tail, which can include different frame numbers.

| Preset and lap | Tick callbacks | Tick native | Tick servers | Tick process | Tick draw | Tail callbacks | Tail process | Tail draw |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Street 1 | 0.16 | 0.01 | 0.00 | 0.08 | 0.16 | 0.16 | 0.31 | 0.37 |
| Street 2 | 0.13 | 0.00 | 0.00 | 0.08 | 0.17 | 0.11 | 0.29 | 0.11 |
| Late 1 | 0.14 | 0.00 | 0.00 | 0.07 | 0.10 | 0.23 | 0.12 | 0.16 |
| Late 2 | 0.30 | 0.01 | 0.00 | 0.12 | 0.20 | 0.79 | 0.49 | 0.23 |

**Reading the gaps.** On Late, the callback path excluding the native step accounts for about 83% and 80% of the tick premium. Crowd and Effects alone total 3.16 and 4.76 ms. Effects rises by 1.21 ms between laps as the encounter changes. The native call is only part of Colony's 1.45 and 1.57 ms. Even perfect overlap of that entire call would save at most 0.50 and 0.54 ms of mean tick-frame time before worker overhead.

On Late laps 1 and 2, the pre-callback front of frame was approximately 0.02 ms shorter on both tick-frame samples. That comparison includes other work and cannot isolate sync. The process-to-pre-draw interval rose by 0.01 and 0.52 ms, and the draw interval by 0.57 and 0.73 ms. Driver and bookkeeping were 0.05 and 0.10 ms shorter. These differences explain the remaining frame gap within rounding.

**The tails differ.** Across Late laps, 359/438 frames at or above p95 and 69/96 at or above p99 had a tick. Street had only 29/96 tick frames at or above p99. In the Late p99 tail, process-to-pre-draw alone averaged 14.97 and 18.74 ms. That interval can include worker waits and render synchronization. More precise probes are needed before attributing it to a particular script. The matching workloads still show real execution-time variation, especially in the tail. For instance, Late lap 2 p95 rose from 19.98 to 20.74 ms while mean tick callback and draw costs rose by 0.30 and 0.20 ms. The experiment does not identify a hardware or OS cause.

### What can safely move

**Keep the authoritative tick together.** No whole measured gameplay callback is safe to shift to the next rendered frame. At 144 FPS there is a gap after a physics tick, but render-frame attacks and effects read the results before the next tick. At ordinary frame rates a frame can even contain several ticks. Each result has to be ready for its first reader.

| Work | Earliest safe choice | Why |
| --- | --- | --- |
| Godot physics servers | Leave in engine order | Their step window is tiny. CharacterBody movement queries charge the calling callbacks. Deferring the server would not remove that work. |
| ColonySim | Worker only with exclusive ownership of an input snapshot and mutable sim state, joined before any reader | `ColonySim::step` currently computes the step and uploads MultiMeshes. Isolate plain `step_colony`, publish on the main thread and apply bites, deaths, births and meals in original order. Do not let Crowd, motes or arms read the previous rat hash. The full native column is a ceiling before upload, synchronization and job cost. There is no demonstrated full frame of independent work here. |
| Crowd and Prey | Prepare detached pose data, visibility and transforms on workers for the same draw | `walk.advance` calls back into decisions, room handling and drawing. Keep contact decisions, damage, movement, doors, strike timing and corpse availability on the original tick. Snapshot the results before parallel packing. No worker should walk live nodes or call the scene's common RNG. |
| Effects, Breeds and motes | Consider batched, read-only candidate queries or instance preparation, with a same-tick join before ordered application | `_tick_areas` consumes a budget and pulse hits can immediately change later targets. Keep the original iteration order, dice and hit callbacks. Mote collection credits Blight during the tick. Its `_upload` and cosmetic flight transforms are separable from crediting, but the result must be ready for the same draw to preserve appearance. |
| Work on the following frame or overlapping rendering | Prepare data for a later deadline, such as next-pose lookup tables, spare buffers or already-scheduled spatial field work | Use immutable inputs and invalidate on revision. Keep a deterministic join or synchronous fallback at the consumer. Crowd paths already run as a worker with that pattern. Work whose output is due this draw cannot overlap that draw unchanged. |

**Recommendation.** Instrument Crowd decisions versus pose submission and Effects area enumeration versus synchronous damage first. Also split the idle process window into streaming, arms indexing, damage and render synchronization for the long frames. These are measurements to make before a scheduling change. No scheduling change is in this worktree.
