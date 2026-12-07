# Fights Lane Handover

Branch: `fights` (worktree `C:\Users\Home\Documents\plaag-fights`, cut from `horde`).
Code only, using existing art. No commands were executed and nothing was committed (no shell in this session).

## What is done

### A. No Elites or Journeymen during a boss fight
- Added `boss_fight_on() -> bool` on [round.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/round.gd) (`true` while `church.active` is non-empty, while group `"archangel"` or `"archangel_seal"` has a member, or while a living non-Journeyman node in group `"exterminator"` exists).
- Gated [vigilance_director.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/vigilance_director.gd): `_due()`, `_may()`, `_journeyman_may()`, and `bring_journeyman()` block Elites (including Anointed) and Journeymen while `game.boss_fight_on()` is true; `_keep_target()` pauses `_target_wait` during a boss fight so the chest does not drop a saved target because of a boss fight.
- Gated [elite_roster.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/elite_roster.gd): `promote()` and `bring()` return `false` / `null` while `rites.scene.boss_fight_on()`.
- Elites already on the street remain; Bands, Prey, Archer companies, and the Exterminator timer are unchanged.

### B. Boss throws off gnawers when its stun ends
- Created [shrug.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/bosses/shrug.gd) with named constants at the top:
  - `RADIUS := 6.5` m (scaled by boss size, clamped to `SIZE_MIN := 0.85` .. `SIZE_MAX := 1.35`; Exterminators scale from `Figure.SCALE * Figure.SIZE / 0.056`, Church bosses scale from `BIG / 1.35`, Archangel uses `1.25`).
  - `WARN := 0.6` s telegraph using the existing `Light.RING` enemy-ink patch (`gaps(0, [])`, filled ground band from `0.7` m to `radius`) plus an active `DangerZone` circle (`own_mark = true`) so followers and the dev bot can step clear.
  - `FLASH := 0.22` s lit burn before closing the ring patch.
  - `FORCE := 10.0` outward knockback via `colony.knockback_rats_in_circle(at, radius, FORCE, false, 0.0)`.
  - `CEILING := 0.06` (6% of `colony.adult_count + colony.pup_count`, floored via `Shrug.max_seared()` and guarded with `most > 0` before calling `colony.sear_followers()`).
  - `LEAD_WOUND_SHARE := 0.12` of `lead.max_health` and `LEAD_SHOVE := 3.0` m shove (`lead.knockback`, matching `exterminator.gd _on_warded`), plus `GameFeel.hitstop(0.06, 0.10, 2)`, distance-scaled `GameFeel.shake_camera(0.4)`, `Vfx.play(&"foe_ward")`, `Vfx.disturb_at()`, and light spears on Church bosses.
  - Sealed end bosses (`archangel`, `reliquary_end`, `bell_end`) route a Lead Rat hit through `Shield.strike_lead()` before searing/knockback so packed followers shield him and record shield telemetry into `rec`, deducting `shield_spent` from the remaining sear ceiling.
- Wired into every stun / open window:
  - [ward.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/bosses/ward.gd) & [hunt.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/bosses/hunt.gd): triggers when `exhausted` reaches `0.0` (Exterminators and open-street Church bosses), holding the boss braced for the `0.6 s` warning before `foe.raid_resume()`; cancelled on death, new Ward, or tree exit; Hourglass `held()` stays consistent with `exhausted`.
  - [encounter.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/church/encounter.gd): owns `shrug` + `begin_shrug()`, ticks it during `tick()` without freezing active rings/crosses/seals, cancels in `hush()`, `fall()`, and `_exit_tree()`.
  - [bell.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/church/bell.gd): triggers when `HANGING` ends before `ROLL`; cancels on ringer death / `hush()`.
  - [inquisitor.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/church/inquisitor.gd): triggers when `OPEN` ends before `STALK` (not on `REEL`); cancels on `hush()`.
  - [archangel.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/church/archangel.gd): triggers (`sealed = true`, scale `1.25`) when `OPEN` ends before `_rise()`, replacing the untelegraphed knockback in `_rise()`; cancels on `hush()`.
  - [sealed_fight.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/church/sealed_fight.gd), [reliquary_sealed.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/church/reliquary_sealed.gd), and [bell_sealed.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/church/bell_sealed.gd): triggers (`sealed = true`) when `WARD1_EXHAUSTED` reaches `left <= 0.0` (once per exhaustion) and on `bell_sealed.gd` when `WARD1_HANG` ends before `WARD1_ROLL`; cancels in `hush()` and on ringer death.

