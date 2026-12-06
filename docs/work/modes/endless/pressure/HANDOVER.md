# Handover: Pressure lane (`pressure`)

Neon code-only lane, branch `pressure`, worktree `C:\Users\Home\Documents\plaag-press`, implementing step 3 of `docs/plan/contrast-and-pressure.md` (turnover ladder, **Hue and Cry**, **Cordon**, probe/checks/film flags). No shell was available in this session; all files are left edited and uncommitted for Opus to run checks, films, bot runs, review and commit.

## What is done

### 1. Turnover ladder (`scripts/modes/endless/pressure_ladder.gd`, `data/endless/pressure_ladder.tres`)
A 6-rung hostile baseline ladder laid across a 15-minute **Area** (`area_minutes = 15.0`, `max_active = 3`, `retire_seconds = 60.0`), read by town-minutes (`director.town_minutes()`, so **Vigilance** scales it cleanly):

| Rung | Band `id` | Arrive (town-min) | Retires (60 s fade) | Spawner pair | Stand-in roles & props (existing art only) | Plated / Ranked | Gain | Speed | Scale | Head cost | Arrival toast |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | `ratters` | 1.0 | 6.5 -> 7.5 | `broom` | `carpenter`, `sweeper` + `stick` | no / no | 1.05 | 3.00 | 1.00 | 1.1 | `"Ratters in the street"` |
| 1 | `mob` | 2.6 | 9.5 -> 10.5 | `club` | `carpenter`, `lantern_watchman`, `sweeper` + `torch`/`fork`/`hunter` | unplated armed / no | 0.85 | 3.20 | 1.00 | 1.2 | `"A mob with torches"` *(existing)* |
| 2 | `guards` | 4.0 | 12.5 -> 13.5 | `torch_guard` | `town_guard` + shield (`hunter` on LEAD) | yes / yes | 0.60 | 2.80 | 1.06 | 1.3 | `"The Watch turns out"` *(existing)* |
| 3 | `pikemen` | 6.5 | — | `club_guard` | `town_guard` + `hunter` pole + shield | yes / yes | 0.50 | 2.75 | 1.08 | 1.4 | `"Pikemen in the street"` |
| 4 | `firewatch` | 9.5 | — | `torch_guard` | `lantern_watchman`, `town_guard` + `torch`/`hunter` + shield | yes / no | 0.42 | 3.15 | 1.09 | 1.5 | `"The Fire Watch marches"` |
| 5 | `men_at_arms` | 12.5 | — | `club_guard` | `town_guard` + `standard`/`hunter` + shield | yes / yes | 0.34 | 2.95 | 1.13 | 1.6 | `"Men-at-arms take the street"` |

- **New baseline, old out:** Each rung waits for its announcing **Hue and Cry** (with its toast) before normal **Crowd** selection can roll it. Once 4 rungs have arrived, the weakest older rung's weight ramps linearly to `0.0` over `60 s` (`retire_seconds`), and unroused marching **Bands** of a retired kind walk straight off the street instead of re-routing toward the **Lead Rat**.
- **At most three hostile baseline kinds chosen at once** in steady state (during each 60 s handoff window the outgoing kind tapers to zero while the new rung ramps in). Passive Bands (`market`, `pilgrims`, `flagellants`), **Prey**, **Elites**, **Archers**, **Trebuchets**, **Exterminators** and **The Church** do not count.
- **Spawner alignment:** `scripts/game/spawner.gd` reads `data/endless/pressure_ladder.tres` in `pick_def()` so hostile single-townsfolk types (`broom`, `club`, `torch_guard`, `club_guard`) enter and retire in lockstep with the ladder (`broom` retires by 7.5 min, `club` by 10.5 min), while passive `plain` villagers and `cat` keep their existing gates.
- **Church hours untouched:** `scripts/modes/endless/church/schedule.gd` `HOURS` were not moved (reserved for step 5).

