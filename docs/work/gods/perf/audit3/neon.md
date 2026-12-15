# Plaag Performance Audit 3 — `neon`

- **Worktree / Commit:** `gods-audit3` frozen at `443094fb` (Godot `4.6.3.stable`, Vulkan Forward+, NVIDIA GeForce RTX 3070, `thread_model=1`)
- **Targets:**
  - **Round target (≥ 50% off audit2 `20.30 / 24.43 ms`):** late lap 2 **≤ 10.15 ms p95 / ≤ 12.20 ms p99** at 1920×1080
  - **Standing target (whole game):** **≤ 8.00 ms p95 / ≤ 11.00 ms p99** at 1920×1080
- **Scope:** Read-only measurement and code audit. Zero tracked files edited.

---

## 1. Baseline

### Release Pack
- **Run ID:** `20261215-143156-35832-e9249d21` (`PASS release_pack 26.77s`, `Plaag.exe` + `Plaag.pck` built cleanly without error)
- **Log:** `builds/test-runs/20261215-143156-35832-e9249d21/release_pack/godot.log`

### Alternating Fixed-Lap Release Baseline (`144 fps` fixed, `1440` frames, `600` ticks, `1920×1080`)

| Preset / Run | Run ID | Log Path | Lap | p95 (ms) | p99 (ms) | render med/p95 | gpu med/p95 | draws | primitives | build_ms | Signature |
|---|---|---|---|---:|---:|---|---|---:|---:|---:|---|
| `laps_street_fixed` S1 | `20261215-143233-39952-65f10076` | `builds/test-runs/20261215-143233-39952-65f10076/endless/godot.log` | 1 | 10.58 | 13.07 | 1.55 / 2.65 | 1.99 / 3.36 | 1515 | 1,159,172 | 6196 | `2577598181` |
| `laps_street_fixed` S1 | `20261215-143233-39952-65f10076` | `builds/test-runs/20261215-143233-39952-65f10076/endless/godot.log` | 2 | 10.94 | 13.08 | 1.78 / 2.87 | 2.05 / 3.33 | 1656 | 1,178,783 | — | `2763012653` |
| `laps_street_fixed` S2 | `20261215-143512-23728-f4f65831` | `builds/test-runs/20261215-143512-23728-f4f65831/endless/godot.log` | 1 | 10.40 | 13.72 | 1.35 / 2.91 | 1.96 / 3.62 | 1515 | 1,159,172 | 5625 | `2577598181` |
| `laps_street_fixed` S2 | `20261215-143512-23728-f4f65831` | `builds/test-runs/20261215-143512-23728-f4f65831/endless/godot.log` | 2 | 11.44 | 14.54 | 1.65 / 3.44 | 2.04 / 3.33 | 1656 | 1,178,783 | — | `2763012653` |
| `laps_street_fixed` S3 | `20261215-143842-49352-bc9e8d9f` | `builds/test-runs/20261215-143842-49352-bc9e8d9f/endless/godot.log` | 1 | 9.94 | 12.46 | 1.45 / 2.41 | 1.97 / 3.65 | 1515 | 1,159,172 | 5924 | `2577598181` |
| `laps_street_fixed` S3 | `20261215-143842-49352-bc9e8d9f` | `builds/test-runs/20261215-143842-49352-bc9e8d9f/endless/godot.log` | 2 | 11.54 | 14.48 | 1.75 / 3.11 | 2.04 / 3.83 | 1656 | 1,178,783 | — | `2763012653` |
| `laps_late_fixed` L1 | `20261215-143332-46128-760b6c26` | `builds/test-runs/20261215-143332-46128-760b6c26/endless/godot.log` | 1 | 15.57 | 20.19 | 1.98 / 3.78 | 3.28 / 5.29 | 2067 | 2,480,694 | 5786 | `2154779250` |
| `laps_late_fixed` L1 | `20261215-143332-46128-760b6c26` | `builds/test-runs/20261215-143332-46128-760b6c26/endless/godot.log` | 2 | 17.34 | 20.02 | 2.41 / 3.66 | 3.58 / 5.36 | 2187 | 2,455,281 | — | `2938553636` |
| `laps_late_fixed` L2 | `20261215-143635-39176-24da3b1a` | `builds/test-runs/20261215-143635-39176-24da3b1a/endless/godot.log` | 1 | 16.34 | 21.55 | 2.28 / 4.06 | 3.26 / 5.40 | 2067 | 2,480,694 | 5958 | `2154779250` |
| `laps_late_fixed` L2 | `20261215-143635-39176-24da3b1a` | `builds/test-runs/20261215-143635-39176-24da3b1a/endless/godot.log` | 2 | 19.03 | 22.80 | 2.67 / 4.15 | 3.66 / 5.83 | 2187 | 2,455,281 | — | `2938553636` |
| `laps_late_fixed` L3 | `20261215-144007-42516-54807549` | `builds/test-runs/20261215-144007-42516-54807549/endless/godot.log` | 1 | 17.54 | 20.43 | 2.43 / 4.33 | 3.38 / 5.57 | 2067 | 2,480,694 | 5790 | `2154779250` |
| `laps_late_fixed` L3 | `20261215-144007-42516-54807549` | `builds/test-runs/20261215-144007-42516-54807549/endless/godot.log` | 2 | 18.75 | 22.01 | 2.74 / 4.50 | 3.68 / 5.95 | 2187 | 2,455,281 | — | `2938553636` |

### Summary Medians, Spread, and Contention Note

| Lap | Measured Median p95 (spread) | Measured Median p99 (spread) | Quiet-Machine Reference (`brief.md`) | Determinism (`missed` / `failed` / `signature`) |
|---|---:|---:|---:|---|
| Street L1 | **10.40 ms** (0.64) | **13.07 ms** (1.26) | 7.48 / 9.36 ms | 3/3 exact (`2577598181`), `missed=0`, `failed=0` |
| Street L2 | **11.44 ms** (0.60) | **14.48 ms** (1.46) | 8.38 / 9.63 ms | 3/3 exact (`2763012653`), `missed=0`, `failed=0` |
| Late L1 | **16.34 ms** (1.97) | **20.43 ms** (1.36) | 11.87 / 14.72 ms | 3/3 exact (`2154779250`), `missed=0`, `failed=0` |
| Late L2 | **18.75 ms** (1.69) | **22.01 ms** (2.78) | **15.30 / 17.61 ms** | 3/3 exact (`2938553636`), `missed=0`, `failed=0` |

- **Determinism:** 12 / 12 lap signatures matched the brief's reference values identically (`2577598181`, `2763012653`, `2154779250`, `2938553636`), with `missed=0`, `failed=0`, `draws` and `primitives` invariant across all 3 repeats, and `LAP_PIPELINES draw=0` mid-lap in every run.
- **Host contention during measurement:** All 6 alternating runs executed while other workloads on this host were active, inflating GPU p95 (`3.33–3.83 ms` Street vs `~2.3 ms` quiet; `5.36–5.95 ms` Late L2 vs `3.89 ms` quiet) and `draw` / CPU phases by `+2.2 to +3.5 ms` compared to the brief's quiet-machine medians (`15.30 / 17.61 ms` Late L2). **L1** (`17.34 / 20.02 ms`, `draw` p95 `4.82 ms`) was the least-contended run. All savings projections in Section 3 are therefore anchored conservatively to the **quiet-machine Late Lap 2 baseline (`15.30 / 17.61 ms`)** while citing our exact measured phase proportions from L1–L3.

---

## 2. Where the Frame Goes (Late Lap 2)

Every number below is taken from Late Lap 2 (`followers=660`, `crowd=440`, `visible_mean=417.2`, `draws=2187`, `primitives=2,455,281`, `600` tick frames and `840` non-tick frames out of `1440`).

### 2.1 Tick vs Non-Tick, and p95 / p99 Conditional Phase Breakdown

**100% of p95 frames (`73/73`) and 100% of p99 frames (`16/16`) across all 3 runs (L1, L2, L3) are tick frames.** Non-tick (`idle`) frames average `6.50–7.45 ms` (quiet `~5.8 ms`) and never cross the p95 threshold on Late Lap 2.

| Group (`LAP_PHASE`, ms) | Frames (Ticks) | Total (L1 / L2 / L3) | `callbacks` | `native` | `flush` + `servers` | `process` (`nodes` / `deferred` / `del_sync`) | `draw` | `driver` + `front` |
|---|---:|---:|---:|---:|---:|---|---:|---:|
| **Non-tick (`idle`)** | 840 (0) | 6.50 / 7.18 / 7.45 | 0.00 | 0.00 | 0.00 | 2.35 / 2.57 / 2.64 *(1.69 / 0.55 / 0.11 in L1)* | 3.69 / 4.13 / 4.31 | 0.45 / 0.49 / 0.50 |
| **Tick (`tick`)** | 600 (600) | 14.14 / 15.23 / 15.47 | 5.77 / 6.14 / 6.14 | 0.31 / 0.31 / 0.31 | 0.15 / 0.17 / 0.17 | 3.20 / 3.45 / 3.48 *(2.17 / 0.90 / 0.13 in L1)* | 4.39 / 4.81 / 5.01 | 0.32 / 0.35 / 0.37 |
| **Worst 5% (`p95`)** | 73 (73) | 19.12 / 21.34 / 21.00 | **7.98 / 8.45 / 8.50** | 0.33 / 0.32 / 0.32 | 0.19 / 0.22 / 0.21 | **5.44 / 6.24 / 5.54** *(4.34 / 0.89 / 0.21 in L1)* | **4.82 / 5.70 / 6.03** | 0.36 / 0.40 / 0.40 |
| **Worst 1% (`p99`)** | 16 (16) | 21.97 / 24.32 / 24.18 | **9.77 / 9.43 / 9.92** | 0.35 / 0.30 / 0.33 | 0.24 / 0.22 / 0.28 | **6.02 / 7.47 / 6.89** *(4.88 / 0.93 / 0.21 in L1)* | **5.23 / 6.47 / 6.40** | 0.36 / 0.44 / 0.38 |

