# Handover — Live Palette Sliders & Start-of-Run Fade (`palette-sliders`)

> **Partly superseded on 2026-12-05 by LOOK.md beside this file.** The whole-screen
> start-of-Run fade is gone: no `begin_run`, `set_run_elapsed`, `end_run`, `push_menu`,
> `pop_menu`, `--palette-fade`, `palette_fade_at_start` or "Fade at start" row. The early
> street is faded at its source instead (`Ink.EARLY_CHROMA`). The defaults are no longer
> the source inks: the cold look is on by default, so the remap always runs. The remap
> maths below still holds, except that a white past the bone end now lands on the new bone.

## What is done

- **Whole-screen remap & fade shader** (`shaders/palette_remap.gdshader`):
  - Single-pass `canvas_item` shader reading `hint_screen_texture` with `filter_nearest` (one texture read per pixel, no extra viewports).
  - Projects each pixel in display sRGB onto the hinged two-triangle barycentric complex sharing the `INK–BONE` spine (`(INK, BONE, RED)` and `(INK, BONE, ENEMY)`), rebuilds with residual preservation (`c + Σ w_i (D_i - S_i)`), and applies the start-of-Run `fade` (chroma scaling + contrast compression toward the target `INK–BONE` midpoint).
- **Palette autoload** (`scripts/style/palette.gd`, registered in `project.godot` as `Palette`):
  - `CanvasLayer` at `layer = 129` (`process_mode = PROCESS_MODE_ALWAYS`) holding one full-rect `ColorRect` (`mouse_filter = IGNORE`, `focus_mode = NONE`).
  - Owns all source ink constants, default target constants, fade tuning constants (`FADE_CHROMA_MIN`, `FADE_CONTRAST_COMPRESS`, `RUN_FADE_DURATION`), `Palette.set_defaults(ink, bone, red, enemy)`, `reset_to_defaults()`, Run fade lifecycle (`begin_run`, `set_run_elapsed`, `end_run`), menu overlay fade override (`push_menu`, `pop_menu`), and the `--palette-fade=<0..1>` probe flag.
  - Default targets equal the exact source inks, so nothing visible changes at default except the start-of-Run fade.
- **Settings persistence** (`scripts/ui/settings.gd`):
  - Added `palette_ink`, `palette_bone`, `palette_red`, `palette_enemy`, `palette_fade_at_start` (default `true`) saved to `user://plaag_settings.cfg`, plus `set_palette(...)` for atomic resets and `save_path` for check isolation.
  - Choosing an `Enemy ink` preset (or passing `--enemy-ink=<name>`) syncs `palette_enemy` to `EnemyInk.bright()` so both controls stay coherent.
- **Settings UI** (`scripts/ui/settings_panel.gd`):
  - Added a right-hand `Palette` group in the same plain dark hand-cut style (no glows, gradients, boxes, or drop shadows):
    - Heading `Palette`, column letters `H` / `S` / `V`.
    - Four rows (`Ink`, `Bone`, `Red`, `Enemy`), each with a hand-cut swatch and three H / S / V strips that apply live while dragging and preserve Hue/Saturation when S or V hits 0.
    - Swatches are drawn in the **source** inks so the screen-space remap on layer 129 renders each swatch in its exact live target colour without double-remapping.
    - `Fade at start` toggle (`On` / `Off`, default `On`) and `Reset` control.
    - Full keyboard, gamepad, and mouse navigation; calls `Palette.push_menu()` / `pop_menu()` so opening Settings from the in-Run pause menu always previews true colours at `fade = 0` (unless pinned by `--palette-fade=`).
- **Endless Run lifecycle hook** (`scripts/modes/endless/round.gd`):
  - Calls `Palette.begin_run()` in `_enter_tree()`, connects `tree_exiting` to `Palette.end_run()`, and feeds `director.elapsed` via `Palette.set_run_elapsed(...)` in `_process()`.
- **Quick invariant checks** (`tests/run_checks.gd`):
  - Added `check_palette()` verifying layer order, shader load, default-equals-source invariants, smoothstep fade curve (`0s -> 1`, `90s -> 0.5`, `180s -> 0`), menu fade override, `Fade at start` toggle, `Palette.set_defaults(...)`, `reset_to_defaults()`, `Settings` ConfigFile save/load round-trip on a disposable file, and `settings_panel.tscn` instantiation.

---

## Where the pass lives and why