### 2. Hue and Cry (`scripts/modes/endless/pressure.gd`, `crowd.gd`, `crowd_minds.gd`)
- **Announcement Hue and Cry:** Whenever `town_minutes()` reaches a new rung's `arrive` time, `pressure.gd` queues and spawns a **Hue and Cry** of that rung from out of sight and fires its arrival toast. (If a run starts at `--vigilance=N`, already-passed rungs are marked announced silently so frame 1 does not spam overlapping toasts.)
- **Timed Hue and Cry:** About every `90 s`, tightened by Vigilance (`clampf(90.0 / (1.0 + 0.06 * V), 48.0, 90.0)` with ±8% jitter: 90 s at V0, ~76 s at V3, ~66 s at V6, ~56 s at V10, 48 s at V15). An announcement Hue and Cry nudges the timed clock out by at least half an interval so two never stack back-to-back.
- **Composition and pursuit:** 65% chance to pick the newest active rung (35% weighted toward newer active rungs). Size scales with Vigilance from each rung's `[hue_min, hue_max]` (6–20 heads), strictly clamped within `crowd.CAP` (440) and `crowd.hostile_cap()`. Sits on top of the normal Crowd without charging the Vigilance director's Band purse (`price = 0.0`).
- Every member spawns out of sight with `band.hue_and_cry = true`, `band.roused = true`, `Person.CHARGE` and `Person.LEAD` (with a 1.08× chase speed factor in `crowd_minds._charge()`), and is exempt from the normal behind-camera `far` cull in `crowd.gd` up to 58 m so it chases the Lead Rat until beaten. Recurring Hue and Cries show the short GLOSSARY toast `"Hue and Cry"`.

### 3. Cordon (`scripts/modes/endless/pressure.gd`, `crowd.gd`, `crowd_minds.gd`)
- **Cadence:** About every `180 s` (3 min), tightened by Vigilance (`clampf(180.0 / (1.0 + 0.05 * V), 110.0, 180.0)` with ±6% jitter: 180 s at V0, ~157 s at V3, ~138 s at V6, ~120 s at V10, 110 s at V15).
- **Fairness guards (`cordon_allowed()`):** Never forms during the first 2 minutes (`elapsed < 120.0`), while another Cordon is active, during an **Archangel**, during any active **Church** encounter (`scene.church.active`), or while any living **Exterminator** / **Journeyman** is in group `"exterminator"`. If an Archangel lands while a Cordon is active, the Cordon releases immediately.
- **Ring formation and closing:** Formed by **The Watch** (`guards`, 60% once arrived) or a torch mob (`mob`, 40% or before Watch arrives). Ring size scales with Vigilance (`clampi(roundi(18 + 1.2 * V), 18, 32)` within `CAP` and `hostile_cap()`, minimum 12). Starts just off screen (`start_r = clampf(maxf(rx, rz) + 2.5, 18.0, 34.0)`), gently tracking the Lead Rat while off screen (`radius > lock_radius`), then anchoring as it closes at walking pace (`1.55` to `2.35 m/s` by Vigilance) down to `3.2 m`. Toast: `"A Cordon closes in"`.
- **Enemy-ink ground line:** Held every render frame in `pressure._process()` via `vfx.areas.hold(vfx.Areas.Kind.ENEMY_RIM, center, radius, EnemyInk.mark_or(vfx.Areas.RED), -1.0)` — using the existing `ENEMY_RIM` ring kind (no shader or colour edits). Because `crowd/pressure` precedes `Vfx` in the scene tree, the dashed woodcut enemy-ink ring shrinks live with zero flicker and vanishes the instant the Cordon breaks.
- **Breaking the Cordon:** Members hold their angular ring slots in `Person.POST` (returning to `POST` after swings/strikes/reels via `crowd.return_state()`). `crowd._fall()` immediately notifies `pressure.on_cordon_person_died(p)`. When the **Colony** bites a contiguous gap of `maxi(3, slot_count / 7)` consecutive slots (3 for 18–27, 4 for 28–32) — or kills at least 35% of the ring (min 4) — the Cordon breaks (`cordons_broken += 1`, `band.host = null`, `band.cordon_active = false`), the ground ring clears, and all surviving members fall back into the Crowd's normal `CHARGE` minds (`LINE`/`FLANK`/`LEAD` for Watch, `RATS`/`LEAD` for torch mob). Safety release if the Lead Rat escapes far outside (`> radius + 7 m` for 2.5 s) or after 40 s.

