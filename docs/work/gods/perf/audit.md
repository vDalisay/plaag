# Plaag Whole-Game Performance Audit (p95 / p99)

**Date:** 2026-12-15  
**Hardware / Target:** 1920x1080, NVIDIA GeForce RTX 3070, Godot 4.6.3 Forward+  
**Primary target (`laps_late`):** **p95 <= 8.0 ms**, **p99 <= 11.0 ms**  
**Verdict:** **FAIL** — `laps_late` currently runs at **p95 12.11–16.93 ms** and **p99 16.73–26.46 ms** (`laps_late_live`: **p95 11.69–15.46 ms**, **p99 14.29–25.81 ms**). Closing the gap requires cutting **~9 ms at p95** and **~15 ms at p99** on physics-tick frames, main-thread spikes, and late-street render load.

---

## 1. Where It Stands

All measurements were run strictly one at a time on a packed release export (`pack`, run `20261215-063356-29952-77a548df`, PASS in 30.93 s) or the preset's own runner build, at 1920x1080 with vsync off.

> **Metric note:** The `laps_*` presets (`tests/rites_flow.gd:325-332`) print **separate `idle` and `physics` frame medians (`p50`)** rather than a single combined frame `p50`, alongside combined frame `p95_ms`, `p99`, `over8.33ms%`, `render` CPU med/p95, `gpu` med/p95, and per-subsystem physics-frame med/p95 (`crowd`, `sim`, `arms`, `stream`). At 120–260 fps with a 30 Hz physics clock, ~12–25% of frames include a physics tick, so **physics-tick frames + periodic spikes completely determine p95 and p99**.

### 1.1 Measured Frame-Time Presets (1920x1080, RTX 3070)

| Scene / Preset | Run / Lap | FPS | `idle` p50 / p95 (ms) | `physics` p50 / p95 (ms) | Combined p95 (ms) | Combined p99 (ms) | Over 8.33 ms | Render CPU p50 / p95 (ms) | GPU p50 / p95 (ms) | Primitives / Draws |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **`laps_late`** (pinned, 660 rats, 20 Perks, Rat Wheel) | R1 L1 | 148.70 | 3.59 / 6.79 | 10.16 / 16.16 | **14.23** | **20.43** | 29.6% | 1.48 / 2.25 | 2.91 / 3.20 | 2.63M / 2014 |
| **`laps_late`** | R1 L2 | 125.79 | 3.94 / 8.44 | 10.52 / 18.49 | **16.22** | **26.46** | 38.8% | 1.72 / 2.46 | 3.34 / 3.49 | 2.61M / 2050 |
| **`laps_late`** (repeat) | R2 L1 | 175.67 | 3.33 / 5.63 | 8.80 / 13.54 | **12.11** | **16.73** | 20.7% | 1.39 / 1.91 | 2.77 / 2.99 | 2.46M / 2067 |
| **`laps_late`** (repeat) | R2 L2 | 119.28 | 4.24 / 8.82 | 11.19 / 17.90 | **16.93** | **24.05** | 45.8% | 1.74 / 2.36 | 3.12 / 3.52 | 2.75M / 2102 |
| **`laps_late_live`** (live workers, 660 rats, 20 Perks) | R1 L1 | 170.54 | 3.45 / 6.40 | 9.17 / 13.47 | **11.77** | **14.29** | 23.9% | 1.41 / 2.07 | 2.86 / 3.12 | 2.43M / 1940 |
| **`laps_late_live`** | R1 L2 | 146.74 | 4.04 / 7.63 | 9.86 / 14.37 | **12.60** | **15.53** | 32.9% | 1.68 / 2.29 | 3.15 / 3.34 | 2.63M / 2120 |
| **`laps_late_live`** (repeat) | R2 L1 | 172.00 | 3.41 / 6.80 | 9.02 / 13.42 | **11.69** | **14.70** | 22.3% | 1.41 / 1.92 | 2.83 / 2.99 | 2.43M / 1976 |
| **`laps_late_live`** (repeat) | R2 L2 | 123.49 | 4.28 / 8.41 | 10.73 / 18.59 | **15.46** | **25.81** | 41.8% | 1.74 / 2.58 | 3.13 / 3.40 | 2.80M / 2162 |
| **`laps_street`** (base Town, 100 rats, 0 Perks) | R1 L1 | 260.55 | 2.69 / 4.27 | 6.22 / 9.08 | 7.68 | 10.39 | 3.0% | 1.14 / 1.47 | 1.97 / 2.03 | 1.34M / 1419 |
| **`laps_street`** | R1 L2 | 216.48 | 3.05 / 4.74 | 7.27 / 10.06 | 9.09 | 18.98 | 7.7% | 1.30 / 1.62 | 1.98 / 2.07 | 1.33M / 1686 |
| **`laps_street`** (repeat) | R2 L1 | 261.49 | 2.67 / 4.68 | 6.10 / 9.78 | 7.75 | 12.18 | 3.5% | 1.13 / 1.60 | 1.96 / 2.02 | 1.32M / 1785 |
| **`laps_street`** (repeat) | R2 L2 | 201.73 | 3.18 / 5.26 | 7.42 / 11.38 | 9.59 | 19.53 | 11.3% | 1.37 / 1.78 | 1.98 / 2.04 | 1.35M / 1717 |

### 1.2 Physics-Frame Subsystem Breakdown (`LAP_COST`, med / p95 in ms)

| Preset | Run / Lap | `crowd` | `sim` | `arms` | `stream` | Sum of 4 medians | `physics - idle` median | **Uninstrumented physics work** |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| `laps_late` | R1 L1 / L2 | 1.56/3.54 · 1.18/3.11 | 1.10/1.93 · 1.22/1.88 | 0.17/1.91 · 0.17/2.24 | 0.02/0.85 · 0.02/1.04 | 2.85 · 2.59 | 6.57 · 6.58 | **3.72 · 3.99 ms** |
| `laps_late` | R2 L1 / L2 | 1.56/3.60 · 1.61/3.97 | 1.07/1.78 · 1.22/1.89 | 0.14/0.65 · 0.15/2.00 | 0.01/0.75 · 0.02/0.90 | 2.78 · 3.00 | 5.47 · 6.95 | **2.69 · 3.95 ms** |
| `laps_late_live` | R1 L1 / L2 | 1.54/3.46 · 1.33/3.19 | 1.17/1.83 · 1.18/1.85 | 0.14/0.53 · 0.15/0.96 | 0.01/0.15 · 0.02/0.15 | 2.86 · 2.68 | 5.72 · 5.82 | **2.86 · 3.14 ms** |
| `laps_late_live` | R2 L1 / L2 | 1.38/3.53 · 1.54/3.83 | 1.12/1.78 · 1.23/1.94 | 0.14/0.95 · 0.16/2.80 | 0.01/0.15 · 0.02/0.31 | 2.65 · 2.95 | 5.61 · 6.45 | **2.96 · 3.50 ms** |
| `laps_street` | R1 L1 / L2 | 1.05/2.42 · 1.04/2.74 | 0.44/0.64 · 0.52/0.68 | 0.00/0.00 · 0.00/0.00 | 0.02/0.80 · 0.02/0.90 | 1.51 · 1.58 | 3.53 · 4.22 | **2.02 · 2.64 ms** |
| `laps_street` | R2 L1 / L2 | 1.06/2.60 · 1.02/2.78 | 0.46/0.70 · 0.56/0.72 | 0.00/0.00 · 0.00/0.00 | 0.02/0.79 · 0.02/0.99 | 1.54 · 1.60 | 3.43 · 4.24 | **1.89 · 2.64 ms** |

