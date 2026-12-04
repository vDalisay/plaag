# PACE · Endless playtest 4

The 1080p late street now runs at about 120-130 FPS with a p95 frame time of about 14 ms on the natural route, and at about 175-180 FPS with a p95 of 10-11 ms on the packed route. The target was 90 FPS and 16 ms. The look, the numbers of people and rats and the Colony's results are unchanged. The [frame table](frames.md) has every run.

## Method

`walk.gd` (in this folder) puts a Round of seed 43 at minute 5, 12 or 20 with 999 followers. It then walks the Lead Rat round a square for 20 seconds. The natural route (`n`) keeps the street's own Bands and live Rites. The packed route (`p`) holds 384 Crowd in view and pauses Rites. `measure.ps1 -Label X -Cases n20,p20,...` runs the walk on the hidden desktop through `tests/run_tests.ps1`, holding both slots. It appends one row per case to `measurements.jsonl` and records the CPU time every other process used.

Each row contains:

- **fps, mean, p95, p99, worst.** These are frame times over the walk.
- **physics.** This is the whole physics step per tick.
- **idle.** This is `_process` per frame.
- **render and gpu.** These are the viewport's measured render CPU and GPU time.
- **crowd.** This is the Crowd's own step.
- **sections.** These are per-node physics and idle splits for crowd, prey, rites, wide_street, colony, effects and HUD.
- **frames_by_ticks.** This holds frames grouped by how many physics ticks they carried.
- **worst_ticks.** This is the section split of the worst 5% of ticks.
- **The Colony digest and the ordered-target check.** These are evidence that the Colony did the same thing.

A walk also saves its last frame as `<case>.jpg`.

The before build was a separate copy of the merge base ab484a4. It ran interleaved with this branch: before, after, before, after, before. A difference is claimed only when it held in every pair. Three art lanes were using the other slot between runs. Other processes used 0.6-2.6 CPU seconds per 20-second walk. The seed-43 Colony digest (`6080810772…ac60da`) and the ordered-target match were identical in every row.

For method timings, a local helper wrapped about 150 named GDScript methods in timers for one run and then restored them. That helper is not in the repository. It showed the frame as F + ticks × P, where F is the per-frame cost and P is the per-tick cost. At 100+ FPS, a frame carries either 0 or 1 physics ticks, and the one-tick frames make up the p95. Before this work, a one-tick frame averaged 12.6 ms. The street's building work (chunk stages, residents, reinforcements, batch joins and indexing) put up to 7 ms on top of a tick.

## What changed

Largest first:

1. **The Crowd's per-person step is native.** `StreetWalk.advance` in `native/src/street_walk.cpp` moves, separates, decides and draws each Crowd person in one pass. The per-person state lives in `StreetWalker`, and `crowd_person.gd` now only declares it. GDScript is called back only for rare state changes, through `crowd_minds.gd act/unwall/stuck/give_way`. Dice and per-person order are preserved, and the Colony digest matches. The Crowd's step went from 2.6-2.9 ms per tick to 1.8-2.1 ms on the natural route.
2. **Particles, area marks and street copies run natively, with one buffer upload per frame.**
   - `InkMotes` (`ink_motes.cpp`) is the base of `vfx_particles.gd` and flushes in `frame_pre_draw`.
   - `AreaSheet` (`area_sheet.cpp`) ages, culls and uploads `vfx_areas.gd`'s marks.
   - `StreetCopies` (`street_copies.cpp`) draws the house parts that `wide_street.gd` batches.

   All three use `MultiMesh.set_buffer`, skip the upload when nothing changed, and set custom AABBs. Their pixels are unchanged. Together they cut idle from 2.1-2.9 ms to 1.4 ms per frame.
3. **Building waits for frames without a physics step.** `chunk_round.gd _is_light` lets the street build only in frames with no tick. When the frame rate is above 1.2 × the tick rate, a ticked frame is held back at most two frames running. Chunk stages, retiring old chunks, re-indexing, Endless reinforcements (`round.gd`) and wide-street batch joins all follow this rule. A frame with no step may also build a third chunk stage within twice the second-stage budget. At or below 72 FPS (including 60 Hz vsync) nothing changes. In the same pass, `wide_street._collect` no longer registers a whole chunk's parts at once. It queues each house and piece, and `_join` registers them with a time budget. A part draws itself until it joins its batch. This removed the 13 ms chunk-load spike.
4. **`vfx_recipes.gd` caches `full` and `ground`** instead of making a dynamic call per effect.

Both Windows DLLs in `bin/` were rebuilt. This worktree's `native/godot-cpp` was built with a reduced build profile, so plain `native/build.ps1` failed to link here. The main checkout's full godot-cpp links with plain `native/build.ps1`. If the link fails on a reduced godot-cpp, add a `build_profile` whose enabled classes include MultiMesh, MeshInstance3D, MultiMeshInstance3D, Node3D, OS, RefCounted, WorkerThreadPool, XMLParser, FileAccess and Image. The stray `native/SConstruct.pace` was removed.