*Quiet-machine L2 reference (from `lane_a6_handover` / A8 baseline `15.18 / 17.79 ms` at `443094fb`):* `callbacks + native` ≈ **7.1 ms p95 / 8.6 ms p99**, `process` ≈ **5.2 ms p95 / 5.7 ms p99**, `draw` ≈ **4.1 ms p95 / 4.3 ms p99**.

**Key architectural insight:** On p95/p99 frames, three distinct blocks stack synchronously on the main thread:
1. **`callbacks + native` (~44% of p99):** `_physics_process()` across `Effects`, `Crowd`, `Colony`, `LeadRat`, `Rites`, etc.
2. **`process` (~28% of p99):** `_process()` nodes (`StreetArms` body strikes = 45–50% of `process`!) + `proc_deferred` (2D redraws & deferred registrations) + `delete_sync`.
3. **`draw` (~24% of p99):** `frame_pre_draw -> frame_post_draw` main-thread render submission + render-thread/GPU back-pressure (`2,187` draw calls, `2.455M` primitives).

Because `idle` frames are already 6–7 ms, **nothing that only shrinks `idle` frames without shrinking tick frames moves p95 or p99**; conversely, anything inside `draw`, `process`, or `callbacks` that executes on tick frames moves p95 and p99 directly.

### 2.2 Main Thread vs Worker Threads vs GPU

- **Main thread (`callbacks` + `native` + `process` + `draw` submission):** Owns **~95%+ of the critical path**. Even with `thread_model=1` (separate render thread), `LAP_PHASE.draw` (`4.82–6.03 ms` p95) exceeds `render_cpu` (`3.66–4.50 ms` p95) and approaches `gpu_p95` (`5.36–5.95 ms`, quiet `3.89 ms`), showing `draw` on the main thread pays both scene-sync/cull/pre-draw callbacks (`Vfx._flush` on `RenderingServer.frame_pre_draw`) and swapchain/render-thread wait when submission or GPU time runs long.
- **Worker threads:** Severely underused.
  - `ColonySim` runs `prepare_colony` on 1 `WorkerThreadPool` task (`worker_us = 0.32–0.34 ms` on p95/p99), with only `wait_us = 0.036–0.098 ms` wait before `finish_colony` (`finish_us = 0.29–0.34 ms` single-threaded on main).
  - `PoseSheet` (`cut_figures.gd`) and `Emblems` (`print_budget.gd`) workers are essentially idle during Late Lap 2 (`foundry = 0.004 ms`, `printing = 0.009 ms`), except when bypassed synchronously (see Section 2.3 and Section 5).
- **GPU (`RTX 3070`, 1920×1080):** Quiet median/p95 ≈ `3.3 / 3.9 ms` (`3.58–3.68 / 5.36–5.95 ms` under host load). Not the primary bottleneck on an RTX 3070, **but** `2,187` draw calls and `2.455M` primitives drive **both** `render_cpu` (`2.4–4.5 ms`) and main-thread `LAP_PHASE.draw` (`4.1–6.5 ms`) and will bottleneck mid-tier GPUs.

### 2.3 Script vs Native C++ vs Engine (Inside Each Phase on Late Lap 2)

#### A. Inside `callbacks` (`5.77–6.14 ms` tick mean; `7.98–8.50 ms` p95; `9.43–9.92 ms` p99)
Using L1–L3 `LAP_PHASE components` (tick mean) and `LAP_COUNTERS` (p95 / p99 mean):

| Subsystem | Tick Mean (L1) | p95 Mean (L1–L3) | p99 Mean (L1–L3) | Peak (L1–L3) | Script vs Native / Notes |
|---|---:|---:|---:|---:|---|
| `effects` (`pulse_us` + `breeds`) | 1.59 ms | **2.31–2.50 ms** | **2.65–2.81 ms** | **5.32–6.15 ms** | **Script↔Native boundary!** `213–241` `pulse_hits` p95/p99 (`542` peak). C++ `StreetStrikes::plague` does ~30 Godot `Variant` `get/set/call` crossings per hit back into GDScript `InfectionComponent`, `WorldOverlay`, `Crowd`, `RoundDirector`. |
| `crowd` (total) | 1.98 ms | *~3.7–4.3 ms* | *~4.0–4.6 ms* | *~6.0+ ms* | Breakdown below: |
| ├─ `cpp_walk_us` | 0.22 ms | 0.28–0.31 ms | 0.26–0.34 ms | 0.77–0.89 ms | Native C++ `StreetWalk::advance` (includes `draw_us` `0.07–0.12 ms` and `other_cb_us` `0.06–0.09 ms`). |
| ├─ `act_us` | 0.17 ms | 0.19–0.21 ms | 0.21–0.22 ms | 0.44–0.58 ms | Native C++ 10 Hz (`THINK=6`) decisions (`64–70` calls/tick). |
| ├─ `volleys_us` | 0.15 ms | 0.18–0.23 ms | 0.18–0.27 ms | 0.97–1.38 ms | GDScript ranged volley ticks. |
| ├─ `look_us` | 0.10 ms | 0.16–0.31 ms | 0.20–0.35 ms | **1.86–2.22 ms** | GDScript `Crowd._look()` (`crowd.gd:1418-1514`): 5 Hz (plus Surge toggle) scan of people/prey/houses/volleys. |
| ├─ `rest_us` (`bodies.lay` + `Gnaws`) | 0.33 ms | **0.62–0.77 ms** | **0.72–0.93 ms** | **1.55–1.76 ms** | GDScript `Crowd._rest()` (`15–19` corpses/frame p95/p99, `36` peak). Note: `fall_us` (`0.86–1.34 ms`) nests `rest_us` + `retire_us` (`0.11–0.17 ms`), and `death_us` (`1.61–2.48 ms`) nests `fall_us` + `payout_us` (`0.53–0.82 ms`) + `birth_us` (`0.02 ms`) across *both* `callbacks` and `StreetArms._process`! |
| ├─ Untimed `crowd` GDScript | ~1.01 ms | *~1.5–1.9 ms* | *~1.7–2.1 ms* | — | `_step_flung`, `_fill`/`recruit`, `figures.finish()` (24 Hz MultiMesh uploads at 45 m zoom), `_flash_struck()`, `minds.tick()`, `wide_street.draw_residents()`. |
| `sim` (`Colony`, total) | 1.24 ms | *~2.0–2.2 ms* | *~2.1–2.4 ms* | — | Breakdown below: |
| ├─ `targets` (`sample`) | 0.26 ms | 0.26–0.38 ms | — | — | Native C++ `TownTargets::sample`. |
| ├─ `bites_us` | 0.43 ms | **0.48–0.53 ms** | **0.50–0.58 ms** | **1.12–1.54 ms** | C++ `StreetStrikes::bite_host` -> GDScript `InfectionComponent` + death cascades. |
| ├─ `step_wall_us` (`finish`+`wait`) | 0.57 ms | 0.59–0.66 ms | 0.62–0.67 ms | 0.92–1.20 ms | Native C++ `ColonySim` (`finish_us=0.29–0.34 ms`, `wait_us=0.04–0.10 ms`). |
| ├─ Untimed `sim` GDScript | ~0.24 ms | *~0.35–0.45 ms* | — | — | `_send_houses()` (`scripts/game/colony.gd:569-582`) calling `h.living_occupants().size()` on all ~120–160 houses every 60 Hz tick, plus `_sync_motes`/`_push_colony`. |
| `residents` + `prey` + `motes` + `dot` | 0.71 ms | *~0.65–0.85 ms* | *~0.75–0.95 ms* | — | `residents=0.30–0.33`, `prey=0.23–0.24`, `dot_us=0.10–0.15` (`16–22` DoT ticks), `motes=0.05`. |
| **Untimed `callbacks` remainder** | **~0.50 ms** | **~0.7–1.1 ms** | **~1.5–2.2 ms** | **~10–12 ms!** | **Two hidden hotspots discovered in code:** (1) **`Rites.reserve()` -> `Sign.print_of()` (`rites.gd:254`, `rite_sign.gd:58-64`)** running synchronous ThorVG SVG rasterization inside `_physics_process()` — explains reproducible **Frame 647 (`callbacks=14.33 ms`, 0 arms hits, 5 deaths)** and **Frame 1281 (`callbacks=13.43–16.11 ms`, 0 deaths!)**; (2) **`LeadRat._update_miasma()` (`scripts/game/lead_rat.gd:382-404`)** scanning all ~500 `townsfolk` in GDScript every tick during Miasma sweeps. |

#### B. Inside `process` (`3.20–3.48 ms` tick mean; `5.44–6.24 ms` p95; `6.02–7.47 ms` p99)

