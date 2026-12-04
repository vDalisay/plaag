# Crow Dive — Height, Shadow, Parallax & Draw Order Handover

Branch: `crow-dive` (worktree `C:\Users\Home\Documents\plaag-p3-runs`, cut from `horde`).
Scope: code-only presentation of height during dives for the **Murder** and **Great Crow** in Endless, plus `--crow-dive-film`. No art, meshes, textures, or shaders were made or altered; no shell/Godot commands were run (shell was denied in this session).

---

## 1. What Changed

In Plaag's orthographic camera (`pitch_deg = 65.0`, `follow_camera.gd`), world height `y` previously did not change drawn size and shifted high birds ~2.8–6.0 m north of their ground footprint while still letting taller roofs occlude them. Height is now communicated explicitly through **size**, **batched ground shadow**, **subtle north parallax**, and **camera-axis depth lift** over roofs.

### Murder (`scripts/modes/endless/murder.gd`)

Every `Bird` now tracks normalized altitude `alt` (`0.0` = ground/strike, `1.0` = high wheeling circle), `start_alt`, `anchor`, and `start_anchor` so every state transition is continuous with zero size or position pops.

#### Constants
| Constant | Value | Meaning |
|---|---|---|
| `HIGH_SCALE` | `2.2` | Drawn size multiplier at full wheeling height (`alt = 1.0`) vs true ground size (`1.0×` at `alt = 0.0`). |
| `DIVE_DUR` | `0.52` s | Nominal dive duration (`DIVE_DUR_MIN = 0.45` s, `DIVE_DUR_MAX = 0.60` s) for both `DIVE` and `FEAST_DIVE`. |
| `PARALLAX_MAX` | `0.60` m | Subtle shift toward top of screen (`-Z`) at full height (`alt = 1.0`), converging to `0.0` m at strike (`alt = 0.0`). |
| `HIGH_LIFT` | `16.0` m | Offset along camera view axis (`cam.global_transform.basis.z`, zero screen shift) when high, matching `vfx_layers.gd` `LIFT_MOST` so high crows draw over every roof and street prop. |
| `STRIKE_LIFT` | `1.25` m | Camera-axis depth at standing-person strike (normal street depth, under roofs, over target legs). |
| `GROUND_LIFT` | `0.22` m | Camera-axis depth at corpse strike and `FEAST_PECK`. |
| `GROUND_Y` | `0.06` m | Ground plane height for batched shadows. |
| `SHADOW_HIGH_SCALE` | `0.40` | Shadow scale multiplier while high (small). |
| `SHADOW_LOW_SCALE` | `0.95` | Shadow scale multiplier at strike (stays just inside the crow's outer bone rim so the rim and red crown speck remain crisp on overlap). |
| `SHADOW_PAPER` | `1.1` m | `paper` uniform on `vfx_crow_shadow.gdshader` for Murder shadows (smaller than Great Crow's `4.0` m so dives near the Lead Rat still show landing shadows while keeping the Lead Rat's feet clear). |
| `SHADOW_TIERS` | `[[10.5, 1.0], [6.2, 1.6], [3.8, 2.3]]` | `[spacing, ink_width]` on `vfx_crow_shadow.gdshader` for high/faint (`alt >= 0.78`), mid-dive (`0.32 <= alt < 0.78`), and low/strike (`alt < 0.32`). |

#### Curves
- **Dive (`DIVE` and `FEAST_DIVE`)**:
  - Vertical altitude uses **quadratic ease-in**: `u_drop = t * t`, `alt = lerpf(start_alt, 0.0, u_drop)`. The crow lingers briefly large at the top of the stoop and accelerates down to true ground size (`1.0×`) at `t = 1.0`.
  - Horizontal approach uses `u_xz = t * (1.7 - 0.7 * t)` (70% ease-out + 30% linear), swinging over the target early while still high so the second half reads as a steep vertical stoop onto the victim/corpse without stalling yaw.
- **Recover (`RECOVER`)**:
  - Uses **quadratic ease-out**: `u = 1.0 - (1.0 - t) * (1.0 - t)`, `alt = lerpf(start_alt, 1.0, u)`, growing smoothly back to `2.2×` as it climbs into its circle.
- **Size**: `draw_size = (b.size * view_scale()) * lerpf(1.0, HIGH_SCALE, alt)`.
- **Placement & Draw Order**:
  - `draw_pos = b.anchor + Vector3(0.0, 0.0, -PARALLAX_MAX * alt - bob * 0.4 * alt) + cam_back * lerpf(base_lift, HIGH_LIFT, smoothstep(0.0, 0.55, alt))`.
  - Because `cam_back` (`cam.global_transform.basis.z`) is strictly parallel to the orthographic view rays, `lift` introduces **0.00 m** of screen shift while cleanly lifting high crows over every roof (`HIGH_LIFT = 16.0` m) and returning grounded crows (`FEAST_PECK`, `ROOF_PERCH`, strike) to normal street/roof depth.
  - At `alt = 0.0`, `parallax == 0.0` and `bob * alt == 0.0`, so the crow meets its ground shadow at `b.anchor` **exactly** at the strike.
  - `ROOF_PERCH` anchors directly on `b.goal` (`Pox.roof_of(house)`) with `alt = 0.0`, `base_lift = 0.0`, `grounded = true`, and no street shadow underneath the house. `ROOF_FLY` interpolates `anchor` seamlessly between street and roof ridge so there is no screen jump when chaining to or from roofs.
- **Batched Shadows**:
  - Three `MultiMeshInstance3D` pools (`murder_shadow0`, `murder_shadow1`, `murder_shadow2`, `POOL_SLOTS = 48` each) commit the already-cut `_cut[Birds.GLIDE][0]` body block with existing `shaders/vfx_crow_shadow.gdshader` at `render_priority = Layers.VEIL` (under every Colony mark and enemy telegraph).
  - Unchanged gameplay: dive launch cadence (`_dive_left`), volley count, targeting, Infection damage, blinding, roof jumps, and corpse Blight are untouched.

### Great Crow (`scripts/modes/endless/great_crow.gd`)

Checked `great_crow.gd`: previously its `DIVE` ignored height in both drawn size and shadow density/size, and its world `y = 6.5..12.8` drifted up to 6 m north of its shadow.
- Added `alt` (`0.0..1.0`) and `DIVE_DROP_SHARE := 0.55`: during `DIVE` (triggered by **Surge** or auto-dive), `alt` drops via quadratic ease-in over the first 55% of `_dive_dur` (`~0.44–0.62` s across stages 1–5), skims the street at `alt = 0.0`, lifts gently to `0.14` in the final 15%, and climbs back to `1.0` via ease-out in `PULLUP`.
- **Size**: Wheeling high (`alt = 1.0`) remains capped at Opus's existing `SPAN_MOST` (`0.34` of view height, preserving the 7–9.5% ink budget). Ground size is `wheel_size / Murder.HIGH_SCALE`, so during a dive it shrinks smoothly down to ground size via `Murder.height_scale(alt)` and grows back on pull-up.
- **Shadow**: Stored `_shade_mat` so `_draw_shadow()` smoothly tightens `spacing` (`9.8 -> 4.0`) and widens `ink_width` (`1.1 -> 2.2`) as `alt` drops, while keeping `TELEGRAPH` warning prints crisp (`6.0 / 1.7`). Shadow scale uses `ground_size * Murder.shadow_scale(alt)` and dive trail prints remember each drawing's shadow scale.
- **Placement, Court, Flock & Wedge**: Uses `Murder.height_parallax(alt)` and `Murder.height_lift(alt, STREET_LIFT)` so the Great Crow, Stage 0 flock, court, and dive wedge draw over roofs when high, shrink into the street on dive, and meet their shadows at ground level. `--crow-gallery` is preserved unchanged. Great Crow drawings (`great_crow_meshes.gd`) were not touched.

### Where the Future Red Outline Hooks In (for Opus)

Two clean hooks are ready without restructuring the pools:
1. **Whole-Murder / Great Crow red rim (simplest, zero extra buffers)**:
   - Murder crows have their own dedicated `ArrayMesh`es and `ShaderMaterial`s in `scripts/modes/endless/murder.gd` (`ensure_pools()`, line 158, separate from ambient crows in `prey_figures.gd`).
   - `Birds.mesh()` (`bird_meshes.gd`, line 279) attaches `ink_titan_rim.gdshader` as `coat.next_pass` with `tint` and `rim_width` shader parameters. Changing the rim `tint` from `BONE` to `Shrouds.RED` (or adding an outer `RED` + inner `BONE` rim pass, or enabling `RIM_PIXELS` for constant pixel width) immediately outlines every Colony Murder crow — and `ink_titan.gdshaderinc` line 47 already scales rim width with instance scale across the `2.2× -> 1.0×` dive.
   - The Great Crow's equivalent hook is `great_crow_meshes.gd` `mesh()` (line 274, `ink.ink(Color.WHITE, BONE, rim_width)`).
2. **Per-instance dive/altitude outline emphasis (if desired)**:
   - Enable `mm.use_custom_data = true` on `"murder0"`..`"murder9"` in `street_figures.gd` (add an optional `use_custom := false` arg to `add_pool()` and a `place_custom(key, xf, data)` helper), write `Color(alt, 1.0 if state == DIVE else 0.0, 0.0, 0.0)` from `murder.gd` `_draw_bird()`, and read `INSTANCE_CUSTOM` in `shaders/ink/ink_titan_rim.gdshader`.

---

## 2. Probe Flag `--crow-dive-film` & Commands for Opus

Added `scripts/modes/endless/crow_dive_film.gd` and wired `--crow-dive-film` in `scripts/modes/endless/probe.gd` (lines 372–375).

### What `--crow-dive-film` Saves
Under `PLAAG_TEST_ROOT`:
- `crow_dive_1_high.jpg`: dive start (`t <= 0.24`, `alt ~ 0.95..1.00`, ~`2.2×` ground size, small faint shadow, `0.6 m` north parallax, drawing over roofs).
- `crow_dive_2_mid.jpg`: mid-dive (`t >= 0.52`, `alt ~ 0.65..0.73`, shrinking, medium shadow growing darker).
- `crow_dive_3_strike.jpg`: strike moment (`t >= 0.92` or impact frame, `alt <= 0.15`, ~`1.0×` ground size, dark sharp shadow meeting the crow at the target).
- `crow_dive_4_recover.jpg`: climbing recovery (`RECOVER`, `t >= 0.45`, `alt >= 0.70`, growing large again, shadow shrinking/fading).
- `crow_dive_sheet.jpg`: 4-panel horizontal contact sheet (`2560×360`) of all four moments side by side.
- Also prints `CROW_DIVE_FILM ok=<bool> frames=4 metrics=[...]` verifying `high_scale > mid_scale > strike_scale`, `recover_scale > strike_scale`, `strike_shadow > high_shadow`, and `strike_parallax <= 0.20` (works both rendered and headless).

### Exact Commands for Opus to Run

#### A. Regression Flow Checks (Seeds 43 and 57)
```powershell
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')
```
**Expected**: Exit 0, zero parse/script errors, all `ENDLESS_FLOW` assertions pass.

#### B. Crow Dive Film (Headless Invariant Check + Rendered Frames)
```powershell
# Quick headless math/state verification
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-probe', '--crow-awake', '--crow-dive-film', '--seed=43')

# Rendered frames (saves crow_dive_1_high..4_recover.jpg + crow_dive_sheet.jpg)
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--crow-awake', '--crow-dive-film', '--seed=43')

# Rendered with Stage 2 Great Crow also visible
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--crow-awake=2', '--crow-dive-film', '--seed=43')
```
**Expected**: `CROW_DIVE_FILM ok=true frames=4`; in the saved frames, verify:
1. High crow is ~2.2× ground size, draws cleanly above roofs, sits ~0.6 m north of a small faint hatched shadow.
2. Mid-dive crow has shrunk noticeably and its shadow has grown larger and darker.
3. At strike, crow is ground-sized and lands dead-on its dark sharp shadow (bone rim and red crown speck still crisp).
4. Recovering crow swells back up and lifts away from its shrinking shadow.

#### C. Great Crow Surge Dive Check (Stages 2 & 5)
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--crow-awake=2', '--fixed-kit', '--god', '--start-at=120', '--surge-at=126', '--film-awake=1,4,6.3,6.6,7.0,7.5,9', '--limit=134', '--seed=43')
```
**Expected**: Great Crow shrinks cleanly from wheeling size into the street during the Surge dive (`6.3 -> 6.6 -> 7.0`), shadow darkens as it drops, and it swells back up on pull-up (`7.5 -> 9`) without exceeding ink budget.

#### D. 1080p Performance Probe
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe', '--crow-awake=5', '--full-crowd', '--uncapped', '--dodge', '--start-at=240', '--profile-from=250', '--limit=280', '--seed=43')
```
**Expected**: `weapons_us` p95 remains ~1.1 ms (within noise of the prior Crow art lane's 84 fps / 1.1 ms baseline).

---

## 3. FPS & Cost Notes

- **Batching**: Murder shadows add **3** `MultiMeshInstance3D` pools (`murder_shadow0..2`, 48 slots each) to `street_figures.gd`, auto-hidden when count is 0. Zero per-bird nodes.
- **Zero per-frame allocations in bird loops**:
  - Replaced `"murder%d" % pose`, `"gcrow%d" % pose`, and `"gcrow_shadow%d" % pose` string formatting inside per-bird / per-frame draw calls with constant `PackedStringArray` lookups (`CROW_KEYS`, `SHADOW_KEYS`, `GCROW_KEYS`, `GCROW_SHADOW_KEYS`).
  - Cached `cam_back()` once per frame before iterating `birds`.
  - Replaced `[1.35, 1.2, 1.1][k]` array literal in `great_crow.gd` `_draw_court()` with `const COURT_MIN`.
  - Great Crow shadow darkening updates two scalar uniforms (`spacing`, `ink_width`) on one shared `_shade_mat` once per frame (zero extra draw calls).
- **Numbers measured**: None in this session (shell denied; Opus will record exact fps / `weapons_us` from Command D).

---

## 4. What Is Not Done & Hooks Outside Crow Area

- **Not done**: Runtime execution in Godot (`--endless-check`, `--crow-dive-film`, Great Crow Surge film, 1080p perf probe) and visual sign-off by Opus.
- **Hooks outside crow files**:
  - `scripts/modes/endless/probe.gd` (lines 372–375): added `--crow-dive-film` flag dispatch to `crow_dive_film.gd`.
- **Files added/edited**:
  - `scripts/modes/endless/murder.gd`
  - `scripts/modes/endless/great_crow.gd`
  - `scripts/modes/endless/crow_dive_film.gd` (new)
  - `scripts/modes/endless/probe.gd`
  - `docs/work/modes/endless/crow/DIVE.md` (this file)

---

## 5. Art Needed (for Opus)

All visuals reuse existing Murder crow meshes (`bird_meshes.gd`), Great Crow meshes (`great_crow_meshes.gd`), and `shaders/vfx_crow_shadow.gdshader`.

| Asset | Location / Consumer | Poses / Variants | Target Size / Scale | Notes |
|---|---|---|---|---|
| **Folded-Wing Murder Stoop Pose** | `bird_meshes.gd` (`MURDER_WINGS[Birds.FOLD]` or dedicated stoop pose) -> `murder.gd` `_draw_bird()` (`DIVE`, `FEAST_DIVE`) | 1 pose: `FOLD` / `STOOP` (wings tucked back into a spear/teardrop, head/beak driven forward) | Authored at `~0.45 m` body / `~1.0 m` tucked span; drawn at `0.60..0.80 × view_scale × (2.2 -> 1.0)` | Currently `DIVE` and `FEAST_DIVE` use `Birds.GLIDE` until `t > 0.78`, then `Birds.FLARE`, because `MURDER_WINGS` only sweeps `LEVEL`, `DOWN`, and `GLIDE`. A tucked stoop silhouette (matching the Great Crow's `Cut.FOLD`) will sell the plunge immediately. |
| **Colony Crow Red Outline** | `murder.gd` (`ensure_pools()`) / `bird_meshes.gd` (`mesh()`) / `great_crow_meshes.gd` (`mesh()`) | Material / rim pass change across `murder0..9` (and optionally `gcrow0..5`) | Rim `~0.075` world units (or `~2.5 px` at 1080p via `RIM_PIXELS`) in `Woodcut.RED_COLOR` / `Shrouds.RED` | Distinguishes Colony's Murder crows from ambient roof crows (`street_crows.gd`) and enemy silhouettes. See Section 1 "Where the Future Red Outline Hooks In". |
| **Optional Murder Ground Shadow Cut** | `murder.gd` (`SHADOW_KEYS` pools) | 1 flat shadow silhouette (oval/blot or tucked stoop shadow) if the hatched `Birds.GLIDE` body reads too spiky at `0.40×` high scale | `~0.8–1.2 m` at ground scale `1.0`, scaled `0.40×` (high) to `0.95×` (strike) | Current stand-in reuses `_cut[Birds.GLIDE][0]` laid flat with `vfx_crow_shadow.gdshader` across 3 hatch-density tiers (`10.5/1.0`, `6.2/1.6`, `3.8/2.3`). Inspect in `crow_dive_sheet.jpg` and replace only if a softer flat oval reads cleaner. |