Two structural insights jump out of these tables:
1. **Uninstrumented physics-tick work is the single largest hidden cost:** `physics - idle` is **5.5–7.0 ms** median on `laps_late` (and **3.4–4.2 ms** even on `laps_street` with `arms=0`), yet `crowd + sim + arms + stream` accounts for only **2.6–3.0 ms** (`1.5–1.6 ms` on `laps_street`). **2.0–4.0 ms on every physics tick** is spent in other `_physics_process` nodes + Godot 3D PhysicsServer (principally 105+ live `Townsperson` `CharacterBody3D` residents and `effects`/`breeds`/`motes`/`prey`).
2. **Lap 2 regresses on every single run (even `laps_street` with zero weapons):** `p95` degrades by `+1.4–4.8 ms` and `p99` degrades by `+1.2–11.1 ms` from Lap 1 to Lap 2 across all six runs, while primitives climb by `+150k–360k` and draws climb by `+100–270`. This is driven by accumulating lying bodies (`KEEP=90s`), corpses, stains, unmerged chunks, and background Foundry/Church/StreetFigures GPU mesh commits firing right around the 10–25 s window (`rites_flow.gd:269` only warms ~6.5 s before Lap 1).

### 1.3 Cold Loading, Probe, First Night, and Boss Playground Presets

| Preset | Status | Cold `STREET_BUILD` (ms) | Step Breakdown (ms) | Frame Percentiles | Notes |
|---|---|---|---|---|---|
| **`probe_street`** (R1) | FAIL (timeout 420 s) | **6,868** | `crowd=2350`, `chunks=1966`, `arms=910`, `glbs=642`, `rest=518`, `furnish=204`, `prey=199`, `lead=79` | *Not emitted* (timed out at 377.5 s game time / min 6) | Reached Executioner (200 s) + 2 Rage cycles + 12 levels; picker pauses pushed wall time over 420 s before `probe.finish()`. |
| **`first_night`** (R1) | FAIL (60/61 checks, 258.9 s) | *Not logged* | *Not logged* | *Not emitted* | Functional check only (`check_night.gd`); never attaches `probe.gd`. Pre-existing Drunkard swipe-count flake (`bites=3` vs `4`). |
| **`boss_executioner`** (R1) | PASS (69.7 s) | **6,131** | `crowd=2344`, `chunks=1407`, `arms=906`, `glbs=648`, `rest=541`, `prey=207`, `lead=78`, `furnish=0` | *Not emitted* | Runs `playground.gd`; `probe.gd:200` disables itself when `game.playground` is active. |
| **`boss_executioner`** (R2) | PASS (75.1 s) | **5,960** | `crowd=2294`, `chunks=1365`, `arms=876`, `glbs=637`, `rest=517`, `prey=191`, `lead=80`, `furnish=0` | *Not emitted* | Repeatable cold build (~6.0 s even with 0 houses and 0 crowd). |
| **`boss_gravedigger_captain`** (R1) | PASS (70.7 s) | **5,961** | `crowd=2259`, `chunks=1371`, `arms=906`, `glbs=641`, `rest=506`, `prey=193`, `lead=85`, `furnish=0` | *Not emitted* | Confirms all `boss_<kind>` presets run Playground without frame telemetry. |

### 1.4 Commands and Log Paths

- **`pack`**: `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run.ps1 pack` — `builds/test-runs/20261215-063356-29952-77a548df`
- **`laps_late` R1**: `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run.ps1 laps_late` — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-063442-33780-16a8385c/endless/godot.log)
- **`laps_late` R2**: same command — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-063548-13676-6937fae3/endless/godot.log)
- **`laps_late_live` R1**: `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run.ps1 laps_late_live` — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-063648-37048-a36cd6dc/endless/godot.log)
- **`laps_late_live` R2**: same command — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-063751-24408-70e30318/endless/godot.log)
- **`laps_street` R1**: `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run.ps1 laps_street` — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-063853-46508-42333e74/endless/godot.log)
- **`laps_street` R2**: same command — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-063958-39120-d0355b76/endless/godot.log)
- **`probe_street` R1**: `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run.ps1 probe_street` — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-064050-3380-ec126d97/endless/godot.log)
- **`first_night` R1**: `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run.ps1 first_night` — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-064809-37248-310406f9/endless/godot.log)
- **`boss_executioner` R1**: `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run.ps1 boss_executioner` — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-065237-10144-362c1384/endless/godot.log)
- **`boss_executioner` R2**: same command — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-065402-35668-b7c2b27b/endless/godot.log)
- **`boss_gravedigger_captain` R1**: `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run.ps1 boss_gravedigger_captain` — [godot.log](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/builds/test-runs/20261215-065526-39488-b9fab0ed/endless/godot.log)

---

## 2. Findings (Ranked by Expected Gain at p99, then p95)

