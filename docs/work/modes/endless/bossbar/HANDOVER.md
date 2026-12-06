# Boss bar lane — Handover

Branch: `bossbar` (worktree `C:\Users\Home\Documents\plaag-bar`). Plan: `docs/plan/contrast-and-pressure.md` (step 2). Code only — stand-in drawing built from existing `HudMarks` / `Woodcut` / `EnemyInk` primitives; no art created or altered; no shell commands run; changes left uncommitted for Opus to verify, recut art, and commit.

---

## What is done

1. **Replaced the small top-centre boss gauge with the big draining layered boss bar** (`scripts/ui/hud_marks.gd`):
   - Sits top-centre, just below the Blight tail (`y = top_room + 30.0 = 44.0` logical units; Blight tail's max wave bottom is `~38.4`).
   - Displays the boss's GLOSSARY / announcer name centred above the bar in `UiKit.display_font()` with bone outline and ink fill (no box, glow, gradient, drop shadow, or tagline).
   - **Drains left-aligned** (Dark Souls style): empties right-to-left over a dark `Woodcut.INK_COLOR` trough as Infection rises from `0` to `100`, filled in `EnemyInk.bright()`. Hit flashes switch the remaining fill to `Woodcut.BONE_COLOR` for `InfectionComponent.HIT_MS`; Cleanse draws crawling bone nicks along the fill edge. Removed the old red hit tint on the boss emblem and the red `"bubo"` stamp so red remains strictly the player's (ADR 0005).
   - Keeps the existing woodcut head emblem (`Woodcut.STAMPS`) seated to the left of the bar (guarded by `Woodcut.STAMPS.has(stamp_key)` so future Area end bosses without a stamp yet still render cleanly).
   - Updates `bottom_of_top()` and adds `boss_bar_bounds()` so off-screen arrows (`world_overlay.gd`) and Rite edge marks / quest lines (`rite_marks.gd`) stay below the bar.

2. **Layers split at Ward thresholds** (`HudMarks.layer_state` in `scripts/ui/hud_marks.gd`):
   - Splits `0..100` Infection at the boss's `InfectionComponent.ward_at` thresholds (for current bosses `[40.0, 75.0]` -> 3 layers: `0–40`, `40–75`, `75–100`; works for 0, 1, 2, 3+ Wards, including future 4-layer Area end bosses).
   - The active layer fills the bar's full length and drains `1.0 -> 0.0` as Infection rises across its band.
   - Layers still to come (`below`) render as **stacked bar edges** stepping downward (`5.5` u primary / `3.5` u secondary) and inward (`6.0` u / `4.5` u per layer) behind the active bar in `EnemyInk.mark()` with bone/ink separators.
   - At a Ward threshold (`40.0`, `75.0`), the emptied layer gives way immediately to the next full layer underneath (`below` decrements), sealed across its length by crossed woodcut `"tally"` marks (`Ward.draw_bar`, count scales with bar width) and the existing Ward caption (`"Bearers  1/2"`, `"Gnaw bait  1/4"`, etc.) centred cleanly beneath the stacked edges.

3. **Boss coverage, names, and Journeyman exclusion** (`scripts/modes/endless/bosses/ward.gd`, `scripts/ui/hud.gd`):
   - Covers every Exterminator (`The Rat-catcher`, `The Plague Doctor`, `The Executioner`, `The Piper`), every Church foe (`The Reliquary`, `The Inquisitor`, `The Bell of Saint Roch`, `The Archangel`), and any future Area end boss (reads `foe.get("title")` first, then falls back to `Ward.TITLES`).
   - **Journeymen excluded** in both `Ward.collect_bars` and `hud.gd` `_refresh_boss` (`has_meta("journeyman")`), so Journeymen keep only their existing world-space head bars (`world_overlay.gd`).
   - No gameplay changes: Infection, Wards, Cleanse, and boss behaviour are untouched.

4. **Two bosses at once** (`Ward.collect_bars`, `hud.gd`, `hud_marks.gd`):
   - **Decision: nearest boss gets the big primary bar, with active-Ward and Archangel priority, plus 2.5 m hysteresis.**
     - Priority order: (1) active Ward (so the player always reads an active Ward's task caption on the main bar), (2) Archangel (Area end boss), (3) nearest living boss to the Lead Rat (`Ward.PRIMARY_HYSTERESIS = 2.5` m favouring the current primary boss so two circling bosses do not flicker-swap).
     - Reasoning: when a second Exterminator spawns off-screen at a Square while the player is fighting the first, "newest" would demote the active fight; "nearest" keeps the boss in front of the player on the main bar while showing the second boss cleanly in the thinner bar beneath it.
   - Secondary boss renders centred directly beneath the primary bar (and its stacked edges / Ward caption) at `72%` width and `9.0` u height (vs `16.0` u primary), with a smaller `15` px name, `0.55` emblem, and compact stacked edges.
   - Promoting the secondary boss to primary (when the primary dies) immediately clears the stale secondary ghost slot so the boss is never drawn twice during fade-out.

5. **Film flag `--boss-bar-film`** (`scripts/ui/hud.gd`, `scripts/modes/endless/probe.gd`):
   - Added `--boss-bar-film` in `hud.gd` `_parse_debug_args()` following the `--ui2-film` / `_debug_grab` pattern (`_debug_grab(tag, "bossbar")` saves `bossbar_<tag>.jpg` into `PLAAG_TEST_ROOT`).
   - Spawns each Exterminator (`catcher`, `doctor`, `executioner`, `piper`) and the `archangel` in turn, stepping each through Layer 1 (`16%`, 2 layers below), Ward 1 (`40%`, active Ward with progress caption), Layer 2 (`58%`, 1 layer below), and Layer 3 (`88%`, 0 layers below).
   - Also films a two-boss frame (`two_bosses`: nearest primary + further secondary), a Ward-promotion frame (`two_bosses_ward`: further boss enters Ward 1 and promotes to primary), and verifies Journeyman exclusion (`_marks.boss_bars.is_empty()`), then prints `BOSS_BAR_FILM ok=... frames=22 ...` and quits cleanly.

6. **Quick contract checks** (`tests/run_checks.gd`):
   - Added unit assertions in `check_ui_bits()` covering `HudMarks.layer_state` (3-layer `[40, 75]`, single-layer `[]`, 4-layer `[25, 50, 75]`), layout geometry at `1280x720`, `1720x720`, and `914x514` (`1.4x` HUD scale), two-boss stacking & promotion, `bottom_of_top()`, and `Ward.boss_title` for all 8 bosses.

---

## Numbers measured

Because this lane has no shell, geometry numbers below are exact calculated values from `project.godot` (`1280x720`, `canvas_items` / `expand`) and `HudMarks` constants; live frame timings and visual verification await Opus's runs.

| Viewport / HUD scale | `_root.size` (logical) | Primary bar (`w x h` logical / physical px) | Primary `x` span (logical) | Secondary bar (`w x h` logical / physical px) | Top clearance below Blight tail (max `~38.4` u) |
|---|---|---|---|---|---|
| 1920x1080 @ 1.0x | `1280 x 720` | `640 x 16` (`960 x 24 px`, 50% width) | `320 .. 960` | `460.8 x 9` (`691 x 13.5 px`) | Block top `44.0` (`+5.6` u / `8.4 px`); bar top `68.0` |
| 3440x1440 @ 1.0x | `1720 x 720` | `760 x 16` (`1520 x 32 px`, 44.2% width) | `480 .. 1240` | `547.2 x 9` (`1094 x 18 px`) | Block top `44.0` (`+5.6` u / `11.2 px`); bar top `68.0` |
| 1920x1080 @ 1.4x | `914.3 x 514.3` | `374.3 x 16` (side-clamped at `270` u) | `270 .. 644.3` | `269.5 x 9` | Clears top-left health mark (`~225` u) with emblem at `226..260` |

- **Vertical stack footprint (logical units at `hud_scale = 1.0`)**:
  - 1 boss, 2 layers below, no Ward: `y = 44 .. 99` (`13.8%` of 720p height).
  - 1 boss, 1 layer below + Ward caption: `y = 44 .. 117` (`16.3%` of height).
  - 2 bosses (2 layers below primary + 1 layer below secondary, no Ward): `y = 44 .. 142` (`19.7%` of height).
  - 2 bosses with primary Ward active: `y = 44 .. 160` (`22.2%` of height).
- **Layer bands for `Ward.THRESHOLDS = [40.0, 75.0]`**:
  - Layer 1: `0–40%` Infection (`span = 40`, `below = 2`).
  - Layer 2: `40–75%` Infection (`span = 35`, `below = 1`).
  - Layer 3: `75–100%` Infection (`span = 25`, `below = 0`).

---

## What is not done

- No Godot executable, headless checks, rendered film captures, or git commands were run (no shell in this lane).
- Final woodcut art for the boss bar frame, stacked layer edges, Ward seal, and name plate is not cut (stand-in uses existing `_quad`, `Woodcut`, `UiKit.display_font()`, and `EnemyInk`).
- Changes are left uncommitted in `C:\Users\Home\Documents\plaag-bar` on branch `bossbar`.

---

## Verification commands for Opus

Run from `C:\Users\Home\Documents\plaag-bar`:

1. **Quick unit & boot checks** (verifies parse, `HudMarks.layer_state`, 1080p/3440p/1.4x layout, two-boss stacking, and all 8 `Ward.boss_title` names):
   ```powershell
   ./tests/run_tests.ps1 -Check run_checks
   ```
   Expected: `PASS run_checks`, zero Godot errors/warnings, all new boss-bar checks passing inside `CHECKS_QUICK`.

2. **Endless flow checks on seeds 43 and 57**:
   ```powershell
   ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
   ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')
   ```
   Expected: `PASS endless` on both seeds, `ENDLESS_FLOW ... failed=0`.

3. **Church / Archangel check**:
   ```powershell
   ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--church-check', '--seed=43')
   ```
   Expected: `PASS endless`, `ENDLESS_CHURCH ... failed=0`.

4. **Boss bar film — headless state check** (fast sanity check of all 4 Exterminators, Archangel, two-boss ordering, Ward promotion, and Journeyman exclusion):
   ```powershell
   ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-probe', '--seed=43', '--boss-bar-film')
   ```
   Expected: `PASS endless`, `BOSS_BAR_FILM ok=true frames=22 catcher:ok doctor:ok executioner:ok piper:ok archangel:ok two_bosses two_bosses_ward journeyman_excluded`.

5. **Boss bar film — rendered at 1920x1080 and 3440x1440** (saves 22 JPGs per run into `PLAAG_TEST_ROOT`):
   ```powershell
   ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe', '--seed=43', '--boss-bar-film')
   ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Arguments @('--endless-probe', '--seed=43', '--boss-bar-film')
   ```
   Expected frames in `PLAAG_TEST_ROOT`:
   - `bossbar_{catcher,doctor,executioner,piper,archangel}_layer1.jpg` (name above bar, 60% remaining fill in enemy ink, 2 stacked edges beneath)
   - `bossbar_{catcher,doctor,executioner,piper,archangel}_ward1.jpg` (layer 2 revealed full, 1 stacked edge beneath, crossed Ward tallies across bar, Ward caption cleanly under the stacked edge)
   - `bossbar_{catcher,doctor,executioner,piper,archangel}_layer2.jpg` (~49% remaining fill, 1 stacked edge beneath, no Ward caption)
   - `bossbar_{catcher,doctor,executioner,piper,archangel}_layer3.jpg` (48% remaining fill, 0 stacked edges beneath)
   - `bossbar_two_bosses.jpg` (`The Rat-catcher` on big primary bar + `The Executioner` on thinner secondary bar below)
   - `bossbar_two_bosses_ward.jpg` (`The Executioner` promoted to primary big bar with active Ward + `The Rat-catcher` on thinner secondary bar below)

---

## Hooks in files outside the core UI area

- `scripts/modes/endless/probe.gd` (3 lines): exits `probe.gd` `_ready()` cleanly after applying `PLAAG_TEST_RESOLUTION` when `--boss-bar-film` is present, so the probe bot does not interfere with `hud.gd`'s film runner.
- `scripts/modes/endless/rite_marks.gd` (2 small hooks): pushes `rites.quest_line()` below `HudMarks.boss_bar_bounds().end.y + 24 * u` and merges `boss_bar_bounds()` into `_clear()`'s top-centre keep-out zone so off-screen Rite arrows never overlap the wider boss bar.
- `tests/run_checks.gd`: added boss-bar unit checks in `check_ui_bits()`.
- **Future Area end bosses**: any boss that attaches a `Ward` (`raid_boss` group) or joins `exterminator` (without `journeyman` meta) gets the big bar automatically; setting `@export var title := "..."` on the boss supplies its bar name, and `InfectionComponent.ward_at` supplies any number of layers.

---

## Art needed

All sizes below are in **HUD logical units** (`1280x720` base; multiply by `1.5` for `1920x1080` physical px, `2.0` for `3440x1440` physical px). Palette strictly four inks per ADR 0005 (`INK`, `BONE`, `EnemyInk.bright()`, `EnemyInk.mark()`; no red, no boxes, no glows, no gradients, no drop shadows).

1. **Primary boss bar frame & end caps** (`boss_bar_frame_left`, `boss_bar_frame_mid`, `boss_bar_frame_right` — or single wide woodcut cut):
   - Target span: `640 x 16` track at 1080p (`760 x 16` at 3440x1440), outer carved border `~22–26` tall with hand-cut irregular finials/ends (`~28 x 28` each cap) so it reads like a carved woodcut rule rather than a `_quad` polygon.
   - Colours: `INK` outer cut, `BONE` inner rim, `INK` empty trough.

2. **Secondary (thin) boss bar frame** (`boss_bar_thin_left`, `boss_bar_thin_mid`, `boss_bar_thin_right`):
   - Target span: `460 x 9` track at 1080p (`547 x 9` at 3440x1440), outer carved border `~14–16` tall, simpler tapered ends (`~18 x 16` caps).

3. **Active fill & drain edge** (`boss_bar_fill`, `boss_bar_drain_edge`):
   - Hand-cut ragged / chisel right-hand tip (`~12 x 14` primary, `~8 x 7` secondary) so the draining edge looks carved rather than straight-clipped.
   - Fill in `EnemyInk.bright()`; hit-flash pose in `BONE`; Cleanse nicks pose (carved scratches creeping right).

4. **Stacked layer marks / under-plates** (`boss_bar_layer_edge`, `boss_bar_layer_pip`):
   - Currently drawn as stepped `_quad` plates (`5.5` u vertical step, `6.0` u horizontal inset per remaining layer, filled in `EnemyInk.mark()`).
   - Final cut: hand-cut stacked wooden/iron bar edges beneath the main frame (up to 3 visible below for 4-layer Area bosses), OR paired with carved end-notches / pips (`~10 x 10` each) on the bar's right end for instant countability.

5. **Ward seal overlay** (`boss_bar_ward_seal` / chain or cross-cuts):
   - Currently reuses `Woodcut` `"tally"` stamps crossed along the bar (`~5 x 12` each).
   - Final cut: a dedicated woodcut Ward binding (iron clasps, crossed bars, or thorns/chains in `INK` with `BONE` cut-out rim, tileable every `~64–80` u across the `16` u bar height) that visually locks the bar while a Ward is active, plus a broken/shattered 3-frame burst (at 12 fps) when the Ward breaks.

6. **Boss name lettering / plate accent** (`boss_bar_name_rule`, optional):
   - Currently uses `UiKit.display_font()` (`22` px primary, `15` px secondary, bone outline + ink fill) directly above the bar with no box.
   - Final cut: either keep the plain outline type or use `Emblems.line(...)` woodcut lettering with subtle hand-cut flanking hairlines/scroll ticks (`~24 x 8` each side of the name) — no rectangular box.

7. **Head emblem seating / future Area boss stamps**:
   - All 8 current bosses already have `Woodcut.STAMPS` (`catcher`, `doctor`, `executioner`, `piper`, `reliquary`, `inquisitor`, `bell_roch`, `archangel`, drawn at `0.85` primary / `0.55` secondary = `~32–34 u` / `~21–22 u`).
   - Future Area end bosses (Harbour, Plague Pits, Abbey, Countryside) will each need one `~38 x 34` stamp in `Woodcut.STAMPS` matching the existing 8.
