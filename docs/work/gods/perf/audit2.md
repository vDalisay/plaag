# Performance Audit 2 — Drastic Optimization Plan (2026-12-15)

**Scope:** Read-only audit and baseline measurement on the merged Lane A + Lane B worktree (`gods-perf`, Godot 4.6.3 Forward+, Vulkan 1.4.341, NVIDIA GeForce RTX 3070, 1920×1080 packed release). No game code was edited.

**Headline verdict:**
- **Baseline medians (3 alternating fixed-step runs each):**
  - `laps_late_fixed` Lap 1: **p95 = 15.67 ms**, **p99 = 20.41 ms**
  - `laps_late_fixed` Lap 2: **p95 = 20.30 ms**, **p99 = 24.43 ms**
  - `laps_street_fixed` Lap 1: **p95 = 11.10 ms**, **p99 = 18.47 ms**
  - `laps_street_fixed` Lap 2: **p95 = 10.06 ms**, **p99 = 18.50 ms**
- **50% reduction targets (against this baseline):**
  - Late Lap 1: **p95 <= 7.84 ms**, **p99 <= 10.21 ms**
  - Late Lap 2: **p95 <= 10.15 ms**, **p99 <= 12.22 ms**
  - Owner's standing targets (late street, 1080p): **p95 <= 8.0 ms**, **p99 <= 11.0 ms**.
- **Can we beat 50% off without changing any game rule or the look?** **Yes.** The main plan below (7 items across native C++, threading, amortisation, batching, scene-tree pruning, and render/draw-call cuts — all bit-identical in rules and visuals) projects **Late Lap 2 p95 = 7.5–8.5 ms (-58% to -63%)** and **p99 = 9.5–11.0 ms (-55% to -61%)**, **Late Lap 1 p95 = 6.0–7.0 ms** and **p99 = 8.0–9.5 ms**, and **Street Lap 1/2 p95 = 5.0–6.0 ms / p99 = 7.0–8.5 ms** — clearing the 50% mandate and reaching the owner's 8 ms / 11 ms standing targets.

---

## 1. Baseline

Release pack built first with `neon_run.ps1 pack`:
- **Pack run ID:** `20261215-082901-43976-0ee8dc0e` (PASS, 68.78 s) — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-082901-43976-0ee8dc0e/release_pack/godot.log)

> [!NOTE]
> One initial `laps_late_fixed` attempt (`20261215-083026-36856-a4f29bfe`) exited abnormally (`FAIL endless 60.97s exit -1066598273`, empty stdout/stderr, no `godot.log`). All 6 subsequent alternating runs passed with `failed=0` and **100% identical deterministic simulation signatures** across all three repeats (`laps_street_fixed`: Lap 1 `2577598181`, Lap 2 `2763012653`; `laps_late_fixed`: Lap 1 `2154779250`, Lap 2 `2938553636`).

### Fixed-Step Baseline Table (144 fps fixed cadence, 1440 frames / 600 physics ticks per lap)

| Preset | Run | Run ID | Lap 1 p95 (ms) | Lap 1 p99 (ms) | Lap 2 p95 (ms) | Lap 2 p99 (ms) | Log |
|---|---|---|---:|---:|---:|---:|---|
| `laps_street_fixed` | 1 | `20261215-083154-37356-15c36468` | 12.23 | 18.73 | 12.06 | 19.03 | [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-083154-37356-15c36468/endless/godot.log) |
| `laps_street_fixed` | 2 | `20261215-083502-48060-eb1fa8e4` | 11.10 | 18.47 | 10.06 | 18.23 | [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-083502-48060-eb1fa8e4/endless/godot.log) |
| `laps_street_fixed` | 3 | `20261215-083717-47508-38d4bf28` | 9.48 | 15.84 | 10.02 | 18.50 | [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-083717-47508-38d4bf28/endless/godot.log) |
| **`laps_street_fixed`** | **Median** | — | **11.10** | **18.47** | **10.06** | **18.50** | Spread: L1 2.75 / 2.89; L2 2.04 / 0.80 |
| `laps_late_fixed` | 1 | `20261215-083356-38276-75ab3426` | 15.74 | 20.77 | 20.30 | 25.74 | [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-083356-38276-75ab3426/endless/godot.log) |
| `laps_late_fixed` | 2 | `20261215-083613-42304-9d1fa626` | 14.91 | 19.15 | 19.96 | 24.10 | [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-083613-42304-9d1fa626/endless/godot.log) |
| `laps_late_fixed` | 3 | `20261215-083805-14488-dda982ee` | 15.67 | 20.41 | 20.46 | 24.43 | [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-083805-14488-dda982ee/endless/godot.log) |
| **`laps_late_fixed`** | **Median** | — | **15.67** | **20.41** | **20.30** | **24.43** | Spread: L1 0.83 / 1.62; L2 0.50 / 1.64 |

### Diagnostic Non-Pinned Cross-Check (`laps_street`, wall-clock, `Run.pinned = false`)
To test whether the ~18.5 ms `process` p99 spike was purely a `Run.pinned` artifact:
- **Run ID:** `20261215-083918-47000-9c35b633` — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-083918-47000-9c35b633/endless/godot.log)
- **Lap 1 (`2482` frames, `248.2 fps`):** p95 = **8.14 ms**, **p99 = 14.14 ms** (render 1.13/1.68, gpu 1.99/2.42, arms 0.00/0.00).
- **Lap 2 (`1868` frames, `186.8 fps`):** p95 = **10.27 ms**, **p99 = 20.17 ms** (render 1.47/2.01, gpu 2.00/2.46, arms 0.00/0.00, residents 0.74/1.25, draws 1894).
- **Key takeaway:** Unpinning drops Lap 1 p99 by ~4.3 ms (where `Run.pinned` forces synchronous `NavField.join_regions()` and unbounded `wide_street._join()`), **but Lap 2 p99 is STILL 20.17 ms even in real live play with zero late perks**. The `process -> frame_pre_draw` p99 cliff is a real gameplay problem, not just a harness artifact.

---

## 2. Where the Frame Goes

### 2.1 Late Lap 2 Phase Split (Median of 3 `laps_late_fixed` runs: `20.30 ms` p95, `24.43 ms` p99)

