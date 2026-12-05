# NEST ZOOM handover: zoomed-in, scrollable Nest tree

Branch `picker-zoom` (cut from `horde`). Code only; no art was created or altered.

## What changed and where

- **`scripts/ui/nest/nest_page.gd`**
  - **Fixed zoom (`ZOOM := 1.8`)**: replaced the old fit-to-room scale (`minf(1.0, room / Cuts.TW)`) with `expected_scale() = ((REF_WIDTH - WORDS - 24.0) / Cuts.TW) * ZOOM` (`≈ 1.7509` page units per tree unit, exact 1.8x of the old 1920x1080 fit). Because the scale is fixed in 720-tall page units rather than proportional to viewport width, 1280x720, 1920x1080, and 3440x1440 all keep the same chamber size relative to screen height, and 3440x1440 shows more of the warren horizontally.
  - **Clean cut-edge clipping**: wrapped `_tree` inside a `Control` (`TreeRoom`, `clip_contents = true`, `mouse_filter = MOUSE_FILTER_IGNORE`) spanning `Rect2(fx0, 0.0, room_w, 720.0)` (`x = fx0..half`, full height). `words` stays a sibling outside `TreeRoom` and does not scroll. No fade, gradient, or glow at the cut edge.
  - **Bounds, panning, and glides**: added camera centre `cam` / `cam_target` in tree units, `bounds_rect()` (ground art box `[-500..500, 0..720]` + small margins so street cobbles `y ≈ 20..46` and shaft `(26, 42) -> (6, 98)` stay reachable at the top), `pan_by()` (direct), `nudge_pan()` (wheel), `glide_to()` (0.20 s cubic ease-out, instant jump when `reduced == true`), `center_on_hub()`, `center_on_chamber()`, `ensure_visible()` (keeps focused chamber + red claw + rank tallies inside view with `VIEW_PAD`), and `frame_purchase()` (centres purchased chamber so dig/light/jolt plays in view). Emits `panned` whenever `_tree.position` changes.
  - **Coordinate transforms**: added `tree_to_page()`, `page_to_tree()`, `view_rect()`, `room_rect()`, `fit_slot_center()`, `is_gliding()`, `is_in_view()`, and updated `slot_rect(id)` to use `tree_to_page()` so hit-tests follow the panned and zoomed transform.
  - **Raster bake**: `_bake()` still scales by `Woodcut.pixel_scale(self) * _tree.scale.x`, so ground, hub, icons, and tunnel rats bake crisply at the new zoom; skipped redundant re-bakes when pixel scale changes by <10%.
  - **Isolated rat drawing**: factored tunnel rat rendering in `_draw_life()` into a single helper `_draw_rat(at, ang, flip, frame, box)` so Opus can swap in redrawn tunnel rats in one place.

- **`scripts/ui/nest/nest.gd`**
  - **Clipped chamber buttons**: moved the 23 upgrade `Button`s into a clipping `Control` (`RoomButtons`, `clip_contents = true`, `mouse_filter = MOUSE_FILTER_IGNORE`) covering `fx0..half`. `Play` and `Back` remain direct children of `Nest` in the words column. `_sync_buttons()` runs on layout and every `page.panned` signal so chamber hit-test rects always match the panned and zoomed transform, and off-room chambers switch to `MOUSE_FILTER_IGNORE` (keeping `FOCUS_ALL` for keyboard/gamepad navigation).
  - **Invariant focus graph**: `_neighbours()` uses `page.fit_slot_center(id)` so arrow/D-pad topology between chambers and `Play`/`Back` never breaks when the tree is panned.
  - **Panning inputs**:
    - Mouse left-button drag on empty ground inside the tree room (`_gui_input` starts drag, clears focus so no glide fights the drag; `_input` pans 1:1 in tree space and ends drag on release).
    - Mouse wheel (vertical) and Shift+wheel (horizontal), plus native horizontal wheel buttons, handled in `_input` so wheel works even when hovering over a chamber button.
    - Gamepad right stick (`JOY_AXIS_RIGHT_X`/`Y`), reading both `InputEventJoypadMotion` and `Input.get_connected_joypads()` with deadzone rescaling.
    - Keyboard WASD when no chamber has focus (`not Nest.UPGRADES.has(focus)`), plus Arrow keys when nothing has focus (`gui_get_focus_owner() == null`, consuming key events so Godot focus does not jump). Arrow keys keep normal UI focus navigation when a chamber or `Play`/`Back` has focus.
  - **Hover-vs-pan safety**: `_hover_ready` is cleared whenever the tree pans and re-enabled on real mouse motion (`relative.length_squared() > 0.25`), preventing stationary cursors from hijacking focus when panning slides a chamber underneath.
  - **Opening and buying**: opens centred on `Nest.last_bought` if bought this session and still held (`Nest.rank > 0`), else centred on the Lead Rat's chamber (`Cuts.HUB`). `_first_focus()` breaks price ties by distance to opening `page.cam` (so an empty Nest with 14 Bones focuses `reach` right in view under the hub). Focusing a chamber calls `page.ensure_visible(key)`; buying calls `page.frame_purchase(id)`; refused purchases call `page.ensure_visible(id)`.