- **Node & layer:** `Palette` autoload (`scripts/style/palette.gd`), `extends CanvasLayer`, **`layer = 129`**, containing one `ColorRect` (`PRESET_FULL_RECT`, `MOUSE_FILTER_IGNORE`, `FOCUS_NONE`).
- **Existing CanvasLayer hierarchy verified in the repo:**
  - `0`: root 2D scenes (`title.tscn`, `story.tscn`, `nest.tscn`, `settings_panel.tscn` when opened from Title)
  - `1`: `HUD` (`scenes/ui/hud.tscn`, containing `plates` z=40, `awakening` z=60, `results_panel` z=60, `church/page` z=65, `announce/announcer` z=66, `gnaw_menu` z=80)
  - `2`: Perk picker stage (`scripts/modes/endless/picker.gd`)
  - `120`: F9 `DevMenu` (`scripts/modes/endless/dev_menu.gd`)
  - `128`: `Transition` autoload (`scripts/ui/transition.gd`)
  - **`129`: `Palette` autoload (this pass)**
- **Why layer 129 with a single `ColorRect`:**
  - Covers the 3D world + `page.gdshader`, `HUD`, `picker`, `story` plates, `title`, `nest`, `settings_panel`, `gnaw_menu`, and `Transition` rat swarm in one pass with zero extra viewports.
  - All 3D shaders (`shaders/ink/page.gdshader`, `shaders/parchment_ink.gdshader`, `shaders/ink/rite_sign.gdshader`) run during the 3D pass before any 2D `CanvasLayer`; `announcer.gd` renders into its own `SubViewport` (which does not contain `/root/Palette`) and composites onto HUD layer 1. Nothing reads the screen after layer 129, so nothing can double-apply the remap.
  - `get_viewport().get_texture().get_image()` (used by `--screenshot`, `--film`, `menu_film.gd`, `drain_film.gd`, `check_flow.gd`) captures after layer 129, so films and screenshots see the exact remapped and faded output.

---

## Source inks, near-variants, and remap maths

### Exact source inks read from the code

| Slot | Constant in `palette.gd` | Display sRGB | Primary code sources |
|---|---|---|---|
| **INK** | `SOURCE_INK` | `#191512` `(0.0980, 0.0824, 0.0706)` | `Woodcut.INK`, `MenuArt.INK`, `picker_emblems.gd`, `health_swap.gdshader`, `picker_print.gdshader` |
| **BONE** | `SOURCE_BONE` | `#fff1cf` `(1.0000, 0.9451, 0.8118)` | `Woodcut.BONE`, `MenuArt.BONE`, `picker_emblems.gd`, `health_swap.gdshader`, `picker_print.gdshader` |
| **RED** | `SOURCE_RED` | `#98291f` `(0.5961, 0.1608, 0.1216)` | `Woodcut.RED`, `MenuArt.RED`, `picker_emblems.gd`, `health_swap.gdshader` |
| **ENEMY** | `EnemyInk.bright()` (default `SOURCE_ENEMY`) | `(0.16, 0.66, 0.60)` for `verdigris` (tracks active `EnemyInk.current`) | `scripts/style/enemy_ink.gd` (`INKS[current][3]`), `Woodcut`, `story.gd`, `announcer.gd` |

*(Note: `Color("f4e6c3")` mentioned in the brief does not appear in the codebase; the real BONE constant across woodcuts, menus, emblems, and 2D shaders is `#fff1cf`.)*

### Near-variants found in the codebase

- **Darker / warmer INK & greys along the INK–BONE axis:**
  - `shaders/ink/page.gdshader` `pal_black` `(0.071, 0.055, 0.051)` (`#120e0d`)
  - `UiKit.INK` / `Ink.INK` / `page.gdshader` `ink_color` `(0.165, 0.129, 0.106)` (`#2a211b`)
  - `MenuArt.DARK` `#2b241e`, `NestPage.FAINT` `#3a312a`, `SettingsPanel.GROOVE` `#3d352d`, `NestPage.TALLY_OFF` / `Nest.DIM_INK` `#4a3e33`, `MenuArt.GREY` / `round.gd` `FOURTH_INK` `#6b6157`, `SettingsPanel.DIM_BONE` / `MenuArt.DIMS[1]` `#a8977a`, `church/page.gd` `DIM` `(0.62, 0.58, 0.50)`
  - `dev_menu.gd` `FILL` `(0.03, 0.03, 0.03)`