| Subsystem | Tick Mean (L1) | p95 Mean (L1–L3) | p99 Mean (L1–L3) | Peak (L1–L3) | Script vs Native / Notes |
|---|---:|---:|---:|---:|---|
| **`arms_body` (`StreetArms._process`)** | 0.79 ms | **2.44–3.06 ms** | **2.62–3.51 ms** | **7.15–8.84 ms** | **`strike_us` is 94–95% of `arms_body`!** `11–14` hits p95/p99 (`26` hit cap reached on top frames). Runs in `_process()` (144 Hz), NOT `_physics_process()`! Each hit pays the same C++→GDScript `Variant` storm + synchronous death cascade (`death_calls=28–39`, `death_us=3.2–4.3 ms`). |
| **`proc_deferred`** | 0.90 ms | **0.89–1.11 ms** | **0.93–1.17 ms** | **3.38–3.98 ms** | Engine `SceneTree::_flush_deferred_calls` + CanvasItem `_draw()` queue: `overlay_draw` = `0.35–0.46 ms` p95/p99 (`0.78–0.91 ms` peak), `ink_flush` = `0.06–0.11 ms` (`0.46–0.60 ms` peak), plus **`0.45–0.65 ms` untimed** from `HudMarks`, `ChainMarks`, `Meter`, `Rites.marks`, `HudHealth` redraws and deferred death/payout callbacks (`RoundDirector._register_id.call_deferred`). |
| `stream` (`ChunkStream`) | 0.17 ms | 0.29–0.45 ms | 0.35–0.50 ms | 2.45–2.72 ms | GDScript chunk step (`chunk_furnish_*`, `chunk_house_*`, `chunk_scenery_*`). |
| `vfx` + `overlay` `_process` + `wide_draw` | 0.35 ms | 0.34–0.38 ms | 0.42–0.55 ms | 1.9 ms | `vfx=0.17–0.24`, `overlay=0.11–0.19`, `wide_draw=0.06–0.13`. |
| `proc_delete_sync` | 0.13 ms | 0.21–0.23 ms | 0.21–0.37 ms | 2.73–3.10 ms | Engine `queue_free()` synchronous tree/physics tear-down on chunk retire / projectile despawn. |
| Untimed `proc_nodes` | ~0.85 ms | ~0.7–1.0 ms | ~0.8–1.2 ms | — | Remaining GDScript `_process()` nodes (camera, HUD polling, `HudMarks`, `ChainMarks`, `Meter`, `LeadRat`, `Rites`, `Finds`, `VigilanceDirector`, `Bodies` sync). |

#### C. Inside `draw` (`4.39–5.01 ms` tick mean; `4.82–6.03 ms` p95; `5.23–6.47 ms` p99; quiet `4.08 / 4.26 ms`)

Cross-referencing our Late L2 metrics (`2,187` draws, `2,455,281` primitives vs Street L2 `1,656` draws, `1,178,783` primitives) with the `LAP_MESH` census in `lane_b2_handover.md` (same frozen commit `443094fb`):
- **Draw-call explosion in `category=other`:** `1,446` visible nodes / `1,748` surfaces / **`634` shadow casters** / `80` `next_pass` surfaces (out of `2,187` total draws and `831` total shadow casters!). Code inspection identifies the exact culprits:
  1. **`WideStreet.draw_residents()` (`scripts/modes/endless/wide_street.gd:75-77`):** When a resident dies (`_rest`), `CrowdFigures` stops drawing them and `WideStreet` **permanently un-hides their full rigged `Skeleton3D` MeshInstances** (6–8 shadow-casting parts per dead resident). On Late Lap 2 (high kill rate), this alone explains **~350–500 extra draw calls** vs Street Lap 2 (`2,187` vs `1,656`).
  2. **`Chunk` `"Batch"` scenery nodes (`scripts/modes/endless/chunk.gd:411`) skipped by `WideStreet._join()` (`wide_street.gd:142-145`):** `WideStreet` explicitly rejects any node whose name is `"Batch"` or whose parent is `"Batch"`, and `wide_street.gd:179` also skips any `MeshInstance3D` with `get_child_count() > 0`.
  3. **`FireProps` (`scripts/world/fire_props.gd:24-78`):** Every lit hearth/torch spawns individual `MeshInstance3D` flame quads + `wall_torch` cylinders (~120–180 unbatched draws across active chunks).
  4. **`House._draw_roof_x()` (`scripts/world/house.gd:293-330`):** Spawns ~20 separate `BoxMesh` `MeshInstance3D` nodes per fallen house instead of one merged `ArrayMesh`.
- **Primitive explosion from Colony rats (`+1,276,498` primitives on Late L2 vs Street L2 for `+560` rats ≈ `2,280` tris/rat across shadow+depth+color+rim!):**
  - `scripts/modes/endless/colony_cut.gd:15, 58-88, 798-886` bakes **all 6 fur-gouge families, all scars, patches, bone splashes, torn ears, docked tail, and Sewer King rib crown into ONE dense `ArrayMesh`**. For each rat, the vertex shader (`colony_cut.gdshader`) collapses ~80% of those triangles to degenerate zero-area triangles on every single pass (shadow, depth prepass, color) at 144 Hz!
- **Shadow frustum over-reach:** `scripts/game/district.gd:101` sets `_sun.directional_shadow_max_distance = 110.0` m (also `scripts/modes/endless/shire/shire.gd:347`), pulling off-screen chunks and props into the shadow map far beyond the ~45 m orthographic camera footprint.
- **`Vfx` pre-draw upload:** `scripts/vfx/vfx.gd:172` runs `_flush()` on `RenderingServer.frame_pre_draw`, executing directly inside `LAP_PHASE.draw`.

### 2.4 What Is Still Unknown
1. Exact per-node split of the **~0.5–1.0 ms** untimed `callbacks` remainder (how much is `LeadRat._update_miasma()` vs `BiteComponent.step_swipe()` vs `Rites._physics_process()` vs `Townsperson` `InfectionComponent`).
2. Confirmation by counter (rather than code deduction) that Frame 647 and Frame 1281's 9–11 ms `callbacks` spikes are 100% `Rites.reserve() -> Sign.print_of()`.
3. Exact per-Control split of the **~0.45–0.65 ms** non-`overlay_draw` portion of `proc_deferred` (`HudMarks`, `ChainMarks`, `Meter`, `Rites.marks`, `RoundDirector._register_id.call_deferred`).
4. Sub-category breakdown of `LAP_MESH category=other`'s 1,748 surfaces (exact counts for dead rigged residents vs `FireProps` vs `"Batch"` scenery vs `House._draw_roof_x`) and GPU pass-level split (shadow pass vs opaque vs 2D `msaa_2d=2`).

---

## 3. The Plan (Ranked by Late Lap 2 p99, then p95)

> All expected gains are conservative estimates against the **quiet-machine Late Lap 2 baseline (`15.30 ms p95 / 17.61 ms p99`)**, independent of the in-flight three (evaluated separately in Section 4).

### Item 1: Native `InfectionMeter` C++ Base Class + Flat `DamageLedger` + Unplated Crowd Fast Path
- **Evidence:**
  - `pulse_us`: **2.31–2.50 ms p95 / 2.65–2.81 ms p99** (peak **6.15 ms**, `542` hits).
  - `strike_us` (`StreetArms`): **2.28–2.89 ms p95 / 2.46–3.32 ms p99** (peak **8.35 ms**, `26` hits).
  - `bites_us`: **0.48–0.53 ms p95 / 0.50–0.58 ms p99** (peak **1.54 ms**).
  - `death_us`: **1.61–2.00 ms p95 / 1.95–2.48 ms p99** (`payout_us`: **0.53–0.82 ms**, `rest_us`: **0.62–0.93 ms**).
  - Code: `native/src/street_strikes.cpp:52-165` (`plague`, `bite_host`, `mark`, `number`, `apply`), `scripts/components/infection_component.gd:26-175`, `scripts/modes/endless/crowd_infection.gd:15-105`, `scripts/modes/endless/crowd.gd:1030-1120` (`_band_struck`, `_wounded`), `scripts/game/round_director.gd:31, 308-469` (`stats_changed.emit()` has **0 listeners** across the entire codebase!).
- **Why it costs:** Every single hit (`250–568` hits on heavy frames) crosses the GDExtension↔GDScript `Variant` boundary **25–35 times**: C++ calls `Object::get/set/call` on `InfectionComponent`, spawns a GDScript `WorldOverlay.Hit` `RefCounted` object via `world_overlay.gd:246`, emits `struck` (handled by `Crowd._band_struck` to mark flash), emits `value_changed` (handled by `Crowd._wounded` -> `Armour.shed` even when the walker has no armour!), and on death emits `stats_changed` + `call_deferred("_register_id")` + GDScript `Bodies.lay` / `Gnaws.pile`. Note: Lane A6 tried moving `InfectionComponent` fields into a GDScript-wrapped `RefCounted` helper and regressed because GDScript property getters/setters added overhead; making `InfectionComponent` **extend a native C++ `InfectionMeter : Node` class directly** avoids that trap completely.
- **Concrete change:**
  1. Introduce `InfectionMeter : Node` in `native/src/` (`value`, `max_value`, `decay_rate`, `armour`, `resistance`, `flags` as plain C++ POD fields, bound via `GDCLASS` properties for GDScript readers). `InfectionComponent extends InfectionMeter`.
  2. In `StreetStrikes::plague()`, `bite_host()`, and `apply_arm_strike()`, cast directly via `Object::cast_to<InfectionMeter>()` — zero `Variant` `get/set` for meter math, resistance, armour check, or threshold crossing.
  3. Replace per-hit `WorldOverlay.damage_at()` `Variant` calls + `Hit.new()` allocations with a native flat C++ `PackedFloat32Array` / struct ring buffer (`DamageLedger`) flushed once per frame by `WorldOverlay`.
  4. For unplated `Crowd` walkers (`meter->armour <= 0`), set `walker->flashed_until` and `walker->bitten_at` directly in C++ instead of emitting `struck` and `value_changed` signals per hit; only emit signals when `plated` or on state transitions (death / armour break / boss / non-crowd).
  5. Remove dead `stats_changed.emit()` calls in `round_director.gd:308,348,373,442,452,469`, `finds.gd:368`, `round.gd:1564`, and batch `Bodies.lay` / `Gnaws.pile` transform writes through a native helper or pooled flat arrays without per-corpse Dictionary/Variant churn.
