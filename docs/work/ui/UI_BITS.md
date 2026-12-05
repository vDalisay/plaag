# UI Bits Handover (`ui-bits`)

Code-only UI lane addressing three post-playtest requests: Palette colour picker + hex input in Settings, Blight's HUD tail growth curve across levels, and left-to-right text reveal with red animated heavy words in the Telling.

No Godot binary or shell commands were run in this session (shell disabled in lane). All edits are static-typed GDScript 4.6 changes left uncommitted in the worktree for Opus to verify, film, review, and commit.

---

## 1. What Changed (Old → New)

### 1.1 Colour picker & `#RRGGBB` hex input
Files: `scripts/ui/settings_panel.gd`, `scripts/ui/settings.gd`, `scripts/style/palette.gd`, `tests/run_checks.gd`

- **Palette row layout (`settings_panel.gd`, 1280×720 virtual page, `PAL_X = 604.0` unchanged):**
  - Swatch X: `PAL_SWATCH_X` `84.0` → `80.0` (`SWATCH = 24.0` unchanged). Each swatch is now a focusable/clickable plain `Button` (invisible over the hand-cut swatch drawn on `_page`) with a red focus notch when focused or open.
  - Hex field added: `PAL_HEX_X = 114.0`, `PAL_HEX_W = 98.0`, `HEX_SIZE = 17`, column header `#` at `PAL_COL_Y = 178.0` alongside `H`, `S`, `V`.
  - HSV strips narrowed slightly to fit cleanly inside the existing `MARGIN = 72.0` right edge:
    - `PAL_HSV_X`: `128.0` → `228.0`
    - `PAL_STRIP`: `120.0` → `90.0`
    - `PAL_STRIP_GAP`: `142.0` → `108.0` (V ends at `xp + 534 = +570`, leaving 70 px right margin; left column `"Terre verte"` still clears the Palette claw at `xp - 40 = -4` by ~31 px).
- **Hex parsing & formatting (`settings.gd`):**
  - Added `Settings.parse_hex(raw: String) -> Variant` and `Settings.format_hex(c: Color) -> String` (`"#" + c.to_html(false)`).
  - Strictly accepts 6-digit `#RRGGBB` or `RRGGBB` (case-insensitive, trimmed). Rejects 3/4/8-digit forms and invalid characters so typing a 6-digit code never snaps prematurely on keystroke 3 or 4.
  - Valid input applies live via `Settings.set_value()` without disturbing the caret (`_hex_applying` guard). Invalid input is ignored and reverts to the current saved `#rrggbb` on Enter (`text_submitted`), focus loss (`focus_exited`), or first `ui_cancel`.
  - While a hex `LineEdit` has focus, letter keys (including `P`, bound to `pause`) do not close Settings; `Esc` / gamepad `B` reverts dirty edits first, then closes Settings.
- **Small plain SV/H colour picker (`settings_panel.gd`, `palette.gd`):**
  - Added read-only `Palette.target_color(slot: String) -> Color` in `scripts/style/palette.gd` so the picker's plain frame matches the live remapped Ink/Bone/Red.
  - Clicking a swatch (or pressing `ui_accept` on it) opens a compact plain picker (`218 × 188` at 720p: `168 × 168` SV square drawn as 48 vertex-coloured strips + `20 × 168` 6-segment Hue strip, `10` px padding, 1 px hairline borders, zero glows/blur/shadows/words).
  - **Design decision — CanvasLayer 130 (`PaletteScript.LAYER + 1`):** `Palette` remaps the entire screen on CanvasLayer `129`. Placing the open picker on Layer `130` keeps the SV square and Hue strip in true un-remapped sRGB while the Settings page and all four swatches underneath remap live as you drag. `close()` immediately hides the picker before `Transition` (Layer `128`) covers the screen.
  - Clicking outside the picker or pressing `Esc` / `B` closes it and returns focus to that colour's swatch.
- **Focus order (keyboard & gamepad):**
  - Up / Down walks every control: Left column → for each Palette row (`Ink`, `Bone`, `Red`, `Enemy`): `Swatch → # Hex → H → S → V` → `Reset`.
  - Right on a Swatch jumps to its `#` Hex field; Left on a Swatch jumps back to the left column; Right on left-column buttons jumps to Ink's Swatch.
  - Inside the open picker, focus stays trapped between `_picker_sv` and `_picker_hue`: arrows / D-pad move SV (`±0.025`) or Hue (`±0.02`); `Enter`/`A` or `Tab` moves SV → Hue; `Left`/`Shift+Tab` moves Hue → SV; `Enter`/`A` on Hue or `Esc`/`B` anywhere closes the picker and refocuses the swatch.
  - Picker, hex fields, H/S/V sliders, Enemy ink presets, Reset, and `Settings` stay in live sync.

