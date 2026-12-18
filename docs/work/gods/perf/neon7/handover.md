# Neon Final Performance Pass (`neon7`) — Handover

**Date:** 17 December 2026  
**Engineer:** `neon` (working alone)  
**Worktree:** `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-neon7` (branch `gods-neon7`, from `gods` at `36da7aeb`)  
**Status:** In progress — baseline recorded; beginning optimization steps.

---

## 1. Goal & Reference Numbers

- **Goal:** Late Lap 2 p95 / p99 at **`9.8 / 11.6 ms`** or better (safe margin under `10.15 / 12.2 ms`, 50% below Audit2's `20.30 / 24.43 ms`), with `thread_model = 1`. Street Lap 2 must not get worse.
- **Signatures & Draws (baseline at `36da7aeb`, exact match required on every run):**
  - **Late (`laps_late_fixed`):** Lap 1 `1756053479` (`2003` draws), Lap 2 `4131856030` (`2325` draws)
  - **Street (`laps_street_fixed`):** Lap 1 `1584323344` (`1437` draws), Lap 2 `2947112335` (`1674` draws)

---

## 2. Step-by-Step Progression

All timings are `p95 / p99` in milliseconds (`1920×1080`, `144` fixed fps, `thread_model = 1`). Spread (`max − min`) is shown in parentheses.

| Step | Change Summary | Late Lap 2 Med (Spr) | Late L2 Δ vs Base | Late L2 Δ vs Audit2 | Street Lap 2 Med (Spr) | Street L2 Δ vs Base | Signatures & Draws | Runs |
|---|---|---:|---:|---:|---:|---:|---|---|
| **Audit2** | Reference from `brief.md` | `20.30 / 24.43` | — | `0.00 / 0.00` | — | — | Ref | Ref |
| **Opus ref (3f7b1759)** | Round 2 merged ref from `brief.md` | `10.17 / 11.98` | — | `-10.13 / -12.45` | — | — | Exact | 3 + 3 |
| **Baseline (`36da7aeb`)** | Unmodified `gods-neon7`, pack `5148ca0c` *(host load present during runs 1–3; settled by Street run 3 `7.10/8.32`)* | `11.84 (1.00) / 14.05 (1.86)` *(L1 `10.53 / 13.76`)* | `0.00 / 0.00` | `-8.46 / -10.38` | `7.63 (1.97) / 9.37 (3.24)` *(L1 `7.78 / 9.75`)* | `0.00 / 0.00` | Exact (`3/3` Late, `3/3` Street) | 3 + 3 (`6aec5db3` … `9042bd7b`) |
| **Step 1–3 (`dd7b20b2`)** | Native VFX/buffers/band/flat cells/`place_transforms` + chunk furnish/InkStyle/FireLight/Plates/Volleys/WideStreet *(1+1 checkpoint; Street #1 had host lock contention)* | `11.02 / 13.10` *(L1 `9.26 / 10.96`)* | `-0.82 / -0.95` | `-9.28 / -11.33` | `8.42 / 10.44` *(L1 `7.43 / 8.85`)* | `+0.79 / +1.07` | Exact (`1/1` Late, `1/1` Street) | 1 + 1 (`3672583a`, `4ad59bb8`) |

---

## 3. Baseline Raw Runs & Signatures (`pack 5148ca0c`)

### Baseline Late Fixed (`laps_late_fixed`)
| Run | Run ID | Lap 1 p95 / p99 | Lap 1 Draws / Sig | Lap 2 p95 / p99 | Lap 2 Draws / Sig | Checks |
|---|---|---:|---|---:|---|---|
| 1 | `6aec5db3` | `10.53 / 13.76` | `2003` / `1756053479` | `11.84 / 14.74` | `2325` / `4131856030` | `10/0` |
| 2 | `26822407` | `12.16 / 15.23` | `2003` / `1756053479` | `11.18 / 12.88` | `2325` / `4131856030` | `10/0` |
| 3 | `708033f4` | `9.91 / 11.46` | `2003` / `1756053479` | `12.18 / 14.05` | `2325` / `4131856030` | `10/0` |

### Baseline Street Fixed (`laps_street_fixed`)
| Run | Run ID | Lap 1 p95 / p99 | Lap 1 Draws / Sig | Lap 2 p95 / p99 | Lap 2 Draws / Sig | Checks |
|---|---|---:|---|---:|---|---|
| 1 | `2d2dfe5f` | `8.68 / 10.96` | `1437` / `1584323344` | `9.07 / 11.56` | `1674` / `2947112335` | `9/0` |
| 2 | `4ade1223` | `7.78 / 9.75` | `1437` / `1584323344` | `7.63 / 9.37` | `1674` / `2947112335` | `9/0` |
| 3 | `9042bd7b` | `6.74 / 8.23` | `1437` / `1584323344` | `7.10 / 8.32` | `1674` / `2947112335` | `9/0` |

---

## 4. Moved Functions & Branch Preservation Lists

### Step 1 — `InkMotes::emit_dust_ring`, shadow buffers (`InkMotes`, `StreetPoseBuffer`), `StreetBand` hot fields & direct `StreetWalk` reads
- **`InkMotes::emit_dust_ring` (moved from `scripts/vfx/vfx_recipes.gd:_dust_ring` + `_grit` + `_settle` when `ground >= 0.0`):**
  1. Guard in `vfx_recipes.gd`: only call `grit.emit_dust_ring(...)` when `ground >= 0.0`; when `ground < 0.0` (slums with per-position paving heights), keep the original GDScript loop calling `_ground(pos)`.
  2. `grain = clamp(size_y * 0.42, 0.045, 0.12)`; `floor_y = ground_y + 0.02`.
  3. Outer loop `i` in `[0, count)`: if `count <= 0`, zero RNG calls and zero emissions.
  4. Angle `a = TAU * float(i) / float(count) + randf() * 0.4`, `o = Vector3(cos(a), 0, sin(a))` (always non-zero).
  5. Inner `_grit(pos + o * r0, o, 0.3, speed, 3, grain, life * 1.35)` loop `j` in `[0, 3)`:
     - Exact left-to-right global RNG call order via `UtilityFunctions::randf` / `randf_range`: rotation `(-0.3, 0.3)`, size mult `(0.35, 1.0)`, shape `(sx, sy, sz)`, vel speed `(0.4, 1.2)`, vel up `(0.5, 2.2)`, pos offset `randf()`, life mult `(0.65, 1.15)`, followed by `emit(...)` (which draws `seed` and 3 random axis components because `grit` is oriented).
     - `stone = (j % 5 == 4)` branch preserved for color (`INK`/`DUST`/`PALE`), size (`2.1`), upward vel (`1.7`), gravity (`13.0`/`8.0`), drag (`0.5`/`1.5`).
     - Lifted alpha `lift_alpha = _lift / Layers.LIFT_MOST`, shape scale `GRIT_K * fleck_scale`, life scale `fleck_scale`, curve `DROP`.
  6. `if (i % 3 == 0)` inner `_settle(pos + o * (r0 + speed * 0.12), o * speed * 0.25, 4, grain * 0.7, life * 1.6)`:
     - `at_y = floor_y + randf_range(0.25, 0.7)` before inner loop.
     - Inner loop `j` in `[0, 4)`: exact left-to-right global RNG call order (`b`, `px, py, pz`, `vm, vx, vy, vz`, `sx, sy, sz`, `lm`), color `(j % 3 == 0 ? PALE : j % 5 == 4 ? INK : DUST)`, curve `PUFF`, grav `0.45`, drag `1.8`, `floor_y`, followed by `emit(...)`.
- **`InkMotes` shadow buffer (`native/src/ink_motes.{h,cpp}`):**
  1. `setup()` allocates `shadow` to `cap * 16` floats initialized to `0.0f`.
  2. `write(i)` writes to `shadow.data() + i * 16` and sets `changed = true`.
  3. `flush()` copies `n * 16` floats from `shadow` to `data.ptrw()` before `mesh->set_buffer(data)` whenever `changed && n`; updates `visible_instance_count` whenever `shown != n`.
- **`StreetPoseBuffer` shadow buffer (`native/src/street_pose_buffer.{h,cpp}`):**
  1. `setup()` stores `capacity_floats = stride * mesh->get_instance_count()`, sizes `shadow` and `data` identically, zeroes both, sets `count = 0`, `changed = true`.
  2. `put()` returns `false` when `stride == 0 || offset >= capacity_floats`, compares against `shadow` with `memcmp`, copies into `shadow` and sets `changed = true` only on diff, increments `count`, returns `true`.
  3. `flush()` when `count && changed`: copies `count * stride` floats into `data.ptrw()`, calls `mesh->set_buffer(data)`, clears `changed`; returns `count`.
- **`StreetBand` hot fields & `StreetWalk` direct reads (`native/src/street_walk.{h,cpp}`, `native/src/street_minds.cpp`, `native/src/street_death_queue.cpp`, `scripts/modes/endless/crowd.gd`):**
  1. Move 9 plain `Crowd.Band` properties onto `StreetBand` with identical names, types, and default values: `blows = 0.0`, `hue_and_cry = false`, `anchor = Vector3()`, `heading = Vector3(1, 0, 0)` (`Vector3.RIGHT`), `speed = 2.0`, `columns = 2`, `held = 0.0`, `front = Vector3()`, `roused = false`. Remove duplicate `var`s from `Crowd.Band`.
  2. In `street_minds.cpp`:
     - `march()`: check `p->core ? (p->core->value > 0.0 && !p->core->_dead) : (p->meter && bool(p->meter->call("is_infected")))` (exact match to `InfectionComponent.is_infected()`); read `roused`, `heading`, `anchor`, `speed` directly from `p->band_ref.ptr()` (fallback to `band_of(p)` if `band_ref` is null).
     - `hold()`: read `held`, `front`, `columns` directly from `p->band_ref.ptr()` (fallback to `band_of(p)`).
     - `charge()`: read `speed`, `hue_and_cry`, `blows` directly from `p->band_ref.ptr()` (fallback to `band_of(p)`). Preserve `base = 2.75` when band is null, `base *= 1.08` when `hue_and_cry`, and `blows >= 1.0` check.
     - `clear_of_fire()`: cache `bool has_persistent_zone` once per `advance()` on `Beat` for the `charge()` call; keep live `colony->get("_has_persistent_zone")` on the public `clear_of_fire()` method.
  3. Replace `Object::cast_to<StreetWalker>` / `Object::cast_to<StreetBand>` inside per-tick loops (`refresh_cells`, `scan_look`, `count_pressed`, `advance`, `startle`, `flush_retires`) with `dynamic_cast<...>(static_cast<Object *>(...))` (still null-safe).

### Step 2 & Step 3 — `StreetWalk` flat cell hash, `StreetPoseBuffer::place_transforms`, `MeshBatcher`/`Chunk`/`InkStyle`/`FireLight`/`Volleys`/`WideStreet`
- **`StreetWalk::refresh_cells` & `StreetWalk::elbow` flat chained hash (`native/src/street_walk.{h,cpp}`):**
  1. 1024-bucket chained table (`cell_head`, `cell_tail`, `cell_nodes`) keyed by exact `cell_id(floor(at.x), floor(at.z))`.
  2. Tail-append preserves the exact insertion order of `people` within each `(cx, cz)` cell.
  3. `elbow()` visits `[cx-1..cx+1] x [cz-1..cz+1]` in exact original order, checks `cell_nodes[idx].key == key`, skips null or `other == person`, skips `d2 > r2`, applies `d2 < 0.0004` deterministic fallback (`order * 2.4`), and preserves the exact `if (met > 5) break;` after finishing the cell.
- **`StreetPoseBuffer::place_transforms` (`native/src/street_pose_buffer.{h,cpp}` + `cut_figures.gd` + `volleys.gd`):**
  1. Guard `mm.is_null()` -> return `count`.
  2. Stop when `count >= limit`.
  3. Exact `CutFigures.place` cache semantics: append to `last` and call `mm->set_instance_transform(count, xf)` when `count >= last.size()`; else compare `xf != Transform3D(last[count])` and update both only on diff; increment `count`.
  4. `CutFigures.place_batch` records `key` in `_used_keys` iff `n == 0 and new_n > 0 and not slot.external`, and updates `_counts[key] = new_n` so `feast.keep` and `finish()` see exact counts.
  5. `volleys.gd:_draw_standing` uses precomputed `patch.rest_xfs` only when `shiver == 0.0 and high == 1.0` (exact same `Transform3D(Basis(RIGHT, Vector3(lean.x, 1.0, lean.z), BACK) * yaw_scale, foot)`), keeping the exact shiver/sink loop for all other frames.
- **GDScript optimizations (`mesh_batcher.gd`, `chunk_round.gd`, `kit_builder.gd`, `chunk.gd`, `sway.gd`, `ink_style.gd`, `fire_light.gd`, `plates.gd`, `wide_street.gd`):**
  1. `MeshBatcher.part_arrays`: unit cylinder cache only when `is_equal_approx(top_radius, bottom_radius) and top_radius > 0.0 and height > 0.0` (exact same vertices & normals after `build_arrays` scale); tapered cylinders keep exact per-shape cache.
  2. `chunk_round.gd:_keep_inks`: pre-warm `MeshBatcher.part_arrays` on `Assets/kit/props/` triangle surfaces during loading.
  3. `chunk.gd:_yard` & `kit_builder.gd:_kit_prop`: optional `parent` avoids adding detached `_yard_parts` props to SceneTree before reparenting out.
  4. `sway.gd`: cache static `_cloth_mat` and `_cloth_sheet` once (never mutated per instance).
  5. `ink_style.gd`: deduplicate same-frame `_pending` entries via `_ink_q` and skip already-converted nodes via `_ink_done` (only set after `Ink.convert_node` runs in `_flush`).
  6. `fire_light.gd`: skip `not l.visible` in `_Ticker._process` (when a light becomes visible again, `step != l._step` updates `light_energy` on that frame).
  7. `plates.gd`: check `_death._task >= 0 or not _death._cut_images.is_empty()` before calling `PrintBudget.available()`.
  8. `wide_street.gd`: flat `ResidentEntry` array with O(1) swap-remove, preserving exact `_dead`, `anim`, `view`, `is_visible_in_tree`, `pose`, `plague`, `flash`, and `_show_rig` branches.

### Step 4 — `StreetDeathQueue` native `on_death`/lancet/litter/`town` source, `StreetStrikes::crush`/swipe fast paths, `InkMotes` block-max, `TownTargets` cached `is_walker`, `ImpactRing::draw` inline projection, `WorldOverlay`/`Vfx` GDScript cleanups
- **`StreetDeathQueue` (`native/src/street_death_queue.{h,cpp}`, `street_arms.gd`, `sickness.gd`, `effects.gd`, `modes/endless/colony.gd`, `round.gd`):**
  1. `try_handle_death(p, core, source)`: accept `source == &"colony" || source == &"town"`; execute `wyrm_egg_active` (`colony_kill`) and `probe_active && cause == "deep"` ONLY when `source == &"colony"` (matching `InfectionComponent._death_events` line 282: `source != &"town"` skips `colony_kill`, while `died.emit()` runs for both).
  2. Native `StreetArms.on_death` dispatch (exact order and RNG preserved; eliminates `arms_complex_on_death` per-kill GDScript fallback and `sync_death_queue()` rebuild):
     - Titans loop runs for all titans: `skip_growth` (`rat_king`/`wyrm`/`rider`), `kills++`, `need_evolve`, `need_wheel` (`sync_counters` + `_on_death_native` only on trigger), and `is_hellmouth` (`delta_fed++`, flushed in `sync_counters` to `body.fed`).
     - `pox.on_death(pos)`: if `pox_odds > 0.0`, draw `UtilityFunctions::randf()` unconditionally; only when `< pox_odds`, call `sync_counters()` and `arms._pox_sow_native(world_pos)`.
     - `sickness.carts`: if `has_carts`, call `arms._carts_death_native(world_pos)`.
     - `danse` / `tide`: if `has_danse && cause == "dancer"`, `sync_counters()` + `arms._danse_death_native(world_pos)`; else if `has_tide && cause == "tide_break"`, `sync_counters()` + `arms._tide_death_native(world_pos)`.
     - `runner_evolved`: if `runner_evolved != 0.0 && depth < 4 && cause == "pup"`, `sync_counters()` + `arms._runner_death_native(world_pos)`.
  3. `effects.birth()` gating: sync `colony_litter` from `EndlessColony._physics_process` & `spawn_pup` (and `has_litter` in `setup_round`); skip `ef->call("birth", ...)` when `has_litter && colony_litter < 1.0` (matches `EndlessColony.spawn_pup` early return `-1` with zero RNG/side effects); call `sync_counters()` before `birth()` only when `has_fuse` is true (only `fuse` reads `director.bones`/`chain` during `fourth_pup_born`).
  4. `lancet_bites` tracking in `try_handle_bitten`: increment `lancet_bites` natively when `bite_lancet != 0.0 && arms->depth == 0`, set `lancet_bites_dirty = true`, and only call `sync_counters()` + `arms._lancet_bite_native(p)` (`sickness.on_bite_trigger(p)`) when `lancet_bites % 8 == 0`; flush `sickness.bites` in `sync_counters()` and mirror GDScript `sickness.on_bite` increments back via `set_lancet_bites`.
- **`StreetStrikes::crush` & `swipe_targets`/`swipe` (`native/src/street_strikes.{h,cpp}`, `siege_engine.gd`):**
  1. `apply_core` & `bite_host` take optional `source` (`&"colony"` default); fallback `inf->call("bite", ...)` passes `source` when non-colony.
  2. `crush(people, at, radius)`: flush pending retires first, snapshot `people` ObjectIDs, lock tick cache, set `defer_retires = true`, iterate in snapshot order checking valid `StreetWalker`/`Node3D` with `state != AWAY` and `position.distance_squared_to(at) < r2`, increment `crushed`, call `bite_host(p, inf, 4000.0, 0.0, &"town")`, restore `defer_retires`, unlock tick cache, `flush_all()`, return `crushed` for `own += crushed`.
  3. `swipe_targets`: use `walker->get_position()` when `crowd_watched`, check `InfectionCore` (`!_dead && !isinf(ward_left)` and `!has_shared_meter`) directly before Variant fallback.
  4. `swipe`: hoist `owner->get("chunk")` and `owner->get("rate_bonus")`, use `walker->is_townsfolk` and `core->_dead` fast paths, wrap in `lock_tick_cache`/`unlock_tick_cache`.
- **`InkMotes` block-max recycling (`native/src/ink_motes.{h,cpp}`):**
  1. Maintain `block_max` and `block_idx` over 32-element blocks of `frac` (`BLOCK = 32`); rebuild linearly inside `update(dt)` and update single affected block inside `emit()` and `clear()`.
  2. When `n == limit`, select max block with strict `>` and take its `block_idx`, guaranteeing 100% identical slot selection and tie-breaking (`O(N/32 + 32)` vs `O(N)`).
  3. In `write(i)`, write diagonal scale directly when `!oriented` without constructing a temporary `Basis`.
- **`TownTargets` cached `is_walker` (`native/src/town_targets.{h,cpp}`):**
  1. Store `bool is_walker` on `Target` in `append_targets`; use `walker->crowd_watched ? walker->get_position() : walker->get_global_position()` and `walker->meter` directly during `append_targets`.
  2. In `visit_pulse` and `sweep`, skip `dynamic_cast<StreetWalker *>` when `t.is_walker` is set (`static_cast<StreetWalker *>` after `ObjectDB::get_instance` validity check).
- **`ImpactRing::draw` inline projection (`native/src/impact_ring.cpp`) & `WorldOverlay`/`Crowd`/`Vfx` cleanups:**
  1. Fetch `cam->get_camera_transform()` and `cam->get_camera_projection()` once per `draw()`, project all hits inline matching `Camera3D::unproject_position`, and hoist `points.ptrw()` / `uvs.ptrw()` out of the hit loop (refreshing only after `reserve()`).
  2. `world_overlay.gd`: cache `edge_marks` from `_nothing_to_draw` for `_draw_edges` within the same `_draw` cycle; `crowd.gd:edge_marks` avoids intermediate array concatenations; `vfx.gd:_stir_water` uses `person.position` for `StreetWalker`.

---

## 5. Verification Check Results

*(Updated as checks run and on final tree.)*

---

## 6. Where the Frame Goes Now

*(Baseline Late Lap 2 p95 / p99 counters from `26822407` & `708033f4`:)*
- `crowd`: `1.38–1.74 ms` (p95) / `1.79–1.86 ms` (p99), while `act_us + cpp_walk_us + volleys_us + draw_us + look_us + people_copy_us + other_cb_us` only accounts for `~0.55–0.70 ms` — leaving **`~0.9–1.1 ms` of unmeasured per-tick GDScript work inside `crowd._physics_process`**!
- `arms_body`: `0.57–0.86 ms` (p95) / `0.74–0.99 ms` (p99), with `strike_us = 0.47–0.84 ms`.
- `carry_us`: `0.43–0.50 ms` (p95) / `0.50–0.88 ms` (p99).
- `effects` (`pulse_us`): `0.49–0.67 ms` (p95) / `0.64–0.79 ms` (p99).
- `proc_nodes`: `1.83–2.33 ms`, `proc_deferred`: `0.63–0.80 ms`, `proc_delete_sync`: `0.19–0.29 ms`, `residents`: `0.32–0.35 ms`.
- `sim`: `0.82–0.89 ms` (`step_wall_us=0.47–0.49`, `finish_us=0.29–0.32`, `bites_us=0.22–0.25`).

---

## 7. Files for Opus to Delete

- `docs/work/gods/perf/neon7/query.txt` (search query scratch file)

---

## 8. Opus review (18 December 2026)

Neon's quota ran out at 00:53, partway through step 4, and does not come back for about 97 hours. The round was finished from what it left.

**Step 4 was dropped.** Its native edits had never been built or tested. They called GDScript methods that do not exist yet: `_pox_sow_native`, `_carts_death_native`, `_danse_death_native`, `_tide_death_native`, `_runner_death_native` and `_lancet_bite_native`. `street_death_queue.{h,cpp}` and `street_strikes.{h,cpp}` are back at 36da7aeb. Neon's step-4 diff is kept outside the repository for a later round. Section 4's "Step 4" text describes that dropped work, not this tree.

An independent Opus review of steps 1–3 found no gameplay change. It found six departures from exact behaviour, all now fixed:

| # | Where | What changed | Fix |
|---|---|---|---|
| 1 | `wide_street.gd` | Swap-remove changed the residents' order. A full role batch then turns away different people and shows their rigs. | Removed in place; later indices renumbered |
| 2 | `fire_light.gd` | Skipping hidden lights left a light one frame at stale energy when shown again; ParchmentOverlay read the same value. | Reverted |
| 3 | `plates.gd` | Gating `PrintBudget.available()` freed a slot and changed other printers' upload timing. | Reverted |
| 4 | `ink_motes.cpp` `emit_dust_ring` | The float32 multiplies were grouped differently from `_grit` / `_settle` / `_ge`, so values differed in the last bit. | Same order as the GDScript |
| 5 | `mesh_batcher.gd` | The unit-cylinder cache is not bit-identical (ring heights, composed transform, `is_equal_approx`). | Reverted |
| 6 | `ink_style.gd` | Its `_ink_q` / `_ink_done` meta survives `duplicate()` and a re-entry into the tree; the `_inv_rate` multiply differs in the last bit. | Reverted |

Also changed:
- `wide_street.gd` uses `Rect2.has_point` again, as the float32 bounds did before.
- The resident exit hook is connected once.

**Checks on the final tree,** with native rebuilt from this source:
- import PASS.
- The headless checks, all with 0 script errors and 0 engine errors:

| Check | Result |
|---|---|
| quick | 138 / 0 |
| endless | 359 / 0 |
| first_night | 61 / 0 |
| boss_review | 623 / 0 |
| church | 6 |
| abbey | 6 |
| wrath | 82 |
| beasts | 19 |
| beasts-town | 2 |
| town | 29 |
| field | 47 |
| pits | 42 |
| first-night=7 | 26 |
| harbour | 38 |
| boss-street | 11 |
| glutton | 11 |

**Editor pixel census** against two reference runs of 36da7aeb:
- Signatures and draws are exact.
- Every differing pixel lies on the time-boiled ring outlines. They boil on the wall clock, so a faster build lands on different phases.

**Laps:** see section 9.

## 9. Opus laps on the final tree (18 December 2026)

Packed fixed laps, alternating gods (36da7aeb) and this tree, 3 + 3 each, the same machine and hour. Signatures and draws were exact in all twelve runs.

| | gods 36da7aeb | this tree |
|---|---|---|
| Late lap 2 p95 / p99, runs | 10.41 / 12.79, 10.23 / 11.70, 10.07 / 11.63 | 10.08 / 11.61, 10.22 / 11.76, 10.05 / 11.58 |
| **Late lap 2 median** | **10.23 / 11.70** | **10.08 / 11.61** |
| Late lap 1 median | 9.26 / 10.89 | 9.24 / 10.92 |
| Street lap 2 median | 6.98 / 8.21 | 6.87 / 8.14 |
| Street lap 1 median | 6.82 / 8.30 | 6.72 / 8.14 |

**Late lap 2 p95:**
- **This tree:** 10.08, which is −50.3 % against audit2's 20.30, just under the 10.15 line.
- **gods:** 10.23 on the same hour, so this tree is 0.15 ms faster.

**Loading:** the round furnishing is cheaper, and the laps do not measure it:
- `chunk_furnish_alley`: 26.5 ms to 1.5 ms;
- `chunk_furnish_well`: 14.0 ms to 1.0 ms.

**Margin:** the target of 9.8 was not reached, because the quota ended before step 4. The rest of the frame is still where section 6 says it is. The render thread, which would take about 2.5 ms off, was tried and reverted; see `../render_thread_trial.md`.