- **`scripts/modes/endless/nest_upgrades.gd`** *(hook outside `scripts/ui/nest/`)*
  - Added `static var last_bought := ""` and set `last_bought = id` in `Nest.buy(id)` so returning to the Nest within the same session centres on the last chamber bought.

- **`scripts/ui/nest/nest_film.gd`** and **`scripts/modes/endless/probe.gd`** *(hook outside `scripts/ui/nest/`)*
  - Updated `--nest-film` (and `--nest-film=reduced`) for the zoomed view, asserting opening zoom/hub framing and waiting `0.25-0.30 s` after focus changes so glides settle before captures.
  - Added `--nest-pan-film` (and `--nest-pan-film=reduced`), routed through `probe.gd`, filming start, street/shaft top bounds, all five branches via each pan input, panned click hit-tests, cut-edge click clipping, purchase glide, and session reopen on last bought chamber.

## Constants

| File | Constant | Value | Meaning |
|---|---|---|---|
| `scripts/ui/nest/nest_page.gd` | `ZOOM` | `1.8` | Zoom multiplier over the old 1920x1080 fit (one named constant). |
| `scripts/ui/nest/nest_page.gd` | `REF_WIDTH` | `1280.0` | Reference 16:9 page width (`720 * 16/9`) keeping chamber size invariant across resolutions. |
| `scripts/ui/nest/nest_page.gd` | `PAN_MARGIN` | `32.0` | Horizontal pan margin past ground art bounds `[-500, 500]` (tree units). |
| `scripts/ui/nest/nest_page.gd` | `PAN_MARGIN_BOTTOM` | `24.0` | Bottom pan margin past ground art bottom `720` (tree units; top `0` already has ~20 u above cobbles). |
| `scripts/ui/nest/nest_page.gd` | `VIEW_PAD` | `36.0` | Extra breathing room kept around a focused chamber's hollow + claw + tallies (tree units). |
| `scripts/ui/nest/nest_page.gd` | `GLIDE_TIME` | `0.20` | Duration in seconds of cubic ease-out glides (instant jump when `reduced` is on). |
| `scripts/ui/nest/nest.gd` | `PAN_SPEED` | `360.0` | Keyboard and right-stick pan speed (tree units / second). |
| `scripts/ui/nest/nest.gd` | `WHEEL_STEP` | `64.0` | Pan distance per mouse wheel notch (tree units; ~5-6 notches top-to-bottom). |
| `scripts/ui/nest/nest.gd` | `STICK_DEADZONE` | `0.22` | Radial deadzone for gamepad right-stick panning. |

## Geometry & calculated numbers

- **Tree-to-page scale**: `s = ((1280 - 400 - 24) / 880) * 1.8 = 1.7509` page units per tree unit (old 1080p fit was `0.9727`, ratio `1.800x`).
- **Chamber diameter (`2 * NODE_R = 62` tree u)**: `108.6` page units (`163 px` at 1920x1080; `217 px` at 3440x1440 — identical fraction of screen height).
- **Visible tree span inside clipped room**:
  - `1280x720` / `1920x1080` (`room_w = 880` page u): `502.6 × 411.2` tree units; clamped `cam.x ∈ [-280.7, +280.7]`, `cam.y ∈ [205.6, 538.4]`.
  - `3440x1440` (`room_w = 1320` page u): `753.9 × 411.2` tree units; clamped `cam.x ∈ [-155.1, +155.1]`, `cam.y ∈ [205.6, 538.4]`.
- **Opening view at `Cuts.HUB = (0, 138)`**: clamped to `cam = (0.0, 205.6)` -> visible `y ∈ [0.0, 411.2]`, framing the street cobbles (`y = 20..46`), shaft (`y = 42..98`), Lead Rat's chamber (`y = 60..220`), and the upper root chambers together.
- **Ground SVG raster size**: `ground` box is `1000 × 720` tree u -> `2626 × 1891 px` at 1920x1080 (`ps = 2.626`), `3502 × 2521 px` at 3440x1440 (`ps = 3.502`).