- **Expected gain (Late L2):** **p95: -1.6 to -2.4 ms | p99: -2.4 to -3.5 ms** (Confidence: **High**)
- **Risk & proof:** Changing floating-point order of operations or signal ordering on lethal hits could shift a deterministic RNG call or death tick. **Proof:** Match all 4 fixed-lap reference signatures (`2577598181`, `2763012653`, `2154779250`, `2938553636`) bit-for-bit, plus `rites_flow`, `boss_quarantine_master`, `duel_archangel`, `duel_gatewarden` passing with `failed=0`.
- **Verification:** `laps_street_fixed` ×3, `laps_late_fixed` ×3 (verify `pulse_us`, `strike_us`, `bites_us`, `death_us`, `payout_us` drop by >50% and all 4 signatures stay equal).

---

### Item 2: Cut `draw` Cost — Batch Dead Residents, `FireProps`, `"Batch"` Scenery, Tighten Shadow Distance, and Trim Degenerate Rat Tris
- **Evidence:**
  - `LAP_PHASE.draw` on Late L2: **4.82–6.03 ms p95 / 5.23–6.47 ms p99** (quiet **4.08 / 4.26 ms**); `draws = 2,187`, `primitives = 2,455,281` (vs Street L2 `1,656` draws, `1,178,783` primitives).
  - `LAP_MESH`: `category=other` = **1,446 visible nodes, 1,748 surfaces, 634 shadow casters, 80 `next_pass`** (`lane_b2_handover.md`).
  - Code: `scripts/modes/endless/wide_street.gd:75-77` (un-hiding full `Skeleton3D` rigs for dead residents), `wide_street.gd:142-145, 179` (rejecting `"Batch"` and multi-child meshes), `scripts/world/fire_props.gd:24-78` (per-prop flame/torch `MeshInstance3D`), `scripts/world/house.gd:293-330` (~20 `BoxMesh` roof-X nodes per dead house), `scripts/game/district.gd:101` (`directional_shadow_max_distance = 110.0`), `scripts/modes/endless/colony_cut.gd:15, 58-88, 798-886` (all 6 fur-gouge families baked into 1 mesh and degenerate-collapsed in vertex shader).
- **Why it costs:** Every unbatched `MeshInstance3D` adds Vulkan draw submission, culling, and shadow-pass overhead on both main and render threads. Un-hiding dead rigged residents adds ~350–500 shadow-casting draws late in a lap. Baking 6 fur families + rare traits into every rat's single `ArrayMesh` forces the RTX 3070 vertex stage to transform and discard ~1,200–1,600 degenerate triangles per rat × 660 rats × 2–3 passes (~1.28M extra primitives on Late L2!).
- **Concrete change:**
  1. **Dead residents -> `CrowdFigures` `LYING` batch (`wide_street.gd:75-77`, `crowd_figures.gd`):** Keep dead residents hidden in their rigged `Skeleton3D` trees and render them in the existing `CrowdFigures` `LYING` MultiMesh (same visual corpse pose as street walkers), saving ~300–500 shadow-casting draws on Late L2.
  2. **Batch `FireProps` & `House._draw_roof_x` (`fire_props.gd:24-78`, `house.gd:293-330`):** Merge `House._draw_roof_x`’s ~20 BoxMeshes into a single cached `ArrayMesh` per house; batch `FireProps` flames and torches per chunk (or via `WideStreet` MultiMesh) with `cast_shadow = SHADOW_CASTING_SETTING_OFF` on flame quads.
  3. **Admit `"Batch"` scenery & parent-with-children static meshes into `WideStreet` (`wide_street.gd:142-145, 179`, `chunk.gd:411`):** Allow `WideStreet._join()` to collect static `MeshInstance3D` leaves inside `"Batch"` containers (and only skip nodes with dynamic/animated children, not static collider/marker children).
  4. **Tighten directional shadow distance (`district.gd:101`, `shire.gd:347`):** Compute `_sun.directional_shadow_max_distance` from the orthographic camera size (`~68–75 m` instead of `110.0 m`, keeping full visible-frustum shadow coverage with margin) and turn `cast_shadow = OFF` on sub-30 cm ground clutter/flames.
  5. **Split `ColonyCut` adult mesh by fur-gouge family (or 3 base variants) (`colony_cut.gd:798-886`, `colony.gd`):** Instead of 1 `MultiMeshInstance3D` carrying all 6 gouge families (~80% degenerate tris), split Adult into 3–6 family `MultiMeshInstance3D` batches (only +2 to +5 draw calls total!) so each rat mesh carries **only its own family's gouges**, cutting Colony primitives by **~55–65% (~700k–850k fewer triangles/frame)** with zero visual change!
- **Expected gain (Late L2):** **p95: -1.1 to -1.8 ms | p99: -1.2 to -1.9 ms** (`draws` `2187 -> ~1050–1250`, `primitives` `2.46M -> ~1.55–1.70M`, `draw` phase `4.1 -> ~2.5–3.0 ms`) (Confidence: **Medium-High**)
- **Risk & proof:** Visual look (shadows, rat silhouettes, fallen houses, dead residents). **Proof:** Frame-diff screenshots of Late L2, Street L2, and `boss_quarantine_master` before/after; confirm zero missing shadows inside camera bounds, identical woodcut rat silhouettes, and all 4 lap signatures unchanged.
- **Verification:** `laps_late_fixed` ×3, `laps_street_fixed` ×3 (check `draws`, `primitives`, `render_cpu`, `gpu_p95`, `LAP_PHASE.draw`).

---

### Item 3: Eliminate Synchronous Mid-Frame Hitches (`Rites.reserve` SVG, `Bodies` First-Death, `ShroudMeshes` Normals)
- **Evidence:**
  - **Late L2 Frames 647 & 1281 (reproducible in every run):** L1 Frame 647: `frame=22.50 ms`, `callbacks=14.33 ms` (only `1.57 ms` pulse, `1.11 ms` look, `0.68 ms` death → **~9.5 ms untimed inside `callbacks`**). L1/L3 Frame 1281: `frame=22.96–26.69 ms`, **`callbacks=13.43–16.11 ms`**, **0 deaths, 0 arms hits** → **~10–12 ms untimed inside `callbacks`**!
  - Code: `scripts/modes/endless/rites.gd:254` calls `Sign.print_of()` (`scripts/modes/endless/rite_sign.gd:58-64`), which synchronously calls `Emblems.raster()` (ThorVG CPU SVG rasterization) inside `_physics_process()` even though async `Sign.attach()` + `Sign.flush()` already exist! Same synchronous bypasses exist in `scripts/modes/endless/discovery_art.gd:43, 65, 108, 113` and `scripts/modes/endless/site_art.gd:59`.
  - **Late L1 Frame 110 (L3):** `callbacks=14.12 ms`, **`rest_calls=1, rest_us=5.35 ms`** — synchronous `Bodies._prepare()` building pale meshes for `ROBED` roles on first death (`scripts/modes/endless/bodies.gd:50, 168`).
  - **Boss/Elite/Church hitches:** `scripts/modes/endless/shroud_meshes.gd:70` (`Block.prepare()`) computes smooth vertex normals in a nested GDScript Dictionary loop (~10–15 ms per pose cut), feeding `bosses/foundry.gd` and `elites/foundry.gd`.
- **Why it costs:** Synchronous CPU rasterization or mesh normal baking on the main thread during `_physics_process()` blows the entire 11 ms p99 budget in a single call, placing otherwise ordinary frames directly into the p99 tail.
- **Concrete change:**
  1. Switch `rites.gd:254` from `Sign.print_of()` to async `Sign.attach()` (and pre-queue site emblems during chunk/round warmup), removing the synchronous ThorVG call from `_physics_process()`.
  2. Gate `DiscoveryArt._warm()` (`discovery_art.gd:65`) and `SitePlates.turn()` (`site_plates.gd:70`) behind `PrintBudget.available()` and route `discovery_art.gd:43,108,113` and `site_art.gd:59` through the async worker queue.
  3. Pre-warm `Bodies._prepare()` for `ROBED` roles across idle frames (1 role per idle frame after `PoseSheet` finishes) so the first death of a robed walker never stalls `rest_us` for 5+ ms.
  4. Port `Block.prepare()` (`shroud_meshes.gd:70`, smooth-normal weld + tangent/index packing) to a small native C++ helper in `native/src/` (30–50× faster: `10–15 ms -> <0.25 ms`).
- **Expected gain (Late L2):** **p95: -0.1 to -0.3 ms | p99: -0.7 to -1.3 ms** (eliminates the 2 worst untimed `callbacks` spikes in Late L2 and the 5.35 ms first-death spike in Late L1, plus major boss/Church hitch reduction) (Confidence: **High**)
- **Risk & proof:** Emblem/sign appears 1–2 frames later while worker finishes (already handled by `Sign.attach()` placeholder/reveal). **Proof:** Visual check of Rite sites & Discovery plates; all 4 lap signatures unchanged (`Sign` is purely visual).
- **Verification:** `laps_late_fixed` ×3 (verify Frames 647 & 1281 disappear from `LAP_TOP` and Late L1 Frame 110 `rest_us` drops from `5.35 ms` to `<0.15 ms`).

