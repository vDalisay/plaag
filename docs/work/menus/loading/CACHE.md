# Street build cache: handover

Branch `cache` (from `horde`). Code-only lane.

## What is done

Every Play after the first in one session now reuses run-invariant baked meshes, pose textures, LOD tables, geometry arrays, and street GLB `PackedScene`s through `static var` caches on the existing script classes (no new autoloads). Every `LoadingScreen.pump()` call is preserved. Per-step build timing lines (`STREET_BUILD`) are emitted on `--endless-probe`, and `--loading-film=twice` runs an uncached Play followed by a cached Play in one session without screenshots so Opus can measure the exact speedup.

**No shell was available in this session**, so Godot and the checks have not been run yet; all edits are left uncommitted in `C:\Users\Home\Documents\plaag-cache` for Opus to run, verify, and commit.

---

## What is cached and keyed on what

All caches live as `static var`s on the scripts that already own the resources (matching the existing pattern in `elites/foundry.gd`, `finds.gd`, `ink.gd`, and `ship_meshes.gd`). Every cached class exposes `static func clear_cache() -> void` (or `clear_warm_kit()` on `chunk_round.gd`), and `round.gd` exposes `static func clear_street_caches() -> void` to clear all of them at once.

| Step / Script | Static cache | What is cached | Key / invalidation | Mutation safety |
|---|---|---|---|---|
| **Crowd figures** (`scripts/modes/endless/crowd_figures.gd`) | `_role_cache`, `_prop_cache` | Per role (12 roles: 8 `ROLES` + 4 `ROBED`): posed standing surface `arrays` (from `ImporterMesh.get_mesh().surface_get_arrays(0)`), `lods` index dictionary, `pose_points` & `pose_normals` `ImageTexture`s, `pose_rows`, `drawing` albedo texture, `lying_points`, `aabb`. Plus 8 prop `ArrayMesh`es (`cross`, `torch`, `fork`, `hunter`, `standard`, `stick`, `shout`, `buboes`). | Role name / prop name. **Invariant** to seed, Area, Nest ranks, `Palette` (post-process on CanvasLayer 129), `EnemyInk` (uses constant `EnemyInk.KEY`), and `Settings`. Prop flat materials are registered once with `Look.street_flat`, so `Look.choose()` automatically re-tints them in place. | **Critical:** `deep_figures.gd::wet()` mutates `surface_get_material(0).next_pass = rim` on `_live` when The Drowned God awakens. Therefore each Run creates a **fresh `ArrayMesh`** (from cached `arrays` + `lods`) and a **fresh `ShaderMaterial`** referencing the cached textures; `wet()` never leaks across Runs. |
| **Crowd bodies** (`scripts/modes/endless/bodies.gd`) | `_pale_cache` | Per role: bled pale `ArrayMesh` (with pale `ShaderMaterial`) and lying-pose `middle` halves `[centre - along, centre + along]`. | Role name (invariant; matches `crowd_figures.gd`). | Body materials are never mutated during play (`wet()` only iterates `crowd.figures._live`). Each Run gets its own `Body` pool array and duplicates the 2-element `middle` array. |
| **Crowd stains** (`scripts/modes/endless/stains.gd`) | `_blot_cache` | 5 triangulated stain `ArrayMesh`es (`SHAPES`). | Index `0..4` (invariant). | Immutable meshes and flat material; each Run builds its own `MultiMesh`es and ring tables. |
| **Archer figures** (`scripts/modes/endless/archer_figures.gd`) | `_mesh_cache` | 16 archer poses, 5 captain poses, 2 flags, `pavise`, `arrow`, `streak`. | Pool key (invariant). | Immutable meshes; `CutFigures._white()` flashes via per-Run `MultiMeshInstance3D` `instance_shader_parameter(&"flash", 1.0)`, never mutating mesh materials. |
| **Siege engines** (`scripts/modes/endless/siege_engine.gd`) | `_mesh_cache` | 12 Trebuchet part `ArrayMesh`es (`frame`, `wheel`, `drum`, `arm_long`, `arm_short`, `weight`, `boulder`, `barrel`, `hive`, `bee`, `blot`, `rope`). | Part key (invariant). | Immutable meshes; `DangerZone`s and `CutFigures` pools stay per-Run. |
| **Elite street meshes** (`scripts/modes/endless/elites/street_meshes.gd`) | `_mesh_cache` | 2 Watch plates, 5 armour shards, 3 blazes, 3 breaths (13 `Knife` meshes). | Pool key (invariant). | Immutable meshes; `CutFigures` pools stay per-Run. |
| **Street GLB kit** (`scripts/town/chunk_round.gd`) | `_warm_kit` | `PackedScene` handles for all character GLBs (`Townsperson.ROLE_MODELS`) and kit GLBs (`buildings/*.glb`, `props/*.glb`). | Static list (invariant across Runs). | `PackedScene`s are immutable templates; holding references prevents `ResourceLoader` from evicting and reloading them from disk when leaving the street for the title or Nest. |
| **Arms' core pools** (`scripts/modes/endless/street_figures.gd`) | `_mesh_cache` | All 24 `POOLS` meshes (`bundle`, `rag`, `caul`, `caul_torn`, `hull`, `mast` [2× 256×256 CPU-painted images], `main`, `cow_fall`, `cow_lying`, `castle`, `oar`, `anchor`, `wave0..2`, `swell0..2`, `bell`, `hand`, `stitch`, `beam`, `bone_bar`, `link`) plus all 19 finished Black Mother (`Mother.KEYS`) & Dark Young (`Young.KEYS`) meshes once inked. | Pool key (invariant). | Immutable meshes (`ink_titan` reads global shader parameter `endless_lead_at`). If Run 1 leaves before all 19 Mother/Young frames finish inking, Run 2 cuts and inks only the missing keys; once all 19 are cached, Run 2+ skips the `WorkerThreadPool` task and disables `_process`. |
| **Rat pools** (`scripts/modes/endless/rat_meshes.gd`) | `_pool_cache` | 4 running `rat0..3`, 9 `beast0..8`, `carried` (`limp`). | Pool key (invariant). | Immutable meshes; per-Run `MultiMesh`es built in `street_figures.pool()`. |
| **Hellmouth pools** (`scripts/modes/endless/maw_meshes.gd`) | `_cache` | `maw0..3`, `maw_eye`, `maw_stone`, `lick`, `fang`. | Pool key (invariant). | Immutable meshes. |
| **Drowned God / Tentacles** (`scripts/modes/endless/tentacles.gd`, `scripts/modes/endless/deep_figures.gd`) | `tentacles._mesh_arrays`, `deep_figures._mesh_cache` | Tentacle indexed surface geometry `Array` (72×16 rings + 52 suckers); `hole`, `collar0..2`, `cult0..3` `ArrayMesh`es. | Static / pool key (invariant). | `tentacles.gd` mutates `_texture` (spine) and `_inks` (`lead_at`) every Run, so only geometry arrays are cached and each Run builds a fresh `ArrayMesh` + fresh `body`/`rim` `ShaderMaterial`s. `deep_figures.gd` keeps `_sea`, `_eye`, `sheet`, `leaf`, and `_rims` per-Run. |
| **Calamity pools** (`scripts/modes/endless/calamity_meshes.gd` via `blazing_star.gd`, `locusts.gd`, `vitus.gd`, `wild_hunt.gd`) | `_cache` | `comet0..2`, `flame0..2`, `stone`, `rim0..3`, `hatch0..3`, `shade`, `locust0..1`, `bare`, `dancer0..3`, `clasp`, `hound0..7`, `rider0..7`, `king0..7`, `lane0..3`, `hoof0..1`. | Pool key (invariant). | Immutable meshes (`_print` was already static and unmutated). |
| **Pox / Graves / Sickness pools** (`scripts/modes/endless/pox_meshes.gd` via `open_graves.gd`, `pox.gd`, `sickness.gd`) | `_cache` | `grave`, `sore0..4`, `spurt0..2`, `pox_stain`, `mother0..2`, `bladder0..1`, `fire0..2`, `cart`, `boards`. | Pool key (invariant). | Immutable meshes. `vein_quad(_ink)` in `pox.gd` is **not** cached because `_ink` is mutated every frame. |
| **Lead Rat figure** (`scripts/modes/endless/lead_figure.gd`) | `_mesh_cache`, `_line_cache` | 17 Lead Rat pose `ArrayMesh`es (`Rats.beast_poses() + Moves.LEAD_POSES`, with `window_radius = 0.0`) and the unmutated `_chain()` outline `ShaderMaterial`. | Static (invariant). | Wound/shield flashes set `material_overlay` on per-Run `MeshInstance3D` nodes, never mutating the cached meshes or `_line_cache`. |
| **Prey & street crows** (`scripts/modes/endless/prey_figures.gd`) | `_cache` | All 64+ prey meshes (`pigeon`, `hen`, `chick`, `rooster`, `pig`, `dog`, `cat`, `rat0..3`, `feather`, `squeal`), 10 `crows` meshes, struck `paper` material, and the shared `EnemyEdge` pass table (`_edges`). | **Keyed on `EnemyEdge.on()`** (rebuilt if `--no-enemy-edge` state differs). `edge_ink` on cached `_edges` is synced to `EnemyInk.current` immediately in `setup()` and whenever `EnemyInk.current` changes in `finish()`. | Each Run builds fresh `MultiMesh`es and `MultiMeshInstance3D`s; `crows` array is copied via `crows.assign(...)` into each Run's instance. |