## Input map

- **No actions were added to `project.godot`.**
- Existing actions used: `ui_cancel` (Back to title), plus Godot's built-in `ui_left`/`ui_right`/`ui_up`/`ui_down`/`ui_accept` for chamber and Play/Back focus navigation.
- Direct events read in `scripts/ui/nest/nest.gd`:
  - `InputEventMouseButton`: `MOUSE_BUTTON_LEFT` (empty-ground drag in `_gui_input`, release in `_input`), `MOUSE_BUTTON_WHEEL_UP/DOWN` (vertical, horizontal with `shift_pressed`), `MOUSE_BUTTON_WHEEL_LEFT/RIGHT` (horizontal).
  - `InputEventMouseMotion`: 1:1 drag pan while `_dragging`, hover-to-focus when not dragging.
  - `InputEventJoypadMotion` + `Input.get_connected_joypads()` / `Input.get_joy_axis()`: `JOY_AXIS_RIGHT_X`, `JOY_AXIS_RIGHT_Y`.
  - `Input.is_key_pressed` / `Input.is_physical_key_pressed`: `KEY_W/A/S/D` when no chamber has focus (`focus` not in `Nest.UPGRADES`); `KEY_UP/DOWN/LEFT/RIGHT` when no control has focus (`gui_get_focus_owner() == null`, with `_input` consuming arrow key events in that state so GUI focus stays clear).

## Decisions made

- **Short cubic ease vs 12 fps stepped glide**: chose a `0.20 s` smooth cubic ease-out for camera glides while keeping rats/dig/jolt/claw animations at 12 fps. This keeps map motion readable without judder, finishes cleanly inside `nest_film.gd`'s `0.25-0.30 s` wait windows, and jumps instantly in reduced motion.
- **Right edge of clipped room**: extended `TreeRoom` to `half` (`room_w = half - fx0`) instead of `half - 24.0` so the zoomed warren fills seamlessly to the right window edge while keeping the clean vertical cut against the words at `fx0`.
- **Keyboard pan when `Play`/`Back` has focus**: WASD pans freely whenever no chamber has focus (including on `Play`/`Back`); Arrow keys keep normal UI navigation on `Play`/`Back` so keyboard-only players can still press Right from `Play` to enter the tree, and pan freely once focus is cleared (e.g., clicking empty ground).

## Film flags and verification commands for Opus

> Note: this lane had no shell access, so **none** of the commands below have been executed yet. Opus should run them to verify parsing, checks, and rendered films.

### 1. Quick & Endless flow checks
```powershell
./tests/run_tests.ps1
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')
```
Expected: `CHECKS_QUICK ... failures=0` and `ENDLESS_FLOW checks=41 failed=0` on both seeds (including `Continue to the Nest`, `Buy rank`, `Reload rank`, `Play with permanent rank and fresh Perks`), zero Godot errors/warnings.

### 2. Existing Nest film (zoomed view)
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe', '--nest-film', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Arguments @('--endless-probe', '--nest-film', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1280x720  -Arguments @('--endless-probe', '--nest-film', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe', '--nest-film=reduced', '--seed=43')
```
Expected: `NEST_FILM ok=true`, `NEST_FRAME` draw times low (~0.1-0.3 ms). Key frames to check:
- `nest_00_empty.jpg`: zoomed in, centred on Lead Rat's chamber, street + shaft visible at top, `reach` focused with red claw, crisp vertical cut at words edge.
- `nest_10_part.jpg` / `nest_11_part_b.jpg`: zoomed warren with rats running at 12 fps; compare 1920x1080 vs 3440x1440 to verify identical chamber height and wider warren view on 3440x1440.
- `nest_12_part_focus_{health,litter,weapons,reroll}.jpg`: panned cleanly to each chamber with claw + tallies fully in view.
- `nest_20_buy_before.jpg` .. `nest_29_buy_8.jpg` and `nest_32_dig_0.jpg` .. `nest_33_dig_12.jpg`: purchase jolt and first-rank dig/light/scratch animations framed in view.
- `nest_40_keys.jpg` and `nest_52_full_focus_move.jpg`: key navigation passes (`stuck == []`) and glides down to `move`.

### 3. New Nest pan film (`--nest-pan-film`)
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe', '--nest-pan-film', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Arguments @('--endless-probe', '--nest-pan-film', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe', '--nest-pan-film=reduced', '--seed=43')
```
Expected: `NEST_PAN_FILM ok=true`. Frames to check:
- `pan_00_start.jpg`: opening on Lead Rat's chamber at `ZOOM = 1.8`.
- `pan_01_street_shaft.jpg`: wheel-up clamped at top bounds, street cobbles + shaft fully reachable.
- `pan_10_brood_drag.jpg`: Brood branch after left-mouse drag on empty ground (focus cleared, words show only Bones + Play/Back).
- `pan_11_larder_keys.jpg`: deep Larder (`stores`, `pups_feed`) after Arrow + WASD panning.
- `pan_12_throne_wheel.jpg`: Throne branch after Shift+wheel and wheel panning.
- `pan_13_heap_stick.jpg`: Bone Heap branch after gamepad right-stick panning.
- `pan_14_ossuary_focus.jpg`: deep Ossuary (`gift`) after focus-change glide (and `r_pan_14_ossuary_focus.jpg` instant jump in reduced motion).
- `pan_20_buy_click_dig.jpg` & `pan_21_buy_click_lit.jpg`: `growth` bought via synthetic mouse click at zoomed+panned screen coords, dig/light animation in view; cut-edge click on a chamber behind the words column ignored.
- `pan_22_buy_glide.jpg`: `blight` purchased while panned away to Ossuary, camera glided to centre the dig/light animation.
- `pan_30_reopen_last_bought.jpg`: Nest reopened in the same session centred on `blight`.