---

### Item 4: Move `LeadRat._update_miasma()` & `Crowd._look()` to Native C++, Dirty-Flag `Colony._send_houses()`
- **Evidence:**
  - `look_us` (`Crowd._look()`): **0.16–0.31 ms p95 / 0.20–0.35 ms p99**, **peaks `1.86–2.22 ms`** (e.g., L1 Rank 1 Frame 1137: `look_us = 2.11 ms`!). Code: `scripts/modes/endless/crowd.gd:1418-1514` scans people, prey, houses, and volleys in GDScript at 5 Hz + every Surge toggle.
  - `LeadRat._update_miasma()` (`scripts/game/lead_rat.gd:382-404`): iterates the entire `townsfolk` group (~440–500 nodes) in GDScript every 60 Hz tick during Miasma sweeps, calling GDScript `inf.bite()` (bypassing `StreetStrikes` completely!).
  - `Colony._send_houses()` (`scripts/game/colony.gd:569-582`): iterates all ~120–160 loaded houses every 60 Hz tick calling `h.living_occupants().size()` (allocating/copying an array per house per tick!).
- **Why it costs:** Pure GDScript O(N) loops at 60 Hz (or 5 Hz bursts colliding with heavy combat ticks) eat 0.6–1.0 ms on average tick frames and >2 ms on burst ticks like Frame 1137.
- **Concrete change:**
  1. Route `LeadRat._update_miasma()` through `TownTargets` spatial query + `StreetStrikes::bite_host()` (native spatial lookup + Item 1's direct `InfectionMeter` write).
  2. Move `Crowd._look()` contact-point gathering (`crowd.gd:1418-1514`) into `StreetWalk` C++ (reading the walker arrays already resident in C++ memory instead of marshalling across GDScript), and spread across 2 sub-slices so no single tick pays a 2.1 ms spike.
  3. Cache each house's `living_count` integer (updated only when a resident enters/leaves/dies) and maintain a dirty flag on `Colony._send_houses()` so it only pushes to `ColonySim` when house occupancy or loaded chunks actually change.
- **Expected gain (Late L2):** **p95: -0.4 to -0.7 ms | p99: -0.6 to -1.1 ms** (Confidence: **High**)
- **Risk & proof:** `LeadRat._update_miasma` target ordering must remain deterministic. **Proof:** Iterate `TownTargets` in deterministic index order matching `townsfolk` order; verify all 4 lap signatures remain bit-identical.
- **Verification:** `laps_late_fixed` ×3 (verify `look_us` peak drops from `2.1 ms` to `<0.3 ms`, untimed `callbacks` drops by `0.3–0.6 ms`).

---

### Item 5: Trim `proc_deferred` & 2D Redraw Churn (`WorldOverlay`, `HudMarks`, `ChainMarks`, `Meter`) + `Vfx` Pre-Draw
- **Evidence:**
  - `proc_deferred`: **0.89–1.11 ms p95 / 0.93–1.17 ms p99** (peak **3.38–3.98 ms**).
  - `overlay_draw`: **0.35–0.41 ms p95 / 0.39–0.46 ms p99** (peak **0.78–0.91 ms**), running at **144 Hz**!
  - Code:
    - `scripts/ui/world_overlay.gd:481-505`: calls `get_tree().get_first_node_in_group(&"crowd_host")` every draw, calls `_font.get_string_size()` (HarfBuzz text shaping!) for every active damage number on every 144 Hz frame, and alternates `draw_circle` + `UiIcons.draw` per flight (`world_overlay.gd:532-533`), breaking 2D texture batching twice per flight.
    - `scripts/ui/hud_marks.gd:72, 389-392`: calls `queue_redraw()` at 12 Hz unconditionally even when nothing changed, AND on every tick where `followers` changes (`~25` pups born/tick).
    - `scripts/modes/endless/chain_marks.gd:133-136, 213-217`: redraws toll at 12 Hz + every death tick, and redraws `_top` crown on **every 144 Hz frame** whenever `at != _crown_at` (continuous camera/rat motion) even though `_top` is a separate CanvasLayer texture that could simply update `Sprite2D`/`Control.position` & `rotation` without re-recording draw commands!
    - `scripts/modes/endless/meter.gd:99-113`: redraws the full Blight tail at 12 Hz even when `_shown == fill` and `_leveled` animation is over.
- **Why it costs:** Recording CanvasItem draw commands, HarfBuzz string measurement, and 2D batch breaks at 144 Hz across 4–5 HUD Controls consumes `~0.9–1.1 ms` inside `proc_deferred` on every tick frame and adds 2D GPU commands under `msaa_2d=2`.
- **Concrete change:**
  1. In `WorldOverlay`: cache `hit.width = _font.get_string_size(...)` once at spawn (`world_overlay.gd:266`), cache the `crowd_host`/`lead` ref instead of group lookup, draw all flight backing circles in one pass and all icons in a second pass (halving 2D draw state switches), and draw all number outlines then all fills (or cache formatted text).
  2. In `ChainMarks`: position/rotate the crown `TextureRect`/node directly in `_track_crown()` instead of calling `_top.queue_redraw()` at 144 Hz; only `queue_redraw()` when the crown count text actually changes.
  3. In `HudMarks` and `Meter`: skip `queue_redraw()` on 12 Hz ticks when no visible state/animation actually changed, and throttle `followers`/`toll` visual updates to the existing 12 Hz woodcut cadence (already the stated art cadence in `meter.gd:18` and `hud_marks.gd:389`).
  4. Batch `RoundDirector._register_id` registration directly instead of `call_deferred()` per death.
- **Expected gain (Late L2):** **p95: -0.35 to -0.60 ms | p99: -0.45 to -0.75 ms** (Confidence: **High**)
- **Risk & proof:** Pure HUD/2D presentation; zero simulation impact. **Proof:** HUD visual smoke test + all 4 lap signatures identical.
- **Verification:** `laps_late_fixed` ×3 (check `proc_deferred` drops from `0.9–1.1 ms` to `~0.4–0.5 ms`, `overlay_draw` drops by >50%).

---

### Item 6: Overlap `StreetWalk::advance` + Parallelize `ColonySim::finish_colony` / `CrowdFigures` Pack on Worker Thread
- **Evidence:**
  - `LAP_COUNTERS` Late L2 p95/p99: `cpp_walk_us = 0.28–0.34 ms`, `act_us = 0.19–0.22 ms`, `finish_us = 0.29–0.34 ms`, `worker_us = 0.32–0.34 ms`, `wait_us = 0.04–0.10 ms`; plus untimed `Crowd` GDScript `figures.finish()` (`~0.3–0.5 ms` on 24 Hz draw ticks, `draw_calls = 12–15` p95/p99, `42` peak).
  - Code: `native/src/colony_step.cpp` runs `prepare_colony` on 1 worker thread, then runs `finish_colony` (crowd pass + MultiMesh `PackedFloat32Array` buffer pack) single-threaded on the main thread; `Crowd` then runs `StreetWalk::advance` + `CrowdFigures.finish()` synchronously afterward on the main thread.
- **Why it costs:** Two independent CPU-heavy float-array passes (`ColonySim` render-buffer pack and `StreetWalk` movement + `CrowdFigures` MultiMesh transform-buffer pack) execute serially on the main thread while 6+ CPU cores sit idle.
- **Concrete change:**
  1. Kick `StreetWalk::advance_motion` (pure C++ positions, collision push, pose selection, and MultiMesh float-buffer packing) onto a `WorkerThreadPool` task at the start of `_physics_process`, overlapping with `ColonySim` `finish_colony` and `Effects`, and join before `Crowd` applies callbacks/MultiMesh `set_buffer()`.
  2. In `CrowdFigures`, build the `MultiMesh` `PackedFloat32Array` directly inside `StreetWalk` C++ (one `RenderingServer.multimesh_set_buffer()` call per role instead of GDScript per-instance loops) and reduce `CrowdFigures` upload cadence at 45 m zoom from 24 Hz to the 12 Hz woodcut pose cadence where poses do not change (keeping smooth 24 Hz only for moving positions if needed — or packing transforms in C++ makes 24 Hz near-free at `<0.05 ms`).
- **Expected gain (Late L2):** **p95: -0.35 to -0.60 ms | p99: -0.40 to -0.65 ms** (Confidence: **Medium-High**)
- **Risk & proof:** Thread safety & deterministic order. **Proof:** Worker only reads immutable snapshot + writes its own disjoint C++ output buffers; main thread applies callbacks in fixed walker-index order. All 4 lap signatures must stay bit-identical.
- **Verification:** `laps_late_fixed` ×3 (`cpp_walk_us`, `draw_us`, `crowd` tick time, and `sig`).

---

### Item 7: Amortize `ChunkStream` Burst Steps & `proc_delete_sync` Spikes
- **Evidence:**
  - `stream` (`chunk_step`): **0.29–0.45 ms p95 / 0.35–0.50 ms p99**, **peaks `2.45–2.72 ms`** (e.g., L1 Frame 1137 `stream=1.17 ms`, Frame 261 `stream=1.51 ms` + `proc_delete_sync=1.83 ms`, Frame 403 `stream=1.27 ms`).
  - `proc_delete_sync`: **0.21–0.23 ms p95 / 0.21–0.37 ms p99**, **peaks `2.73–3.10 ms`** when retiring chunks `queue_free()` whole subtrees at once.
- **Why it costs:** `ChunkStream` runs a `chunk_step` (`chunk_furnish_*`, `chunk_house_*`, `chunk_scenery_*`) on **tick frames** without checking whether the current frame already paid a heavy combat tick, and retires entire chunk subtrees in one `queue_free()` burst.
- **Concrete change:**
  1. Run `ChunkStream` build/retire steps **only on non-tick (`idle`) frames** (60% of frames at 144 fps have ~8 ms of free headroom!) unless the queue backlog exceeds a safety cap (e.g., 1 chunk behind camera).
  2. Split chunk retirement (`detach` / `queue_free`) across 4–6 idle frames (freeing 1 house/prop group per idle frame) instead of one 2–3 ms `proc_delete_sync` burst.
  3. Split `chunk_furnish_*` (peaks `2.2–2.7 ms` in L2, `4.5–7.6 ms` in L1!) into 2 smaller sub-steps.
- **Expected gain (Late L2):** **p95: -0.25 to -0.45 ms | p99: -0.45 to -0.80 ms** (Confidence: **High**)
- **Risk & proof:** Slightly slower streaming only on sustained 60 fps-locked machines (safety cap prevents falling behind). **Proof:** Deterministic fixed-lap runs (`144 fps` has 840 idle frames/lap — plenty of budget) and fast-move streaming check; verify chunk spawn order stays deterministic if keyed to tick count or camera distance. *(Note: deferring chunk steps to non-tick frames can shift the exact frame a chunk finishes; if signature depends on chunk resident spawn tick, keep resident spawn on tick and defer visual `furnish`/`scenery`/`retire` to non-tick frames!)*
- **Verification:** `laps_late_fixed` ×3 (`stream` p95/p99 -> `<0.05 ms`, `proc_delete_sync` peak -> `<0.4 ms`, signatures intact).

---

### Cumulative Projection Toward Targets (Quiet-Machine Late Lap 2 Baseline: `15.30 ms p95 / 17.61 ms p99`)

| Package | Late L2 p95 Delta | Late L2 p99 Delta | Projected Quiet p95 | Projected Quiet p99 | vs Round Target (`10.15 / 12.20`) | vs Standing (`8.00 / 11.00`) |
|---|---:|---:|---:|---:|---|---|
| **Baseline (quiet `brief.md`)** | — | — | **15.30 ms** | **17.61 ms** | +5.15 / +5.41 ms | +7.30 / +6.61 ms |
| **In-flight three alone** *(Section 4)* | -1.35 to -2.40 | -1.85 to -3.20 | 12.90 – 13.95 ms | 14.41 – 15.76 ms | Misses by ~2.8–3.8 ms | Misses by ~4.9–5.9 ms |
| **Our Main Plan alone (Items 1–7)** *(accounting for ~15% overlap between items)* | **-3.7 to -5.8 ms** | **-5.3 to -8.1 ms** | **9.50 – 11.60 ms** | **9.51 – 12.31 ms** | **Meets/beats midpoint (~10.2 / 10.9 ms)** | Hits p99 ≤ 11 ms; p95 ~1.5–2.2 ms away |
| **In-flight three + Our Main Plan (Items 1–7)** *(accounting for overlap on hit-cost × spread)* | **-4.7 to -6.8 ms** | **-6.4 to -9.0 ms** | **8.50 – 10.60 ms** | **8.61 – 11.21 ms** | **Clears `10.15 / 12.20 ms` decisively** | **Hits `11 ms` p99; within `0.5–1.5 ms` of `8 ms` p95** |
| **+ Top 2 "Needs approval" items** *(Section 6: `msaa_2d=0` + `AREA_STEP` 6→4 or Colony/Crowd LOD)* | additional -0.7 to -1.3 | additional -0.8 to -1.5 | **7.40 – 9.30 ms** | **7.50 – 9.90 ms** | Cleared with huge margin | **Clears `8 / 11 ms` standing target** |

---

## 4. The In-Flight Three (Estimates & Critique)

### 4.1 Spread Hits Over Two Ticks
- **Estimated gain (Late L2):** **p95: -1.0 to -1.6 ms | p99: -1.5 to -2.4 ms** *only if `StreetArms._process` is budgeted too*; **only -0.4 to -0.8 ms p95 / -0.8 to -1.3 ms p99** if it only budgets `_physics_process` (`Effects.pulse` / `Colony.bites`).
- **Critique & Traps:**
  1. **Critical trap — `StreetArms` runs in `_process()`, NOT `_physics_process()`!** On p95/p99 frames, `arms_body` (`2.44–3.51 ms`, peak `8.84 ms` at `26` hits) is nearly as large as `pulse_us` (`2.31–2.81 ms`, peak `6.15 ms`). Spreading only physics hits leaves `arms_body` spikes untouched. Even better: moving `StreetArms` hit resolution into a per-frame hit-budget queue (e.g., max 10–12 arm hits + max 120 pulse hits per tick, draining remainder on the next **non-tick** frame for visual-only effects or next tick for sim hits) flattens the worst spikes dramatically.
  2. **Pooled walker reuse hazard:** `StreetWalker` instances are pooled/recycled on death (`Crowd._retire`). Deferring a hit to tick `N+1` without storing a `(walker, life_generation_id)` token will damage a newly respawned citizen on tick `N+1`.
  3. **Mutable state capture:** `StreetArms` reuses transient fields (`cause`, `depth`, `blast_force`, `blast_at`); queued hits must snapshot those values at enqueue time.
  4. **Diminishing returns at p95:** Because 100% of p95 frames are tick frames, shifting hits from tick `N` to tick `N+1` reduces peak variance (p99) much more than steady-state tick cost (p95), and **stacks multiplicatively (not additively) with Item 1** — once Item 1 cuts per-hit cost by 60–70%, spreading hits saves less raw ms, though it remains valuable as a p99 spike capper.

### 4.2 Crowd and Colony Decisions on Alternating Ticks (30 Hz)
- **Estimated gain (Late L2):** **p95: -0.20 to -0.45 ms | p99: -0.20 to -0.45 ms** (much smaller than Lane A6's `1.48 ms` estimate, which double-counted work that is already amortized or offloaded).
- **Evidence:**
  - `Crowd` AI decisions (`act_us`) are **already 10 Hz (`THINK = 6`)** and native C++, costing only **`0.19–0.22 ms`** on p95/p99 frames (`64–70` walkers/tick). Halving `act_us` saves `~0.10 ms`.
  - `Colony` decisions (`prepare_colony`) **already run on a worker thread** (`worker_us = 0.32–0.34 ms`, main-thread `wait_us = 0.04–0.10 ms`!). The main-thread part (`finish_us = 0.29–0.34 ms`) is mostly applying movement/feeding and packing the render buffer. Skipping decisions on odd ticks saves at most `~0.10–0.25 ms` on the main thread.
- **Critique & Traps:**
  1. **Parity trap with `SLICE_COUNT = 4` (`native/src/sim_core.h:28`):** `ColonySim` already time-slices target/feed updates across `4` slices (`tick % 4`). Because `4` is even, running Colony decisions only on even ticks (`tick % 2 == 0`) permanently starves slices `1` and `3` (half the Colony!) unless slice increment is decoupled from `tick` (`decision_step % 4`).
  2. **Better alternative:** Keep 60 Hz cadence and instead overlap `StreetWalk::advance` on a worker thread (Item 6) + move `Crowd._look()` to C++ (Item 4) — that gives **3× the real main-thread win** with zero 30 Hz responsiveness or parity risk.

### 4.3 Shorter Shadows (Edge Crowd Figures Stop Casting Shadows)
- **Estimated gain (Late L2):** **p95: -0.15 to -0.35 ms | p99: -0.15 to -0.35 ms** as scoped to Crowd figures alone.
- **Evidence:** In the `LAP_MESH` census (`lane_b2_handover.md`), `crowd` accounts for only **23 of 831 shadow-casting surfaces** (vs **`634`** in `category=other` and **`111`** in `category=wide`) and only ~5–7% of scene triangles.
- **Critique & Traps:**
  1. **MultiMesh draw-call doubling trap:** Godot `MultiMeshInstance3D` has a single `cast_shadow` flag per instance. Splitting each Crowd role into "inner shadow-casting" and "outer non-shadow-casting" `MultiMeshInstance3D`s **doubles Crowd main-pass draw calls** (from 23 to 46), eating back most of the tiny shadow-pass win on CPU!
  2. **Better alternative (Item 2):** Tighten `_sun.directional_shadow_max_distance` (`district.gd:101`) from `110.0` m to `~68–75` m (hardware frustum-clips ALL categories — `other`, `wide`, `crowd`, `colony` — outside the camera bounds for free with zero extra draw calls!) and turn off shadows on dead rigged residents (moved to `CrowdFigures` `LYING`), flames, and small clutter.

---

## 5. Hitches and Beyond the Late Street

### 5.1 Measured Presets Outside the Late Street (Debug Build, 1920×1080)

| Preset | Run ID | Log Path | Result | `STREET_BUILD` (ms) | p50 / p95 / p99 (ms) | render p95 / gpu p95 | `STREET_WORST` |
|---|---|---|---|---:|---|---:|---|
| `boss_quarantine_master` *(redrawn Harbour master)* | `20261215-144157-50656-1ca1d897` | `builds/test-runs/20261215-144157-50656-1ca1d897/endless/godot.log` | PASS | **8,160 ms** (`crowd=2592, glbs=1773, chunks=1650`) | 6.03 / **7.66 / 8.58** | 1.02 / 2.29 | `10.61 ms` @ 27.48s |
| `duel_archangel` *(Church boss, 80 rats)* | `20261215-144829-46616-f565028a` | `builds/test-runs/20261215-144829-46616-f565028a/endless/godot.log` | PASS | **6,287 ms** (`crowd=2144, chunks=1436, glbs=1038`) | 6.09 / **8.01 / 9.59** | 0.75 / 2.36 | **`18.10 ms`** @ 14.32s |
| `duel_gatewarden` *(Gatewarden, 80 rats)* | `20261215-145646-46312-ffc07f4a` | `builds/test-runs/20261215-145646-46312-ffc07f4a/endless/godot.log` | PASS | **6,091 ms** (`crowd=2108, chunks=1492, glbs=777`) | 6.06 / **7.52 / 8.43** | 0.62 / 2.19 | `11.83 ms` @ 14.37s |
| `first_night` | `20261215-145215-51188-3f92f95f` | `builds/test-runs/20261215-145215-51188-3f92f95f/endless/godot.log` | **FAIL** (`checks=61 failed=5`) | *(not printed)* | **NOT EMITTED** (`perf_run.ps1:31` omits `--profile-1080`) | — | — |

### 5.2 Concrete Findings & Fixes Beyond the Late Street

1. **Boss / Church / Elite On-Demand Pose Cutting Hitches (`duel_archangel` `18.10 ms` worst frame @ 14.32s; `bosses/foundry.gd`, `elites/foundry.gd`, `shroud_meshes.gd:70`):**
   - **Cause:** Steady-state boss duels run cleanly at `7.5–8.0 ms p95 / 8.4–9.6 ms p99` (already meeting `8/11`!), **except** when a boss/Church foe spawns or enters a new attack pose before the background worker has finished cutting it. `Foundry.now()` (`bosses/foundry.gd`, `elites/foundry.gd`) falls back to cutting the pose **synchronously on the main thread** — even if the worker is already mid-cut on that exact pose (no `_in_flight` check!) — and `shroud_meshes.gd:70` (`Block.prepare()`) computes smooth vertex normals in pure GDScript (`10–15 ms` per pose). Additionally, `duel_archangel`’s `18.10 ms` worst frame at `14.32s` coincides with the Archangel’s phase/attack spawn (`church/archangel.gd`).
   - **Fix:** (a) Port `Block.prepare()` smooth-normal welding to native C++ (Item 3); (b) in `bosses/foundry.gd` and `elites/foundry.gd`, prioritize active/upcoming boss poses to the front of the queue and track `_in_flight` keys so the main thread waits/reuses or shows the idle pose for 1 frame rather than duplicating a 12 ms cut; (c) pre-warm the boss’s entry & first-attack poses during the telegraph banner (`BANNER_TIMES`).
2. **Synchronous SVG Rasterization in `_physics_process()` & Unbudgeted Plate Commits (`rites.gd:254`, `discovery_art.gd:43,65,108,113`, `site_art.gd:59`, `site_plates.gd:70`):**
   - **Cause:** `Rites.reserve()` calls `Sign.print_of()` synchronously during `_physics_process()` (causing the reproducible **9–12 ms `callbacks` spikes on Late L2 Frames 647 & 1281**), while `DiscoveryArt._warm()` and `SitePlates.turn()` commit GPU textures without checking `PrintBudget.available()`.
   - **Fix:** Switch all three to async `attach()` / worker queues and gate every `ImageTexture.create_from_image()` upload behind `PrintBudget.available()` (max 1 upload per non-tick frame).
3. **First-Death `ROBED` Pale Mesh Build Hitch (`bodies.gd:50, 168`, Late L1 Frame 110: `rest_us = 5.35 ms` for `rest_calls = 1`):**
   - **Cause:** `Bodies._prepare()` builds the `ROBED` pale meshes lazily on the exact tick the first robed citizen dies.
   - **Fix:** Pre-warm `ROBED` pale meshes 1 per idle frame during the first second of the round (after `PoseSheet` completes).
4. **6.1–8.2 s `STREET_BUILD` Load Time (`crowd=2.1–2.6 s`, `chunks=1.4–1.7 s`, `glbs=0.8–1.8 s`):**
   - **Cause:** `boss_quarantine_master` took `8.16 s` (`crowd=2592 ms`, `glbs=1773 ms`, `chunks=1650 ms`), and Late/Street release runs took `5.6–6.2 s` before frame 0. Synchronous GLB/pose baking and `Crowd` startup pool creation serialize on the main thread.
   - **Fix:** Cache baked `ColonyCut` + `CrowdFigures` `ArrayMesh`/pose textures across scene reloads (already static in `ColonyCut._baked`, extend to `Bodies` and `Crowd` pools) and parallelize initial GLB/mesh prep via `WorkerThreadPool` during the transition veil.
5. **`first_night` Harness Gap & Check Failures:**
   - **Finding:** `scripts/perf/perf_run.ps1:31` launches `first_night` **without `--profile-1080`**, so no frame-time profile was recorded. Additionally, `first_night` failed `5/61` gameplay checks on this unpinned rendered run (Drunkard Swipes / gorge / pup mature + Gatewarden leap).
   - **Fix:** Add `--profile-1080 --profile-from=0` to `perf_run.ps1`’s `first_night` preset (Lane B instrumentation step) so First Night lessons and Gatewarden intro hitches are measured on every audit.

---

## 6. Needs Approval (Ranked by Gain; Main Plan Does NOT Depend on These)

| Rank | Change | Expected Gain (Late L2) | Visual / Rule Trade-Off |
|---:|---|---:|---|
| 1 | **Disable 2D MSAA (`project.godot:133` `msaa_2d=2 -> 0`)** | **p95: -0.35 to -0.65 ms \| p99: -0.40 to -0.75 ms** | Removes 4× MSAA resolve pass on the 2D HUD/overlay layer at 1920×1080. All woodcut stamps & SVG glyphs are already rasterized with `LINEAR_WITH_MIPMAPS`; only diagonal `draw_line`/`draw_circle` primitives (damage-number rings, CutBar nicks) lose 4× MSAA unless drawn with antialiased lines/stamps. |
| 2 | **Raise `Effects.AREA_STEP` (`effects.gd:41`) from `6` to `4` (or `10 Hz -> 15 Hz`? No: `6` ticks = 10 Hz → `8` or `10` ticks = 7.5 / 6 Hz with scaled damage per pulse)** | **p95: -0.40 to -0.70 ms \| p99: -0.55 to -0.95 ms** | Changes DoT/area pulse cadence from 10 Hz to 6–7.5 Hz (same DPS, slightly chunkier damage numbers). Alters fixed-lap combat signatures — requires rule approval. |
| 3 | **12 Hz Woodcut Rat & Crowd Pose/Transform Cadence at Zoom ≥ 38 m (with smooth Lead Rat)** | **p95: -0.30 to -0.55 ms \| p99: -0.35 to -0.60 ms** | Halves `CrowdFigures` MultiMesh upload rate (`24 -> 12 Hz`) and simplifies distant Colony rat mesh (LOD without fine fur gouges when zoomed out to 43–45 m). Matches the 12 Hz woodcut pose cadence, but distant movement steps at 12 Hz instead of 24 Hz. |
| 4 | **Switch Default Renderer from `forward_plus` to `mobile` (`project.godot:131`)** | **p95: -0.60 to -1.20 ms \| p99: -0.70 to -1.30 ms** | Faster render-pass submission and lower GPU overhead on Forward Mobile, **but** requires checking every custom shader (`colony_cut`, `woodcut_ink`, `outline`, `shadow` hatching) for visual parity. |
| 5 | **Shorter Corpse Keep / Lower Max Active Corpses on Late Street** | **p95: -0.15 to -0.30 ms \| p99: -0.20 to -0.40 ms** | Reduces `Bodies` and `Gnaws` pile counts during sustained 440-crowd carnage, slightly altering visual battlefield persistence. |
| 6 | **Snap 2D `WorldOverlay` Damage-Number Screen Positions to 12 Hz** | **p95: -0.15 to -0.25 ms \| p99: -0.20 to -0.30 ms** | Damage-number rise `t` is already quantized to 12 Hz (`world_overlay.gd:488`); snapping screen projection to 12 Hz cuts `WorldOverlay._draw()` rate by 12× (`144 -> 12 Hz`) at the cost of slight camera-pan judder on floating numbers. |

---

## 7. Work Split for Two Implementers

**Strict file-ownership boundary:** Zero overlapping files between Lane A and Lane B. **All native C++ (`native/src/`) lives exclusively in Lane A.** Boss folders (`bosses/`, `elites/`, `church/`, `first_night/`) are touched only with small, named changes listed explicitly below.

### Lane A — Native C++, Combat Hot Loop, Sim & Normal Baking

**Owned files:**
- `native/src/*` (`street_strikes.cpp`, `street_strikes.h`, `town_targets.cpp`, `colony_step.cpp`, `sim_core.h`, `crowd_infection_sim.cpp`, `register_types.cpp`, plus new `infection_meter.h/.cpp`, `damage_ledger.h/.cpp`, `mesh_normals.h/.cpp`)
- `scripts/components/infection_component.gd`
- `scripts/modes/endless/crowd_infection.gd`, `scripts/modes/endless/crowd.gd`, `scripts/modes/endless/crowd_figures.gd`, `scripts/modes/endless/bodies.gd`, `scripts/modes/endless/gnaws.gd`
- `scripts/modes/endless/street_arms.gd`, `scripts/modes/endless/effects.gd`
- `scripts/game/colony.gd`, `scripts/game/lead_rat.gd`, `scripts/game/round_director.gd`
- `scripts/modes/endless/shroud_meshes.gd`
- *Small named boss-folder edits:* `scripts/modes/endless/bosses/foundry.gd` & `scripts/modes/endless/elites/foundry.gd` (add `_in_flight` dedupe + active-boss priority queue; zero combat-rule changes).

**Ordered steps:**
1. **Step A0 (Instrumentation first):** Add `LAP_COUNTERS` timers for `miasma_us`, `send_houses_us`, `crowd_figures_finish_us`, `crowd_flung_us`, `bodies_prepare_us`, and `shroud_prepare_us` (plus C++ `strikes_variant_calls` counter) and verify baseline signatures match before changing behavior.
2. **Step A1 (Item 1 — Big win):** Implement native `InfectionMeter : Node`, `DamageLedger`, unplated `Crowd` fast path in `StreetStrikes`, remove dead `stats_changed.emit()`, and optimize `Bodies.lay` / `Gnaws.pile`. Run `laps_street_fixed` + `laps_late_fixed` (verify 4 signatures identical).
3. **Step A2 (Item 3 — Native normals & first-death fix):** Implement native `MeshNormals.prepare()` called by `shroud_meshes.gd:70`, add `_in_flight` + priority queue to `bosses/foundry.gd` and `elites/foundry.gd`, and pre-warm `Bodies._prepare()` for `ROBED` roles on idle frames.
4. **Step A3 (Item 4 — Native Miasma, `_look`, dirty `_send_houses`):** Move `LeadRat._update_miasma()` onto `TownTargets` + `StreetStrikes::bite_host`, move `Crowd._look()` gather into `StreetWalk` C++, and dirty-flag `Colony._send_houses()`.
5. **Step A4 (Item 6 — Worker overlap):** Overlap `StreetWalk::advance_motion` + `CrowdFigures` MultiMesh float-buffer packing on a `WorkerThreadPool` task with `ColonySim::finish_colony`. Re-verify all 4 signatures and full regression suite.

### Lane B — Rendering, Draw-Call Batching, Async SVG/Plates, Streaming & 2D HUD

**Owned files:**
- `scripts/perf/perf_run.ps1`, `scripts/modes/endless/tests/rites_flow.gd` (instrumentation / mesh census / `first_night` profile flag)
- `scripts/modes/endless/wide_street.gd`, `scripts/modes/endless/chunk.gd`, `scripts/modes/endless/chunk_stream.gd`, `scripts/modes/endless/colony_cut.gd`
- `scripts/world/fire_props.gd`, `scripts/world/house.gd`, `scripts/game/district.gd`, `scripts/modes/endless/shire/shire.gd`
- `scripts/modes/endless/rites.gd`, `scripts/modes/endless/rite_sign.gd`, `scripts/modes/endless/discovery_art.gd`, `scripts/modes/endless/site_art.gd`, `scripts/modes/endless/site_plates.gd`
- `scripts/ui/world_overlay.gd`, `scripts/ui/hud_marks.gd`, `scripts/modes/endless/chain_marks.gd`, `scripts/modes/endless/meter.gd`
- *Small named boss-folder edits:* `scripts/modes/endless/church/archangel.gd` (pre-warm entry/first-attack pose during spawn telegraph) and `scripts/modes/endless/first_night/first_night.gd` (emit `STREET_PROFILE` when `--profile-1080` is passed).

**Ordered steps:**
1. **Step B0 (Instrumentation first):** Add `LAP_COUNTERS` for `rites_reserve_us`, `proc_deferred` per-Control `_draw()` timers (`hud_marks_draw`, `chain_marks_draw`, `meter_draw`), a sub-breakdown of `LAP_MESH category=other` (dead residents vs `FireProps` vs `"Batch"` vs `House` roofs), and `--profile-1080` on `first_night` in `perf_run.ps1`. Confirm Frame 647/1281 spike attribution and `other` draw counts.
2. **Step B1 (Item 3 — Async SVG & budgeted plates):** Switch `rites.gd:254` to `Sign.attach()`, route `discovery_art.gd` and `site_art.gd` through async worker queues, and gate `DiscoveryArt._warm()` / `SitePlates.turn()` on `PrintBudget.available()`. Verify Frames 647 & 1281 spikes vanish.
3. **Step B2 (Item 2 — Draw calls, shadows & rat primitives):** Route dead residents through `CrowdFigures` `LYING` instead of un-hiding `Skeleton3D` rigs (`wide_street.gd:75`), merge `House._draw_roof_x` into 1 `ArrayMesh`, batch `FireProps` flames/torches (`cast_shadow=OFF` on flames), admit `"Batch"` scenery into `WideStreet`, tighten `directional_shadow_max_distance` (`110 -> ~70 m`), and split `ColonyCut` adult mesh by gouge family (cutting ~700k–850k degenerate tris). Visual diff + `laps_late_fixed` verification.
4. **Step B3 (Item 5 — 2D `proc_deferred`):** Cache `WorldOverlay` text widths & `crowd_host` ref, two-pass flight batching (circles then icons), switch `ChainMarks` crown from 144 Hz `queue_redraw()` to transform positioning, and skip no-op 12 Hz redraws in `HudMarks` & `Meter`. *(When Lane A lands `DamageLedger`, wire `WorldOverlay` to consume the flat buffer in a 10-line handoff PR.)*
5. **Step B4 (Item 7 — Idle-frame streaming):** Move visual `ChunkStream` `furnish`/`scenery`/`retire` steps onto non-tick frames and amortize `queue_free()` retirement across 4–6 idle frames. Final full preset verification (`laps_street_fixed`, `laps_late_fixed`, `boss_quarantine_master`, `duel_archangel`, `duel_gatewarden`, `first_night`).

---

## 8. What You Could Not Measure (and the Probes That Would)

| Blind Spot | Why It Was Unmeasured | Exact Counter / Probe Needed |
|---|---|---|
| **`first_night` frame times & lesson hitches** | `scripts/perf/perf_run.ps1:31` omits `--profile-1080`, so the 261 s run emitted zero `STREET_PROFILE` / `STREET_WORST` lines (and failed 5/61 gameplay checks). | Add `--profile-1080 --profile-from=0` to `first_night` in `perf_run.ps1`, plus per-lesson `FIRST_NIGHT_LESSON_PROFILE` p95/p99/worst lines. |
| **First 8 seconds of boss/duel presets** | `boss_quarantine_master`, `duel_archangel`, and `duel_gatewarden` all hardcode `from=8.0`, hiding spawn-time pose cuts, banner telegraphs, and first-death hitches. | Add `--profile-from=0` (and a separate `from=0..8` warmup summary alongside steady-state `from=8.0`) plus `BOSS_CUT_HIT` / `BOSS_CUT_MISS` (`Foundry.now()` main-thread fallback) counters. |
| **Untimed `callbacks` spikes on Late L2 Frames 647 & 1281 (`~10–12 ms`)** | `Rites.reserve()`, `LeadRat._update_miasma()`, `BiteComponent.step_swipe()`, and `Colony._send_houses()` have no `LAP_COUNTERS` scopes. | Wrap `rites_reserve_us`, `miasma_us`, `swipe_us`, `send_houses_us`, `crowd_flung_us`, and `crowd_figures_finish_us` in `PerfCounters` (Step A0 / B0). |
| **Non-`overlay_draw` half of `proc_deferred` (`~0.5–0.7 ms`)** | Only `overlay_draw` and `ink_flush` are timed inside `proc_deferred`. | Add `PerfCounters` around `HudMarks._draw`, `ChainMarks._draw`, `ChainMarks._draw_crown`, `Meter._draw`, `Rites.marks._draw`, and `RoundDirector._register_id`. |
| **Sub-breakdown of `LAP_MESH category=other` (`1,748` surfaces / `634` shadow casters)** | `LAP_MESH` groups all non-`wide`/`crowd`/`colony` nodes into one `other` bucket, and our audit runs did not re-run a debug mesh dump. | Extend `LAP_MESH` to tag `other` by owner (`dead_resident_rig`, `fire_props`, `chunk_batch_scenery`, `house_roof_x`, `props_with_children`, `vfx`). |
| **GPU pass-level breakdown (shadow vs opaque vs rim vs 2D `msaa_2d=2`)** | `LAP_COST` reports only total `gpu` median/p95 (`RenderingServer` timestamp total), not per-render-pass GPU time, and host contention inflated our GPU readings by ~1.5 ms. | Capture one quiet-machine Vulkan timestamp breakdown (Godot Visual Profiler / RenderDoc single-frame capture of Late L2 frame ~839) showing ShadowMap vs DepthPrepass vs Opaque vs Rim vs 2D MSAA Resolve in ms. |
| **Clean quiet-machine baseline on this host** | Concurrent host activity during the measurement window inflated p95/p99 by `+2.2 to +3.5 ms` vs `brief.md`’s quiet medians, and C: free space reached `10.1 GB` after `duel_gatewarden`, precluding repeat runs. | Re-run the 3+3 alternating fixed-lap baseline once host load is quiet and C: has >15 GB free before merging Step A1 / B1 so before/after deltas are strictly apples-to-apples. |