---

## What is still rebuilt every Run and why

- **All `MultiMesh`, `MultiMeshInstance3D`, and `StreetPoseBuffer` objects:** instance counts, transforms, custom data, and visibility change continuously during play.
- **Crowd live `ArrayMesh` wrapper + `ShaderMaterial` (`crowd_figures.gd`):** cheap (< 1 ms for all 12 roles when built from cached arrays/LODs/textures) and required so `deep_figures.gd::wet()` never leaks its `next_pass` rim from one Run to the next.
- **Per-Run animated/mutated materials:** `tentacles.gd` (`_texture` + `_inks`), `deep_figures.gd` (`_sea`, `_eye`, `_rims`), `pox.gd` (`_ink` vein shader + `vein_quad`), `lead_figure.gd` (`_wound_materials`), `round.gd` (`_ink_page` colour drain).
- **Seed- and Run-dependent world state:** `district_def.exterminator_packed()` (seed-selected hunter), the initial 9 `Chunk`s, `NavField` bake, `_warm_furnishings()`, `wide_street`, `squares`, `rites`, `motes`, `finds`, `HUD`, `picker`, `plates`, `church`, `vigil`, `rage`.
- **Lazy mid-Run worker-thread cuts** (`murder.gd`, `giants.gd`, `great_crow.gd`, `tide_figures.gd`): left untouched because they do not run during Play loading (only when the corresponding Perk/Abomination activates mid-Run).