### C. Automatic leaps do not break a gorge (setting, off by default)
- Added `var leaps_break_gorge := false` (declared, saved, and loaded) in [settings.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/ui/settings.gd).
- Added `_toggle_row("Leaps break a gorge", "leaps_break_gorge", 0, y)` in [settings_panel.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/ui/settings_panel.gd).
- In [glutton.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/glutton.gd) `_choose()`: skips `"pounce"` when `lead.gorging()` is true unless `Settings.leaps_break_gorge` is on (read via `UiKit.settings()`). Standing blows (`haunch`, `bellow`, `retch`) still fire, and manual Movement moves (RMB) still end a gorge.

### D. Colony's count over the Lead Rat
- Added `Woodcut.abbreviate_count(n: int) -> String` in [woodcut.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/ui/woodcut.gd) using integer floor division so it never rounds up:
  - `< 1000`: exact (`"0"`, `"999"`).
  - `1000..9999`: one decimal dropping `".0"` (`"1K"`, `"1.1K"`, `"9.9K"`).
  - `10000..999999`: whole thousands (`"10K"`, `"312K"`, `"999K"`).
  - `1000000..9999999`: one decimal dropping `".0"` (`"1M"`, `"1.2M"`, `"9.9M"`).
  - `>= 10000000`: whole millions (`"10M"`).
- Added optional `rim := BONE` parameter to `Woodcut.number()` and `Woodcut.warm_number()` (and optional 4th rim-colour entry in `Woodcut.raster()` layers), preserving all existing callers unchanged while allowing bone digits with an ink rim (`fill = Woodcut.BONE, rim = Woodcut.INK`).
- Added `var lead_count := true` (declared, saved, and loaded) in [settings.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/ui/settings.gd) and `_toggle_row("Colony count over the Lead Rat", "lead_count", 0, y)` in [settings_panel.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/ui/settings_panel.gd). Tightened `LINE` (`46 -> 42`) and `BACK_GAP` (`30 -> 24`) and computed toggle value X as `maxf(VALUE_X, label_width + 20.0)` so the 10 left-column rows fit cleanly above `y = 720` and `"On"/"Off"` never overlaps the `"Colony count over the Lead Rat"` label.
- Drew the count centred just above the crown in [chain_marks.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/chain_marks.gd) (`COUNT_SIZE := 0.44`, `COUNT_GAP := 4.0`), reading `colony.adult_count`, using `Woodcut.number` with bone fill and ink edge (no glow). Because `"."`, `"K"`, `"M"` are not yet cut in `Woodcut.GLYPHS`, those three characters fall back to `UiKit.display_font()` with ink outline + bone fill and will automatically switch to `Woodcut.number` as soon as Opus adds them to `Woodcut.GLYPHS`. HUD count is untouched.

### Checks added
- [check_flow.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/check_flow.gd): added `check_fights()` awaited immediately after `check_bell_end()`, verifying:
  - `boss_fight_on()` false with no boss, true with a real Exterminator; Elite not bought (`_due`, `_may`, `roster.bring`, `roster.promote`) and Journeyman not sent (`_may`, `bring_journeyman`) during the boss fight; both spawn again once the boss is gone.
  - Exterminator Ward exhaustion ending starts the shrug warning (`boss.raid.shrug.active`), strikes, throws rats out of the radius (`thrown > 0`, `outside_after > 0`, `inside_after < inside_before`), and sears at most `Shrug.max_seared(total_before)` (`6%`).
  - Glutton Pounce skips while `lead.gorging()` with `Settings.leaps_break_gorge = false`, and fires with `Settings.leaps_break_gorge = true`.
  - `Woodcut.abbreviate_count` for `999, 1000, 1049, 1100, 9999, 10000, 1200000`.