### 1.2 Blight's HUD tail grows more with level
File: `scripts/modes/endless/meter.gd`

- **Finding:** Previously, `meter.level` only drove the level digits at the right end of the bar and the level-up flash/shed (`_leveled`). Tail thickness, track weight, and wave amplitude were completely flat across all levels (`_thick` returned `lerpf(14.0, 5.0, x / full)` regardless of `level`).
- **New `level`-driven curve (`_level_growth()` = `pow(clampf(level / 12.0, 0.0, 1.0), 0.85)`):**

| Parameter | Old (all levels) | New: level 0 | New: level 1 | New: level 5 | New: level 11 | New: level 12+ (cap) |
|---|---:|---:|---:|---:|---:|---:|
| Root thickness (`_root_thick`, page u) | `14.0` | `7.6` | `9.05` | `13.30` | `18.75` | `19.6` |
| Midpoint thickness (`x = 50%`, page u) | `9.5` | `5.1` | `6.25` | `9.61` | `13.93` | `14.6` |
| Tip thickness (`_tip_thick`, page u) | `5.0` | `2.6` | `3.45` | `5.93` | `9.10` | `9.6` |
| Track ahead (red / ink heart, px) | `3.6 / 1.4` | `2.2 / 0.8` | `2.47 / 0.91` | `3.25 / 1.23` | `4.24 / 1.64` | `4.4 / 1.7` |
| Wave amplitude (page u) | `4.2` | `2.7` | `2.95` | `3.70` | `4.65` | `4.8` |
| Raster print tiers (`base`) | `0.75 / 0.40` | `1.00 / 0.65 / 0.32` (adds `HUGE` so thick late tails stay crisp without over-thick rims) | — | — | — | — |

- **Loop join (`COLLAR = 36.0`):** `meter_loop.gd` (`Loop.LOOP`) is a pre-cut SVG ending at `Loop.THICK = 14.0` at `x = 146.0`. Over the first `36.0` page units (`~3.3%` of the bar), `_thick` blends smoothly from `Loop.THICK` to the level's body thickness via `smoothstep(0.0, COLLAR, x)` so there is no abrupt step at any level, and max height at level 12 (`22 - 9.8 - 1.8 = 10.4` at root, `8.1..35.9` at mid wave peak) stays clear of both the top viewport edge (`y = 0`) and the Exterminator boss head (`y = 36.7`).
- **Note on user phrasing ("rat braid tail"):** This lane only touched the HUD Blight tail (`scripts/modes/endless/meter.gd`) as scoped. If the playtester also had the 3D street weapon **Tail Flail** (`lash` in `scripts/modes/endless/street_arms.gd`, described as *"A braid of rats revolves 4 m from the Lead Rat"*) in mind, that lives in the gameplay lane and was left untouched.

### 1.3 The Telling's text animation & `*heavy*` marks
File: `scripts/ui/menus/story.gd`

- **Reveal timing (Old → New):**
  - Old: whole line faded in via alpha over `LINE_FADE = 0.7 s` after `LINE_WAIT = 0.4 s`.
  - New: crisp character-by-character left-to-right reveal starting at `LINE_WAIT = 0.4 s` at `CHAR_RATE = 20.0` chars/s, clamped between `REVEAL_MIN = 0.65 s` and `REVEAL_MAX = 1.90 s` (fits comfortably inside every `3.0–4.2 s` plate stand, leaving `1.5–2.75 s` standing complete before fade-out).
  - Full-line width is pre-measured per wrapped line so already-revealed characters never jump horizontally as subsequent characters appear.
- **Input during reveal (`advance()`):**
  - Press during reveal (after `QUIET = 0.35 s`) sets `_line_forced = true` and reveals the whole line immediately without advancing.
  - Next press (or any press once already revealed) advances to the next plate as before (`_fade_out(FADE_OUT * 0.6)`).
  - Hold (`0.7 s`) and `Esc` skip behavior are unchanged.
