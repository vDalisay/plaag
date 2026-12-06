# Clock Lane Handover (15-Minute Area & 15:00 Archangel)

Branch: `clock` (worktree `C:\Users\Home\Documents\plaag-clock`)  
Plan reference: `docs/plan/contrast-and-pressure.md` — Decision 9 (Area length ~15 min), Decision 6 ("The start": Archangel on the clock at 15:00, announced like a Hue and Cry), and Step 5.

## What is done

### 1. Church hours stretched to 15 minutes on town-time (`scripts/modes/endless/church/schedule.gd`)
- **`HOURS` moved from `[360.0, 450.0, 540.0, 720.0]` to `[450.0, 570.0, 690.0, 900.0]`** (7:30, 9:30, 11:30, 15:00):
  - **Reliquary at 450 s (7:30):** keeps the exact 50% mid-Area entry (`360/720 = 0.50`, `450/900 = 0.50`) and arrives 1 minute after Pikemen (6:30) and 30 s before the second Exterminator (8:00).
  - **Inquisitor at 570 s (9:30):** +2:00 after the Reliquary, arriving cleanly alongside the Fire Watch rung (9:30).
  - **Bell of Saint Roch at 690 s (11:30):** +2:00 after the Inquisitor, 1 minute before Men-at-arms (12:30) and 30 s before the third Exterminator (12:00).
  - **Archangel at 900 s (15:00):** +3:30 after the Bell, giving 2.5 minutes of Men-at-arms and late Vigilance pressure before the sealed end boss.
  - Ratios: old `[0.50, 0.625, 0.75, 1.00]` (gaps `90 / 90 / 180 s`, `1:1:2`); new `[0.50, 0.633, 0.767, 1.00]` (gaps `120 / 120 / 210 s`, `1:1:1.75`, clean half-minute landmarks, zero collision with the 4:00 / 8:00 / 12:00 Exterminator cadence).
- **Town-time clock (`town_seconds()`):** `schedule.gd` now reads `game.director.town_minutes() * 60.0` relative to `began` (and records `began = town_seconds()` on `_walk_on()`), so Church hours scale with Vigilance pace (Curse and Pilgrimages) and still fall back cleanly to `elapsed` under `--old-clocks`.
- **On the clock at 15:00:** stopped subtracting `minf(CALLED_MOST, dead_count * CALLED)` from the Archangel's due time so kills no longer pull the Archangel up to 135 s early. Kept `const CALLED` and `const CALLED_MOST` in place so any static caller remains safe.
- Added `due_seconds(index: int) -> float` helper (applies `maxf(0.32, 0.7 - 0.08 * pilgrimages)` on Pilgrimages; e.g., Pilgrimage 1 Reliquary is `450.0 * 0.62 = 279.0` town-seconds).

### 2. The 15:00 Archangel announcement & `--archangel-at=<s>` (`scripts/modes/endless/church/schedule.gd`)
- **Announcement window:** `ARCHANGEL_WARN := 6.0` seconds before landing (14:54 to 15:00 in town-time; Square still prepares at `due - 10.0` = 14:50).
- **Hue-and-Cry-style toast & charge-like build-up** (reusing existing art/effects only; no new art or shaders):
  - Right-edge HUD toast: `hud.toast("eye", ARCHANGEL_TOAST)` with `ARCHANGEL_TOAST := "The Archangel"` (GLOSSARY term, two words).
  - HUD bell ring (`hud._marks.ring(true)`).
  - Uploads Church/Seraph meshes ahead of landing (`_print()`) so there is no hitch at 15:00.
  - Opens a `Light.ROUND` warning patch (`Light.WARN` mode) on the prepared Square (`_archangel_spot`), expanding from radius 4.5 m to 11.5 m with a gentle pulse as `warn(u)` fills `0.0 -> 1.0`.
  - Tosses falling `"feather"` bits (`bits.toss("feather", ...)`) across the street around the Lead Rat (65%) and prepared Square (35%), accelerating from every 0.28 s to every 0.10 s as landing nears.
  - Three rising camera tremor beats (`0.18`, `0.30`, `0.48`, skipped when `UiKit.reduce_motion()` is enabled).
  - Emits `signal archangel_announced(at: Vector3, warn_seconds: float)` when the build-up begins.
  - At landing (`900.0` town-seconds, or `_archangel_due` for forced runs), closes the warning patch, advances `next`, and calls `spawn("archangel")` (which consumes the already-prepared Square via `game.squares.take(game)`).