- **BONE / parchment / Church pale white variants:**
  - `shaders/ink/page.gdshader` `pal_cream` `(0.851, 0.796, 0.678)` (`#d9cbad`)
  - `UiKit.PARCHMENT` / `Ink.CREAM` `(0.937, 0.890, 0.784)` (`#efe3c8`), `UiKit.PARCHMENT_LIGHT` `(0.965, 0.933, 0.858)`, `UiKit.PARCHMENT_DARK` `(0.847, 0.776, 0.635)`
  - `announcer.gd` pale white `(0.98, 0.965, 0.918)` / `#faf6ea`
- **RED variants:**
  - `shaders/ink/page.gdshader` `pal_red` `(0.561, 0.106, 0.082)` (`#8f1b15`)
  - `picker_emblems.gd` `RED_LIT` `#c4432f` `(0.769, 0.263, 0.184)`
  - `picker.gd` `NOTE_RED` `#e0664f` `(0.878, 0.400, 0.310)`
  - `picker_print.gdshader` burn red `(0.67, 0.13, 0.08)`
  - `UiKit.RED` / `Ink.RED` `#b5523b`, `RED_DARK` `#8e3b2b`
  - `chain_marks.gd` `FILLS` `#3a1d18`, `#5f241c`
- **ENEMY variants:**
  - `EnemyInk.printed()` (`INKS[current][2]`, e.g. `(0.04, 0.47, 0.43)` for Verdigris) and `EnemyInk.mark()` (`INKS[current][1]`, e.g. `(0.06, 0.41, 0.39)`)
- **Other accents:**
  - `MenuArt.CROWN` / `chain_marks.gd` `YELLOW` `#e0a92c`
  - Early-Run full-colour 3D street (`Ink.KIT_WASH` / `Ink.SURFACES`) before `ink_drain` reaches 1.0.

### Why a raw 3D tetrahedron inverse fails here, and what the shader does instead

In display sRGB, `SRC_INK`, `SRC_BONE`, `SRC_RED`, and default `SRC_ENEMY` (Verdigris `(0.16, 0.66, 0.60)`) are **nearly coplanar**:
- `det([BONE - INK, RED - INK, VERDIGRIS - INK]) = -0.00385`
- The perpendicular thickness of the tetrahedron is only `~0.008` (~2/255 in 8-bit colour), because `0.5 * RED + 0.5 * VERDIGRIS = (0.378, 0.410, 0.361)` passes right beside the `INK–BONE` axis.
- A naive `inv(M) * (c - INK)` therefore has condition number > 150: a 1/255 change on a neutral grey or Church pale white (`#faf6ea`) explodes into huge bogus `RED` and `ENEMY` weights.

Instead, `palette_remap.gdshader` splits the four inks along their shared `INK–BONE` spine into two well-conditioned closed triangles:
- **Triangle R:** `(S_ink, S_bone, S_red)` (`det_2d = 0.233`)
- **Triangle E:** `(S_ink, S_bone, S_enemy)` (`det_2d = 0.406` for Verdigris; `0.059..0.532` across all 5 `EnemyInk` pigments)

For each pixel `c` (display sRGB):
1. Project `c` orthogonally onto each closed triangle (exact Euclidean closest point on the interior or 3 edges) to get non-negative barycentric weights `wr = (w0, w1, w2)` and `we = (w0, w1, w3)` summing to `1`, with squared distances `d2_r`, `d2_e`.
2. Blend smoothly across the equidistant plane with `pick_e = smoothstep(-0.0005, 0.0005, d2_r - d2_e)` to form `w = (w_ink, w_bone, w_red, w_enemy)` (`w_i >= 0`, `Σ w_i = 1`). Both triangles agree identically on the shared `INK–BONE` edge, so neutral greys always get `w_red = w_enemy = 0`.
3. Rebuild with residual preservation:
   ```
   col = clamp(c + w_ink*(D_ink - S_ink) + w_bone*(D_bone - S_bone)
                 + w_red*(D_red - S_red) + w_enemy*(D_enemy - S_enemy), 0, 1)
   ```
   - For any colour inside either triangle, `c = Σ w_i S_i`, so this equals `Σ w_i D_i` exactly.
   - Near-variants outside the triangles snap cleanly to the nearest ink/edge weights (`pal_black` -> `w_ink = 1`, Church `#faf6ea` -> `w_bone = 1`, `RED_LIT` -> `~0.85 red + 0.15 bone`, `EnemyInk.printed()` -> `~0.67 enemy + 0.33 ink`) while preserving their small lightness/chroma offset.
   - When `D_i == S_i` (default palette), `D_i - S_i == 0` (and a uniform branch skips projection altogether), giving **bit-exact 0/255 identity** on every pixel — including early full-colour streets and story plates.