- **Wrapping & centring:**
  - `LINE_MAX_W = 860.0` (clamped to `half * 2.0 - 120.0`), `LINE_GAP = 32.0`, centred vertically around `LINE_Y = 676.0` (1 line at `676.0`; 2 lines at `660.0` and `692.0`).
  - Supports explicit `\n` breaks and automatic balanced two-line wrapping (minimizing `max(line1_w, line2_w)` so captions don't leave a single orphan word), falling back to greedy wrap for 3+ lines.
- **Reduced motion (`reduced == true`):**
  - Whole line is shown at once (`_shown_chars == _laid_chars`), fading with the plate's short fade (`page.modulate.a`).
  - Heavy `*marked*` words remain printed in Red ink (`MenuArt.RED_COLOR`) with `Vector2.ZERO` offset (completely still).
- **Temporary heavy marks added to current `LINES`** (pending the separate writer's new script):
  - `"A *star* fell."`
  - `"Its stone was set in a crown."`
  - `"Kings knelt to the light."`
  - `"His daughter would *not*."`
  - `"The king *hanged* himself."`
  - `"The crows took his *eyes*."`
  - `"The crown fell. A rat ate the *stone*."`
  - `"And the rat *rose*."`

---

## 2. How `*marks*` Work (For the Writer & Maintainers)

- Wrap any heavy word or multi-word phrase in single asterisks inside `LINES` in `scripts/ui/menus/story.gd`:
  - Single word: `"The crows took his *eyes*."` → `eyes` is heavy; the trailing `.` stays normal Bone ink and stays attached to `eyes` when wrapping.
  - Multi-word span: `"The *Hanged King* fell."` → both `Hanged` and `King` are heavy and can wrap across lines if needed.
  - Multiple spans in one line are supported: `"A *crown* fell, and a *rat* rose."`
  - Explicit line break: `"\n"` splits into two centred lines manually; otherwise long lines auto-wrap into two balanced centred lines within `LINE_MAX_W` (`860` page units).
  - An unmatched `*` or empty `**` is left literal (never swallows text or errors).
- Rendering:
  - Normal characters print in `MenuArt.BONE_COLOR` (`#fff1cf` → remapped by `Palette` to live Bone).
  - Heavy characters print in `MenuArt.RED_COLOR` (`#98291f` → remapped by `Palette` to live Red, same ink as the claw cut), each character independently offset at 12 FPS (`story.step`) through the 8-pose `SHIVER` table (`±1.0` page units, stepped, not tweened).
  - Under Reduced motion, heavy characters stay Red and still.

---

## 3. Exact Checks for Opus to Run

Run from the worktree root `C:\Users\Home\Documents\plaag-n2` (after ensuring `.godot` is imported with Godot 4.6.3 if this worktree doesn't have `.godot` yet: `./tests/run_tests.ps1 -Check import -LockWaitSeconds 600`).

### 3.1 Quick suite (headless)
```powershell
./tests/run_tests.ps1
```
- **Expected:** `PASS run_checks` with `0` failures and `0` warnings. Verifies `Settings.parse_hex` / `format_hex`, `SettingsPanel` hex live sync + bad-input ignore/revert + swatch-opens-picker on Layer 130 + picker-to-slider/hex/Palette sync + Reset sync, `meter.gd` level 0 → 12 thickness growth + cap, and `story.gd` `*marks*` parsing, two-line wrapping, first-press reveal vs second-press advance, and Reduced motion instant reveal.

### 3.2 Endless flow check on seeds 43 and 57 (headless)
```powershell
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')
```
- **Expected:** `PASS endless` on both seeds (`ENDLESS_FLOW ... failed=0`), zero `ERROR:` / `SCRIPT ERROR:` / `Parse Error:`.

### 3.3 Settings panel films (rendered)
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--menu-film=title')
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--menu-film=esc')
```
- **Expected:** `MENU_FILM ok=true`. Inspect `title_50_settings.jpg` and `esc_50_settings.jpg` in the run output folder:
  - Palette column shows Swatch, `#` hex code (`#0b0f13`, `#e8eff3`, `#961429`, enemy hex), and `H`, `S`, `V` strips cleanly aligned inside the right margin with no overlap against `"Terre verte"` on the left.
  - Dark, plain style (no boxes/glows/shadows around hex fields; thin underline only).
- **Manual interactive check recommended** (existing films don't click the swatch): open Settings from Title or ESC pause, click a swatch (confirm plain SV/H picker opens on top with true un-remapped colours while the page & swatches behind it shift live), type `#33aa66` and `aa2244` and `badhex` into a hex field, test Reset, and walk every control with keyboard arrows/Tab and a gamepad.

### 3.4 HUD Blight tail films (rendered)
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--vfx-film=1', '--vfx-script=res://scripts/ui/hud_menu_film.gd', '--vfx-scenes=early,late')
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--vfx-film=1', '--vfx-script=res://scripts/ui/hud_film.gd', '--vfx-scenes=hud')
```
- **Expected:** `VFX film done` with exit `0`. Compare `vfx/early.jpg` (`level = 0`) vs `vfx/late.jpg` (`level = 11`) and `vfx/full.jpg` / `vfx/level_0..7.jpg`:
  - `early.jpg` (`level = 0`) shows a visibly thinner, lighter braided tail and lighter track along the top of the HUD.
  - `late.jpg` (`level = 11`) shows a substantially thicker, heavier braided tail (~2.7× midpoint thickness vs `early.jpg`), clearing both the top edge and the Exterminator head below it, with a smooth collar out of the behind-the-head loop.

### 3.5 The Telling films — normal & Reduced motion (rendered)
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--menu-film=story')
./tests/run_tests.ps1 -Check endless -Rendered -Arguments @('--endless-probe', '--menu-film=story,reduced')
```
- **Expected:** `MENU_FILM ok=true` on both runs, including `a press goes on to the next plate`.
  - Normal run: `story_6_1_00..04.jpg` (plate 6, `"The crows took his *eyes*."`) and `story_7_1_00..06.jpg` (plate 7) show the left-to-right reveal progressing across early frames and `*eyes*` / `*stone*` printed in Red ink with a subtle 1-px letter shiver across frames (and plate 1 `*star*`, plate 4 `*not*`, plate 5 `*hanged*`, plate 8 `*rose*`).
  - Reduced run (`r_story_*.jpg`): full lines appear at once with no partial reveal; red words remain Red and stay completely still across frames.
- **Manual interactive check recommended:** click/press during a plate's reveal (`0.4–1.5 s`) to confirm the first press completes the line and the second press advances.

---

## 4. What Is Not Done / Hooks Outside This Area

- **No runtime verification in this lane** (shell/Godot disabled); Opus must run the checks and films in Section 3.
- **Writer's final Telling copy:** Only placeholder `*heavy*` marks were added to the existing 8 `LINES` in `scripts/ui/menus/story.gd`. When the writer delivers the new lines (including two-line captions), drop them straight into `LINES` with `*...*` marks.
- **Automated film shot of the open colour picker:** `menu_film.gd` films the Settings page rest state (`title_50_settings.jpg`, `esc_50_settings.jpg`) and `tests/run_checks.gd` asserts picker open/sync/close state headlessly, but no rendered film currently opens the picker popup itself. Verify visually in-game or add a 3-line shot in `menu_film.gd` if desired.
- **Tail Flail (`lash`) 3D weapon:** Untouched (`scripts/modes/endless/street_arms.gd`), outside the UI lane. Flagged in Section 1.2 in case the playtester also wanted the 3D weapon's level-1 size reduced.
- **Hooks outside UI area:** None — changes are confined to `scripts/ui/settings_panel.gd`, `scripts/ui/settings.gd`, `scripts/style/palette.gd`, `scripts/modes/endless/meter.gd`, `scripts/ui/menus/story.gd`, and `tests/run_checks.gd`.

---

## 5. Art Needed

No new art is strictly blocking these features — all three work with existing cuts and plain procedural drawing — with one optional polish item for Opus's review:

- **Optional — Blight tail behind-the-head loop variants (`scripts/modes/endless/meter_loop.gd`):**
  - Currently `Loop.LOOP` (`131.7 × 129.7` page units, `END = (146.0, 22.0)`, exit thickness `14.0`) is one fixed SVG cut, and `meter.gd` blends smoothly over a `36.0` px collar into the thin level-0 tail (`7.6`) and thick level-12 tail (`19.6`).
  - If the collar behind the ear reads noticeably at level 0 or level 12 in `hud_menu_film.gd` (`early.jpg` / `late.jpg`), cut two additional loop poses matching `HEAD_AT = (32, 20)` and `END = (146, 22)`:
    - `loop_thin` (`132 × 130` page units, exit thickness `8.0` at `END`) for early levels (`0–3`)
    - `loop_thick` (`132 × 130` page units, exit thickness `19.5` at `END`) for late levels (`9+`)