- **Direct spawn / Pilgrimage hygiene:** `spawn("archangel")` and `_walk_on()` clear any active warning patch/state. Starting directly at `--vigilance=15` still plays the full 6 s announcement before landing (`land_at = since + ARCHANGEL_WARN` when `since >= due`).
- **Film flag `--archangel-at=<s>`:** parsed in `schedule.gd` `_ready()` from `OS.get_cmdline_user_args()`. Skips `next` to `3`, prepares the Square at `maxf(0.0, s - 10.0)`, fires the announcement at `maxf(0.5, s - ARCHANGEL_WARN)`, and lands the Archangel at `maxf(s, announce_elapsed + ARCHANGEL_WARN)`. Prints `ARCHANGEL_ANNOUNCE t=... town_s=...` and `ARCHANGEL_LAND t=... town_s=...`.

### 3. Project-wide 12-minute / 720 s timing audit

| File | Old timing | Action | New value & reason |
|---|---|---|---|
| `scripts/modes/endless/church/schedule.gd` | `HOURS := [360, 450, 540, 720]`, `elapsed`, `CALLED` kill-pull | **Moved** | `[450, 570, 690, 900]` in town-time, Archangel strictly on the clock at 900 s with 6 s announcement before landing. |
| `scripts/modes/endless/pressure.gd` | Line 236: `v / 12.0` for Hue and Cry band size | **Moved** | `v / maxf(1.0, ladder.area_minutes)` (reads 15.0 from `pressure_ladder.tres`). |
| `scripts/modes/endless/crowd.gd` | `WANT` 10 entries (flat from min 10); `hostile_cap()` `16 + 14*v` (caps 130 at V=8.14); `late()` clamped at `8.0` (`4 + 8 = 12`) | **Moved** | `WANT` extended to 13 entries (`[14..420]`, peaking at town-min 13–14); `hostile_cap()` slope `14.0 -> 11.0` (reaches 130 at V=10.36); `late()` stretched `(town_minutes() - LATE) * (8.0 / 11.0)` clamped `0..8` so the proven combat curve peaks at 15:00 instead of overshooting. |
| `scripts/modes/endless/siege_engine.gd` | `late()` clamped at `8.0` (`FROM 4 + 8 = 12`) | **Moved** | Stretched `(town_minutes() - FROM / 60.0) * (8.0 / 11.0)` clamped `0..8` across minutes 4..15; 2nd trebuchet (`late() >= 2.0`) arrives at ~6:45 instead of 6:00. |
| `scripts/modes/endless/vigilance_director.gd` | `ELITE_FLOOR` closes at V=10; `elite_cap` 1/2/3 at 7/11; `COMPANY_FROM [2.9, 5.0, 6.5, 7.5, 9.0]`; `CHEST_FROM 6.0`; `JOURNEYMAN_FROM 8.0`; `ANOINTED_FROM 9.0` | **Moved** | `ELITE_FLOOR` closes at V=13; `elite_cap` 1/2/3 at 8/12.5; `COMPANY_FROM [3.5, 5.5, 7.5, 9.5, 11.5]`; `CHEST_FROM 7.0`; `JOURNEYMAN_FROM 9.0`; `ANOINTED_FROM 10.5`; `_pick_target` smoothly lerps `ANOINTED_SAVE` (`0.25 -> 0.75`) over V=10.5..15.0. Purse formula `BASE/K/P/BANK_MOST` kept (smooth to V=15, caps cleanly at 1500). |
| `scripts/modes/endless/archers.gd` | `wanted(minute)` thresholds `2.9, 5.0, 6.5, 7.5, 9.0` | **Moved** | `3.5, 5.5, 7.5, 9.5, 11.5` to match `vigilance_director.gd` `COMPANY_FROM` under `--old-clocks`. |
| `scripts/modes/endless/rites.gd` | Old-clocks fallback `ELITE_GAP_SHRINK_BY := 600.0`, `ELITE_TWO_AFTER := 480.0` | **Moved** | `780.0` (13 min) and `540.0` (9 min) for `--old-clocks` parity with the stretched Vigilance director. |
| `scripts/modes/endless/church/check.gd` | `game.director.elapsed = church.began + 224` (old Reliquary Pilgrimage-1 `360 * 0.62 = 223.2`) | **Moved** | `game.director.elapsed += 280.0` (new Pilgrimage-1 Reliquary is `450 * 0.62 = 279.0` town-seconds, well below normal 450 s and below Pilgrimage-1 Inquisitor 353.4 s). |
| `scripts/modes/endless/bosses/raid_probe.gd` | `HOUR` had `reliquary: 360, inquisitor: 450, bell: 540, archangel: 660` | **Moved** | `reliquary: 450, inquisitor: 570, bell: 690, archangel: 900`. |
| `scripts/modes/endless/probe.gd` | `--god` default `limit = 600.0`; minute logs/shots `[1, 3, 6, 10]` / `[1, 5, 10]` | **Moved** | `--god` default `limit = 960.0` (16 min, crosses 15:00 Archangel; `--limit=` still overrides); added minute 15 to `STREET_BUILD` and minute screenshots; added `archangel_announced_at` to `ENDLESS_SAMPLE`. Default `limit := 1800.0` already covers 15 min. |
| `data/endless/pressure_ladder.tres` | `area_minutes = 15.0` | **Left** | Already laid out over 15 minutes (per plan/prompt). |
| `data/endless/config.tres` | `exterminator_period = 240.0` (4:00) | **Left** | Lands at 4:00, 8:00, 12:00 — 3 clean Exterminators across 15 minutes with a 3-minute clear run into the 15:00 Archangel (better than 12 min, where the 3rd collided with the Archangel) and zero collision with Reliquary (7:30), Inquisitor (9:30), or Bell (11:30). |
| `scripts/game/round_director.gd` | `YEAR_START := 476`, `YEAR_STEP := 87.1` (10th toll = 1347) | **Left** | `GLOSSARY.md` defines the 10th toll as 1347 and `scripts/modes/endless/year_film.gd` asserts `year_of(1) == 563 and year_of(10) == 1347`. (At minute 15 this reads AD 1783; if the user later wants the 15th toll to read 1347, `YEAR_STEP` would become `58.067` alongside Glossary & `year_film.gd` updates.) |
| `scripts/modes/endless/titan.gd` | `DIAL := 12`, `midnight_count` | **Left** | Combat mechanic (every 12th hand strike of the Ossuary Clock Abomination), not a run-length timer. |
| `scripts/modes/endless/meter.gd` | `LEVEL_CAP := 12` | **Left** | Blight tail thickness cap by Blight level (verified in `tests/run_checks.gd`), not a run-time clock. |
| `scripts/modes/endless/volleys.gd` | `FROM := 200.0` (3:20) | **Left** | Anchored in ADR 0004 ("Volleys from 3:20"); `pause()`/`patches()` already clamp smoothly, and company cadence is paced by `COMPANY_FROM` / `archers.wanted()`. |
| `scripts/modes/endless/lead_rat.gd` | `clampf(floorf(director.vigilance) - 4, 0, 12)` | **Left** | Already scales up to Vigilance 16 (covers the entire 15-minute Area). |
| `scripts/modes/endless/draft_sim.gd` | `range(10, 600)` | **Left** | Measures early Abomination awakening window (by 420 s). |