---

## Expected savings & baseline numbers

Baseline warm Play times from `docs/work/menus/loading/HANDOVER.md` (before caching, 3440x1440 / 1920x1080, Play `c` without pictures):

| Step | Before (warm Play) | Expected Play 2 (cached) | Notes |
|---|---|---|---|
| Crowd setup (`crowd`) | 2.1–2.2 s | ~50–120 ms | Skips 12 GLB rig instantiations, 252 skeleton pose bakes, 12 `ImporterMesh.generate_lods`, 24 `ImageTexture` uploads, pale body bleed/PCA, archer/trebuchet/elite/stain mesh builds. |
| Arms & effects setup (`arms`) | 0.8–0.9 s | ~30–80 ms | Skips all 24 `POOLS` meshes (incl. `Ships.mast` 2×256×256 CPU paints & `Ships.wave`), `Rats.fill`, `Maws`, `Tentacles` geometry, `Deep`, all 4 Calamities, Pox/Graves/Sickness, and Mother/Young worker task once inked. |
| Street GLB loads (`glbs`) | 0.4 s | ~0–20 ms | `_warm_kit` keeps all character + kit GLBs resident; only `exterminator_packed()` runs. |
| Lead Rat figure (`lead`) + Prey (`prey`) | part of ~0.6 s "rest" | ~10–30 ms combined | Skips 17 heavy `Rats.rat()` cuts (Lead) + 74 prey/crow cuts (Prey). |
| Chunks (`chunks`) + Furnishings (`furnish`) + Rest (`rest`) | ~0.1 s + ~0.2–0.4 s | ~0.2–0.5 s unchanged | Seed-dependent; still built every Run. |
| **Total street `_ready()`** | **4.5–4.9 s** | **~0.35–0.85 s** | **~3.7–4.3 s saved on Play 2+**. `LoadingScreen.HOLD` (0.8 s) + fades mean Play-to-street should drop from ~5.4–5.8 s to ~1.4–2.0 s. |