### F1. Background Foundry, Church, StreetFigures, and Plate Uploads Firing on Physics Frames (and Cutting Off-Area Bosses)
- **Evidence:**
  - `laps_late` Lap 2 spikes to **p99 24.05–26.46 ms** (`laps_late_live` Lap 2 **25.81 ms**, `laps_street` Lap 2 **18.98–19.53 ms**), coinciding with background workers completing and committing meshes 10–25 s after scene load.
  - [bosses/foundry.gd:51-112](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/bosses/foundry.gd#L51-L112): `Foundry.warm()` cuts **all 19 bosses** across every Area + unused Journeyman variants; `Foundry.turn()` calls `k.commit()` on every frame (including physics frames, ignoring `light_frame`).
  - [elites/foundry.gd:120-126](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/elites/foundry.gd#L120-L126): holds `_lock` mutex while calling `k.commit()`, blocking worker threads on main-thread GPU upload.
  - [church/schedule.gd:98-133](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/church/schedule.gd#L98-L133) & [church/schedule.gd:313-315](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/church/schedule.gd#L313-L315): cuts all Church sets (`People`, `Works`, `CherubCast`, `ForswornCast`, `Seraph`) at Round start and uploads one mesh per frame in `_process()` regardless of physics tick.
  - [street_figures.gd:82-129](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/street_figures.gd#L82-L129): cuts Black Mother + Dark Young on Round start and commits meshes in `_process()` even if never picked and without gating off physics frames.
  - [plates.gd:80](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/plates.gd#L80), [plates.gd:147-156](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/plates.gd#L147-L156), [plates.gd:288-295](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/plates.gd#L288-L295): uploads all 23 SVG `ImageTexture`s in a single frame once `_task` finishes; `killer_head()` rasterizes a 6x SVG synchronously on the main thread when Results opens.
  - [picker_emblems.gd:712-721](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/picker_emblems.gd#L712-L721): `glory()` rasterizes 1728x1728 (`108 * 16.0`) SVGs synchronously on the main thread if requested before warm finishes.
- **Why it costs:** Each `ArrayMesh` commit / `ImageTexture.create_from_image()` takes 0.5–4 ms on the render thread and Vulkan staging queue; landing on a 10 ms physics frame directly pushes frames past 20 ms (`p99`). Cutting bosses for other Areas and unpicked Abominations saturates CPU cores during the first 20 s of every run.
- **Fix:**
  1. Gate `Foundry.turn()`, `Church._print(false)`, `StreetFigures._process()`, `Plates` texture upload (1 texture/frame instead of all 23 at once), and `Emblems.take_warm()` on **non-physics frames** (`Engine.get_physics_frames() == _last_phys_frame`) AND a 1.0 ms/frame upload budget.
  2. Scope `Foundry.warm(area_id)` to the current Area's Exterminators (plus `token`), and scope `Church._cut()` to the current Area's Church roster (skip `ForswornCast` outside Countryside, `CherubCast` outside Abbey, defer `Seraph` until 60 s before Archangel).
  3. Defer `Mother`/`Young` cutting in `street_figures.gd` until the player takes a Black Mother Perk (or warm lazily after t=30 s on idle frames).
  4. Release `_lock` in `elites/foundry.gd:120-126` before `k.commit()`.
  5. Cache `Plates.killer_head()` from `_cut` (already printed) instead of calling `_head()` synchronously; pre-warm `glory` at `8.0x` (864x864) on worker threads and cap upload to 1 frame per idle tick.
- **Expected gain:** **3.0–8.0 ms at p99**, **0.5–1.5 ms at p95** (and eliminates main-thread hitches on first boss/picker/death).
- **Risk to look/rules:** None (pure scheduling and scoping; art is identical; `glory` at 864 px still exceeds on-screen card size at 1080p, or keep 16x if Opus wants 4K headroom and upload on worker/idle frames).
- **Verify:** `laps_late`, `laps_late_live`, `laps_street` (compare Lap 2 p99 and `over8.33ms%`).

---

### F2. Uninstrumented Physics-Tick Floor: 105+ Live `Townsperson` `CharacterBody3D` Residents + Per-Resident Material Duplication
- **Evidence:**
  - `physics - idle` median is **5.5–7.0 ms** on `laps_late` and **3.4–4.2 ms** on `laps_street`, leaving **2.0–4.0 ms/tick** unattributed outside `crowd`/`sim`/`arms`/`stream` (Section 1.2).
  - [chunk_round.gd:159-167](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/town/chunk_round.gd#L159-L167): spawns live `Townsperson` (`CharacterBody3D`) residents on every streamed chunk (5x5+ chunks -> 105+ active `CharacterBody3D`s with `FearComponent`, `WeaponComponent`, `InfectionComponent`, `AnimationPlayer`).
  - [townsperson.gd:316-662](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/townsperson.gd#L316-L662) & [fear_component.gd:39-96](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/components/fear_component.gd#L39-L96): every non-rested resident calls `move_and_slide()` (3D physics collision against chunk `StaticBody3D`s), `FearComponent._physics_process`, and `_animate()` at 30 Hz. `_rest_far` does not rest residents in or near view, and [wide_street.gd:68-98](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/wide_street.gd#L68-L98) (`draw_residents`) hides the rig (`model.visible = false`) while leaving the `CharacterBody3D` + components + physics body ticking!
  - [character_model.gd:43-58](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/character_model.gd#L43-L58): `_privatize()` duplicates 5–8 `ShaderMaterial`s per resident the moment it becomes infected (allocating materials & forcing shader/pipeline churn mid-combat).
- **Why it costs:** Running 100+ `CharacterBody3D.move_and_slide()` calls against dozens of chunk `StaticBody3D` house boxes every 33 ms dominates Godot's 3D `PhysicsServer` step and GDScript `_physics_process` dispatch, even though Endless already has the C++ `StreetWalk` + `NavField` crowd engine (`crowd_minds.gd`) that moves 400+ Crowd people in ~1 ms with zero 3D physics bodies.
- **Fix:**
  1. Replace `Townsperson` `move_and_slide()` on streamed Endless streets with `NavField.resolve_xy()` 2D movement (same as `StreetWalker`), disabling their `CollisionShape3D` / `CharacterBody3D` physics collision layer when managed by `ChunkRound` (keep only `LeadRat` + house doors in 3D physics, or migrate chunk residents into `Crowd` directly).
  2. Disable `Townsperson._animate()` and `AnimationPlayer` completely whenever `wide_street` is drawing residents via `CrowdFigures` MultiMesh (`wide_street.gd:68-98`), and stagger `FearComponent` / wandering AI to 5–10 Hz.
  3. Replace `character_model.gd:43-58` `_privatize()` material duplication with Godot 4 `instance uniform float infection_tint` / `set_instance_shader_parameter()` on the shared `ShaderMaterial`.
- **Expected gain:** **3.0–5.0 ms at p99**, **2.5–3.5 ms at p95** (cuts the uninstrumented physics-tick floor in half on both `laps_late` and `laps_street`).
- **Risk to look/rules:** None if `NavField.resolve_xy()` keeps residents outside walls/doors and `instance uniform` reproduces the exact infection tint. (Flag `character_model.gd` tint parity for Opus spot-check.)
- **Verify:** `laps_street` and `laps_late` (watch `physics` median/p95 drop directly toward `idle + crowd + sim`).

---

### F3. `street_arms._process()` Running Combat Sweeps, Death Cascades, Group Scans, and MultiMesh Rebuilds Every Render Frame (140 Hz)
- **Evidence:**
  - `laps_late` `arms` is `0.14–0.17 ms` median but spikes to **1.91–2.24 ms p95**; `laps_late_live` Lap 2 spikes to **2.80 ms p95** (a **17x** p95/p50 spike!).
  - [street_arms.gd:342-377](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/street_arms.gd#L342-L377): `_index()` calls `get_tree().get_nodes_in_group("townsfolk")` (400–540 nodes), reads `global_position`, and allocates a fresh GDScript Dictionary spatial grid every 0.12 s; `around()` allocates a fresh `Array` on every single query (called by `street_arms`, `effects.pulse()`, `breeds`).
  - [street_arms.gd:650-737](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/street_arms.gd#L650-L737): `_process()` runs `_step_flights()`, `_step_jobs()`, `_sweep()`, `_hit()`, `inf.bite()` (triggering synchronous death -> `effects._payout()` -> `motes.drop()` -> `birth()` -> VFX cascades) AND `figures.begin()` / `draw_body()` / `figures.finish()` **every render frame** (~140 Hz!), not stepped to physics or 12 Hz!
  - [street_figures.gd:269-285](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/street_figures.gd#L269-L285): `place()` writes MultiMesh transforms one-by-one via `mm.set_instance_transform()` at 140 Hz instead of batching a `PackedFloat32Array` buffer at 12 Hz.
- **Why it costs:** Every time a Rat Wheel sweep, Lash, Bile, Fuse pup, or Bloater burst lands, the synchronous cascade of `around()` allocations + `get_node_or_null("Infection")` + death payouts + MultiMesh updates runs inside `_process()` and can coincide with a physics tick, adding 2–3 ms to `p95`/`p99`.
- **Fix:**
  1. Move `street_arms` simulation (`_index`, `_step_jobs`, `_step_flights`, `_sweep`) to a fixed-rate step (15 Hz or alternating physics ticks, staggered off `crowd._weigh_contacts` ticks) with a strict per-tick hit/cascade microsecond budget (e.g., stop dequeuing `jobs` past 0.8 ms).
  2. Throttle `figures.begin()` / `draw` / `finish()` in `street_arms.gd` to **12 Hz** (matching the woodcut stepping contract) and reuse a single preallocated scratch `Array` in `around()` instead of allocating per call; store `[person, infection_component, pos_xz]` in `cells` during `_index()` to eliminate repeated `get_node_or_null("Infection")` and `is_in_group("townsfolk")` checks.
  3. Feed `street_arms` spatial queries directly from `Crowd`'s existing native spatial grid (or a C++ `StreetTargets` helper) instead of rebuilding a GDScript Dictionary from `get_nodes_in_group("townsfolk")`.
- **Expected gain:** **1.5–2.5 ms at p99**, **1.2–2.0 ms at p95** (`arms` p95 from `2.0–2.8 ms` down to `< 0.5 ms`).
- **Risk to look/rules:** None; stepping `street_figures` at 12 Hz aligns with `docs/guidance/woodcut-animation.md` ("drawings step at 12 a second"). Verify Rat Wheel / Lash / Bile DPS unchanged via `laps_late` kill/hit telemetry.
- **Verify:** `laps_late` and `laps_late_live` (watch `arms` p95 drop from `1.9–2.8 ms` to `<= 0.5 ms`).

---

### F4. `crowd._weigh_contacts()` 5 Hz GDScript Loop Over All Rat IDs + Per-Tick `walk.set_walls()` Full Array Copy
- **Evidence:**
  - `laps_late` `crowd` median is `1.18–1.61 ms`, but **p95 is 3.11–3.97 ms** (+2.0–2.4 ms periodic spike every 6th physics tick!). Even on `laps_street` (100 rats), `crowd` jumps from `1.04 ms` med to `2.74–2.78 ms` p95.
  - [crowd.gd:1460-1510](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd.gd#L1460-L1510): `_weigh_contacts()` runs at 5 Hz in GDScript, calling `sim.rat_ids()` (660–1,000 IDs), then 4 GDExtension calls per rat (`rat_position`, `rat_state`, `rat_is_pup`, `rat_breed`) = **2,640–4,000 GDScript->C++ marshaling calls in one tick**, plus `TownTargets.nearest_slot()` per rat!
  - [crowd_minds.gd:68](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_minds.gd#L68): `walk.set_walls(nav._solid, ...)` copies the entire town wall `PackedByteArray` (~78 KB on a 5x5 chunk grid) into `StreetWalk` on **every physics tick**, even when `nav` has not changed!
- **Why it costs:** Every 0.2 s, `_weigh_contacts()` turns a 1.4 ms `crowd` tick into a 3.6–4.0 ms spike (directly creating 17% of physics frames — more than enough to own the p95!). Unconditional `set_walls()` adds steady memory bandwidth and copy overhead every tick.
- **Fix:**
  1. Add a single native C++ method on `ColonySim`, e.g. `sim.weigh_contacts(hostile_positions: PackedVector3Array, radii: PackedFloat32Array, weights_by_breed: PackedFloat32Array) -> PackedFloat32Array`, using `ColonySim`'s existing spatial hash (`core.hash`) to accumulate contact weights in ~0.05 ms with zero per-rat GDScript calls.
  2. Track a monotonic `nav_revision: int` on `NavField` (incremented in `bake()` and `apply_blockers()`) and call `walk.set_walls()` in `crowd_minds.gd:68` **only when `nav_revision` changes**.
- **Expected gain:** **1.8–2.5 ms at p99**, **1.5–2.2 ms at p95** (`crowd` p95 drops from `3.5–4.0 ms` to `~1.6–1.9 ms`).
- **Risk to look/rules:** Zero visual change; exact same contact-weight math moved to C++.
- **Verify:** `laps_late`, `laps_late_live`, `laps_street` (watch `crowd` p95 collapse toward `crowd` median).

---

### F5. Unthrottled 140–260 Hz 2D CanvasItem Redraws & 24–30 Hz MultiMesh Rebuilds When `camera.size < 55.0` + Main-Thread SVG Rasterization
- **Evidence:**
  - `laps_late` `idle` (render-only!) frames take **3.33–4.28 ms median** and **5.63–8.82 ms p95** — breaching the 8 ms target even without physics!
  - [tests/rites_flow.gd:238-242](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/tests/rites_flow.gd#L238-L242): street camera sits at **45.0 m** (`< 55.0`), which is also normal gameplay zoom.
  - [world_overlay.gd:97-101](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/ui/world_overlay.gd#L97-L101) & [hud_marks.gd:378-382](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/ui/hud_marks.gd#L378-L382): `if camera == null or camera.size < 55.0 or drawing != _last_drawing: queue_redraw()` forces full 2D HUD and WorldOverlay canvas redraws on **every single frame (140–260 Hz)**!
  - [hud.gd:272, 296](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/ui/hud.gd#L272) & [hud_marks.gd:264](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/ui/hud_marks.gd#L264): `Hud._refresh_boss()` scans `get_nodes_in_group("exterminator")` twice per frame and calls `primary.duplicate(true)` inside `set_boss_bars()` every frame.
  - [chain_marks.gd:99, 123-126, 222](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/chain_marks.gd#L99): calls `queue_redraw()` + `_top.queue_redraw()` on **every frame**; AND has a **cache-warming bug**: line 99 warms digits in `Woodcut.INK` with rim `w=2.3`, while line 222 draws digits in `Woodcut.RED` with rim `w=5.5`, triggering synchronous main-thread `Image.load_svg_from_string()` spikes whenever a new chain digit appears!
  - [meter.gd:254-287](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/meter.gd#L254-L287): synchronously calls `img.load_svg_from_string()` inside `_draw()` when Blight levels up (`red=true` -> `"rim_bone"` + `"red"`) or tail thickness crosses `SMALL`/`BIG`/`HUGE`.
  - [crowd.gd:1265-1267](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd.gd#L1265-L1267) & [prey.gd:490](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/prey.gd#L490): `camera.size < 55.0` doubles Crowd MultiMesh rebuilds to 24 Hz and Prey to 30 Hz instead of 12 Hz.
  - [vfx.gd:335-355](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/vfx/vfx.gd#L335-L355): `_stir_water` calls `get_nodes_in_group("townsfolk")` every 5th frame even on dry Town streets with no water.
- **Why it costs:** Rebuilding 2D CanvasItem command lists (damage numbers, boss bars, ribs, chain digits, emblems) 150–260 times/sec inflates `idle` frame CPU and render CPU; synchronous SVG rasterization inside `_draw()` stalls the main thread for 2–8 ms on chain/level events (p99 spikes).
- **Fix:**
  1. Remove the `camera.size < 55.0` bypass in `world_overlay.gd:99`, `hud_marks.gd:380`, `crowd.gd:1266`, and `prey.gd:490`; step `HudMarks`, `WorldOverlay`, `ChainMarks`, `Crowd._draw_street()`, and `Prey` at **12 Hz** (or dirty-flag `HudMarks`/`WorldOverlay` so static HUD doesn't redraw at all when unchanged).
  2. Fix `chain_marks.gd:99` to warm the exact `(Woodcut.RED, rim=5.5)` variant used at line 222, and pre-warm `meter.gd`'s `"rim_bone"`/`"red"`/size-tier textures on a worker thread (same pattern as `hud_health.gd`).
  3. Cache boss-bar state in `hud.gd` / `hud_marks.gd` without `duplicate(true)` per frame; gate `vfx.gd:_stir_water` on active water/Harbour chunks.
- **Expected gain:** **1.0–2.0 ms at p99** (removes SVG hitches + `idle` tail), **0.6–1.2 ms at p95**.
- **Risk to look/rules:** Stepping `WorldOverlay`, `HudMarks`, `Crowd`, and `Prey` at 12 Hz at 45 m zoom matches Plaag's 12 fps woodcut rule (`docs/guidance/woodcut-animation.md`). **Opus review** recommended to confirm close-up camera motion feel at 12 Hz vs 24 Hz (if 24 Hz travel interpolation is desired for Crowd at 45 m, keep 24 Hz only when `visible_count < 150` or move packing to C++).
- **Verify:** `laps_late` and `laps_street` (watch `idle` p50/p95 and `render` CPU p95 drop).

---

### F6. Geometry, Shadow-Pass, and Draw-Call Bloat (2.43–2.80M Primitives, 1,940–2,162 Draws)
- **Evidence:**
  - `laps_street` (100 plain rats): `1.33M` primitives, `1,419–1,785` draws, `render` CPU `1.13–1.78 ms`, `gpu` `1.96–2.07 ms`.
  - `laps_late` (660 rats + late kit + bodies): **2.43–2.80M primitives**, **1,940–2,162 draws**, `render` CPU **1.91–2.58 ms**, `gpu` **2.99–3.52 ms** (+1.3M tris, +500 draws, +1.4 ms GPU, +0.8 ms render CPU!).
  - **Cause A — Colony rat mesh complexity (needs Opus):** [colony_cut.gd:114-162, 532-791](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/colony_cut.gd#L532-L791) + [colony_cut.gdshader](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/shaders/ink/colony_cut.gdshader) + [colony_cut_rim.gdshader](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/shaders/ink/colony_cut_rim.gdshader): every Adult rat embeds **~653–720 triangles** (all 6 gouge families, 3 splashes, scars, 17 fur locks, 29-tri ears, King crown) rendered **twice** (body + `EDGE` `next_pass`), with `cull_disabled`, running full trait/hash vertex code on collapsed triangles too. 660 rats x ~700 tris x 2 passes = **~924,000 triangles**!
  - **Cause B — Crowd `lod_bias = 3.0` + 90-second lying bodies + non-buffer body updates:** [crowd_figures.gd:26, 321-325, 503-515](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_figures.gd#L310-L329) sets `node.lod_bias = 3.0` on shadow-casting live Crowd batches (forcing LOD 0 on all 300+ visible people in BOTH shadow and main passes) and creates individual `MultiMeshInstance3D` nodes per sleeper (`sleeper()`). [bodies.gd:10, 128-160](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/bodies.gd#L128-L160) retains up to 1,344 full-rig lying bodies for `KEEP = 90–98 s` (driving the Lap 2 +300k tri / +0.4 ms GPU jump) and updates slots in GDScript calling `sim.feed_progress()` + per-instance `set_instance_transform`/`set_instance_custom_data` instead of `set_buffer()`.
  - **Cause C — Unbatched wind props & cross-chunk draw calls:** [wide_street.gd:161-176](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/wide_street.gd#L161-L176) skips any node with `root.get_script() != null`, excluding **every `wind_mesh.gd` prop** (awnings, signs, stalls, trees, weeds — 3–5 per house x 50+ houses) from `StreetCopies` MultiMesh batching, contributing hundreds of draw calls (`1,940–2,162` draws!).
- **Why it costs:** 2.7M triangles and >2,000 draw calls push both the Vulkan render thread (`render` CPU 2.0–2.6 ms) and GPU vertex/shadow stages (`gpu` 3.0–3.5 ms), consuming nearly half the 8 ms frame budget before gameplay even runs.
- **Fix:**
  1. **Non-visual (Astra):** Convert `bodies.gd` to upload via `MultiMesh.set_buffer()` (or a small C++ `StreetPoseBuffer` helper) and only poll `sim.feed_progress()` for corpses with active feeders; allow `wide_street.gd` to batch `wind_mesh.gd` props into `StreetCopies` using a vertex-shader wind sway (uniform time stepped at 12 Hz) instead of per-node `wind_mesh.gd` scripts; cull `bodies` outside `view_rect(6.0)` so off-screen corpses aren't transformed/drawn.
  2. **Visual-touching (Opus):** Reduce `colony_cut.gd` triangle count (e.g., split `EDGE` rim pass to draw only the `HIDE`+`LIMB` sub-mesh — cutting rim vertex count by ~65% with **zero** visual change since non-hide/limb triangles are already collapsed in `colony_cut_rim.gdshader`! — plus add a zoomed-out Colony LOD mesh for `camera.size >= 40 m`); lower `crowd_figures.gd` shadow/body `lod_bias` (e.g., `1.5` live / `0.8` shadow / `0.7` lying bodies) and cap visible lying bodies or shorten `KEEP` (`90 s -> 35 s`) with Opus visual review.
- **Expected gain:** **1.0–1.5 ms at p95 and p99** (`-0.8–1.4 ms` GPU, `-0.5–0.9 ms` render CPU; primitives `2.7M -> ~1.2M`, draws `2,100 -> ~1,100`).
- **Risk to look/rules:** Splitting the rim sub-mesh in `colony_cut.gd` is bit-for-bit visually identical; `lod_bias`, `KEEP` lifetime, and simplified rat LODs **touch appearance -> require Opus**.
- **Verify:** `laps_late` and `laps_street` (check `primitives`, `draws`, `render` CPU p95, `gpu` p95).

---

### F7. `ColonySim` GDScript Bridge Churn & `blight_motes` Per-Mote Native Calls
- **Evidence:**
  - `laps_late` `sim` = `1.10–1.23 ms` med / **1.78–1.94 ms p95** (vs `0.44–0.56 / 0.64–0.72 ms` on `laps_street`).
  - [scripts/game/colony.gd:387-408](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/colony.gd#L387-L408) & [scripts/modes/endless/colony.gd:168-176](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/colony.gd#L168-L176): `_sync_params()` allocates **three Dictionaries** (~35 keys total) and calls `sim.configure()` **every physics tick** AND again on every single `spawn_pup()`/`spawn_adult()`!
  - [scripts/game/colony.gd:486-512](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/colony.gd#L486-L512): `_send_corpses()` iterates `get_tree().get_nodes_in_group("corpses")` (up to 144 nodes) calling dynamic `c.get("max_meals")` and `c.global_position` every tick whenever `colony_feed`/`pups_feed`/`kings_feed` is active.
  - [blight_motes.gd:206-290](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/blight_motes.gd#L206-L290): calls `sim.nearest_follower()` per active mote every physics tick and uploads every mote via per-instance `set_instance_transform` / `set_instance_color` (not `set_buffer()`, not stepped to 12 Hz).
- **Why it costs:** Repeated Dictionary creation, string-key hashing in `ColonySim::configure()` (`native/src/colony_sim.cpp:93-213`), dynamic property lookups, and per-mote GDExtension round-trips add ~0.6–0.9 ms to every late physics tick.
- **Fix:**
  1. Add a dirty flag `_params_dirty` on `Colony` (set when stats, Rage, Bell, Feast, or `_open` change) and pass the few per-tick changing floats (`speed_factor`, `follow_stream_width/length/spacing/alignment/packing`) via a direct native method `sim.set_dynamic_tuning(...)` with zero Dictionary allocations.
  2. Maintain a typed `Array[Node3D]` corpse list updated on add/remove (instead of `get_nodes_in_group("corpses")` + `.get()`), caching `max_meals`.
  3. Batch mote attraction in one native call (`sim.pull_motes(positions, radius) -> PackedInt32Array` or `PackedVector3Array`), and upload `blight_motes` via a single `MultiMesh.set_buffer()` stepped at 12 Hz.
- **Expected gain:** **0.6–1.0 ms at p99**, **0.4–0.8 ms at p95**.
- **Risk to look/rules:** None (pure data-plumbing optimization; 12 Hz mote render matches woodcut stepping).
- **Verify:** `laps_late` and `laps_late_live` (watch `sim` med/p95 and `physics` p95).

---

### F8. Full-Screen `page.gdshader` and Overdrawn `vfx_area.gdshader` / `church/light.gdshader` GPU Cost
- **Evidence:**
  - `laps_late` GPU p95 is **2.99–3.52 ms** at 1080p (2.07M pixels/frame), up from `2.02–2.07 ms` on `laps_street`.
  - [shaders/ink/page.gdshader:109-139](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/shaders/ink/page.gdshader#L109-L139): `lin_depth()` executes a full `INV_PROJECTION_MATRIX * vec4(...)` + perspective divide **5 times per pixel** inside `ink_edges()`, plus another `INV_PROJECTION_MATRIX` at line 169 and `INV_VIEW_MATRIX` at line 204 — even though the camera is **orthographic** (`lin_depth = -(d * INV_PROJECTION_MATRIX[2][2] + INV_PROJECTION_MATRIX[3][2])` is exact in 1 FMA!).
  - [shaders/ink/page.gdshader:326-329](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/shaders/ink/page.gdshader#L326-L329): computes `PROJECTION_MATRIX * (VIEW_MATRIX * vec4(endless_lantern_at, 1.0))` **2,073,600 times per frame in `fragment()`** even though it is frame-constant!
  - [shaders/ink/page.gdshader:220-229](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/shaders/ink/page.gdshader#L220-L229): runs two 4-octave `ink_fbm()` calls per pixel whenever `decay > 0.001`, even under Lantern (`ink_look > 0.5`) where `inked` uses `pre_decay` and overwrites `color` at line 377.
  - [shaders/vfx_area.gdshader:1089-1102](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/shaders/vfx_area.gdshader#L1089-L1102): a 1,105-line 27-branch megashader with `depth_test_disabled` drawn on up to 176 overlapping quads executes `textureLod(depth_texture)` + `INV_PROJECTION_MATRIX` + `INV_VIEW_MATRIX` **BEFORE** `if (page.a < 0.02) discard;` — reconstructing world height on ~80% empty pixels, with no early radial reject (`if (r > 1.05 && k != ...) discard;`).
  - [shaders/church/light.gdshader:260-283](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/shaders/church/light.gdshader#L260-L283): fetches both `depth_texture` AND `screen_texture` before checking `if (d > 2.4) discard;`.
- **Why it costs:** Every pixel on screen pays 15 texture fetches + 7 matrix multiplies in `page.gdshader`, while late-build Miasma/Bile/Wave/Rupture/Seep VFX quads cause heavy pixel overdraw through `vfx_area.gdshader` (contributing directly to the `+1.2–1.5 ms` GPU jump in `laps_late`).
- **Fix:**
  1. In `page.gdshader`: move `endless_lantern_at` projection to `vertex()` as `flat varying vec2 lead_uv`; replace orthographic `lin_depth()` with 1 FMA (`-(d * inv_p22 + inv_p32)` precomputed in `vertex()`, falling back to full multiply only if `PROJECTION_MATRIX[3][3] < 0.5`); skip `decay` `ink_fbm` when `ink_look > 0.5 && pal_keys > 0.5` (or compute `is_red` from `pre_decay` — confirm with Opus).
  2. In `vfx_area.gdshader`: move `if (page.a < 0.02) discard;` **above** line 1089 (before the `depth_texture` fetch and matrix multiplies!), and add an early `if (r > 1.08 && ... ) discard;` before dispatching radial mark functions.
  3. In `church/light.gdshader`: move `texture(screen_texture, SCREEN_UV)` below `if (d > 2.4) discard;`.
- **Expected gain:** **0.5–1.0 ms GPU p95 / p99** (and larger wins during heavy Church/Archangel/Miasma screens).
- **Risk to look/rules:** Moving `lead_uv` to `vertex()`, orthographic `lin_depth`, and early `discard` before depth lookup are **bit-for-bit identical** (zero visual risk). Skipping `decay` fbm under Lantern needs **Opus visual check** on `is_red` threshold parity.
- **Verify:** `laps_late` and `laps_street` (check `gpu` p50/p95).

---

### F9. Boss & Siege Synchronous `NavField.clone()` + `would_seal_pocket()` + Full SDF Rebuild Spikes
- **Evidence:**
  - [nav_field.gd:84-91, 136-229](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/nav_field.gd#L84-L229): `would_seal_pocket()` calls `clone()` (duplicating 4 full PackedArrays covering the whole streamed town — ~700 KB on a 5x5 chunk grid), runs `apply_blockers()`, and allocates two more `f_cols * f_rows` arrays for `_flood_stats()` BFS in GDScript.
  - [gravedigger_captain.gd:123-178, 240-247](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/bosses/gravedigger_captain.gd#L123-L178): `choose_safe_trench()` loops `3 lengths x 6 offsets x 4 tilts` = **up to 72 calls to `nav.would_seal_pocket()` in a SINGLE physics tick**, and `_finish_pending_dig()` re-validates + calls `colony.set_dynamic_blockers()` ([colony.gd:245-282](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/game/colony.gd#L245-L282)) which clones the entire `NavField` again and pushes the full grid across GDExtension to `ColonySim`.
  - [siege_engine.gd:223-237](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/siege_engine.gd#L223-L237): every boulder landing and crumbling triggers `would_seal_pocket()` + `set_dynamic_blockers()`.
- **Why it costs:** A single rejected trench search or boulder impact triggers multi-millisecond main-thread allocations and GDScript BFS loops, causing severe **p99 hitches (4–15 ms)** during Plague Pits / Siege fights.
- **Fix:**
  1. In `nav_field.gd`, implement `would_seal_pocket()` using a **reusable scratch bitset / generation-stamped local window** (e.g., 40x40 cells around `lead_xy`) with zero `clone()` and zero array allocations; stamp candidate cells temporarily into a tiny overlay list checked during BFS.
  2. In `gravedigger_captain.gd:169-177`, cap candidate checks to 4–6 per physics tick across multiple ticks (or move the pocket check + dynamic blocker stamping into `ColonySim` C++).
  3. Add incremental `ColonySim.set_dynamic_blockers(rects)` in C++ so `colony.set_dynamic_blockers()` patches only the affected cells instead of cloning and re-uploading the entire `NavField`.
- **Expected gain:** **4.0–15.0 ms at p99 during Gravedigger Captain and Siege Engine encounters**.
- **Risk to look/rules:** None (preserves exact pocket-safety invariant).
- **Verify:** `boss_gravedigger_captain` (after adding Playground frame telemetry per Section 4) and `probe_street` in Plague Pits.

---

### F10. Periodic `contagion.gd` Full-Townsfolk Scan, `picker.gd` 6-CanvasItem Per-Frame Redraw, `nest_page.gd` 100-Texture Upload, and `bone_burner` Node Churn
- **Evidence:**
  - [contagion.gd:104-156](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/components/contagion.gd#L104-L156): every 1.0–1.5 s scans all 540 `townsfolk`, builds a GDScript Dictionary spatial grid, and calls `get_node_or_null("Infection")` per person.
  - [picker.gd:852-895](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/picker.gd#L852-L895): calls `queue_redraw()` on 6 full-screen CanvasItems on **every frame** while open instead of stepping at 12 Hz.
  - [nest_page.gd:423-424](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/ui/nest/nest_page.gd#L423-L424): creates ~100 SVG `ImageTexture`s synchronously in one frame when entering the Nest.
  - [bone_burner.gd:238-246](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/bosses/bone_burner.gd#L238-L246): spawns 6 `WeaponComponent.FirePatch` nodes (each a Node3D + DangerZone + material) per bone landing (up to 24 live nodes).
- **Why it costs:** Causes isolated 2–6 ms p99 spikes whenever Contagion ticks, Nest opens, Picker animates, or Bone-Burner volleys land.
- **Fix:**
  1. Have `contagion.gd` query `street_arms` / `Crowd`'s existing spatial index (and process in slices if >100 infected).
  2. Gate `picker.gd` `_animate()` redraws to 12 Hz (`_pose` already steps at 12 fps; skip redundant `queue_redraw()` between drawings).
  3. Amortize `nest_page.gd` `ImageTexture.create_from_image()` uploads to 4–6 textures/frame during fade-in.
  4. Pool `FirePatch` nodes in `bone_burner.gd` (or evaluate ring fire as data + `VfxAreas` marks like `effects.gd`).
- **Expected gain:** **1.5–4.0 ms at p99** on Contagion builds, Picker hands, Nest entry, and Bone-Burner fights.
- **Risk to look/rules:** None (12 Hz Picker redraw preserves 12 fps stepping).
- **Verify:** `laps_late` (with Contagion), `boss_bone_burner`, and Nest/Picker telemetry (Section 4).

---

### F11. Cold Load Time (`STREET_BUILD` = 6.0–6.9 s): Synchronous Main-Thread Pose Baking, Unneeded Abomination Meshes, and `force_draw()`
- **Evidence:**
  - Measured `STREET_BUILD` cold load: **6,868 ms** in `probe_street` (`crowd=2350`, `chunks=1966`, `arms=910`, `glbs=642`, `rest=518`, `furnish=204`, `prey=199`, `lead=79`) and **5,960–6,131 ms** in `boss_executioner` / `boss_gravedigger_captain` (even with 0 houses and 0 crowd!).
  - [crowd_figures.gd:57-205](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/crowd_figures.gd#L57-L205): bakes all 12 roles (8 `ROLES` + 4 `ROBED`: `pilgrim`, `flagellant`, `archer`, `unplated`) x 21 poses via `bake_mesh_from_current_skeleton_pose()` + `ImporterMesh.generate_lods(45.0, 0.0, [])` synchronously on the main thread (2.35 s!).
  - [street_figures.gd:46-75](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/street_figures.gd#L46-L75): builds all Abomination & Ship meshes (`Ships.hull/mast/castle/oar/anchor/wave/swell`, `Shrouds`, `Cauls`, `Rats`) synchronously at Round start (0.91 s) even before any Perk is taken.
  - [loading.gd:326-340](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/ui/loading.gd#L326-L340): `LoadingScreen._pump()` calls `RenderingServer.force_draw(true, ...)` synchronously mid-build, stalling the main thread on GPU flush every ~76 ms.
- **Why it costs:** Adds ~3.5 s of avoidable cold-start latency on every launch and forces even empty Playground scenes to spend 6 s booting.
- **Fix:**
  1. Lazy-bake late/rare `ROBED` roles (`pilgrim`, `flagellant`, `archer`, `unplated`) on worker/idle frames after minute 0 (or pre-bake pose textures + LOD index buffers as cached resources at export/pack time — cuts `crowd` from `2,350 ms` to `< 100 ms`!).
  2. Lazy-build Abomination/Ship/Caul meshes in `street_figures.gd` on worker threads when their Patron/Perk is acquired (or lazily after Round start on idle frames), cutting `arms` from `910 ms` to `< 150 ms`.
  3. Skip `crowd`/`prey`/`arms` full baking in Playground when not needed, and rate-limit `LoadingScreen._pump()` to 8–12 Hz without forcing full 3D sync when `disable_3d = true`.
- **Expected gain:** **2.5–3.8 s faster cold load** (`6.87 s -> ~3.0 s`; `< 1.5 s` if crowd pose textures are pre-baked at pack time). Does not change in-lap p95/p99, directly improves Loading UX.
- **Risk to look/rules:** None (identical meshes and pose textures).
- **Verify:** `probe_street` and `boss_executioner` `STREET_BUILD total_ms` log lines.

---

### Projected Impact Summary on `laps_late` (1920x1080, RTX 3070)

| Metric | Current (`laps_late` R1–R2, L1–L2) | Current (`laps_late_live` R1–R2, L1–L2) | Conservative Summed Gain (F1–F8) | Projected Post-Fix | Target |
|---|---:|---:|---:|---:|---:|
| **p95** | 12.11 – 16.93 ms | 11.69 – 15.46 ms | **-7.5 to -9.5 ms** | **~5.5 – 7.8 ms** | **<= 8.0 ms** |
| **p99** | 16.73 – 26.46 ms | 14.29 – 25.81 ms | **-11.0 to -16.0 ms** | **~8.0 – 10.8 ms** | **<= 11.0 ms** |

*(Note: `laps_late` runs with `Run.pinned = true`, which also forces synchronous `stream` p95 of `0.75–1.04 ms` vs `0.15–0.31 ms` in `laps_late_live`; keeping chunk-stage budget tight in `chunk_round.gd` preserves another ~0.5 ms on pinned laps.)*

---

## 3. Work Split for Two Implementers (Non-Overlapping Files)

The two lanes own **strictly disjoint files**. Any item touching appearance is marked **[Opus]** so Astra either defers it to Opus or lands the plumbing behind an Opus visual review.

### Lane A — Native C++, Physics, Crowd Simulation, Combat & Navigation

**Owned files:**
- `native/src/colony_sim.h`, `native/src/colony_sim.cpp`, `native/src/colony_step.cpp`, `native/src/street_walk.h`, `native/src/street_walk.cpp`
- `scripts/game/colony.gd`, `scripts/modes/endless/colony.gd`, `scripts/game/nav_field.gd`
- `scripts/game/townsperson.gd`, `scripts/components/fear_component.gd`, `scripts/components/contagion.gd`, `scripts/town/chunk_round.gd`
- `scripts/modes/endless/crowd.gd`, `scripts/modes/endless/crowd_minds.gd`, `scripts/modes/endless/prey.gd`
- `scripts/modes/endless/street_arms.gd`, `scripts/modes/endless/effects.gd`, `scripts/modes/endless/blight_motes.gd`
- `scripts/modes/endless/bosses/gravedigger_captain.gd`, `scripts/modes/endless/siege_engine.gd`, `scripts/modes/endless/bosses/bone_burner.gd`

**Ordered tasks (highest p99/p95 impact first):**
1. **F2 — Eliminate `Townsperson` 3D `move_and_slide()` on Endless streets** (`townsperson.gd`, `fear_component.gd`, `chunk_round.gd`): move streamed residents onto `NavField.resolve_xy()` with 3D collision disabled, disable `_animate()`/`AnimationPlayer` when drawn by `wide_street`, stagger `FearComponent` to 5–10 Hz.
2. **F4 — Move `crowd._weigh_contacts()` into C++ `ColonySim` + revision-guard `walk.set_walls()`** (`native/src/colony_sim.*`, `native/src/street_walk.*`, `crowd.gd`, `crowd_minds.gd`, `nav_field.gd`).
3. **F3 — Step `street_arms` simulation & eliminate per-frame allocations / group scans** (`street_arms.gd`, `effects.gd`): move combat sweeps/jobs off 140 Hz `_process()` to fixed-rate stepped ticks with microsecond cap, throttle `figures.begin()/finish()` calls to 12 Hz, reuse scratch array in `around()`, cache `InfectionComponent` refs.
4. **F7 — Remove per-tick `Colony._sync_params()` Dictionary churn + batch `blight_motes` & corpses** (`native/src/colony_sim.*`, `scripts/game/colony.gd`, `scripts/modes/endless/colony.gd`, `blight_motes.gd`).
5. **F5 (sim half) — Step `crowd._draw_street()` and `prey.gd` at 12 Hz at 45 m zoom** (`crowd.gd`, `prey.gd`) — **[Opus review]** to verify close-up travel cadence at 12 Hz vs 24 Hz.
6. **F9 — Allocation-free `NavField.would_seal_pocket()` + incremental dynamic blockers** (`nav_field.gd`, `native/src/colony_sim.*`, `gravedigger_captain.gd`, `siege_engine.gd`).
7. **F10 (sim half) — Reuse spatial index in `contagion.gd` + pool `FirePatch` in `bone_burner.gd`** (`contagion.gd`, `bone_burner.gd`).

### Lane B — Rendering, Shaders, Batching, Background Cutting, HUD/UI & Loading

**Owned files:**
- `shaders/ink/page.gdshader`, `shaders/vfx_area.gdshader`, `shaders/church/light.gdshader`, `shaders/ink/colony_cut.gdshader`, `shaders/ink/colony_cut_rim.gdshader`, `shaders/ink/colony_cut.gdshaderinc`
- `scripts/modes/endless/colony_cut.gd`, `scripts/modes/endless/crowd_figures.gd`, `scripts/modes/endless/bodies.gd`, `scripts/modes/endless/street_figures.gd`
- `scripts/modes/endless/wide_street.gd`, `scripts/town/kit_builder.gd`, `scripts/game/character_model.gd`, `scripts/vfx/vfx.gd`
- `scripts/modes/endless/bosses/foundry.gd`, `scripts/modes/endless/elites/foundry.gd`, `scripts/modes/endless/church/schedule.gd`, `scripts/modes/endless/plates.gd`
- `scripts/ui/world_overlay.gd`, `scripts/ui/hud.gd`, `scripts/ui/hud_marks.gd`, `scripts/modes/endless/chain_marks.gd`, `scripts/modes/endless/meter.gd`, `scripts/modes/endless/picker.gd`, `scripts/modes/endless/picker_emblems.gd`, `scripts/ui/nest/nest_page.gd`, `scripts/ui/loading.gd`

**Ordered tasks (highest p99/p95 impact first):**
1. **F1 — Idle-frame-gate and Area-scope all background cutting & uploads** (`bosses/foundry.gd`, `elites/foundry.gd`, `church/schedule.gd`, `street_figures.gd`, `plates.gd`, `picker_emblems.gd`): gate GPU commits off physics frames (`Engine.get_physics_frames()`), release `elites/foundry.gd` `_lock` before `commit()`, scope bosses/Church to current Area, defer `Mother`/`Young`, spread `plates.gd` 23 uploads + cache `killer_head()`.
2. **F5 (UI/VFX half) — Stop 140–260 Hz CanvasItem redraws & fix synchronous SVG spikes** (`world_overlay.gd`, `hud_marks.gd`, `hud.gd`, `chain_marks.gd`, `meter.gd`, `vfx.gd`): remove `< 55.0` bypass in `world_overlay.gd` and `hud_marks.gd` (**[Opus review]** on 12 Hz HUD feel), stop `primary.duplicate(true)` per frame, fix `chain_marks.gd:99` `Woodcut.RED` warming bug, worker-warm `meter.gd` SVGs, gate `vfx.gd:_stir_water`.
3. **F8 — GPU shader fast paths** (`shaders/ink/page.gdshader`, `shaders/vfx_area.gdshader`, `shaders/church/light.gdshader`): `flat varying lead_uv`, orthographic 1-FMA `lin_depth`, early `discard` before depth/screen fetches in `vfx_area.gdshader` and `light.gdshader`. (**[Opus review]** if skipping `decay` fbm under Lantern.)
4. **F6 (non-visual) — Buffer upload for `bodies.gd`, batch `wind_mesh` props in `StreetCopies`, `instance uniform` in `character_model.gd`** (`bodies.gd`, `wide_street.gd`, `kit_builder.gd`, `character_model.gd` — **[Opus review]** on tint/sway parity).
5. **F6 (visual — [Opus])** — **Colony rim sub-mesh split + Colony LOD + Crowd `lod_bias` / body `KEEP` tuning** (`colony_cut.gd`, `colony_cut*.gdshader*`, `crowd_figures.gd`, `bodies.gd`). *Split rim pass to hide/limb vertices first (zero look change); Opus owns any rat silhouette LOD or `lod_bias`/`KEEP` change.*
6. **F10 (UI half) — 12 Hz `picker.gd` redraws + amortized `nest_page.gd` texture uploads** (`picker.gd`, `nest_page.gd`).
7. **F11 — Cold-load reduction** (`crowd_figures.gd`, `street_figures.gd`, `loading.gd`): lazy-bake late `ROBED` roles (or pre-bake pose sheets at pack time), defer unowned Abomination/Ship meshes, trim `LoadingScreen._pump()` sync stalls.

**Cross-lane contracts (no shared files needed):**
- Lane B checks `Engine.get_physics_frames() == _last_phys_frame` locally to detect idle frames without touching `round.gd`.
- Lane A disables `Townsperson._animate()` when `townsperson.has_meta(&"wide_drawn")` (or checks existing `_model.visible == false`), which Lane B's `wide_street.gd` already toggles.

---

## 4. What Could Not Be Measured (and How to Measure It)

| Unmeasured Scene / Subsystem | Why It Could Not Be Measured With Current Presets | Concrete Flag or Probe Extension to Add |
|---|---|---|
| **All 12 Exterminator boss fights (`boss_<kind>`)** | `boss_<kind>` runs `playground.gd`; [probe.gd:200-202](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/probe.gd#L200-L202) immediately disables itself (`set_process(false); return`) when `game.playground` is active, and [playground.gd:164-176](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/playground.gd#L164-L176) quits without printing frame/GPU percentiles. | Add `--playground-profile` (or allow `probe.gd` to keep sampling frames when `game.playground != null` and `--profile-from=` is passed) and have `playground._finish()` invoke `probe.finish()` so every `boss_<kind>` prints `STREET_PROFILE`, `p50/p95/p99`, `gpu_p95`, and `worst_work`. |
| **First Night (`first_night`)** | Runs `--endless-check --first-night=0 --first-night-check` ([check_night.gd](file:///C:/Users/Home/Documents/plaag/.claude/worktrees/gods-perf/scripts/modes/endless/first_night/check_night.gd)), which never attaches `probe.gd` and prints zero frame/GPU timings. | Add a `--first-night-profile` flag in `check_flow.gd` that records `frame_ms` and `RenderingServer.viewport_get_measured_render_time_gpu()` per lesson (Tree, Hen, Drunkard, Surge, Farmstead, Gatewarden) and prints a per-lesson `p50/p95/p99/gpu_p95` line before exiting. |
| **Full live Endless run (`probe_street`)** | Timed out at the runner's 420 s cap at minute 6 (`377.5 s` game time + 6.9 s cold build + 12 Picker pauses) before `probe.finish()` could emit `STREET_PROFILE` / `ENDLESS_SAMPLE`. | Pass `--limit=240` in the `probe_street` preset (or raise its timeout to 600 s) AND print an incremental `STREET_PROFILE_MINUTE` summary every 60 s in `probe.gd:1043` so even timed-out runs yield percentiles. |
| **Menus (Title Page, Nest, Shire), Loading Screen, Plates (Boss Arrival / Death / Awakening), and Picker Opening/Animating** | No allowed preset launches Title, Nest, Shire, Picker, or Plates with frame-time logging; `loading.gd` tracks `worst_hold_ms` internally (`loading.gd:306, 333`) but does not print it in normal runs. | Add a `--perf-report` mode to `menu_film.gd`, `loading_film.gd`, `picker_film.gd`, `death_film.gd`, and `shire_check.gd` that skips PNG saves (`get_image()` stalls) and logs `MENU_PERF scene=<name> p50=... p95=... p99=... max_ms=... gpu_p95=...` plus `LOADING_PERF total_ms=... worst_hold_ms=...` (first-frame open spike captured separately as `first_frame_ms`). |
| **Other Areas (Harbour, Plague Pits, Countryside, Abbey), Church Bosses (Reliquary, Inquisitor, Bell, Archangel, Forsworn), and the other 9 Abominations** | `laps_late` only tests Town + `rat_wheel`. Harbour water/boats, Pits trenches/pyres, Countryside hedges/cats, Abbey architecture, Archangel's `light.gdshader` beams/eyes, and Black Mother / Great Crow / Living Tide / Drowned God are unmeasured. | Add `--area=<id>` and `--forms=<csv>` flags to `tests/rites_flow.gd:street_laps()` plus a `church_<kind>` preset running `--church=<kind> --profile-from=15 --limit=90` with `probe.gd` active. |
| **Breakdown of the 2.0–4.0 ms uninstrumented physics-tick work in `LAP_COST`** | `tests/rites_flow.gd:316-320` only samples `crowd`, `sim`, `arms`, and `stream`, leaving `Townsperson` physics, Godot 3D `PhysicsServer`, `effects`, `breeds`, `motes`, and `bodies` bundled into `physics`. | Extend `LAP_COST` in `tests/rites_flow.gd` to also print `phys_engine` (`Performance.TIME_PHYSICS_PROCESS`), `effects`, `breeds`, `motes`, `bodies`, and `residents` medians/p95s so Lane A can verify each physics reduction directly. |