### 4. Checks extended (`scripts/modes/endless/check_flow.gd`)
- Added `check_clock()` (called after `check_rage()`, before the all-perks death sequence), adding **4 checks** (`ENDLESS_FLOW checks=74 failed=0`):
  1. `church.HOURS == [450.0, 570.0, 690.0, 900.0]`.
  2. At `890.0` s town-time (even with `dead_count = 3000`, which previously triggered `CALLED`), neither the announcement nor the Archangel fires.
  3. At `900.0 - ARCHANGEL_WARN + 1.0` (`895.0` s town-time), the announcement fires (`archangel_warning`, `archangel_announcements` increments, `archangel_announced` emits, HUD shows `"The Archangel"` toast) while the Archangel has not yet spawned.
  4. At `900.0` s town-time, the warning clears and `church.active.has("archangel")` becomes true (`church.next == church.HOURS.size()`).
- Cleanly frees the staged Archangel, clears `church.page` / `church.light` / `church.seraph`, and restores `director` and `church` state before the remaining flow checks run.

## Numbers calculated (not measured live — no shell in this lane)
- **Church hours (normal / Pilgrimage 1):**
  - Normal: `450 s (7:30)`, `570 s (9:30)`, `690 s (11:30)`, `900 s (15:00)` (announcement at `894 s / 14:54`).
  - Pilgrimage 1 (`* 0.62`): `279.0 s`, `353.4 s`, `427.8 s`, `558.0 s` (announcement at `552.0 s`).
- **Vigilance purse rate `0.7 * (1 + 0.25 * V)^2.8`:** V=12 -> 44.8 credits/s, V=15 -> 72.9 credits/s (capped at `BANK_MOST = 1500.0` / `CHEST_MOST = 1200.0`).
- **Expected check counts:**
  - `tests/run_checks.gd`: `checks=88 failures=0` (unchanged).
  - `check_flow.gd`: `checks=74 failed=0` (70 existing + 4 new in `check_clock()`).
  - `church/check.gd` (`--church-check`): all existing checks passing with the updated Pilgrimage-1 Reliquary timing (`280 s` > `279 s`).