### 4. Probe, film flags, and `--endless-check`
- **`ENDLESS_SAMPLE` (`scripts/modes/endless/probe.gd`):** Added top-level keys `hue_and_cries`, `cordons`, `cordons_broken`, and `hostile_kinds` (the array of hostile baseline kinds currently chosen).
- **Film flags (`scripts/modes/endless/pressure.gd`):** `--hue-at=<s>` and `--cordon-at=<s>` (accepting one time or comma-separated times) force a Hue and Cry or Cordon at `elapsed >= s`, bypassing the 2-minute Cordon floor for quick films, and log `PRESSURE_HUE`, `PRESSURE_CORDON`, and `PRESSURE_CORDON_BROKEN`.
- **Flow check (`scripts/modes/endless/check_flow.gd`):** Added `check_pressure()` covering the 15-minute ladder turnover & 3-kind steady window, spawner type retirement (`broom`, `club`), Cordon fairness during a boss fight / first 2 minutes, Hue and Cry raising & `LEAD` pursuit, and Cordon formation -> 4-slot bitten gap -> break -> survivors returning to normal `CHARGE` minds.

## Decisions

- **No global `class_name` on `pressure_ladder.gd`:** Preloaded via `const PressureLadder := preload("res://scripts/modes/endless/pressure_ladder.gd")` (same pattern as `mode_config.gd` + `data/endless/config.tres`), so checks run cleanly even before a fresh `-Check import` updates `global_script_class_cache.cfg`.
- **`ratters` promoted to Rung 0 (1.0 min):** `crowd.gd` (`HOSTILE`, `recruit`) and `vigilance_director.gd` (`HEAD`) already had `"ratters"` wired with the `"stick"` prop. Making it rung 0 bridges Prey into Torch Mobs (2.6 min) and Watch (4.0 min) without shifting `mob` or `guards` arrival times.
- **Stand-in later rungs (`pikemen`, `firewatch`, `men_at_arms`):** Built strictly from existing baked roles (`town_guard`, `lantern_watchman`) and props (`hunter`, `torch`, `standard`) plus existing `street_armour.gd` plating so the 15-minute ladder genuinely rotates 3 times with zero art changes in this lane.
- **Existing `ENEMY_RIM` via `areas.hold()` (not `DangerZone`):** Using `vfx.areas.hold(ENEMY_RIM, ..., -1.0)` draws the enemy-ink perimeter ring with no interior hatch fill and avoids tricking `probe.gd --dodge` (which flees away from `DangerZone` centers, which would walk a bot straight into the Cordon wall).
- **Hue and Cry and Cordon sit outside the Vigilance director's Band purse:** Both set `band.price = 0.0` and respect `CAP` and `hostile_cap()`, leaving the director's credit economy untouched while hooking `_harder()` and `_head_cost()` into the ladder.

## Hooks in files outside `pressure.gd` / `pressure_ladder.gd`

- `scripts/modes/endless/crowd.gd`: owns `pressure` child node; `KINDS`/`HOSTILE`/`ARRIVALS`/`FEASTS` synced via `register_ladder()`; `Band` gains `style`, `plated`, `ranked`, `body_scale`, `hue_and_cry`, `cordon_active`; `return_state(p)` keeps Cordon members in `POST`; `_pick_kind()` reads `pressure.selection_factor()` and respects `hostile_cap()`; `_march()` lets retired unroused Bands walk off; `_physics_process()` steps `pressure.step(delta)` and preserves `hue_and_cry` chasers up to 58 m from `far` culling; `_fall()` notifies `pressure.on_cordon_person_died(p)`.
- `scripts/modes/endless/crowd_minds.gd`: `_charge()` reads `p.band.speed` (×1.08 for `hue_and_cry`); `REEL` and un-blinding restore state via `crowd.return_state(p)`; `arm()` checks `p.band.plated`.
- `scripts/modes/endless/vigilance_director.gd`: `_harder()` asks `crowd.pressure.pick_hostile_kind(_dice)`; `_head_cost()` reads `crowd.pressure.head_cost()` with fallback to `HEAD`. No card prices, timers, chest rules or caps changed.
- `scripts/game/spawner.gd`: loads `data/endless/pressure_ladder.tres` and multiplies ladder-governed hostile types (`broom`, `club`, `torch_guard`, `club_guard`) by `spawner_factor()` in `pick_def()`.
- `scripts/modes/endless/probe.gd`: exports `hue_and_cries`, `cordons`, `cordons_broken`, `hostile_kinds` in `ENDLESS_SAMPLE`.
- `scripts/modes/endless/check_flow.gd`: calls `await check_pressure()` (12 new assertions).
- **Untouched as required:** `scripts/modes/endless/crowd_figures.gd`, all shaders, all colours, `scripts/modes/endless/church/schedule.gd`.