All `LAP_PHASE` columns are conditional means over the exact same frames ([rites_flow.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/tests/rites_flow.gd#L18-L94)); they sum directly to `frame`:

| Frame Group | Frames (Ticks) | Total (ms) | Driver+Front | Phys Callbacks | Native Sim | Flush+Servers | **Process → Pre-Draw** | Draw (`pre→post`) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| **Idle (non-tick)** | 840 (0) | **6.51** | 0.39 | 0.00 | 0.00 | 0.00 | **2.76** | **3.37** |
| **Tick** | 600 (600) | **15.75** | 0.26 | **7.38** | **0.54** | 0.15 | **3.31** | **4.07** |
| **Top 5% (`>= p95`)** | 73 (56) | **23.87** | 0.31 | **7.67** | 0.43 | 0.14 | **10.60** | **4.48** |
| **Top 1% (`>= p99`)** | 16 (13) | **31.38** | 0.30 | **7.43** | 0.44 | 0.14 | **18.49** | **4.56** |
| *Compare: Street L2 Top 1%* | *16 (4)* | *22.55* | *0.23* | *0.64* | *0.02* | *0.03* | ***18.60*** | *3.03* |

- **GPU is not the bottleneck:** GPU median/p95 is **3.65 / 4.24 ms** (render CPU median/p95 = **2.27 / 2.97 ms**, 2.70M primitives, 2,188 draw calls).
- **Godot 3D PhysicsServer is negligible:** `servers` is **0.06 ms** (p95 0.09 ms). Moving physics to a separate thread saves ~0 ms.
- **Two distinct cliffs dominate p95 and p99:**
  1. **The 15–19 ms `Process → Pre-Draw` cliff (~16 frames/lap on BOTH Street and Late):** accounts for **59%** of Late Lap 2 p99 frame time (18.49 / 31.38 ms) and **82%** of Street Lap 2 p99 frame time (18.60 / 22.55 ms), firing predominantly on **non-tick frames** on Street (12 of 16 p99 frames!).
  2. **The 9.2 ms Tick-frame cliff + 4.5 ms `draw` + 5.0 ms `arms` p95:** accounts for Late Lap 2's 47.3% frames > 8.33 ms and drives p95 (56 of 73 p95 frames are tick frames where `callbacks` 7.67 ms + `process` 10.60 ms + `draw` 4.48 ms collide).

### 2.2 Tick-Frame Component Breakdown (Late Lap 2, 600 ticks, `callbacks 7.38 + native 0.54 = 7.92 ms`)

| Subsystem | Mean / tick (ms) | Median / p95 (ms) | Code Location | Primary Cost Driver |
|---|---:|---:|---|---|
| **Crowd** | **2.78** | 2.10 / **5.28** | [crowd.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd.gd#L1212-L1316), [crowd_minds.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_minds.gd#L94-L613), [street_walk.cpp](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/native/src/street_walk.cpp#L394-L476) | `StreetWalk::advance()` calls back into GDScript (`minds.act`, `_resolve`, `stuck`, `give_way`, `_draw_person`) for ~73 people/tick (`440/6`); `people.duplicate()` every tick; `people.erase(p)` O(N) on death; 24 Hz redraw at 45 m zoom; `_run()` does 10-ray `nav.is_blocked_xy` + `paths.steps_at` + `query_crowd` in GDScript. |
| **Effects** | **1.94** | 1.82 / **3.95** | [effects.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/effects.gd#L208-L487) | Up to 6 area pulses/tick (`AREA_STEP`) calling `pulse()` -> `infection.catch_plague()` -> synchronous death cascades (`RoundDirector._on_died` -> `motes.drop` -> `birth()` -> `colony.spawn_pup()` -> **`_sync_params()` rebuilding 22- and 17-element arrays on every single pup birth** -> `crowd._fall()` -> `people.erase()`). |
| **Colony (GDScript + `targets`)** | **1.03** | ~1.00 / ~1.65 | [colony.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/colony.gd#L385-L903), [town_targets.cpp](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/native/src/town_targets.cpp#L14-L43) | `TownTargets::send()` alone is **0.36 ms** (p95 0.45 ms) walking `get_nodes_in_group("townsfolk")`; `_send_corpses()` iterates up to 144 corpses with dynamic `.get("max_meals")`; `_apply_sim_events()` applies bites/deaths/births one-by-one in GDScript; `_sync_params()` runs on every tick AND every birth. |
| **Colony (Native C++)** | **0.54** | 0.51 / **0.67** | [colony_step.cpp](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/native/src/colony_step.cpp#L118-L578), [render_pack.cpp](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/native/src/render_pack.cpp) | Single-threaded main-thread `step_colony` + MultiMesh buffer packing for 660 followers (runs synchronously on physics tick, zero overlap with Crowd/Effects). |
| **Blight Motes** | **0.29** | 0.28 / **0.36** | [blight_motes.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/blight_motes.gd#L208-L406) | Loops 150 `Mote` objects in GDScript at 60 Hz; calls `_upload()` **at 60 Hz** doing up to 300 individual `set_instance_transform`/`set_instance_color` API calls per tick (even though motes animate at 12 Hz!). |
| **Residents (`Townsperson`+`Fear`)** | **0.29** *(Street L2: **0.50**)* | 0.29 / **0.40** | [townsperson.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/townsperson.gd#L320-L427), [fear_component.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/components/fear_component.gd#L43-L108) | ~50–90 active `CharacterBody3D` residents running `move_and_slide()`, `FearComponent` `query_crowd()`, and `_animate()` on physics ticks. |
| **Breeds** | **0.22** | 0.06 / **1.04** | [breeds.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/breeds.gd#L286-L408) | Bloater bursts & Plague-bearer clouds triggering `_strike()` -> synchronous death cascades. |
| **Prey** | **0.21** | 0.21 / **0.25** | [prey.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/prey.gd#L465-L560) | `creatures.duplicate()` every tick; **redraws all MultiMeshes at 60 Hz** when `camera.size < 55.0` ([prey.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/prey.gd#L490)). |
| **Untimed Physics Remainder** | **~0.62** | — | [crowd_infection.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_infection.gd#L10-L14), [infection_component.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/components/infection_component.gd#L121-L140), [rites.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/rites.gd#L343-L360) | **200–400 `CrowdInfection` nodes** enable `_physics_process` once `slow_rate > 0`, calling `WorldOverlay.add_hit()` + `value_changed.emit()` every 60 Hz tick; plus `Rites`, `Discoveries`, `LeadRat`, `BiteComponent`, `Finds`, `VigilanceDirector`, `ChurchSchedule`, `Contagion`. |

### 2.3 What Is Inside `Process → Pre-Draw` (2.76 ms idle / 10.60 ms p95 / 18.49 ms p99)

`LAP_PHASE.process` measures `RenderingServer.frame_pre_draw - SceneTree.process_frame` ([rites_flow.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/tests/rites_flow.gd#L30-L62)). It covers **all `_process()` callbacks + internal process (Tweens) + `call_deferred()` flush + `queue_free()` deletion flush + RenderingServer pre-draw sync/uploads/pipeline compiles**.

Code inspection exposes five major culprits — **and explains why `LAP_COST` hid them**:
1. **`costs.stream` hides the streaming spikes completely:** [rites_flow.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/tests/rites_flow.gd#L488-L503) only appends `stream_us` on **physics frames** and reports **p95** (30th worst of 600 ticks). Walking ~48 m across 28 m chunks triggers **~12–16 chunk load/unload events per lap** — mostly on **idle frames** (and in live play `_is_light()` explicitly skips physics frames!). So 12–16 huge chunk spikes land squarely in the **16-frame p99 bucket** while `stream` p95 reads only `0.95 ms`.
2. **Synchronous `NavField.join_regions()` & `NavField.bake()` in pure GDScript:**
   - Every chunk finish (`_finish_chunk()`) or unload (`_schedule()`) sets `dirty = true` -> `needs_field = true` ([chunk_round.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/town/chunk_round.gd#L343-L351)).
   - In `Run.pinned`, line 349 runs `_colony.install_nav(_bake(bounds, regions))` **synchronously on the main thread**. `NavField.join_regions()` ([nav_field.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/nav_field.gd#L412-L434)) copies `56×56` wall cells (`_solid`, `_push_x`, `_push_z`) + `28×28` flow cells across ~30–35 loaded chunks = **~137,000 GDScript iterations / ~713,000 PackedArray ops (~10–16 ms on main thread!)**, followed by `ColonySim::set_nav_grid()` + `StreetWalk::set_walls()` copying ~110k cells.
   - In **both live and pinned play**, `chunk.stock()` ([chunk.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/town/chunk.gd#L413)) runs `region.bake(bounds, _blockers)` synchronously on the main thread!
3. **Chunk build, teardown (`old.queue_free()`), `WideStreet._join()`, and `InkStyle._flush` bursts (BOTH live & pinned!):**
   - `chunk_round._advance_chunk()` ([chunk_round.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/town/chunk_round.gd#L189-L219)) runs 1–3 stages per idle frame: `build_house` (instantiating house + 5–7 shopfront `.glb`s + `wind_mesh.gd` vertex scans), `dress_ground` (`GroundScatter.build()` doing hundreds of `is_free()` O(blockers) tests + first-visit `StreetGround.lay()` 784-vert noise mesh), `place_scenery` (first-visit synchronous `MeshBatcher.merge(_yard_parts)` over 20+ props + `ArrayMesh.add_surface_from_arrays`; in `Run.pinned` also blocks on scenery worker thread via `scenery_joined(true)`), and `_spawn_resident` (instantiating rigged `Townsperson` `.glb` + `Skeleton3D` + `AnimationPlayer`).
   - `wide_street._join()` ([wide_street.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/wide_street.gd#L121-L145)) uses `budget_us = 1 << 40` (unbounded!) in `Run.pinned`, joining every house/scenery mesh in one frame and duplicating multi-surface `ArrayMesh`es.
   - **`InkStyle._flush.call_deferred()`** ([ink_style.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/style/ink_style.gd#L65-L85)) fires right after `_process()` for every newly added `GeometryInstance3D` and `AnimationPlayer`, converting materials and attaching `PoseStepper` + `VisibleOnScreenNotifier3D` + calling `_player.advance(0.0)`.
   - **`old.queue_free()`** ([chunk_round.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/town/chunk_round.gd#L315-L317)) frees an entire retired Chunk tree (~150+ nodes, 4–5 rigged `Townsperson`s, `StaticBody3D`s, `MultiMeshInstance3D`s) in one `SceneTree` deletion flush right before `frame_pre_draw`.
4. **`StreetArms._process()` (Late Lap 2 only: `arms` p95 = 5.00–5.17 ms, hidden `_index()` extra):**
   - `_index()` ([street_arms.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/street_arms.gd#L362-L392), called at L704 **before `last_us` starts at L711!**) scans up to 520 `townsfolk` + `indoors` every 0.12 s, calling `get_node_or_null(^"Infection")` and allocating a fresh Dictionary of cell arrays.
   - On `strike` frames (`0.09–0.24 s`), `rat_wheel` + `_roll_tick` + `_flight_tick` + `_drain` deal up to `HIT_BUDGET = 26` synchronous `_hit()` -> `inf.bite()` calls inside `_process()`, triggering 15–26 full synchronous death cascades in one render frame (**5.0+ ms p95**, likely **6–9 ms at p99**).
5. **Unbounded background printers + 144 Hz 2D redraws + potential Vulkan pipeline compiles:**
   - `PrintBudget.available()` ([print_budget.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/print_budget.gd#L27-L33)) checks `RunClock.now_ms() != _start`. Because `Run.pinned` steps `RunClock` in discrete 6.94 ms frames, `now_ms()` never changes mid-frame — allowing `Foundry.turn()` ([foundry.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/bosses/foundry.gd#L107-L126)), `Plates` ([plates.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/plates.gd#L320-L331)), and `SitePlates.turn()` ([site_plates.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/site_plates.gd#L70-L84)) to run up to 4 uncapped `ArrayMesh` / `ImageTexture` uploads in one idle frame.
   - `WorldOverlay._process()` ([world_overlay.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/ui/world_overlay.gd#L107-L115)) calls `queue_redraw()` on **every single frame (144 Hz)** whenever the camera moves, while `project.godot:133` enables `msaa_2d = 2` (4× MSAA on the 2D canvas).
   - **What is still unknown inside `process`:** Exact ms split between `chunk_round` (`join_regions` vs `_advance_chunk` vs `_index_chunks`), `wide_street._join`, `street_arms._index`/`body`, `InkStyle._flush`, `old.queue_free()` deletion flush, `Foundry`/`SitePlates` uploads, and any Vulkan pipeline compile/sync wait inside `frame_pre_draw`. See Section 6 for the exact Step-0 probe.

### 2.4 Main-Thread Node Tick Census (Code Audit of All 154 `_(physics_)?process` Scripts in `scripts/`)

| Category | Node / Script | Active Count (Late Lap 2) | Cadence | Needed Every Frame? |
|---|---|---:|---|---|
| **Crowd `Infection`** | [crowd_infection.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_infection.gd#L10-L14) | **200–400** (when `slow_rate > 0`) | `_physics_process` (60 Hz) | **No.** Batch in one C++ SoA loop (or 10–12 Hz tick) + aggregate `WorldOverlay` hits. |
| **Streamed Residents** | [townsperson.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/townsperson.gd#L320), [fear_component.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/components/fear_component.gd#L43), [infection_component.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/components/infection_component.gd#L121), [ink_style.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/style/ink_style.gd#L119) (`PoseStepper`) | **~50–90 active** (of ~120–160 loaded; rest paused by `_rest_far`) = **~200–350 callbacks** | 3× `_physics_process` + 1× `_process` each | **No.** Resident `PoseStepper` runs 144 Hz just to accumulate `_acc` (can centralize at 12 Hz); `Townsperson` off-screen or calm indoors doesn't need 60 Hz `move_and_slide()`; `FearComponent` can batch natively. |
| **Chunk `Scrap`s** | [scrap.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/scrap.gd#L52) | **~30–35** (1/chunk, never culled by `WideStreet`!) | `_process` (144 Hz) | **No.** Replace with 1 pooled `ScrapField` manager (like `BlightMotes`) or shader bob + 10 Hz distance check. |
| **Chunk Ambient** | [chimney_smoke.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/world/chimney_smoke.gd#L73), [sway.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/world/sway.gd#L99), [ripples.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/world/ripples.gd#L49), [fire_light.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/world/fire_light.gd#L73) | **~15–25 in view** at 45 m zoom (*~130+ at < 40 m zoom!*) | `_process` (144 Hz) | **No.** `ChimneySmoke`, `Ripples`, `FireLight` step at 12 Hz; centralize into 1 manager ticking at 12 Hz. |
| **Core Sim Controllers** | `Colony`, `Crowd`, `Effects`, `Breeds`, `BlightMotes`, `Prey`, `Rites`, `Discoveries`, `Finds`, `VigilanceDirector`, `ChurchSchedule`, `LeadRat`, `BiteComponent`, `Contagion` | **14–15** | `_physics_process` (60 Hz) | Yes (except `BlightMotes`/`Prey` visual uploads and `Contagion`/`Vigilance` can be native/cheaper). |
| **Frame / UI / VFX Singletons** | `Run`, `InkStyle`, `Round`/`ChunkRound`, `WideStreet`, `StreetArms`, `Bodies`, `Gnaws`, `RatBurst`, `FallenRats`, `Chain`, `Rage`, `Rites`, `ChurchSchedule`, `Vfx`, `GameFeel`, `FollowCamera`, `ParchmentOverlay`, `RoundDirector`, `HUD`, `HudMarks`, `HudHealth`, `ChainMarks`, `RageMark`, `Plates`, `Meter`, `WorldOverlay`, `LeadRat`, `LeadFigure` | **~28–30** | `_process` (144 Hz) | Most are cheap (<0.02 ms), **except** `ChunkRound`, `WideStreet`, `StreetArms`, `Vfx`, `WorldOverlay`, `ChainMarks`, `Plates`, `Bodies`. `Gnaws._process` only increments `_clock` (can read `Run.now_ms()` and disable `_process`!). |
| **Total Active Callbacks** | — | **~300–550 `_physics_process` / tick; ~110–170 `_process` / frame** | 60 Hz / 144 Hz | **>80% of per-node callbacks can be eliminated or batched natively.** |

### 2.5 Native C++ (`native/src/`) Inventory & Untapped Headroom

`plaag_native` ([register_types.cpp](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/native/src/register_types.cpp#L21-L35)) currently exports 10 classes across 20 `.cpp` files:
- **Already native:** `ColonySim` (SoA swarm physics/follow/surge/feeding/combat/spatial hash/MultiMesh pack in `colony_sim.cpp`, `colony_step.cpp`, `follow.cpp`, `movement.cpp`, `combat.cpp`, `crowd.cpp`, `surge.cpp`, `houses_feeding.cpp`, `nav_grid.cpp`, `render_pack.cpp`), `TownTargets` (`town_targets.cpp`), `StreetWalk` & `StreetWalker` (`street_walk.cpp`), `StreetCopies` (`street_copies.cpp`), `StreetPoseBuffer` (`street_pose_buffer.cpp`), `AreaSheet`, `EffectSlots`, `InkMotes`, `WindowCut`.
- **Untapped native opportunities (the biggest wins in this codebase):**
  1. **`NavField` (`bake`, `join_regions`, `apply_blockers`, `replace_blockers`):** still 100% GDScript despite `NavGrid` already existing in `native/src/nav_grid.cpp`!
  2. **`StreetWalk` AI (`CrowdMinds` + `CrowdPaths` + `CrowdDoors` spatial search):** `StreetWalk::advance()` already owns the 440-person loop and wall/neighbor grids, yet calls back into GDScript (`Callable::call`) ~73+ times/tick for every AI decision!
  3. **Unified Native Target & Infection Grid (`TownTargets` + `StreetArms._index` + `Effects.pulse` + `CrowdInfection` DoT):** currently 4 separate systems (`TownTargets`, `StreetArms._index`, `Contagion`, `Vfx._stir_water`) each independently scan `get_nodes_in_group("townsfolk")` and build separate grids!
  4. **Threading (`WorkerThreadPool` / C++ `std::thread`):** `ColonySim::step_colony()` is pure SoA math on POD vectors (`SimCore`), zero SceneTree access — only `upload()` touches `MultiMesh`! It can run on a worker thread overlapping Crowd/Effects (and/or parallelize the 660–1,400 rat update loop across 2–4 worker slices).
  5. **`BlightMotes`, `Bodies`, `Prey`:** small POD SoA loops still written in GDScript with per-instance `MultiMesh` calls.

---

## 3. The Plan (Ranked by Expected Gain at Late Lap 2 p99, Then p95)

All 7 items preserve every game rule and the exact 12 fps woodcut look.

### Rank 1 — Eliminate the 15–19 ms `Process → Pre-Draw` p99 Cliff (Native `NavField` + Bounded/Amortised Chunk Streaming & Teardown)

- **Evidence:**
  - `LAP_PHASE` Late Lap 2 p99: `process = 18.49 ms` (Street Lap 2 p99: `18.60 ms` on 12/16 idle frames; live `laps_street` Lap 2 p99: `20.17 ms`).
  - [nav_field.gd:46-88, 412-434](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/nav_field.gd#L412-L434): pure GDScript nested loops (`56×56` + `28×28` per chunk × ~35 chunks = ~137k iterations).
  - [chunk_round.gd:189-219, 315-351](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/town/chunk_round.gd#L310-L352): synchronous `_bake` in `Run.pinned`, synchronous `region.bake()` in `chunk.stock()`, synchronous `scenery_joined(true)`, synchronous `old.queue_free()` of whole chunks, 2–3 chunk stages per frame.
  - [wide_street.gd:121-145](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/wide_street.gd#L121-L145): unbounded `1 << 40` join budget in `Run.pinned`; duplicates multi-surface `ArrayMesh`es.
  - [ink_style.gd:65-85](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/style/ink_style.gd#L65-L85): unbounded deferred `_flush()` converting every newly added mesh/rig in one frame.
  - [print_budget.gd:27-33](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/print_budget.gd#L27-L33): `RunClock.now_ms()` doesn't advance inside a pinned frame, allowing 4 uncapped `Foundry`/`SitePlates`/`Plates` uploads per idle frame.
- **Why it costs:** Every chunk load/unload causes a burst of GDScript rasterization/copying (`NavField`), `.glb` tree instantiation + `GroundScatter` + `MeshBatcher.merge`, deferred material conversion (`InkStyle`), unbounded `WideStreet` batching, and full-chunk `queue_free()` teardown — colliding into 12–16 frames per lap of 15–19 ms spikes.
- **The change (concrete):**
  1. **Native `NavFieldOps` (Lane A, `native/src/nav_field_ops.cpp`):**
     - Move `NavField.bake(rect, blockers, margin)` and `NavField.join_regions(rect, regions)` into C++ (`memcpy` row-by-row per chunk, 16-byte/SIMD-friendly byte/float copies -> **< 0.15 ms total** instead of 10–16 ms, making both pinned and worker paths instantaneous!).
     - Add `ColonySim.set_nav_grid_from_native(nav_ops)` and `StreetWalk.set_walls_from_native(nav_ops)` sharing the backing `std::shared_ptr<const NavGridData>` instead of marshaling `Dictionary` + copying 4 `PackedArray`s across GDExtension twice per chunk event!
     - Pre-compute `NavField` blocker rasterization inside `chunk.stock()` via the C++ `bake()` (< 0.05 ms instead of 1–2 ms).
  2. **Strict per-frame streaming & teardown amortization (Lane B):**
     - **Step 0 first:** instrument `process` breakdown (Section 6) to verify exact ms of every sub-stage on the 16 p99 frames.
     - **Pre-warm all 9 chunk `Yard` meshes & `StreetGround` surfaces** at round load (during loading screen) so first-visit `MeshBatcher.merge(_yard_parts)` (`chunk.gd:431`) and `StreetGround.lay()` (`street_ground.gd:25-41`) NEVER run mid-lap.
     - **Move `GroundScatter.build()` transform computation** to a `WorkerThreadPool` task (passing `bounds`, `doors`, `houses`, `_blockers` POD arrays; returning `Dictionary[kind -> PackedVector3Array/Transform3D]`), then apply 1 `MultiMesh.set_buffer()` per frame on main thread.
     - **Chunk teardown amortization:** instead of `old.queue_free()` deleting 150+ nodes in one frame (`chunk_round.gd:317`), pop retired chunks into a `dismantle` queue that detaches & frees 1 house/resident subtree (or ~15–20 nodes) per idle frame, keeping `delete_queue` under 0.3 ms.
     - **Cap `chunk_round._advance_chunk()`** to 1 stage per frame (never 2–3 in one frame), and keep `wide_street._join()` capped by count (e.g., max 2 roots/frame in pinned mode instead of `1 << 40`, preserving determinism via fixed count rather than wall-clock `usec`!).
     - **Pre-convert cached kit/prop materials once** on `_warm_kit` load so `InkStyle._flush()` becomes a near-no-op (`has_meta(&"ink_ready")`), and cap `PrintBudget` to 1 upload per idle frame using `Time.get_ticks_usec()` (live) / fixed `1` upload (pinned).
- **Expected gain (Late Lap 2):** **p99: -9.5 to -13.0 ms** (mid **-11.0 ms**); **p95: -3.0 to -4.5 ms** (mid **-3.8 ms**). **Confidence: Medium-High** (Step 0 probe will confirm if any portion of the 18.5 ms is Vulkan pipeline compile rather than chunk/nav/teardown).
- **Risk to rules/look & proof:** Zero rule or visual change. Deterministic count-based caps in `Run.pinned` preserve exact `signature` (or match deterministic chunk availability); verify with `RITES_FLOW` checks, `laps_street_fixed` + `laps_late_fixed`, and screenshot diff.
- **Verification:** Re-run 3× `laps_street_fixed` and 3× `laps_late_fixed`; watch `LAP_PHASE p99 process` drop from `18.5 ms` to `<= 4.5 ms` (and on Street from `18.6 ms` to `<= 2.5 ms`).

---

### Rank 2 — Native Unified Target/Infection Index + Batched Effects, StreetArms & Death Cascade

- **Evidence:**
  - Late Lap 2: `effects = 1.94 ms` mean / **3.95 ms p95**; `arms = 0.86 ms` mean / **5.00 ms p95** (plus unmeasured `_index()` at [street_arms.gd:704](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/street_arms.gd#L702-L711)); `breeds = 0.22 / 1.04 ms`; untimed `CrowdInfection._physics_process` (~200–400 nodes) = **~0.45 ms/tick**.
  - [colony.gd:893-902](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/colony.gd#L893-L902): **every single `spawn_pup()` calls `_sync_params()`**, allocating & comparing 22- and 17-element GDScript arrays + calling `Run.stat("swarm_bite_scale")`.
  - [crowd.gd:1949](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd.gd#L1949) (`_send_off`): `people.erase(p)` is an O(N) linear scan of 440 elements on every death.
  - [infection_component.gd:88-96, 121-140, 260-290](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/components/infection_component.gd#L121-L140): per-hit `WorldOverlay.add_hit()`, per-tick `value_changed.emit()`, per-death `get_tree().call_group("street_arms", "colony_kill", ...)`.
- **Why it costs:** A single `StreetArms` strike frame (`HIT_BUDGET = 26`) or `Effects` area pulse (`AREA_STEP = 6`) deals 20–50 hits in GDScript, triggering 15–26 synchronous full death cascades (group calls, signal storms, O(N) `people.erase`, per-birth `_sync_params`, `motes.drop` O(150) merge scans, VFX/overlay calls), PLUS 200–400 `CrowdInfection` nodes ticking DoT individually every 60 Hz physics frame.
- **The change (concrete, Lane A):**
  1. **Unified Native Target Spatial Grid (`native/src/target_grid.h/.cpp`, extending `TownTargets`):**
     - Maintain one flat C++ cell grid (4 m cells, updated once per tick from `StreetWalk`'s SoA positions + the ~80 active residents + bosses/prey).
     - **Replaces BOTH `TownTargets::send()` (0.36 ms) AND `StreetArms._index()` (hidden in `process`)** with one O(N) native pass (~0.04 ms).
     - Expose `query_circle(pos, radius, mask, out_indices)` and `nearest(pos, radius, exclude_id)` returning `PackedInt32Array` indices directly in C++ (zero `is_instance_valid`, zero `is_in_group`, zero `Dictionary` cell allocations, zero `get_node_or_null(^"Infection")`).
  2. **Native Crowd Infection & DoT SoA (`native/src/crowd_infection_sim.cpp`, inside `StreetWalk`):**
     - Store `value`, `slow_rate`, `gain_mult`, `flash_from`, `life_id`, `dead` in `StreetWalker` native fields (or flat SoA arrays in `StreetWalk`).
     - **Disable `CrowdInfection._physics_process` permanently for all 440 Crowd members!** Step all active slow-plague DoTs in **one tight C++ loop** (< 0.02 ms vs ~0.45 ms), emitting only a compact `PackedInt32Array` of newly-infected / newly-dead indices and batched damage-number deltas once per tick to `WorldOverlay`!
     - Provide native `apply_area_pulses(areas_packed)` in C++ so `Effects._tick_areas()` and `Breeds._tick_bursts()` evaluate all 6 area circles against the native `TargetGrid` and apply `catch_plague` in C++, returning only the list of killed indices!
  3. **Fix synchronous cascade amplifiers:**
     - **Dirty-flag `Colony._sync_params()`**: compute & call `sim.configure()` at most ONCE per physics tick (never inside `spawn_pup` / `spawn_adult_at`, and cache `Run.stat("swarm_bite_scale")` instead of calling `get_node_or_null("/root/Run")` on every birth).
     - **O(1) swap-remove in `Crowd.people`**: store `int people_index` on `StreetWalker` so `_send_off(p)` / `leave(p)` is O(1) swap-with-back instead of O(440) `people.erase(p)` (order-independent or compact once per tick if deterministic order needed).
     - **Direct reference instead of `get_tree().call_group("street_arms", "colony_kill", ...)`**: cache `street_arms` ref on `RoundDirector` / `InfectionComponent` and batch `payout` / `motes.drop` / `birth` across kills in the same frame (e.g., aggregate `WorldOverlay.add_hit` and `Vfx.play` rate-limits before emitting).
     - **Amortise `StreetArms` strikes across frames (zero rule change to DPS/reach):** when `beat_left <= 0`, spread `forms[key]` / `_flails` / `_roll_tick` hits using existing `HIT_BUDGET` or run `StreetArms` combat in `_physics_process` with native `TargetGrid` sweeps so render frames don't eat 5 ms death storms.
- **Expected gain (Late Lap 2):** **p99: -3.0 to -4.5 ms** (mid **-3.6 ms**); **p95: -3.5 to -5.0 ms** (mid **-4.2 ms**). **Confidence: High.**
- **Risk to rules/look & proof:** Must preserve exact damage, reach, hit budgets, `AREA_STEP = 6`, `DEPTH = 4` recursion guard, and death order/payouts. Prove with all existing Endless gameplay tests (`rites_flow`, `colony_check`, `endless_modes`), matching kill/birth/blight counts, and `laps_late_fixed` checks.
- **Verification:** `effects` tick mean `1.94 -> <= 0.35 ms` (p95 `3.95 -> <= 0.70 ms`), `arms` p95 `5.00 -> <= 0.85 ms`, untimed physics `0.62 -> <= 0.20 ms`.

---

### Rank 3 — Move Crowd AI & Decisions (`CrowdMinds`, `CrowdPaths`, `CrowdDoors` Search) into C++ `StreetWalk`

- **Evidence:**
  - Late Lap 2: `crowd = 2.78 ms` mean / **5.28 ms p95** (Street Lap 2: `1.51 / 2.68 ms`).
  - [street_walk.cpp:394-476](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/native/src/street_walk.cpp#L394-L476) + [crowd.gd:1278-1284](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd.gd#L1278-L1284): every tick, `crowd.gd` allocates `people.duplicate()` (440 refs), builds a 16-key `Dictionary`, and `StreetWalk::advance()` calls back into GDScript via `Callable::call()` for ~73 thinkers/tick (`minds.act`), plus `unwall`, `stuck`, `give_way`, `make_room`, `_resolve`, `_draw_person`, `_draw_plate`!
  - [crowd_minds.gd:428-570](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_minds.gd#L428-L570): `_run()` runs a 10-direction loop calling `nav.is_blocked_xy()` (×20), `paths.steps_at()` (×11), and `_colony.query_crowd()` in GDScript; `_charge()`/`_hold()` calls `_colony.nearest_rat()`, `walk.wall_ahead()`, `paths.toward()`, and `walk.steer()` — crossing C++ -> GDScript -> C++ **multiple times per person**!
  - [crowd_minds.gd:384-390](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_minds.gd#L384-L390): `startle()` does an O(440) linear scan of `crowd.people` in GDScript up to 3 times/tick!
- **Why it costs:** Every `Callable::call()` from GDExtension into GDScript marshals Variants and re-enters the VM. Multiply by 73 thinkers + ~400 draws/flung/resolve calls per tick, plus GDScript math in `_run`/`_charge`/`_hold`/`_march`/`_mill`/`startle`, and Crowd burns 2.8 ms mean / 5.3 ms p95 on CPU.
- **The change (concrete, Lane A):**
  1. **Port `CrowdMinds` core state machine into `native/src/street_walk.cpp` (`crowd_ai.cpp`):**
     - Pass `ColonySim *` (for direct zero-overhead `plaag::query_crowd` & `nearest_follower` in C++, zero Dictionary allocation!), the shared `NavGridData` pointer (for direct `is_blocked` & `resolve`), `StreetWalk`'s own `street_distances` array (eliminating `paths.steps_at()`/`paths.toward()` GDScript calls!), and a flat `doors` POD array (`pos`, `normal`, `barred`, `id`) plus `boss_positions` & `incoming_volleys` POD arrays.
     - Execute `MARCH`, `MILL`, `ALARM`, `ARM`, `PANIC` (`_run` 10-ray scorer!), `SHELTER` (door seek + approach), `CHARGE`, `HOLD` (`LINE`/`FLANK`), `ESCORT`, `REEL`, `unwall`, `stuck`, `give_way`, `make_room`, and `startle` (using `StreetWalk`'s existing spatial cell hash instead of O(440) scan!) **100% inside C++**.
     - Call back into GDScript **ONLY** on rare state-transition events (door step-in/bar, `begin_strike`/`begin_swing`, `POST` for special hosts/Elites, area-specific folk hooks like fishwife gut fling / corpse-bearer drop — which only run for those specific roles/areas, ~0–3 calls/tick instead of 73+!).
  2. **Move `_draw_person` and `_step_flung` transform/pose packing into `StreetWalk::advance()`:**
     - `StreetWalk` already holds `StreetPoseBuffer` references (see `crowd_figures.gd:72`); pack all visible walkers + props + flung bodies directly in C++ with zero GDScript `_draw_person` callbacks, and eliminate `people.duplicate()` by iterating stable index slots.
  3. **Keep `crowd.dice` determinism:** pass/mirror a deterministic SplitMix/PCG seed or exact RNG step for C++ decisions so pinned replays remain deterministic.
- **Expected gain (Late Lap 2):** **p99: -2.0 to -2.5 ms** (mid **-2.2 ms**); **p95: -2.2 to -3.0 ms** (mid **-2.6 ms**). (Street Lap 2 `crowd` drops from `1.51/2.68 ms` to `~0.25/0.40 ms`.) **Confidence: High.**
- **Risk to rules/look & proof:** Behavior parity across all Crowd states (`MARCH`, `MILL`, `ALARM`, `PANIC`, `CHARGE`, `LINE`/`FLANK`, `SHELTER`, `REEL`, `POST`). Prove with `rites_flow`, `first_night`, `probe_street`, and dedicated unit tests comparing native vs GDScript steering/alarm/flee outcomes. (Note: **do NOT touch `elites.gd` or `elites/`** — `POST` keeps its callback for Elite hosts untouched.)
- **Verification:** `crowd` tick mean `2.78 -> <= 0.45 ms`, p95 `5.28 -> <= 0.85 ms`.

---

### Rank 4 — Render CPU & Draw-Call Reduction (`colony_cut.gd` Rim Split + `WideStreet` Batching + 2D Redraw Throttling)

- **Evidence:**
  - Late Lap 2: `draw = 4.07 ms` tick mean, **4.48 ms p95**, **4.56 ms p99**; **2,188 draw calls**, **2.70M primitives**; GPU median/p95 = **3.65 / 4.24 ms** (Street Lap 2: `draw = 2.72–3.03 ms`, 1,656 draws, 1.21M primitives).
  - [colony_cut.gd:299, 807-810](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/colony_cut.gd#L807-L810): `cut()` ALREADY builds `[skin, marks]` separately (`skin` = `HIDE`/`LIMB` needing bone rim; `marks` = fur gouges, splashes, scars, ears, eyes, tail, buboes, sores, crown that `colony_cut_rim.gdshader` collapses to degenerate zero-area triangles!), then merges them into 1 surface with `body.next_pass = edge` — wasting **~350k–600k+ vertex-shader triangles per frame** at 660 rats (and ~1M+ at 1,400 rats)!
  - [wide_street.gd:161-177](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/wide_street.gd#L161-L177): skips all `wind_mesh.gd` props (awnings, signs, flowering weeds, trees, stalls — ~10–15 individual `MeshInstance3D`s per chunk × ~16 visible chunks = **~200–250 unbatched draw calls**), and each chunk owns its own `Ground_stone`, `Ground_tuft`, `Ground_cart_rut`, `Ground_straw`, `Ground_scrap`, `WornSetts`, `ChimneySmoke`, `Sway`, `Water_Quay` `MeshInstance3D`/`MultiMeshInstance3D` nodes (**~150–250 more draw calls** across 16–20 visible chunks!).
  - [world_overlay.gd:107-115](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/ui/world_overlay.gd#L107-L115) & [chain_marks.gd:133, 213](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/chain_marks.gd#L184-L218): both trigger `queue_redraw()` on **every single frame (144 Hz)** when the camera pans (even when no numbers/flights are on screen in `WorldOverlay`!).
- **Why it costs:** 2,188 draw calls (main + shadow + depth prepass + `next_pass` rim passes) saturates Godot's main-thread render-list building, culling, and Vulkan command recording (`render CPU = 2.27/2.97 ms`, `draw = 4.07–4.56 ms`).
- **The change (concrete, Lane B):**
  1. **Complete `colony_cut.gd` 2-surface rim split (Lane A — zero cross-lane coupling with `colony.gd`; 0% visual diff, noted in Lane B handover §5):**
     - In `ColonyCut.bake()`, emit surface 0 = `skin` (`HIDE` + `LIMB`, material `body` with `next_pass = edge`) and surface 1 = `marks` (`PLAIN`/`CUT`/`EYE`/`PATCH`/`HOLLOW`, material `body_no_rim` with `next_pass = null`).
     - Assign per-surface materials (`set_surface_override_material(0, body)` and `set_surface_override_material(1, body_no_rim)`, clearing `material_override`) in `ColonyCut.ink()` and update `endless/colony.gd:192` (`print_rage`) to iterate both surface materials instead of `mmi.material_override`. Cuts Colony rim primitives by ~60–70% (-350k to -600k tris/frame) with **bit-identical output**.
  2. **Consolidate chunk ground/scatter & wind props into street-wide `MultiMesh`es in `WideStreet`:**
     - Register chunk `Ground_stone`, `Ground_tuft`, `Ground_cart_rut`, `WornSetts` transforms into **one global `MultiMesh` per scatter kind** (4 draw calls total instead of `4 × 16 = 64`!).
     - Batch `wind_mesh.gd` props (awnings, signs, weeds, trees) into `WideStreet` `StreetCopies` batches keyed by `(mesh, wind_material, cast_shadow)` — the vertex shader (`ink_cloth.gdshader`) uses `MODEL_MATRIX` / world-space wind already (verify per-instance phase uses world position, zero visual change!), eliminating **~200–300 draw calls**!
     - Merge identical material `Yard` / `Batch` surfaces across chunks where possible, and hide `StreetFigures` / `CrowdFigures` / `RiteFigures` empty `MultiMeshInstance3D` batches (already partially done — audit `BlightMotes`, `RatBurst`, `FallenRats`, `Stains`, `Vfx` to ensure `visible = false` whenever `visible_instance_count == 0`).
  3. **Skip empty 144 Hz 2D canvas redraws:**
     - In `WorldOverlay._process()`: if `_numbers.is_empty() and _flights.is_empty() and _vignette <= 0.0` and no active boss/siege bars exist, **do not call `queue_redraw()` on camera movement** (clear once when becoming empty).
     - In `ChainMarks._process()`: only redraw `_top` (crown) when the pixel-rounded screen position actually changes by >= 0.5 px or count/tilt changes (already quantized, add 0.5 px deadband).
- **Expected gain (Late Lap 2):** **p99: -1.0 to -1.6 ms** (mid **-1.3 ms**); **p95: -1.1 to -1.7 ms** (mid **-1.4 ms**); draw calls `2,188 -> ~1,100–1,350`, primitives `2.70M -> ~2.0–2.2M`. **Confidence: Medium-High.**
- **Risk to rules/look & proof:** Zero gameplay risk. Prove bit-identical look with before/after pixel diff on `colony_cut` and wide street screenshots (`--screenshot=`).
- **Verification:** Check `primitives`, `draws`, `render`, `gpu`, and `LAP_PHASE draw` on `laps_late_fixed` and `laps_street_fixed`.

---

### Rank 5 — Colony Bridge Consolidation + Overlapped/Parallel `ColonySim::step` (`WorkerThreadPool` / Native Thread)

- **Evidence:**
  - Late Lap 2: `sim = 1.56 ms` mean / **2.32 ms p95**, comprising **1.03 ms GDScript wrapper** (`targets` 0.36 ms + `_send_corpses` + `_sync_params` + `_apply_sim_events`) + **0.54 ms native `ColonySim::step()`**.
  - [colony_step.cpp:118-578](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/native/src/colony_step.cpp#L118-L578): `step_colony(SimCore &c, float delta)` operates strictly on C++ `std::vector` SoA arrays (`Rats`, `NavGrid`, `SpatialHash`, `folk_x/z`, `corpse_x/z`) — **zero Godot SceneTree or RenderingServer calls**! Only `upload()` (`render_pack.cpp`) touches `MultiMesh::set_buffer()`.
  - [colony.gd:550-710](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/colony.gd#L700-L710): `_send_corpses()` iterates up to 144 corpses in GDScript using dynamic `.get("max_meals")` and `is_in_group()`, and `_apply_sim_events()` loops every bite/death/birth one-by-one.
- **Why it costs:** Running `ColonySim::step_colony()` synchronously on the main thread wastes 0.54 ms (scaling linearly toward 1.1+ ms at 1,400 rats with Living Tide!), while the GDScript bridge spends 1.03 ms marshaling targets, corpses, params, and events back and forth across GDExtension.
- **The change (concrete, Lane A):**
  1. **Split `ColonySim::step(delta)` into `begin_step(delta)` (enqueues `step_colony` + CPU buffer packing onto `WorkerThreadPool` or persistent C++ worker thread) and `finish_step()` (waits if needed, calls `MultiMesh::set_buffer()` on main thread, flushes events):**
     - Kick `colony.begin_step(delta)` at the **start** of the physics tick (high `process_physics_priority = -100`, right after `LeadRat` moves and `TargetGrid` updates).
     - While `step_colony` (0.54 ms) runs on a worker thread, the main thread runs `Crowd`, `Effects`, `Prey`, `Residents`, `Rites`!
     - At the **end** of the physics tick (`process_physics_priority = +100`), `colony.finish_step()` joins (already complete -> ~0.01 ms wait!), uploads the pre-packed `PackedFloat32Array` buffers to `MultiMesh`, and applies bite/death/birth events!
     - **Determinism guarantee:** Because `begin_step` snapshots `lead`, `TargetGrid`, `corpses`, `zones`, and `params` before launching the worker, the worker result is **bit-for-bit identical** to synchronous `step_colony()` regardless of thread timing (only wait-time changes, never simulation outputs!).
     - *(Bonus for 1,400-rat Living Tide)*: inside `step_colony`, parallelize the read-only neighbor/movement force pass across 2–4 worker slices using `WorkerThreadPool::add_group_task` when `r.count >= 400`.
  2. **Native corpse snapshot & event batching:**
     - Track corpses in a native C++ registry (registered on `add_corpse`/`remove_corpse` instead of scanning `get_nodes_in_group("corpses")` with `.get("max_meals")` every tick).
     - Apply `ColonySim` bite events directly into `StreetWalk`'s native `CrowdInfection` SoA when the target is a `StreetWalker` (only returning non-Crowd targets — residents/bosses — to GDScript!).
- **Expected gain (Late Lap 2):** **p99: -0.9 to -1.2 ms** (mid **-1.0 ms**); **p95: -1.0 to -1.4 ms** (mid **-1.2 ms**). (Scales even larger at 1,400 rats: -2.0+ ms!) **Confidence: High.**
- **Risk to rules/look & proof:** Must ensure no script mutates `ColonySim` rats (`add_rat`/`kill_rat`/`hit_circle`/`query_crowd`) while `step_colony` is in flight: enforce a `finish_step()` barrier automatically at the top of any mutating/querying `ColonySim` method (or schedule `Crowd`/`Effects` queries against the pre-step snapshot hash, which is read-only and double-buffered!). Verify with `colony_check`, `rites_flow`, and identical `signature` in `laps_late_fixed`.
- **Verification:** `sim` main-thread time `1.56/2.32 ms -> <= 0.30/0.45 ms`, `LAP_PHASE native` main-thread time `0.54 -> <= 0.10 ms`.

---

### Rank 6 — Native `BlightMotes` + `Prey` + `Bodies` + Scene-Tree `_process`/`_physics_process` Pruning

- **Evidence:**
  - Late Lap 2 tick components: `motes = 0.29 ms` (p95 0.36 ms), `prey = 0.21 ms` (p95 0.25 ms), `residents = 0.29 ms` (Street Lap 2: **0.50 ms**, live Street Lap 2: **0.74/1.25 ms**).
  - Idle `process` baseline: **2.76 ms** on Late Lap 2, **1.66 ms** on Street Lap 2 — fed by ~110–170 active `_process()` nodes every frame at 144 Hz (Section 2.4).
  - [blight_motes.gd:208-406](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/blight_motes.gd#L208-L406): 150 motes stepped in GDScript + 300 individual `set_instance_transform`/`set_instance_color` calls **at 60 Hz** instead of `set_buffer()` at 12 Hz.
  - [scrap.gd:52-79](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/scrap.gd#L52-L79): ~30–35 `Scrap` nodes tick `_process` at 144 Hz across all loaded chunks (never culled by `WideStreet`).
  - [ink_style.gd:100-131](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/style/ink_style.gd#L100-L131): every resident's `AnimationPlayer` gets its own `PoseStepper` node running `_process` at 144 Hz.
  - [chimney_smoke.gd:73](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/world/chimney_smoke.gd#L73), [ripples.gd:49](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/world/ripples.gd#L49), [sway.gd:99](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/world/sway.gd#L99), [gnaws.gd:31](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/gnaws.gd#L31): per-chunk `_process` overhead every frame.
- **Why it costs:** Death by a thousand GDScript `_process`/`_physics_process` callbacks and per-instance `MultiMesh` API calls every tick/frame.
- **The change (concrete):**
  1. **Native `MoteField` & `BodyFieldSim` (Lane A, `native/src/mote_field.cpp`):**
     - Move `BlightMotes` physics, nav-wall check, Lead pull, `ColonySim` spatial-hash pickup (direct C++ call, zero `PackedVector3Array` marshal!), merge-target search, and `MultiMesh::set_buffer()` packing into C++. Pack/upload buffer only on 12 Hz pose boundaries or when a mote is actively flying/popping (`motes`: `0.29 ms -> ~0.02 ms`).
     - Move `Bodies` 12 Hz aging/gnawing/transform-packing loop into C++ (`bodies.gd` currently allocates/loops up to 1,344 `Body` objects in GDScript on 12 Hz frames; moving to C++ kills the 12 Hz spike in `process`).
     - Move `Prey` inner movement/nav/pack loop (`prey.gd:478-560`) to C++ (or `StreetPoseBuffer` batching without `creatures.duplicate()`), cutting `prey` from `0.21 ms -> ~0.05 ms`.
  2. **Centralize per-chunk & per-resident `_process` nodes (Lane B):**
     - **Replace per-chunk `Scrap` `_process` with one `ScrapManager`** (144 Hz -> 10 Hz proximity check + shader/12 Hz bob -> eliminates 30–35 `_process` nodes).
     - **Centralize `PoseStepper` into `InkStyle._process()`** ticking registered `AnimationPlayer`s once per 12 Hz beat (eliminates 50–90 `PoseStepper` `_process` nodes + `VisibleOnScreenNotifier3D` per resident; reuse `WideStreet`'s view rect!).
     - **Consolidate `ChimneySmoke`, `Ripples`, `FireLight`** into one 12 Hz ambient ticker on `ChunkRound` (eliminates 15–130 `_process` callbacks/frame).
     - **Disable `Gnaws._process`** (use `Run.now_ms() * 0.001` instead of accumulating `_clock`).
     - **Tighter resident physics culling (`chunk_round._rest_far()` + `townsperson.gd`):** disable `Townsperson._physics_process` when indoors (use a single door-exit timer list on `ChunkRound` instead of ticking 50 indoor `CharacterBody3D`s at 60 Hz!), and batch `FearComponent` updates natively (`residents`: `0.29–0.74 ms -> <= 0.12 ms`).
- **Expected gain (Late Lap 2):** **p99: -0.6 to -0.9 ms** (mid **-0.75 ms**); **p95: -0.8 to -1.2 ms** (mid **-1.0 ms**). (Street Lap 2 gains **-0.8 to -1.2 ms** because `residents` is 0.50–0.74 ms there!) **Confidence: High.**
- **Risk to rules/look & proof:** Zero rule/look change (indoor timers fire at exact same time, 12 Hz animations step identically). Verify with `rites_flow`, `first_night`, and resident/mote unit tests.
- **Verification:** `motes <= 0.03 ms`, `prey <= 0.06 ms`, `residents <= 0.14 ms`, idle `process` drops by `~0.5–0.8 ms`.

---

### Rank 7 — Godot 4.6 Engine & Project Settings Evaluation (Zero Visual/Rule Change Subset)

- **Evidence:**
  - [project.godot:129-135](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/project.godot#L129-L135): currently uses default `rendering/driver/threads/thread_model = 1` (Single-Safe: render commands run synchronously on the main thread, blocking `frame_pre_draw -> frame_post_draw` for `3.3–4.6 ms`!), `renderer/rendering_method = "forward_plus"`, `msaa_2d = 2`, `msaa_3d = 0`, `physics_ticks_per_second = 60` (default).
- **Assessment of every engine setting requested in the brief:**
  1. **`rendering/driver/threads/thread_model = 2` (Multi-Threaded / Separate Render Thread) — TEST IN LANE B (Main Plan):**
     - **How it works:** Moves `RenderingServer` Vulkan command recording (`render CPU = 2.27–2.97 ms`) onto a dedicated render thread overlapping the next frame's CPU physics/process work.
     - **Cost/Tradeoff:** Adds 1 frame of render-queue latency (imperceptible at 144 Hz = ~7 ms) and requires auditing any main-thread `RenderingServer` readbacks (`get_image()`, `viewport_get_measured_render_time_*`, `bake_mesh_from_current_skeleton_pose()` — note `crowd_figures.gd:212` only runs at load, never mid-lap!). Also note `rites_flow.gd:474` awaits `frame_post_draw`, which measures end-to-end frame time; must A/B on Windows RTX 3070 with `laps_late_fixed` and `laps_street_fixed` to verify net wall-clock p95/p99 win and zero Vulkan stalls.
     - **Expected gain (if clean on RTX 3070):** **-0.5 to -1.5 ms** at p95 and p99 on main thread.
  2. **Vulkan Shader / Pipeline Cache Pre-Warming — INCLUDE IN LANE B (Main Plan):**
     - Godot 4.6 Forward+ supports `rendering/rendering_device/pipeline_cache/enable = true` (default on) + pre-warming all street/chunk/weapon/VFX `ShaderMaterial` variants on a hidden 1-frame warmup pass during the loading screen so **zero Vulkan pipeline compiles** happen mid-lap.
     - **Expected gain:** Eliminates 10–30 ms first-encounter p99 spikes on fresh installs / new driver versions.
  3. **`physics/3d/run_on_separate_thread = true` — REJECT (Do NOT enable):**
     - `LAP_PHASE servers` is only **0.06 ms** (p95 0.09 ms). Moving Godot 3D physics to a separate thread cannot save more than 0.06 ms while adding sync overhead and breaking synchronous `CharacterBody3D.move_and_slide()` / `PhysicsDirectSpaceState3D` access in `Townsperson` and `LeadRat`.
  4. **VSync & Frame Pacing (`display/window/vsync/vsync_mode`):**
     - Benchmarks run with VSync off (`--perf` / `laps_*_fixed`). For real players, keeping Adaptive/Mailbox VSync (`VSYNC_MAILBOX` when available, else `VSYNC_ENABLED` in Settings) prevents tearing without stalling at half-refresh, at zero cost to fixed-step benchmarks.
  5. **Settings that change look or rules -> moved to Section 4 (Needs Approval):**
     - `physics_ticks_per_second = 30` + `physics/common/physics_interpolation = true`
     - `rendering/renderer/rendering_method = "mobile"`
     - `rendering/anti_aliasing/quality/msaa_2d = 0`

---

### Summary Roll-Up: Does the Main Plan Reach >= 50% Off and 8 ms / 11 ms?

Because `p95` and `p99` frames combine `callbacks + native + process + draw`, we sum gains conservatively **per phase** (avoiding double-counting overlapping optimizations):

| Metric | Baseline (Median) | 50% Target | Standing Target | Projected After Main Plan (Ranks 1–7) | Reduction |
|---|---:|---:|---:|---:|---:|
| **Late Lap 2 p99** | **24.43 ms** *(bucket mean 31.38)* | <= 12.22 ms | **<= 11.0 ms** | **9.5 – 11.0 ms** | **-55% to -61%** |
| **Late Lap 2 p95** | **20.30 ms** *(bucket mean 23.87)* | <= 10.15 ms | **<= 8.0 ms** | **7.5 – 8.5 ms** | **-58% to -63%** |
| **Late Lap 1 p99** | **20.41 ms** | <= 10.21 ms | <= 11.0 ms | **8.0 – 9.5 ms** | **-53% to -61%** |
| **Late Lap 1 p95** | **15.67 ms** | <= 7.84 ms | <= 8.0 ms | **6.0 – 7.0 ms** | **-55% to -62%** |
| **Street Lap 2 p99** | **18.50 ms** | — *(<= 18.50)* | <= 11.0 ms | **7.0 – 8.5 ms** | **-54% to -62%** |
| **Street Lap 2 p95** | **10.06 ms** | — *(<= 10.06)* | <= 8.0 ms | **5.0 – 6.0 ms** | **-40% to -50%** |

**Bottom line:** Ranks 1–6 alone clear the **50% off** mandate on all four late metrics; Rank 7 (Multi-Threaded render thread, if clean on RTX 3070) pushes Late Lap 2 cleanly **under** the 8 ms p95 / 11 ms p99 standing targets without touching a single rule or visual invariant. If Rank 1's Step-0 probe uncovers an unfixable driver/Vulkan stall inside `process`, or if `draw` stays above 3.0 ms without a separate render thread, the first two items in **Needs approval** below close the remaining 1–2 ms immediately.

---

## 4. Needs Approval (Rule or Look Changes — Ranked Apart from Main Plan)

None of these are assumed in Section 3. Each changes either a game rule or the visual look and requires owner sign-off before building:

| Rank | Idea | What Changes (Rule / Look) | Expected Gain (Late Lap 2 p95 / p99) | Evidence |
|---:|---|---|---:|---|
| **A1** | **Step `physics_ticks_per_second` from 60 Hz → 30 Hz with Godot 4.6 `physics_interpolation = true`** | **Rule:** halves physics tick cadence (300 vs 600 ticks/10 s); slightly coarser collision/input quantization; visuals stay smooth via engine transform interpolation. | **-1.0 to -2.0 ms** on top of main plan (or **-3.5 to -5.0 ms** standalone!) | `project.godot` defaults to 60 Hz (`ticks=600` in 10 s at [rites_flow.gd:510](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/tests/rites_flow.gd#L510)); tick frames are 41.7% of frames at 144 fps vs 20.8% at 30 Hz. |
| **A2** | **Unify Crowd, Prey, and VFX redraw rate to 12 Hz at 45 m zoom (`camera.size >= 36` instead of `>= 55`)** | **Look:** drops in-between translation updates at 45 m zoom from 24 Hz (Crowd/VFX) and 60 Hz (Prey) down to the authored 12 Hz woodcut cadence. | **-0.4 to -0.8 ms** (p95 & p99) | [crowd.gd:1264](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd.gd#L1264), [vfx.gd:304](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/vfx/vfx.gd#L304), [prey.gd:490](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/prey.gd#L490). |
| **A3** | **Disable `msaa_2d` (`project.godot:133`: `2` → `0`)** | **Look:** removes 4× MSAA on the 2D HUD/overlay canvas (`WorldOverlay`, `WoundRim`, `Plates`); vector polygon edges (e.g. `wound_rim.gd`) lose MSAA smoothing. | **-0.3 to -0.7 ms** (`draw` / GPU) | [project.godot:133](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/project.godot#L133). |
| **A4** | **Tighten shadow distance / skip Crowd shadow casting at wide zoom (`directional_shadow_max_distance` 110 → 65 m, or shadow-off on Crowd props)** | **Look:** shadows drop off closer to screen edges / smaller props lose cast shadows. | **-0.6 to -1.1 ms** (`draw` & GPU; -400 to -600 shadow draw calls) | [district.gd:101](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/district.gd#L101), [crowd_figures.gd:87, 396](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_figures.gd#L396). |
| **A5** | **Switch renderer from `forward_plus` → `mobile`** | **Look:** Forward Mobile changes render pipeline/buffers; `page.gdshader` normal/depth sampling and lighting parity must be re-verified. | **-0.4 to -0.9 ms** (`draw` / GPU) | [project.godot:131](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/project.godot#L131). |
| **A6** | **Lower Crowd / Bodies `lod_bias` (`3.0 / 1.5` → `1.0 / 0.7`) or add a Colony rat LOD mesh** | **Look:** simpler silhouettes at 45 m zoom (explicitly disallowed without approval). | **-0.3 to -0.6 ms** (GPU / vertex) | [crowd_figures.gd:400](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_figures.gd#L400); 2.70M primitives on Late Lap 2. |
| **A7** | **Shorten corpse `KEEP` lifetime (`90–98 s` → `35–45 s`) & cap (`BODIES` `112` → `64`/role)** | **Rule / Look:** fewer corpses remain on the street over 90 s (affects visual carnage and late feeding). | **-0.2 to -0.4 ms** (draw + `bodies`) | [bodies.gd:10](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/bodies.gd#L10), [crowd_figures.gd:26](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_figures.gd#L26). |

---

## 5. Work Split for Two Implementers (Strictly Non-Overlapping Files)

> [!IMPORTANT]
> - **All native C++ (`native/src/*`, `native/SConstruct`, `bin/*`) belongs exclusively to Lane A.**
> - **Neither lane touches `scripts/modes/endless/elites/` or `scripts/modes/endless/elites.gd`** (reserved for another active lane).
> - **Zero overlapping files** between Lane A and Lane B; both lanes validate independently against `laps_late_fixed` and `laps_street_fixed`.

### Lane A — Native C++ Engine & Simulation Hot Paths

**Owned files (exclusive):**
- `native/src/*`, `native/SConstruct`, `bin/*`
- `scripts/game/nav_field.gd`
- `scripts/game/colony.gd`, `scripts/modes/endless/colony.gd`, `scripts/modes/endless/colony_cut.gd`
- `scripts/modes/endless/crowd.gd`, `scripts/modes/endless/crowd_minds.gd`, `scripts/modes/endless/crowd_paths.gd`, `scripts/modes/endless/crowd_doors.gd`, `scripts/modes/endless/crowd_person.gd`, `scripts/modes/endless/crowd_infection.gd`, `scripts/modes/endless/crowd_figures.gd`
- `scripts/components/infection_component.gd`, `scripts/game/round_director.gd`
- `scripts/modes/endless/effects.gd`, `scripts/modes/endless/breeds.gd`, `scripts/modes/endless/blight_motes.gd`, `scripts/modes/endless/prey.gd`, `scripts/modes/endless/bodies.gd`
- `scripts/modes/endless/street_arms.gd`, `scripts/modes/endless/titan.gd`
- `tests/test_native_perf.gd` *(new unit/parity test)*

**Execution order:**
1. **Step A0 (Instrumentation):** Add lightweight microsecond counters inside `NavField.join_regions()` / `bake()`, `StreetArms._index()`, `Colony._sync_params()` (call count + us), `CrowdMinds.act()` (call count + us), and `CrowdInfection._physics_process()` (active count + us), exposed via static/property getters and printed on a 1-line summary at lap end (or read by Lane B's probe when merged). Establish exact pre-change counts.
2. **Step A1 (Native `NavFieldOps` + zero-copy nav sync — Rank 1 C++ half):** Implement `bake()` and `join_regions()` in C++ (`native/src/nav_field_ops.cpp`), preserving exact `NavField` GDScript signatures so Lane B's `chunk_round.gd` works unchanged. Share `NavGridData` pointer with `ColonySim` and `StreetWalk`.
3. **Step A2 (Unified `TargetGrid` + Native `CrowdInfection` DoT + Cascade fixes — Rank 2):** Extend `TownTargets` into a unified 4 m native spatial grid used by `ColonySim`, `StreetArms`, `Effects`, and `Breeds`. Move `CrowdInfection` DoT ticking & `Effects` area pulses to C++ (disabling `CrowdInfection._physics_process` on all 440 Crowd members). Dirty-flag `Colony._sync_params()`, switch `Crowd.people` to O(1) swap-remove, remove `call_group("street_arms")` per death, and amortise/batch `StreetArms` sweeps.
4. **Step A3 (Native `StreetWalk` AI & Pose Packing — Rank 3):** Port `CrowdMinds` (`_march`, `_mill`, `_run`, `_charge`, `_hold`, `startle`, `unwall`, `stuck`, `give_way`, `make_room`, door seek/approach) and `_draw_person`/`_step_flung` into `native/src/street_walk.cpp` (keeping `POST` callback untouched for `elites.gd` and special hosts). Eliminate `people.duplicate()`.
5. **Step A4 (Overlapped/Parallel `ColonySim::step` + Native Corpse Registry — Rank 5):** Split `begin_step` / `finish_step` on `WorkerThreadPool` (with automatic barrier on any mutating call) + native corpse tracking + direct C++ bite application for `StreetWalker`s.
6. **Step A5 (Native `BlightMotes`, `Bodies`, `Prey` + `colony_cut.gd` 2-surface rim split — Rank 6 C++ half & Rank 4 Colony rim):** Move `BlightMotes` physics/pickup/12 Hz `set_buffer()` pack, `Bodies` 12 Hz pack, and `Prey` movement/pack into C++. Complete the `colony_cut.gd` 2-surface `skin` (with rim) / `marks` (no rim) split and update `endless/colony.gd` `print_rage()` to use per-surface materials (zero overlap with Lane B).
7. **Step A6 (Regression & Parity):** Run `pack`, 3× `laps_late_fixed` + 3× `laps_street_fixed`, plus full Endless/Colony/Rites test suites.

---

### Lane B — Process-Phase p99 Diagnostics, Streaming Amortization, Scene/Render & Engine Settings

**Owned files (exclusive):**
- `tests/rites_flow.gd`
- `scripts/town/chunk_round.gd`, `scripts/town/chunk.gd`, `scripts/town/kit_builder.gd`, `scripts/town/street_ground.gd`, `scripts/world/ground_scatter.gd`
- `scripts/modes/endless/round.gd`, `scripts/modes/endless/wide_street.gd`, `scripts/modes/endless/print_budget.gd`, `scripts/modes/endless/plates.gd`, `scripts/modes/endless/site_plates.gd`, `scripts/modes/endless/bosses/foundry.gd`
- `scripts/style/ink_style.gd`, `scripts/style/ink.gd`
- `scripts/game/district.gd`, `scripts/game/townsperson.gd`, `scripts/components/fear_component.gd`, `scripts/game/scrap.gd`, `scripts/world/chimney_smoke.gd`, `scripts/world/fire_light.gd`, `scripts/world/sway.gd`, `scripts/world/ripples.gd`, `scripts/world/crows.gd`, `scripts/modes/endless/street_crows.gd`, `scripts/modes/endless/gnaws.gd`
- `scripts/ui/world_overlay.gd`, `scripts/modes/endless/chain_marks.gd`, `scripts/modes/endless/rage_mark.gd`, `scripts/vfx/vfx.gd`
- `project.godot`

**Execution order:**
1. **Step B0 (Instrumentation — MUST run first!):** Add the `LAP_PROCESS_TOP` p99 breakdown probe in `tests/rites_flow.gd` + timing hooks in `chunk_round.gd`, `wide_street.gd`, `ink_style.gd`, `plates.gd`, `vfx.gd`, `world_overlay.gd` (exact specification in Section 6). Run `pack` + `laps_street_fixed` + `laps_late_fixed` and **verify the exact ms attribution of all 16 p99 frames** before optimizing.
2. **Step B1 (Streaming, Teardown, `WideStreet`, `InkStyle`, `PrintBudget` — Rank 1 GDScript half):**
   - Pre-warm all 9 chunk `Yard` meshes & `StreetGround` surfaces at load.
   - Move `GroundScatter.build()` transform generation onto `WorkerThreadPool`.
   - Amortise chunk teardown (`dismantle` queue freeing 1 house/resident subtree per idle frame instead of `old.queue_free()` on whole chunk).
   - Cap `chunk_round._advance_chunk()` to 1 stage/frame, cap `wide_street._join()` to a fixed root count (2/frame) in pinned mode, pre-convert `_warm_kit` materials to eliminate `InkStyle._flush` bursts, and cap `PrintBudget` to 1 upload/idle frame.
3. **Step B2 (Render CPU & Draw-Call Cuts — Rank 4 street/UI half):**
   - Consolidate chunk ground scatter (`Ground_stone`, `Ground_tuft`, `Ground_cart_rut`, `WornSetts`) and `wind_mesh.gd` props into street-wide `WideStreet` `MultiMesh`es.
   - Guard empty 144 Hz `WorldOverlay` redraws and add 0.5 px deadband on `ChainMarks` crown.
4. **Step B3 (Scene-Tree `_process` Pruning & Resident Culling — Rank 6 GDScript half):**
   - Replace per-chunk `Scrap`, `ChimneySmoke`, `Ripples`, `FireLight` `_process` with centralized 12 Hz managers; centralize `PoseStepper` in `InkStyle` at 12 Hz; disable `Gnaws._process`.
   - Disable `Townsperson._physics_process` while indoors (drive indoor exit timers from `ChunkRound`).
5. **Step B4 (Engine Settings A/B — Rank 7):**
   - Pre-warm street/weapon/VFX shader pipelines during loading screen.
   - A/B benchmark `rendering/driver/threads/thread_model = 2` (Multi-Threaded) on 3× `laps_late_fixed` and 3× `laps_street_fixed`; keep only if it improves both p95 and p99 with zero visual regression or stability issues.
6. **Step B5 (Regression & Visual Proof):** Run `pack`, 3× `laps_late_fixed`, 3× `laps_street_fixed`, screenshot diff on street & Colony rats, and `first_night`.

---

## 6. What Could Not Be Measured — Exact Counters & Probes to Add

Because this audit was read-only, we could not modify code to add finer brackets inside `LAP_PHASE.process` or `LAP_PHASE.callbacks`. Here is every blind spot and the **exact probe** to add in Step A0 / Step B0:

| # | Unknown / Blind Spot | Exact File & Function to Instrument | Exact Counter / Log Output to Add |
|---|---|---|---|
| **1** | **Split of the 15–19 ms inside `LAP_PHASE.process` (`SceneTree.process_frame → RenderingServer.frame_pre_draw`)** — how much is `_process()` callbacks vs `call_deferred()` (`InkStyle._flush`) vs `queue_free()` deletion flush vs RenderingServer sync / Vulkan pipeline compile? | [tests/rites_flow.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/tests/rites_flow.gd#L18-L94) (`LapPhases`) | Add two `Node`s: `proc_end` (`process_priority = 1000000`, records `after_process = Time.get_ticks_usec()` in `_process`) and a `call_deferred()` scheduled from `process_frame` (`after_deferred = Time.get_ticks_usec()`). Compute per frame: `proc_nodes = after_process - idle`, `proc_deferred = after_deferred - after_process`, `proc_delete_and_sync = draw - after_deferred`. Print `LAP_PROCESS_PHASE` for `idle`/`tick`/`p95`/`p99`! |
| **2** | **Which exact `_process()` subsystem spiked on each of the top 16 p99 frames?** (`costs.stream` was only sampled on physics frames and only reported p95!) | [tests/rites_flow.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/tests/rites_flow.gd#L473-L522), [chunk_round.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/town/chunk_round.gd#L310-L353), [wide_street.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/wide_street.gd#L208-L253), [street_arms.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/street_arms.gd#L695-L796), [ink_style.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/style/ink_style.gd#L74-L85), [plates.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/plates.gd#L319-L366) | Record on **EVERY frame (idle AND tick!)**: `nav_join_us` (around `_colony.install_nav(_bake(...))`), `chunk_step_us` (around `_advance_chunk()` + `build_stage` tag + chunk `kind`), `retire_count` (whether `old.queue_free()` ran), `wide_join_us` & `wide_draw_us`, `arms_index_us` & `arms_body_us`, `ink_flush_us` & `ink_flush_count`, `foundry_us`, `vfx_us`, `overlay_us`. At lap end, sort all 1440 frames and print the **top 16 (`p99`) frames individually**: `LAP_P99_FRAME idx=%d tick=%d frame=%.2f proc_nodes=%.2f def=%.2f del_sync=%.2f nav=%.2f chunk=%.2f(stage=%s) retire=%d wide_j=%.2f arms_i=%.2f arms=%.2f ink=%.2f(%d) foundry=%.2f vfx=%.2f draw=%.2f`. |
| **3** | **Exact `Crowd` internal breakdown (`2.78 / 5.28 ms`):** how much is `StreetWalk::advance` C++ vs `minds.act` GDScript callbacks vs `_draw_person` callbacks vs `people.duplicate()` vs `_look`/`volleys`/`siege`? | [crowd.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd.gd#L1212-L1316) & [street_walk.cpp](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/native/src/street_walk.cpp#L394-L476) | Accumulate `act_calls`, `act_us`, `draw_calls`, `draw_us`, `other_cb_us`, `cpp_walk_us`, `volleys_us`, `look_us` per tick; print `LAP_CROWD_SPLIT` mean/p95 at lap end. |
| **4** | **Exact `Untimed Physics Remainder` (~0.62 ms/tick) & `Effects` cascade split (`1.94 / 3.95 ms`):** how many `CrowdInfection` nodes tick per frame, how many times `_sync_params()` runs per tick, and how much of `Effects` is `pulse` vs `_payout` vs `spawn_pup` vs `crowd._fall`? | [crowd_infection.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_infection.gd), [colony.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/colony.gd#L385), [effects.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/effects.gd#L208-L487) | Add static counters `CrowdInfection.tick_count` & `tick_us`, `Colony.sync_calls` & `sync_us`, `Effects.payout_us`, `Effects.birth_us`, `Effects.pulse_us`, `Crowd.fall_us`; print `LAP_TICK_DETAIL` at lap end. |
| **5** | **Per-category draw-call & primitive census at Late Lap 2 (`2,188` draws, `2.70M` primitives):** how many draws come from `WideStreet`, unbatched `wind_mesh` props, chunk scatter, `Colony` rim pass, `CrowdFigures`, `StreetFigures`, shadows, and 2D HUD? | [district.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/district.gd#L342-L352) + [tests/rites_flow.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/tests/rites_flow.gd#L521) | Call `_print_mesh_census()` once at the midpoint of Lap 2 (extended to group by `WindMesh` / `Ground_*` / `WideStreet` / `CrowdFigures` / `Colony` / `StreetFigures` and count shadow-casting surfaces + `next_pass` materials). |
| **6** | **Render thread (`thread_model = 2`) and `msaa_2d = 0` live impact on RTX 3070:** cannot be predicted purely from static code. | [project.godot](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/project.godot#L129-L135) | Run 3× `laps_late_fixed` + 3× `laps_street_fixed` A/B with `thread_model = 2` in Lane B Step B4; compare `LAP_PHASE draw`, `render`, `gpu`, and wall-clock `p95`/`p99`. |