### Fade maths

Controlled by named constants in `scripts/style/palette.gd` (pushed to the shader as uniforms so Opus only edits one file):
- `FADE_CHROMA_MIN := 0.45`
- `FADE_CONTRAST_COMPRESS := 0.25`
- `RUN_FADE_DURATION := 180.0`

When `fade > 0`:
1. `lum = dot(col, vec3(0.299, 0.587, 0.114))`
2. `col = mix(vec3(lum), col, mix(1.0, FADE_CHROMA_MIN, fade))` (chroma × 0.45 at `fade = 1`)
3. `mid_grey = 0.5 * (dst_ink + dst_bone)`
4. `col = mix(col, mid_grey, fade * FADE_CONTRAST_COMPRESS)` (25% contrast compression toward the target INK–BONE midpoint at `fade = 1`)

Over an Endless Run (when `Settings.palette_fade_at_start` is on and `--palette-fade=` is not set):
- `fade = 1.0 - smoothstep(0.0, 1.0, clampf(elapsed / RUN_FADE_DURATION, 0.0, 1.0))`
- Menus (Title, Nest, Story, and Settings even when opened from in-Run Pause) use `fade = 0.0`.

---

## Performance (estimated — no shell in this lane)

- **Work per pixel at 3440×1440 (~4.95 Mpx):**
  - 1 full-screen `hint_screen_texture` backbuffer copy + 1 `filter_nearest` texture fetch + 1 RGBA8 render target write (~40–60 MB total memory traffic per frame).
  - ALU: ~5 ALU ops when targets equal sources (uniform branch skips triangle projection); ~55 FMA/dot/clamp ALU ops when custom targets are active; zero loops, zero transcendentals beyond `smoothstep`.
- **Estimated GPU cost at 3440×1440:** ~0.08–0.18 ms on mid-range desktop GPUs (bandwidth-bound, well under the 0.3 ms budget).
- **CPU cost:** event-driven on `Settings.changed`; one float uniform check per frame during a Run (skips uniform upload once fade reaches `0.0` or delta `< 0.0005`).

---

## Settings keys & API

Saved under `[settings]` in `user://plaag_settings.cfg`:

| Key | Type | Default |
|---|---|---|
| `palette_ink` | `Color` (also accepts `#RRGGBB` string on load) | `Color("#191512")` (`Palette.DEFAULT_INK`) |
| `palette_bone` | `Color` | `Color("#fff1cf")` (`Palette.DEFAULT_BONE`) |
| `palette_red` | `Color` | `Color("#98291f")` (`Palette.DEFAULT_RED`) |
| `palette_enemy` | `Color` | `Color(0.16, 0.66, 0.60)` (`Palette.DEFAULT_ENEMY`) |
| `palette_fade_at_start` | `bool` | `true` |

### Setting new default palette (for Opus)

Edit the four constants `DEFAULT_INK`, `DEFAULT_BONE`, `DEFAULT_RED`, `DEFAULT_ENEMY` in `scripts/style/palette.gd`, **or** call:

```gdscript
Palette.set_defaults(ink, bone, red, enemy)
```

Both update first-launch defaults and `Settings -> Reset`, while keeping `SOURCE_*` fixed to what Plaag's baked assets are printed in.

---

## Probe flags & verification commands for Opus

- **New probe flag:** `--palette-fade=<0..1>` (passed after `--`), pins `fade` to the given value everywhere (menus and runs, ignoring `palette_fade_at_start` and elapsed time).

### Commands to run (Windows PowerShell, Godot 4.6.3)