## Verification commands for Opus (pwsh, from `C:\Users\Home\Documents\plaag-press`)

1. **Quick suite (regression):**
   ```powershell
   ./tests/run_tests.ps1
   ```
   Expected: `CHECKS_QUICK checks=18 failures=0`.

2. **Endless flow check on seeds 43 and 57 (includes `check_pressure`):**
   ```powershell
   ./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43')
   ./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=57')
   ```
   Expected: `ENDLESS_FLOW checks=57 failed=0` on both seeds (45 prior + 12 pressure checks), plus `PRESSURE_HUE`, `PRESSURE_CORDON`, and `PRESSURE_CORDON_BROKEN` lines.

3. **Rendered film of a forced Hue and Cry (`--hue-at=8`):**
   ```powershell
   ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--spared','--street-only','--hue-at=8','--film=9,11,14,18','--limit=22','--seed=43')
   ```
   Expected: `PRESSURE_HUE t=8.0 kind=mob ...`, frames `t009.0.jpg` .. `t018.0.jpg` showing the Band entering from off screen and charging the Lead Rat with its toast, and `ENDLESS_SAMPLE` with `"hue_and_cries":1`.

4. **Rendered film of a forced Watch Cordon (`--cordon-at=8` at Vigilance 5, showing the enemy-ink ring closing in):**
   ```powershell
   ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--spared','--street-only','--vigilance=5','--cordon-at=8','--film=9,12,15,18','--limit=22','--seed=43')
   ```
   Expected: `PRESSURE_CORDON t=8.0 kind=guards ...`, frames showing the Watch ringing the Lead Rat along the dashed enemy-ink `ENEMY_RIM` circle closing inward (and `PRESSURE_CORDON_BROKEN` if the Colony bites through), and `ENDLESS_SAMPLE` with `"cordons":1` and `"hostile_kinds":["ratters","mob","guards"]`.

5. **15-minute bot run (spared, walking on) to verify full turnover ladder, Hue and Cry cadence, and Cordons:**
   ```powershell
   ./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--spared','--church-walk-on','--dodge','--seed=43','--limit=900')
   ```
   Expected over 900 s (V ~ 15):
   - `hue_and_cries`: ~12–16 (6 rung announcements + timed Hue and Cries).
   - `cordons`: ~3–6 (suppressed during Exterminators, Church fights, Archangel, and first 2 min); `cordons_broken >= 1`.
   - `hostile_kinds`: `["pikemen","firewatch","men_at_arms"]` at 15 min (3 kinds; `ratters`, `mob`, and `guards` rotated out).

6. **Early-to-mid dodge bot check:**
   ```powershell
   ./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--dodge','--seed=43','--limit=900')
   ```
   Expected: no script errors, clean `ENDLESS_SAMPLE` with all four new pressure fields.

## What is not done

- No Godot runs, films, bot runs, or commits were executed in this session (no shell in this lane).
- Numbers (`hue_min`/`hue_max`, `CORDON_BASE_CLOSE`, rung `gain` and `arrive` minutes, `gap_need`) are first-pass design values and have not yet been measured in playtests or bot runs.
- Dedicated woodcut figures/props for the later ladder rungs (listed below); currently using existing Crowd figures as stand-ins.

## Art needed

All figures for the Endless woodcut cut (black block, bone cuts, grey/white/black ordinary enemies with danger details in the enemy ink per ADR 0005 / plan step 1), read at the 13 m–30 m Endless view, matching `crowd_figures.gd` baked clips (`walk` 6, `run` 6, `attack` 4, `death` 4, `idle` 1; 21 poses per role):