## Risks

1. **`ground` SVG bake time & memory at 3440x1440**: at `ZOOM = 1.8` and 1440p (`ps ≈ 3.5`), the `ground` SVG rasterizes to ~`3502 × 2521` RGBA8 (~35 MB + mipmaps). Worker-thread bake time could rise noticeably on cold open; check the `NEST art printed in <ms>` log line at 3440x1440 and confirm it stays comfortable (if slow, cap `ground` bake `ps` at ~`2.5` while keeping icons/hub/rats at full `ps`).
2. **`Control.clip_contents` inside `Node2D`**: `TreeRoom` (`Control`, `clip_contents = true`) is a child of `Page` (`Node2D`), clipping `_tree` (`Node2D`). Verify on rendered frames (`pan_10_brood_drag.jpg`, `pan_14_ossuary_focus.jpg`) that the left cut edge at `fx0` clips cleanly at both 1920x1080 and 3440x1440 with no stray pixels bleeding under the words column.
3. **Mouse-wheel & drag feel in live play**: verify in a real windowed run (`Play` -> `The Nest`) that drag speed, wheel notch size (`WHEEL_STEP = 64.0`), right-stick speed (`PAN_SPEED = 360.0`), and hover-after-scroll feel natural with both mouse and gamepad.
4. **No automated run in this session**: GDScript parse/type checks have been audited by hand only; Opus must run the commands above before committing.

## Art needed

**Done in the NEST ART lane (ART.md):** the tunnel rats are now `trun0`-`trun3` and `tdig0`-`tdig1` in `nest_cuts.gd`, cut like the Colony Adult and drawn by `_rat_at()`. The note below describes the old stand-in.

- **Tunnel rat (`run0`..`run3`) redrawn for the zoomed Nest**
  - **Current stand-in**: `MenuArt` pieces `climb0`, `climb1`, `climb2`, `climb3` (4-frame gallop cycle from `scripts/ui/menus/menu_cuts.gd`), baked at `dim = 3` (`ps * RAT_S * 2.0`).
  - **Single draw call**: `scripts/ui/nest/nest_page.gd` -> `_draw_rat(at, ang, flip, frame, box)` (called from `_draw_life()`); bake job is in `_bake()` lines 374-375.
  - **Current box & size**:
    - Source piece box: `Rect2(-15, -15, 130, 130)` (`130 × 130` piece units), drawn with pivot offset `(-50, -70)` at `RAT_S := 0.15`.
    - In **tree units**: box `19.5 × 19.5` (visible rat silhouette ~`17 × 10` tree units) running along dug tunnels `7.5` tree units wide (shaft `9.0` tree units wide).
    - In **page units** (720-tall page at `ZOOM = 1.8`, `s = 1.7509`): box **`34.1 × 34.1` page units** (visible rat body ~`30 × 18` page units) inside dug tunnels **`13.1` page units** wide (shaft **`15.8` page units** wide).
    - In **screen pixels**: ~`51 × 51 px` box (~`45 × 27 px` body) at 1920x1080; ~`68 × 68 px` box (~`60 × 36 px` body) at 3440x1440.
  - **Poses needed**: 4-frame side-profile tunnel scurry cycle (`tunnel_rat0`..`tunnel_rat3`, facing `+x`, flipped horizontally when running `-x`), reading cleanly as rats rather than ants against the bone-coloured `13.1`-page-unit-wide tunnel channels at `~34` page units long.