## Before and after (mean of the repeats: before M1/M3/M5 at Bands 20 and 12, M1/M3 elsewhere; after M2/M4)

| Route | Minute | Before FPS | After FPS | Before p95 | After p95 | Before p99 | After p99 | Before worst | After worst |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Bands | 20 | 91.6 | 127.2 | 18.8 | 14.1 | 23.8 | 18.7 | 36.9 | 28.6 |
| Bands | 12 | 81.2 | 121.4 | 20.6 | 14.1 | 26.9 | 18.2 | 36.9 | 26.1 |
| Bands | 5 | 121.2 | 135.1 | 13.9 | 12.5 | 18.5 | 16.7 | 30.3 | 22.7 |
| Packed | 20 | 141.1 | 178.9 | 13.3 | 10.5 | 18.2 | 14.0 | 26.1 | 19.6 |
| Packed | 12 | 127.0 | 168.7 | 14.4 | 11.0 | 18.6 | 14.4 | 27.4 | 21.7 |
| Packed | 5 | 156.9 | 177.8 | 11.8 | 10.0 | 15.3 | 13.2 | 25.8 | 23.2 |

At minute 20, the sections on the natural route moved as follows:

| Section | Before | After |
|---|---|---|
| Physics per tick | 6.0-6.2 ms | 5.1-5.5 ms |
| Crowd | 2.6-2.8 ms | 2.0-2.1 ms |
| Colony | 1.8 ms | 1.6-1.7 ms |
| Idle per frame | 2.1-2.6 ms | 1.4 ms |
| Render CPU | 2.1 ms | 1.9-2.0 ms |
| GPU | 2.9-3.1 ms | 2.4 ms |

`--endless-check --seed=57` reports 41 checks and 0 failed. `run_checks` passes. A rendered 3-minute bot run (`--endless-probe --god --seed=43 --start-at=900 --limit=1080 --film-every=20`) on both builds showed the same figures, plates, marks, residents, houses and paving. So do the [wide walk frames](walk-before-after.jpg).

## What still costs

At minute 20 on the natural route, the remaining time per tick is:

| Cost | Time per tick |
|---|---|
| The Crowd | about 2.0 ms. GDScript `act` callbacks are 0.8 ms of this, `_charge` 0.5 ms and `_clear_of_fire` 0.2 ms. |
| The Colony | 1.6 ms: native step 0.74 ms, target snapshot 0.38 ms, and events and their bite effects 0.44 ms. `Vfx.burst` runs about 11 times a tick. |
| Residents | about 1.3 ms for about 105 `Townsperson._physics_process` calls. `_act`/`_wander` is 0.7 ms, `_walk`/move_and_slide 0.3 ms and `_animate` 0.25 ms. |

Per frame:

- Render CPU is about 2 ms for about 2,100 draws.
- Overlay drawing (`world_overlay._draw_crowd` with `crowd.bitten_near`) costs about 1 ms at 24 Hz.
- `street_arms._process` costs 0.3 ms.

The remaining spikes come from:

- **The first draw of the movement mark in `chain_marks._draw`.** It costs about 14 ms once and is rasterised on demand.
- **Occasional heavy ticks:**
  - `siege_engine.step`: up to 6 ms
  - `rites._elites`: up to 4 ms
  - `crowd._step_flung` and `bodies.lay`: about 2 ms
- **Resident creation.** It costs about 1.5 ms each, of which `CharacterModel._privatize` duplicating ShaderMaterials is 1.2 ms. It now happens in frames without a step.

Next candidates are `_charge` and `_clear_of_fire` into `StreetWalk`, a cached private-material copy in `CharacterModel`, and `bitten_near` and its sort in native code.

## Risks

- **Building delay at 75-100 FPS.** Building can now wait up to two frames for a frame without a step. The added third stage keeps the street's build rate at or above its old rate in the measured walks: the same metres and the same people counts. A very fast Lead Rat at 75-90 FPS could still see a street finish a few frames later than before.
- **Merge conflicts.** `vfx_areas.gd` and `vfx_particles.gd` are now thin wrappers over native classes. A lane that changes how area marks or particles are cut must edit `area_sheet.cpp` or `ink_motes.cpp` and rebuild. Their GDScript interfaces stayed the same. `crowd_person.gd`'s fields moved into `StreetWalker`, so a new per-person field needs a `WALKER_FIELDS` entry in `street_walk.h`.
- **Unmeasured hardware.** The measurements come from one machine (RTX 3070) that was also running art-lane checks. No numbers were taken at 2560 × 1080 or on slower CPUs.