1. **Ratters (`ratters`, Rung 0, stand-in: `carpenter`/`sweeper` + `stick`)**
   - Role: light, fast early street hunters bridging Prey to Torch Mobs.
   - Look & size: 1.00× base villager (~1.65 m), patched apron/jerkin, leather gloves, knotted cudgel or rat-stick (`stick` prop or baked weapon).
   - Poses: `walk` (6), `run` (6), `attack` (4, low clubbing swing), `death` (4), `idle` (1).
2. **Pikemen (`pikemen`, Rung 3, stand-in: `town_guard` + `hunter` pole)**
   - Role: mid-Area disciplined phalanx rank replacing Ratters; holds a stiff line that forces the Colony to flank or Surge through.
   - Look & size: 1.08× base (~1.78 m), kettle helm, gambeson/brigandine breastplate (with unplated variant when iron shatters at 50% Infection), long 2.8–3.2 m pike/halberd held forward in rank.
   - Poses: `walk` (6, pike carried upright/slanted), `run` (6), `attack` (4, forward pike thrust), `death` (4), `idle` (1, braced pike); optional separate `pike` prop mesh if shared across poses.
3. **Fire Watch / Crossbowmen (`firewatch`, Rung 4, stand-in: `lantern_watchman`/`town_guard` + `torch`)**
   - Role: late-mid aggressive armoured pursuit replacing Torch Mobs (or heavier ranged/fire harriers if the ladder takes crossbowmen here).
   - Look & size: 1.09× base (~1.80 m). Two options depending on Opus's visual pick:
     - **Fire Watch:** hooded iron-capped watchman in dark surcoat with iron fire-basket / heavy pitch-torch pole (enemy-ink rim on the brazier, no red flame) and belt buckler.
     - **Crossbowmen** (if promoted into this rung): pavise-backed or hooded arbalester with windlass crossbow and heavy iron-capped hood.
   - Poses: `walk` (6), `run` (6), `attack` (4, sweeping brazier slam or crossbow loose), `death` (4), `idle` (1).
4. **Men-at-arms (`men_at_arms`, Rung 5, stand-in: `town_guard` + `hunter`/`standard`)**
   - Role: late-Area heavyweight baseline replacing ordinary Watch; widest silhouette, hardest plate, holds ranks and anchors late Hue and Cries.
   - Look & size: 1.13× base (~1.86 m), sallet/bascinet helm, full mail/brigandine shoulders, heavy heater shield (for `plate0`/`plate1` shatter), pollaxe or flanged war-mace (and a pennant-pole variant for every 5th).
   - Poses: `walk` (6, heavy trudge), `run` (6), `attack` (4, two-handed overhead pollaxe/mace chop), `death` (4), `idle` (1, shield raised); plus an unplated shattered-armour variant (`unplated` equivalent).
5. **Cordon ground line (optional polish, stand-in: `vfx_areas.gd` `Kind.ENEMY_RIM`)**
   - Currently uses the existing `ENEMY_RIM` dashed ring in enemy ink. If Opus wants a distinct Cordon mark later (e.g. inward-pointing halberd/stake ticks or taut rope in enemy ink), it can replace `Kind.ENEMY_RIM` in `pressure.gd` `_process()` without touching gameplay.
6. **Sound (not drawing):** a raised horn/shout cue when a **Hue and Cry** spawns, a rhythmic heavy boot-tread/bell cue when a **Cordon** closes in, and a snapping rank-break cue when the Colony bites through a Cordon.

## Opus review (2026-12-06)

- Fixed before commit: `:=` on Variant right-hand sides in `pressure.gd` and `check_flow.gd` (parse errors that hung the check); `crowd.gd` keeps `const BASE_KINDS` for static readers and the live `var KINDS` duplicated from it (`bosses/probe.gd` reads `Crowd.BASE_KINDS`).
- Checks: `--endless-check` seeds 43 and 57 PASS (ENDLESS_FLOW 61/0), quick suite PASS.
- Film at 3440x1440 with `--hue-at=8 --cordon-at=8`: `films/hue_and_cordon_t009.jpg` (toasts, the Watch charging, the dashed enemy-ink Cordon line), `films/cordon_t012.jpg` (the ring closing on the swarm). The red crescents in both are the player's Surge ring, not the Cordon.
- Still to judge in play: the ring reads as a wall of grey heads at 24 strong in the market; the later rungs need their own figures (Art needed above) before the turnover can be seen at a glance.