- [run_checks.gd](file:///C:/Users/Home/Documents/plaag-fights/tests/run_checks.gd): added `check_count_abbreviation()` testing 16 abbreviation cases (including all required boundary values) plus `Settings` defaults and save/load round-trip for `leaps_break_gorge` and `lead_count`.

## Decisions made
- Placed `abbreviate_count` on `Woodcut` rather than `chain_marks.gd` so `tests/run_checks.gd` (which runs via `--script` without autoloads) can call it directly without preloading `chain_marks.gd` -> `movement.gd` -> `vfx.gd`.
- Used `floori(CEILING * float(colony_size))` in `Shrug.max_seared()` with a `most > 0` guard before `colony.sear_followers()` (because `sear_followers()` treats `most <= 0` as uncapped).
- Kept `raid_open()` returning `false` once `shrug.active` begins so the boss's open-window vulnerability closes cleanly during the 0.6 s telegraph.
- Kept `glutton.gd` and `chain_marks.gd` reading settings through `UiKit.settings()` to avoid parse-time autoload dependencies.

## Numbers measured
Not yet measured (no shell in this session). Expected constants:
- Shrug radius: `6.5 m` base (`6.6–7.2 m` Exterminators, `7.1 m` Bell / Sealed Bell, `8.3 m` Reliquary / Sealed Reliquary, `8.8 m` Inquisitor, `8.1 m` Archangel).
- Shrug warn: `0.6 s`; sear ceiling: `6%` (`floori(0.06 * colony_size)`); Lead Rat wound: `12%` of `max_health`; Lead Rat shove: `3.0 m`; follower knockback force: `10.0`.

## Verification commands for Opus

1. **Quick suite** (parses UI/settings/Woodcut, runs `check_count_abbreviation()`):
   ```powershell
   ./tests/run_tests.ps1
   ```
   Expected: `CHECKS_QUICK ... failures=0` (16 abbreviation assertions + Settings defaults/round-trip pass).

2. **Endless flow check on seeds 43 and 57** (runs `check_fights()` after `check_bell_end()`):
   ```powershell
   ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
   ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')
   ```
   Expected: `ENDLESS_FLOW ... failed=0` on both seeds, including all 6 `Fights:` checks (boss gate on, shrug warning, shrug throw & ceiling, boss gate off, Pounce gorge toggle, abbreviated counts).

3. **Boss / Church / Director soak & visual checks**:
   - Exterminator + Church boss shrug visual & timing check (verify `Light.RING` enemy-ink telegraph at stun end, 0.6 s warning, knockback + sear cap, and no Elites/Journeymen arriving during the boss):
     ```powershell
     ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--church-check', '--seed=43')
     ```
     Expected: passes with `failed=0`.
   - Endless probe with high Vigilance to confirm Elites/Journeymen stay out during bosses and resume between them:
     ```powershell
     ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-probe', '--seed=43', '--vigilance=10')
     ```
   - Manual / visual check in rendered Endless:
     - Open Settings (`Esc -> Settings`): verify `"Leaps break a gorge"` (`Off`) and `"Colony count over the Lead Rat"` (`On`) sit cleanly in the left column with no label/`On` overlap and `Back` above the bottom edge.
     - Watch the Lead Rat's crown in-game: verify the small bone-with-ink-edge count sits just above the crown, matches the HUD adult count, toggles cleanly with the setting, and formats `1K` / `1.1K` when grown.
     - Gorge on a corpse with Pounce held: verify Pounce waits while gorging (`Leaps break a gorge = Off`), Haunch/Bellow/Retch still fire, RMB Movement still cancels gorge, and toggling `Leaps break a gorge = On` lets Pounce fire during gorge.

## What is not done
- Runtime execution of quick checks, `--endless-check` (seeds 43 & 57), `--church-check`, bot probes, and visual inspection (no shell available in this session).
- Git commit (left as working-tree edits per lane rules).

## Hooks in files outside our area
- [scripts/ui/woodcut.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/ui/woodcut.gd): added `abbreviate_count()`, optional `rim := BONE` parameter on `number()` and `warm_number()`, and optional 4th rim-colour element in `raster()` layers. All existing call signatures and outputs are unchanged.
- [scripts/ui/settings.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/ui/settings.gd) & [scripts/ui/settings_panel.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/ui/settings_panel.gd): added the two toggles and adjusted left-column row spacing (`LINE = 42`, `BACK_GAP = 24`) and dynamic toggle value X.
- [scripts/modes/endless/chain_marks.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/chain_marks.gd): added count drawing right inside `_draw_crown()`.
- **Untouched**: `scripts/ui/world_overlay.gd` and `scripts/ui/hud_marks.gd` were not modified (reserved for Opus's `look` lane).

## Art needed
1. **Woodcut glyphs `.`, `K`, `M` in [scripts/ui/woodcut.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/ui/woodcut.gd) `GLYPHS`** (same 30-unit em height and rough woodcut knife style as `"0"-"9"`):
   - `"."`: advance ~`8.0`, box `(8, 30)`, low cut dot sitting near baseline (`y ≈ 23..29`).
   - `"K"`: advance ~`22.0`, box `(22, 30)`, full-cap woodcut uppercase K matching the stroke weight of `"0"-"9"`.
   - `"M"`: advance ~`27.0`, box `(27, 30)`, full-cap woodcut uppercase M matching the stroke weight of `"0"-"9"`.
   - Once added to `Woodcut.GLYPHS`, [chain_marks.gd](file:///C:/Users/Home/Documents/plaag-fights/scripts/modes/endless/chain_marks.gd) will automatically render them with `Woodcut.number()` (bone fill + ink rim) and stop falling back to `UiKit.display_font()`.
2. **Optional shrug release flourish** (currently standing in with existing `Light.RING` warn/burn + `Vfx &"foe_ward"` + `church.bits.spear`): if desired, a dedicated radial outward dust/shock stroke cut (~`6.5 m` radius world-space ground mark or `foe_shrug` burst) to visually distinguish the stun-end shrug from a Ward activation roar.