**Numbers measured in this lane:** none (no shell available). Opus will record the real numbers from `--loading-film=twice`.

---

## Timing output and `--loading-film=twice`

### New `STREET_BUILD` lines (on every `--endless-probe` run)
At the end of `round.gd::_ready()`, when `--endless-probe` is active, it prints:
```text
STREET_BUILD total_ms=<int> chunks_ms=<int> furnish_ms=<int> rest_ms=<int>
STREET_BUILD step=glbs ms=<int> cached=<true|false>
STREET_BUILD step=arms ms=<int> cached=<true|false>
STREET_BUILD step=lead ms=<int> cached=<true|false>
STREET_BUILD step=crowd ms=<int> cached=<true|false>
STREET_BUILD step=prey ms=<int> cached=<true|false>
```

### New `--loading-film=twice` flag (`scripts/ui/menus/loading_film.gd`)
Because `tests/run_tests.ps1 -Check endless` boots into `round.tscn` first, `--loading-film=twice`:
1. Switches from the boot street to `scenes/ui/title.tscn`, waits two frames so the boot street is freed, and calls `RoundScript.clear_street_caches()`.
2. Presses Play (`run=first`) with **no screenshots** (`_expose` is a no-op) so timings reflect real player speed with empty street caches.
3. Returns to the title and presses Play again (`run=second`) with street caches warm.
4. Asserts both Plays reach the street, free the loading screen, and hit all five street caches on `second` (`LOADING ok    second: street caches hit`).
5. Prints `LOADING_TWICE first_ready_ms=<int> second_ready_ms=<int> saved_ms=<int>` and `LOADING_FILM ok=true`.

Existing `--loading-film` and `--loading-film=reduced` keep their exact `a`/`b`/`c` screenshot behaviour and now also emit `STREET_BUILD`.

---

## Proof commands for Opus

Run inside `C:\Users\Home\Documents\plaag-cache`:

### 1. Quick suite (headless)
```powershell
./tests/run_tests.ps1
```
**Expect:** `PASS run_checks` (all checks pass, exit 0, no GDScript parse errors).

### 2. Endless checks on seeds 43 and 57 (headless)
```powershell
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check','--seed=43') -TimeoutSeconds 180
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check','--seed=57') -TimeoutSeconds 180
```
**Expect:** `ENDLESS_FLOW checks=145 failed=0` (or current check count with `failed=0`) in `godot.log` on both seeds, and no new errors introduced by this branch. *(Note from `HANDOVER.md`: both seeds had a pre-existing `ERROR: Parameter "material" is null.` in `material_get_instance_shader_parameters` after RatCatcher arrives on `horde`.)*