```powershell
$env:GODOT_EXE = 'C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe'

# 1. Quick contracts (includes check_palette: layer, shader load, fade curve, set_defaults, Settings save/load, SettingsPanel build)
./tests/run_tests.ps1
# Expect: PASS run_checks, 0 failures, 0 warnings/errors.

# 2. Endless flow checks on seeds 43 and 57
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')
# Expect: PASS endless on both seeds, 0 failures.

# 3. Identity verification vs horde (default targets, fade pinned to 0)
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--bot', '--seed=43', '--palette-fade=0', '--film=5,30', '--limit=35')
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--menu-film=title', '--palette-fade=0')
# Expect: frames match horde to within 1/255 (expected 0/255 with default targets and fade=0);
# title_50_settings.jpg shows the new right-hand Palette group cleanly without clipping or overlap.

# 4. Start-of-Run fade progression film (fade = 1 at start, 0.5 at 90s, 0 at 180s)
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--bot', '--seed=43', '--palette-fade=1.0', '--film=5', '--limit=8')
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--bot', '--seed=43', '--palette-fade=0.5', '--film=5', '--limit=8')
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--bot', '--seed=43', '--palette-fade=0.0', '--film=5', '--limit=8')
# And unpinned live ramp check (default Fade at start = on):
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--bot', '--seed=43', '--film=5,90,185', '--limit=190')
# Expect: t=5s is visibly desaturated/low-contrast, t=90s halfway strengthened, t=185s full colour matching --palette-fade=0.

# 5. GPU cost measurement at 3440x1440
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Arguments @('--endless-probe', '--bot', '--seed=43', '--gpu-perf', '--palette-fade=0.5', '--limit=15')
# Compare gpu_median_ms against horde (or with _rect hidden): delta should be well under 0.3 ms.

# 6. Manual interactive check in real game
# Open Title -> Settings: drag Ink/Bone/Red/Enemy H/S/V sliders -> whole screen + swatches update live,
# restart game -> custom colours persist, press Reset -> restores defaults;
# start Run -> starts faded and strengthens over 3 min; ESC -> Settings previews at fade=0 and returns to Run fade on close;
# toggle "Fade at start" Off -> Run immediately shows full colour.
```

---

## Hooks in files outside the palette area

- `project.godot`: registered `Palette="*res://scripts/style/palette.gd"` under `[autoload]` (after `InkStyle` and `Settings`).
- `scripts/ui/settings.gd`: added the 5 `palette_*` properties, `save_path`, `set_palette(...)`, CLI `--enemy-ink=` sync, and ConfigFile load/save.
- `scripts/ui/settings_panel.gd`: two-column layout with the `Palette` group on the right, swatch/HSV slider controls, `Fade at start`, `Reset`, and `Palette.push_menu()` / `pop_menu()`.
- `scripts/modes/endless/round.gd`: `_enter_tree()` registers `begin_run` / `end_run` and `_process()` feeds `director.elapsed` to `Palette.set_run_elapsed()`.
- `tests/run_checks.gd`: added `check_palette()`.

---

## Risks & limitations

- **OS chrome not covered:** the Windows window title bar, OS cursor, and any native OS dialogs sit outside Godot's viewport and are not affected by the pass.
- **Extreme user palettes on Settings:** because the remap covers Settings itself, dragging `Ink` and `Bone` to the same colour makes Settings text low-contrast until the user moves a slider back or clicks `Reset` (or deletes `user://plaag_settings.cfg`).
- **Narrow (< 16:9) windows:** the two-column Settings layout is sized symmetrically for 16:9 (`1280×720` base, `72` logical units margin left and right) and wider (`21:9` `3440×1440`). Very narrow 4:3 viewports may clip the rightmost `V` strip.
- **`Enemy ink` preset vs custom `Enemy` slider:** clicking one of the 5 `Enemy ink` pigments intentionally resets `palette_enemy` to that pigment's `bright()` so the player can either pick a preset or fine-tune from it.
- **Pause & Results fade:** opening the in-Run ESC pause menu (`gnaw_menu.gd`) keeps the Run's current fade because half of the screen is still the street; opening `Settings` from ESC pushes fade to `0` so sliders can be judged accurately; `ResultsPanel` keeps the frozen Run's fade until returning to the Nest or Title.
- **Story / early-Run non-four-ink hues:** `CROWN` gold (`#e0a92c`) and the early full-colour 3D street (before `ink_drain` reaches `1.0`) lie outside the four-ink triangles; they remain bit-exact at default targets and shift smoothly with their nearest ink triangle when custom targets are set.

---

## What is not done

- No Godot executable, headless checks, `--endless-check`, bot runs, GPU measurements, or films were executed in this session (no shell access in this lane). Opus needs to run the verification commands above and commit after review.

---

## Art needed

- None required for this lane's mechanism: the `Palette` group in `settings_panel.gd` reuses the existing hand-cut slider strips (`_draw_strip`) and jittered pigment blocks (`_draw_swatch`, matching `_draw_inks`) in plain dark ink/bone/red. If Opus wants custom woodcut marks for the `H` / `S` / `V` headers or swatch frames later, sizes in 720p logical units are `24×24` per swatch and `120×22` per slider strip.