## What is not done
- **Live Godot runs, tests, bot runs, and films:** this session had no shell access, so Opus needs to run the verification suite below and review the rendered announcement film before committing.
- **Sealed arena & Archangel fight rebuild:** intentionally untouched (Opus's lane: `archangel.gd`, `encounter.gd`, seal/phases/lulls, shaders, page).

## Hooks in files outside this area
None of `archangel.gd`, `encounter.gd`, shaders, or art were touched. If Opus's sealed-arena rebuild wants to react during the 6-second pre-landing window before `spawn("archangel")` runs:
- Connect to `church.archangel_announced(at: Vector3, warn_seconds: float)` on `scripts/modes/endless/church/schedule.gd` (`at` is the prepared Square centre where `spawn("archangel")` will place the Archangel; `warn_seconds` is `6.0`).
- When the Archangel lands and `encounter.gd` / `archangel.gd` stops the town clock (Decision 6: *"its square seals, and the Crowd and the clock stop"*), `schedule.gd` already guards its clock tick with `not active.has("archangel")`, so no further Church hours advance while the Archangel is active. If `RoundDirector` is paused or frozen during the sealed fight, `town_seconds()` will also stay frozen cleanly.

## Verification commands for Opus

Run from `C:\Users\Home\Documents\plaag-clock` (PowerShell, serialized, isolated per `docs/guidance/godot-tooling.md`):

1. **Quick suite (no autoloads):**
   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/run_tests.ps1
   ```
   Expected: `CHECKS_QUICK checks=88 failures=0`, exit code 0.

2. **Endless flow checks on seeds 43 and 57:**
   ```powershell
   & "C:\Users\Home\scoop\apps\godot\current\godot.exe" --headless --path . res://scenes/modes/endless/round.tscn -- --endless-check --seed=43
   & "C:\Users\Home\scoop\apps\godot\current\godot.exe" --headless --path . res://scenes/modes/endless/round.tscn -- --endless-check --seed=57
   ```
   Expected on both seeds: `ENDLESS_FLOW checks=74 failed=0`, exit code 0.

3. **Church pilgrimage check:**
   ```powershell
   & "C:\Users\Home\scoop\apps\godot\current\godot.exe" --headless --path . res://scenes/modes/endless/round.tscn -- --endless-check --church-check --seed=43
   ```
   Expected: `ENDLESS_CHURCH ... failed=0` (including `"Returning Reliquary came earlier"` after `+280.0 s`), exit code 0.

4. **Year film & Vigilance director film (regression checks):**
   ```powershell
   & "C:\Users\Home\scoop\apps\godot\current\godot.exe" --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --year-film --seed=43
   & "C:\Users\Home\scoop\apps\godot\current\godot.exe" --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --director-film --seed=43
   ```
   Expected: `YEAR_FILM ok=true ...` and `DIRECTOR_FILM ok=true ...`, exit code 0.

5. **Rendered announcement & early landing film (`--archangel-at=12`):**
   ```powershell
   $env:PLAAG_TEST_ROOT = "C:\Users\Home\Documents\plaag-clock\.tmp_clock_film"
   New-Item -ItemType Directory -Force -Path $env:PLAAG_TEST_ROOT | Out-Null
   & "C:\Users\Home\scoop\apps\godot\current\godot.exe" --path . res://scenes/modes/endless/round.tscn -- --endless-probe --spared --archangel-at=12 --film=5.5,6.5,9.0,11.5,12.5,14.5 --limit=16 --seed=43
   ```
   Expected:
   - Log lines: `ARCHANGEL_ANNOUNCE t=6.0 ...` and `ARCHANGEL_LAND t=12.0 ...`.
   - `t005.5`: normal street before warning.
   - `t006.5`, `t009.0`, `t011.5`: `"The Archangel"` right-edge toast with eye icon, HUD bell ringing, falling feathers over the street, growing `Light.ROUND` warning patch on the Square.
   - `t012.5`, `t014.5`: warning patch closed and Archangel descending onto the prepared Square.

6. **15-minute bot run (pacing & 15:00 Archangel check):**
   ```powershell
   & "C:\Users\Home\scoop\apps\godot\current\godot.exe" --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --spared --limit=930 --seed=43
   ```
   Expected: `ENDLESS_SAMPLE` reports `archangel_announced_at` ~`894.0` (at normal pace `1.0`), `still_fighting` includes `"archangel"` (or `"archangel"` in `church`), and `town_by_minute` / `colony_by_minute` span all 15 minutes smoothly.

## Art needed
Currently using existing `"eye"` icon in `UiIcons`, existing `Light.ROUND` warning patch, existing `"feather"` bit mesh, and existing HUD bell mark (no audio).
- **Toast icon (optional, 22×22 px logical, `UiIcons` woodcut ink):** a small dedicated Archangel / winged-eye icon to replace the stand-in `"eye"` icon on the `"The Archangel"` right-edge toast (`scripts/modes/endless/church/schedule.gd`, `hud.toast("eye", ARCHANGEL_TOAST)`).
- **Audio (when sound is wired):** a deep church-bell toll + distant rising choir/wing-beat swell over the 6-second `ARCHANGEL_WARN` build-up, resolving on impact at `spawn("archangel")`.