### 3. Measure Play 1 (uncached) vs Play 2 (cached) in one session (rendered)
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe','--loading-film=twice','--seed=43') -LockWaitSeconds 600 -TimeoutSeconds 300
```
*(Optionally repeat at `-Resolution 3440x1440` to compare directly with `HANDOVER.md`.)*

**Lines to read in `godot.log`:**
- After boot (ignore the first `STREET_BUILD` block from boot):
- **Play 1 (`first`):**
  - `STREET_BUILD total_ms=...` (~3500–4800 ms)
  - `STREET_BUILD step=glbs/arms/lead/crowd/prey ms=... cached=false`
  - `LOADING_TIMES run=first ... street_ready_ms=...`
- **Play 2 (`second`):**
  - `STREET_BUILD total_ms=...` (target < 900 ms)
  - `STREET_BUILD step=glbs/arms/lead/crowd/prey ms=... cached=true` (crowd/arms/lead/prey/glbs each dropping to tens of ms or near 0 ms)
  - `LOADING_TIMES run=second ... street_ready_ms=...`
- **Summary & assertions:**
  - `LOADING ok    second: street caches hit`
  - `LOADING_TWICE first_ready_ms=... second_ready_ms=... saved_ms=...` (`saved_ms` should be ~3000–4200 ms)
  - `LOADING_FILM ok=true` and `PASS endless`

### 4. Existing loading film regression check (rendered)
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe','--loading-film','--seed=43') -LockWaitSeconds 600 -TimeoutSeconds 300
```
**Expect:** `LOADING_FILM ok=true`, `PASS endless`, and Play `c` (`LOADING_TIMES run=c`) substantially faster than `HANDOVER.md`'s 4.71 s `street_ready_ms`.

---

## Risks & what is not done

1. **Session memory footprint:** Keeping baked Crowd pose textures (24 `ImageTexture`s of `FORMAT_RGBF`), procedural meshes, and town kit GLB `PackedScene`s in `static var`s retains them for the lifetime of the process (~few tens of MB RAM/VRAM). Intentional for fast replays; `RoundScript.clear_street_caches()` is available if memory ever needs freeing.
2. **`--loading-film=twice` GLB measurement caveat:** Clearing `_warm_kit` before `first` drops our references, but OS file cache (and any `PackedScene` still referenced indirectly by Godot or another autoload) can make `first`'s `glbs` step faster than a cold boot from disk. Comparing `STREET_BUILD step=glbs` at boot vs `first` vs `second` shows both disk and in-session costs.
3. **`CrowdFigures` live `ArrayMesh` surface format:** Caching `ImporterMesh.get_mesh().surface_get_arrays(0)` and rebuilding each Run's live `ArrayMesh` via `add_surface_from_arrays(..., arrays, [], lods)` mirrors what `bodies.gd` already does for fallen bodies. Opus should visually spot-check Crowd rendering and Drowned God `wet()` rim across two back-to-back Runs to confirm LODs and vertex IDs match 1:1.
4. **Settings changes between Runs:**
   - `Palette`: post-process shader only; unaffected.
   - `Look`: `Look.street_flat` tracks cached prop materials via `WeakRef` and re-tints them automatically when `Look.choose()` runs; `ink_crowd.gdshader` uses global uniform `ink_look`.
   - `EnemyInk`: world meshes use constant `EnemyInk.KEY`, and `prey_figures.gd` syncs `edge_ink` on cached `EnemyEdge` materials in both `setup()` and `finish()`.
   - `reduce_motion` / `effects_level`: not read during mesh/texture baking (only read at runtime during `_process`/drawing).
5. **Not done:**
   - No caching of `_warm_furnishings()` or initial `Chunk` geometry (depends on `world_seed` and `lean.streets()`).
   - No caching of lazy mid-Run worker-thread pools (`murder.gd`, `giants.gd`, `great_crow.gd`, `tide_figures.gd`).
   - No headless unit test added for cache clearing/reuse (the figure bakes are skipped headless; `--loading-film=twice` exercises the full real-game cache hit path).

---

## Hooks in files outside `scripts/ui/menus/`

All files modified in this lane:
- `scripts/town/chunk_round.gd` — `_warm_kit` static cache, `clear_warm_kit()`, `_glbs_ms` / `_glbs_cached` / `_chunks_ms` timing fields.
- `scripts/modes/endless/round.gd` — `clear_street_caches()`, `build_times` dictionary, `STREET_BUILD` probe prints.
- `scripts/modes/endless/crowd_figures.gd` — `_role_cache`, `_prop_cache`, `cache_hit`, `clear_cache()`, fresh per-Run `ArrayMesh` + `ShaderMaterial` wrapper.
- `scripts/modes/endless/bodies.gd` — `_pale_cache`, `clear_cache()`.
- `scripts/modes/endless/stains.gd` — `_blot_cache`, `clear_cache()`.
- `scripts/modes/endless/archer_figures.gd` — `_mesh_cache`, `clear_cache()`.
- `scripts/modes/endless/siege_engine.gd` — `_mesh_cache`, `clear_cache()`.
- `scripts/modes/endless/elites/street_meshes.gd` — `_mesh_cache`, `clear_cache()`.
- `scripts/modes/endless/street_figures.gd` — `_mesh_cache` (for `POOLS` + `Mother` + `Young`), `cache_hit`, `clear_cache()`, incremental Mother/Young worker cut.
- `scripts/modes/endless/rat_meshes.gd` — `_pool_cache`, `clear_cache()`.
- `scripts/modes/endless/maw_meshes.gd` — `_cache`, `clear_cache()`.
- `scripts/modes/endless/tentacles.gd` — `_mesh_arrays` geometry cache (materials stay per-Run), `clear_cache()`.
- `scripts/modes/endless/deep_figures.gd` — `_mesh_cache` (water/eye/rims stay per-Run), `clear_cache()`.
- `scripts/modes/endless/calamity_meshes.gd` + `blazing_star.gd`, `locusts.gd`, `vitus.gd`, `wild_hunt.gd` — `_cache`, `cached()`, `clear_cache()`.
- `scripts/modes/endless/pox_meshes.gd` + `open_graves.gd`, `pox.gd`, `sickness.gd` — `_cache`, `cached()`, `clear_cache()`.
- `scripts/modes/endless/lead_figure.gd` — `_mesh_cache`, `_line_cache`, `cache_hit`, `clear_cache()`.
- `scripts/modes/endless/prey_figures.gd` — `_cache` keyed on `EnemyEdge.on()`, `cache_hit`, `clear_cache()`, `EnemyInk.current` sync in `setup()`.
- `scripts/ui/menus/loading_film.gd` — `--loading-film=twice` flag, cache reset before `first`, `LOADING_TWICE` summary and cache-hit check.

---

## Art needed

None. Code-only caching lane; all existing art and shaders are unchanged.

## Measured (Opus, 2026-12-07, 3440x1440, hidden desktop)

- `--loading-film=twice`: the street's build went from 3980 ms (first Play, caches empty) to 504 ms (second Play); the five cached steps fell to 0-8 ms each. Play to the swarm off: 5.7 s, then 1.9 s.
- That fast street showed before the HUD's head had printed on its thread, so later Plays opened without the head for a second or two. The loading screen now waits in a `settling` state until everything in the `printing` group (hud_health.gd `printed()`) is in, at most 2.5 s. With that, `--loading-film` Plays b and c reach the street in 2.6 s (horde: 5.1-5.6 s), with the head whole; the head's print is about 1.1 s of it.
- Checks: seeds 43 and 57 181/181, quick 127/127 (only the known engine noise).

